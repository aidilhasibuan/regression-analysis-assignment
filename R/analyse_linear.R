linear_data <- read.csv("data/linear-regression.csv")
linear_data$obesity <- factor(linear_data$obesity, c("not obese", "obese"))
continuous <- c("qol", "years_working", "phys_activity")
labels <- c("Quality of life", "Years working", "Physical activity")
stopifnot(
  nrow(linear_data) == 400L, !anyNA(linear_data),
  all(linear_data$qol >= 0 & linear_data$qol <= 100),
  all(linear_data$years_working >= 0 & linear_data$years_working <= 40),
  all(linear_data$phys_activity >= 0 & linear_data$phys_activity <= 10)
)
model1 <- lm(qol ~ years_working + phys_activity + obesity, linear_data)
model2 <- lm(qol ~ years_working + phys_activity * obesity, linear_data)
comparison <- anova(model1, model2)

describe <- function(x) c(Mean = mean(x), SD = sd(x), Median = median(x), IQR = IQR(x))
descriptive <- t(vapply(linear_data[continuous], describe, numeric(4)))
rownames(descriptive) <- labels
frequency <- table(linear_data$obesity)
correlations <- cor(linear_data[continuous])
dimnames(correlations) <- list(labels, labels)

pvalue <- function(x) ifelse(x < 0.001, "<0.001", sprintf("%.3f", x))
coefficient_table <- function(model) {
  estimates <- coef(summary(model))
  ci <- confint(model)
  data.frame(
    Term = c("Intercept", "Years working", "Physical activity", "Obese vs. not obese",
             "Physical activity × obesity")[seq_len(nrow(estimates))],
    Estimate = estimates[, 1], SE = estimates[, 2], Lower = ci[, 1],
    Upper = ci[, 2], P = pvalue(estimates[, 4]), row.names = NULL
  )
}
fit_statistics <- function(model) {
  fit <- summary(model)
  f <- fit$fstatistic
  c(R2 = fit$r.squared, Adjusted_R2 = fit$adj.r.squared,
    F = unname(f[1]), df1 = unname(f[2]), df2 = unname(f[3]),
    P = pf(f[1], f[2], f[3], lower.tail = FALSE))
}

# Use the same screening conventions for both models.
influence_summary <- function(model) {
  n <- nobs(model)
  p <- length(coef(model))
  cook <- cooks.distance(model)
  leverage <- hatvalues(model)
  beta <- dfbetas(model)
  flags <- cbind(
    "Cook" = cook > 4 / n,
    "Leverage" = leverage > 2 * p / n,
    "DFBETAS" = apply(abs(beta) > 2 / sqrt(n), 1, any)
  )
  list(cook = cook, leverage = leverage, beta = beta, flags = flags,
       limits = c(4 / n, 2 * p / n, 2 / sqrt(n)),
       flagged = which(rowSums(flags) > 0))
}
inf1 <- influence_summary(model1)
inf2 <- influence_summary(model2)
# Sensitivity analysis only. The all-observation fit is the primary analysis.
sensitivity1 <- update(model1, subset = -inf1$flagged)
sensitivity2 <- update(model2, subset = -inf2$flagged)
largest_cook <- which.max(inf2$cook)
single_case <- update(model2, subset = -largest_cook)

# A linear contrast yields the obese-group activity slope and its interval.
contrast <- function(model, weights) {
  estimate <- sum(weights * coef(model))
  se <- sqrt(drop(t(weights) %*% vcov(model) %*% weights))
  c(estimate = estimate, lower = estimate - qt(.975, df.residual(model)) * se,
    upper = estimate + qt(.975, df.residual(model)) * se)
}
slopes <- rbind(
  "Not obese" = contrast(model2, c(0, 0, 1, 0, 0)),
  "Obese" = contrast(model2, c(0, 0, 1, 0, 1))
)
prediction_grid <- expand.grid(
  years_working = mean(linear_data$years_working),
  phys_activity = seq(0, 10, length.out = 101),
  obesity = levels(linear_data$obesity)
)
predictions <- cbind(prediction_grid, predict(model2, prediction_grid, interval = "confidence"))

# Supplement the residual plots with targeted checks.
quadratic_model <- update(model2, . ~ . + I(years_working^2) +
                            I(phys_activity^2) * obesity)
curvature_p <- anova(model2, quadratic_model)[2, "Pr(>F)"]
variance_model <- lm(I(residuals(model2)^2) ~ years_working +
                       phys_activity * obesity, linear_data)
variance_lm <- nobs(model2) * summary(variance_model)$r.squared
variance_p <- pchisq(variance_lm, length(coef(variance_model)) - 1, lower.tail = FALSE)
normality_p <- shapiro.test(residuals(model2))$p.value
lag_one <- cor(head(residuals(model2), -1), tail(residuals(model2), -1))

# Use a consistent palette for obesity groups throughout the report.
palette_groups <- c("not obese" = "#176B83", "obese" = "#AD4937")
draw_diagnostics <- function(model) {
  previous <- par(mfrow = c(2, 2), mar = c(4, 4, 2.4, 1))
  on.exit(par(previous))
  plot(model, which = c(1, 2, 3), id.n = 0)
  plot(seq_len(nobs(model)), residuals(model), pch = 19, cex = .5,
       col = "#176B83", xlab = "Simulation row order", ylab = "Residual",
       main = "Residuals by row order")
  abline(h = 0, lty = 2)
}
draw_influence <- function(influence) {
  previous <- par(mfrow = c(1, 3), mar = c(4, 4, 2.4, 1))
  on.exit(par(previous))
  values <- list(influence$cook, influence$leverage, apply(abs(influence$beta), 1, max))
  names(values) <- c("Cook's distance", "Leverage", "Maximum absolute DFBETAS")
  for (i in seq_along(values)) {
    plot(values[[i]], type = "h", xlab = "CSV data row", ylab = names(values)[i],
         col = "#176B83")
    abline(h = influence$limits[i], col = "#AD4937", lty = 2)
  }
}

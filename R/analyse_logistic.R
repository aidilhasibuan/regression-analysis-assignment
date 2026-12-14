logistic_data <- read.csv("data/logistic-regression.csv")
logistic_data$depression <- factor(logistic_data$depression,
                                   c("not depressed", "depressed"))
logistic_data$obesity <- factor(logistic_data$obesity, c("not obese", "obese"))
stopifnot(
  nrow(logistic_data) == 400L, !anyNA(logistic_data),
  all(logistic_data$years_working >= 0 & logistic_data$years_working <= 40),
  all(logistic_data$phys_activity >= 0 & logistic_data$phys_activity <= 10),
  all(table(logistic_data$obesity, logistic_data$depression) > 0)
)

continuous <- c("years_working", "phys_activity")
categorical <- c("depression", "obesity")
labels <- c("Years working", "Physical activity")
describe <- function(x) c(Mean = mean(x), SD = sd(x), Median = median(x), IQR = IQR(x))
descriptive <- t(vapply(logistic_data[continuous], describe, numeric(4)))
rownames(descriptive) <- labels
frequency <- do.call(rbind, lapply(categorical, function(variable) {
  counts <- table(logistic_data[[variable]])
  data.frame(Variable = variable, Category = names(counts), Count = as.integer(counts),
             Proportion = as.numeric(prop.table(counts)))
}))
correlations <- cor(logistic_data[continuous])
dimnames(correlations) <- list(labels, labels)
group_events <- table(logistic_data$obesity, logistic_data$depression)

model0 <- glm(depression ~ 1, data = logistic_data, family = binomial())
model1 <- glm(depression ~ years_working + phys_activity + obesity,
              data = logistic_data, family = binomial())
model2 <- glm(depression ~ years_working + phys_activity * obesity,
              data = logistic_data, family = binomial())
stopifnot(model1$converged, model2$converged)
comparison <- anova(model1, model2, test = "LRT")
pvalue <- function(x) ifelse(x < .001, "<0.001", sprintf("%.3f", x))
number <- function(x, digits = 2) sprintf(paste0("%.", digits, "f"), x)

terms_display <- c("Intercept", "Years working", "Physical activity",
                   "Obese vs. not obese", "Physical activity × obesity")
coefficient_table <- function(model) {
  estimates <- coef(summary(model))
  beta <- estimates[, 1]
  se <- estimates[, 2]
  limits <- cbind(beta - qnorm(.975) * se, beta + qnorm(.975) * se)
  data.frame(Term = terms_display[seq_along(beta)], Beta = beta, SE = se,
             Lower_beta = limits[, 1], Upper_beta = limits[, 2], OR = exp(beta),
             Lower_OR = exp(limits[, 1]), Upper_OR = exp(limits[, 2]),
             P = pvalue(estimates[, 4]), row.names = NULL)
}
fit_statistics <- function(model) {
  c(AIC = AIC(model),
    McFadden = 1 - as.numeric(logLik(model) / logLik(model0)),
    Deviance = deviance(model), df = df.residual(model))
}
result <- coefficient_table(model2)
odds_contrast <- function(model, weights) {
  estimate <- sum(weights * coef(model))
  se <- sqrt(drop(t(weights) %*% vcov(model) %*% weights))
  exp(c(OR = estimate, Lower = estimate - qnorm(.975) * se,
        Upper = estimate + qnorm(.975) * se))
}
slopes <- rbind(
  "Not obese" = odds_contrast(model2, c(0, 0, 1, 0, 0)),
  "Obese" = odds_contrast(model2, c(0, 0, 1, 0, 1))
)
predicted_probability <- function(activity) {
  grid <- expand.grid(phys_activity = activity,
                      obesity = levels(logistic_data$obesity),
                      years_working = mean(logistic_data$years_working))
  eta <- predict(model2, grid, type = "link", se.fit = TRUE)
  transform(grid, Probability = plogis(eta$fit),
            Lower = plogis(eta$fit - qnorm(.975) * eta$se.fit),
            Upper = plogis(eta$fit + qnorm(.975) * eta$se.fit))
}
predictions <- predicted_probability(seq(0, 10, length.out = 101))
illustration <- predicted_probability(c(2, 7))

# Test departures from linearity on the logit scale, including group-specific curvature.
curvature_test <- function(model, group_curves = FALSE) {
  expanded <- if (group_curves) {
    update(model, . ~ . + I(years_working^2) + I(phys_activity^2) * obesity)
  } else {
    update(model, . ~ . + I(years_working^2) + I(phys_activity^2))
  }
  anova(model, expanded, test = "LRT")[2, "Pr(>Chi)"]
}
curvature_p <- c(curvature_test(model1), curvature_test(model2, TRUE))
vif <- function(model) {
  design <- model.matrix(model)[, -1, drop = FALSE]
  vapply(seq_len(ncol(design)), function(i) {
    fit <- lm(design[, i] ~ design[, -i, drop = FALSE])
    1 / (1 - summary(fit)$r.squared)
  }, numeric(1))
}
centred <- transform(logistic_data, activity_centred = phys_activity - mean(phys_activity))
centred_model <- glm(depression ~ years_working + activity_centred * obesity,
                     data = centred, family = binomial())
stopifnot(isTRUE(all.equal(fitted(centred_model), fitted(model2), tolerance = 1e-8)))
vif_table <- data.frame(Term = terms_display[-1], Model_1 = c(vif(model1), NA),
                        Model_2 = vif(model2), Model_2_centred = vif(centred_model))
lag_one <- function(model) {
  r <- residuals(model, type = "pearson")
  cor(head(r, -1), tail(r, -1))
}
lag_cor <- c(lag_one(model1), lag_one(model2))

influence_summary <- function(model) {
  n <- nobs(model)
  limits <- c(4 / n, 2 * length(coef(model)) / n, 2 / sqrt(n))
  values <- cbind(Cook = cooks.distance(model), Leverage = hatvalues(model),
                  DFBETAS = apply(abs(dfbetas(model)), 1, max))
  flags <- sweep(values, 2, limits, FUN = ">")
  list(limits = limits, values = values, flags = flags, flagged = which(rowSums(flags) > 0))
}
inf1 <- influence_summary(model1)
inf2 <- influence_summary(model2)
largest_cook <- which.max(inf2$values[, "Cook"])
without_one <- update(model2, subset = -largest_cook)
without_flags1 <- update(model1, subset = -inf1$flagged)
without_flags2 <- update(model2, subset = -inf2$flagged)
stopifnot(without_one$converged, without_flags1$converged, without_flags2$converged)
sensitivity <- data.frame(
  Term = terms_display, M1_all = c(exp(coef(model1)), NA),
  M1_omit_flags = c(exp(coef(without_flags1)), NA),
  M2_all = exp(coef(model2)), M2_omit_top_cook = exp(coef(without_one)),
  M2_omit_flags = exp(coef(without_flags2)), row.names = NULL
)

group_colours <- c("not obese" = "#176B83", "obese" = "#AD4937")
outcome_colours <- c("not depressed" = "#176B83", "depressed" = "#AD4937")
draw_influence <- function(influence) {
  old <- par(mfrow = c(1, 3), mar = c(4, 4, 2, 1))
  on.exit(par(old))
  axis_labels <- c("Cook’s distance", "Leverage", "Maximum |DFBETAS|")
  for (i in seq_along(axis_labels)) {
    plot(influence$values[, i], type = "h", xlab = "CSV data row",
         ylab = axis_labels[i], col = "#176B83")
    abline(h = influence$limits[i], col = "#AD4937", lty = 2)
  }
}

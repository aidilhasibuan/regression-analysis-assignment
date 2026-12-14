# Run from the repository root. This seed is independent of the linear dataset.
set.seed(20261215, kind = "Mersenne-Twister", normal.kind = "Inversion")
n <- 400L
years_working <- runif(n, 0, 40)
phys_activity <- runif(n, 0, 10)
obese <- rbinom(n, 1, 0.40)
log_odds <- -0.35 + 0.035 * years_working - 0.24 * phys_activity +
  1.45 * obese - 0.30 * phys_activity * obese
depressed <- rbinom(n, 1, plogis(log_odds))
logistic_data <- data.frame(
  depression = ifelse(depressed == 1, "depressed", "not depressed"),
  years_working, phys_activity,
  obesity = ifelse(obese == 1, "obese", "not obese")
)
dir.create("data", showWarnings = FALSE)
write.csv(logistic_data, "data/logistic-regression.csv", row.names = FALSE)

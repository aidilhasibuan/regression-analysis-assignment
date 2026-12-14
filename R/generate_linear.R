# Run from the repository root to reproduce the submitted CSV.
set.seed(20261214, kind = "Mersenne-Twister", normal.kind = "Inversion")
n <- 400L
years_working <- runif(n, 0, 40)
phys_activity <- runif(n, 0, 10)
obese <- rbinom(n, 1, 0.40)
qol <- 49 + 0.25 * years_working + 1.5 * phys_activity - 8 * obese +
  1.3 * phys_activity * obese + rnorm(n, 0, 7)

stopifnot(all(qol >= 0 & qol <= 100))
linear_data <- data.frame(
  qol, years_working, phys_activity,
  obesity = ifelse(obese == 1, "obese", "not obese")
)
dir.create("data", showWarnings = FALSE)
write.csv(linear_data, "data/linear-regression.csv", row.names = FALSE)

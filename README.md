# Regression analysis assignment

This project contains the linear regression component of the Continuous Assessment for Statistical Computation, Linear Regression and Logistic Regression.

| Path | Purpose |
|---|---|
| `data/linear-regression.csv` | Original 400 simulated observations in generation order |
| `R/generate_linear.R` | Recreates the CSV from the fixed random seed |
| `R/analyse_linear.R` | Summaries, regressions, diagnostics and sensitivity analyses |
| `linear-regression.qmd` | Quarto report with labelled tables, figures and interpretation |
| `linear-regression.html` | Self-contained rendered report |

## Reproduce the analysis

Install R, Quarto, and the R packages `knitr` and `rmarkdown`. Run from the project root.

```sh
Rscript R/generate_linear.R
Rscript R/analyse_linear.R
quarto render linear-regression.qmd
```

## Simulation specification

The 400 independent records comprise years working (Uniform 0–40), physical activity (Uniform 0–10), obesity (Bernoulli probability 0.40) and a continuous QOL outcome. Let obesity equal 1 for obese and 0 for not obese. The simulated QOL equals 49 + 0.25 × years working + 1.5 × physical activity − 8 × obesity + 1.3 × physical activity × obesity plus independent Gaussian noise with mean 0 and SD 7. The fixed seed is 20261214. The generated QOL values are checked against the 0–100 range. The model uses “not obese” as the reference. Simulation values are illustrative and contain no individual-level health records.

## Publication

The Quarto report links to the [public GitHub repository](https://github.com/aidilhasibuan/regression-analysis-assignment). Publish the rendered HTML on the assessment’s Posit Connect instance. Confirm the visibility setting allows the lecturer to open it. Confirm the full group roster for the assessment by editing the report author and group-member fields if additional names apply.

# Regression analysis assignment

This project contains both components of the Continuous Assessment for Statistical Computation, Linear Regression and Logistic Regression. Each component uses a separate set of 400 independently simulated observations.

- [Linear regression report on Posit Connect Cloud](https://01a274fc-76e7-8d5e-9811-68e2e47b413c.share.connect.posit.cloud/)
- [Logistic regression report on Posit Connect Cloud](https://01a27501-b157-dedb-5122-fd95538ce406.share.connect.posit.cloud/)
- [Logistic regression files and reproduction instructions](LOGISTIC.md)

## Linear regression files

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

Both Quarto reports link to this public GitHub repository.

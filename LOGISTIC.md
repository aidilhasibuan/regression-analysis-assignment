# Logistic regression component

| Path | Purpose |
|---|---|
| `data/logistic-regression.csv` | 400 simulated records in generation order |
| `R/generate_logistic.R` | Recreates the raw CSV using seed 20261215 |
| `R/analyse_logistic.R` | Fits models and computes summaries, diagnostics and predictions |
| `logistic-regression.qmd` | Quarto analysis, plots, tables and interpretation |
| `logistic-regression.html` | Self-contained rendered report |

## Run from the repository root

Install R and Quarto and the R packages `knitr` and `rmarkdown`.

```sh
Rscript R/generate_logistic.R
Rscript R/analyse_logistic.R
quarto render logistic-regression.qmd
```

## Simulation

Years working and physical activity are sampled independently from Uniform(0, 40) and Uniform(0, 10). Obesity is sampled independently from Bernoulli(0.40). The depression outcome is drawn independently per observation with log odds −0.35 + 0.035 × years working − 0.24 × activity + 1.45 × obesity − 0.30 × activity × obesity, where obesity is coded 1 for obese and 0 for not obese. The event in both fitted regressions is depression and the obesity reference category is not obese. These synthetic records contain no real patient information.

The [linear regression companion report](https://01a274fc-76e7-8d5e-9811-68e2e47b413c.share.connect.posit.cloud/) uses a separate simulated dataset.

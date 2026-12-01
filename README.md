# Health Data Science Lab (HDSL) v1.0

Open interactive laboratory for epidemiology, biostatistics and causal inference.

## Run locally (Windows / macOS / Linux)
Install R >= 4.2 and optionally RStudio. Extract this ZIP. Open `app.R` in RStudio, set working directory to the extracted HDSL-v1 folder, and run:

```r
source('install.R') # first run only
shiny::runApp('.')
```

## Four laboratories
- Big data: continuous measurement with additive systematic offset; oracle correction.
- Confounding: randomized noise, measured common cause, crude versus adjusted regression.
- Collider: randomized exposure, conditioning on a common effect opens a noncausal path.
- Missing data: MCAR/MAR/MNAR, complete case versus MAR regression standardization and oracle.

Every lab includes structural DAG, synthetic data, estimates, approximate Wald intervals, Monte Carlo sampling distributions, bias, empirical and model SE, RMSE, coverage and Monte Carlo SE. Download CSVs. Settings are captured when Monte Carlo runs; changes require rerunning. No patient records needed.

## Publishing
Deploy the directory to a Shiny server or shinyapps.io using `rsconnect::deployApp()` after configuring your own account. GitHub Pages alone cannot run this server-side Shiny application. Consider Quarto for companion bilingual tutorials. No public deployment has been performed.

## Limitations
R runtime was unavailable in the build environment; the R application has not been executed here. Run the smoke tests locally with `source('tests.R')` before deployment. DAGs are predefined, not an arbitrary graph editor. The GUI is English; tutorial explanations can be translated. Wald intervals are approximate; coverage is empirical, not guaranteed. Oracle results are available only in simulated data. No license chosen on the author's behalf.

Inspired by Gillen, DOI 10.1002/lrh2.70128; simulation framework: Morris et al., DOI 10.1002/sim.8086. These are original illustrative models, not replications of published patient-level results.

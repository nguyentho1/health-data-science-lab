# Run after installing runtime dependencies with install.R.
# Generate in a clean deployment environment and commit the resulting manifest.
stopifnot(requireNamespace("rsconnect", quietly=TRUE))
rsconnect::writeManifest(appDir=".", appFiles=c("app.R","R/engine.R","R/ui_components.R","R/dag_visualization.R","R/insights.R","R/i18n.R","www/hdsl.css","www/hdsl.js","www/i18n.js"))

# Presentation helpers: simulation calculations remain in engine.R.
scenario_path <- function(m, mechanism) {
  switch(as.character(m),
    "1" = "T and systematic offset B both affect the observed measurement Y. The oracle correction uses the known offset.",
    "2" = "A <- C -> Y is a backdoor path. In this model adjustment for C blocks it; A -> Y is the causal path.",
    "3" = "A -> K <- U -> Y is blocked until conditioning on collider K. Adjusting for K can open this noncausal path.",
    "4" = switch(mechanism, MCAR="R is independent of C and Y in the specified model.",
      MAR="C -> Y and C -> R: observed outcomes depend on C; regression standardization assumes this model is correctly specified.",
      MNAR="Y -> R: observation depends on the outcome itself. MAR standardization need not remove selection bias."))
}
single_insight <- function(fits, target, m) {
  x <- fits[1,]
  sprintf("In this sample, %s = %.3f and the population target = %.3f; the single-sample estimation error is %+.3f. This is not Monte Carlo empirical bias. %s",
    x$method, x$est, target, x$est-target, c(
    "A larger sample does not remove systematic measurement error.",
    "Compare crude and adjusted estimates to explore the common cause.",
    "Compare crude and collider-adjusted estimates.",
    "Compare complete-case, standardization and oracle estimates.")[m])
}
mc_insight <- function(z) {
  s <- z$summary
  paste0("Monte Carlo snapshot (", z$settings$B, " requested replications): ",
    paste(sprintf("%s: empirical bias %+.3f, coverage %.1f%%, valid %d, failed %d",
      s$method,s$bias,100*s$coverage,s$valid,s$failed), collapse="; "),
    ". Empirical bias averages estimation errors across valid replications. Coverage and bias have Monte Carlo uncertainty.")
}
experiment_code <- function(s, monte_carlo=FALSE) {
  args <- sprintf("module = %d, n = %d, b = %s, mechanism = %s",
    s$module, s$n, format(s$b, scientific=FALSE, trim=TRUE), dQuote(s$mechanism, q=FALSE))
  if (monte_carlo) paste0("source('R/engine.R')\nresult <- mc(",args,", B = ",s$B,", seed = ",s$seed,")\nresult$summary\n")
  else paste0("source('R/engine.R')\nset.seed(",s$seed,")\nresult <- simulate(",args,")\nresult$fits\n")
}

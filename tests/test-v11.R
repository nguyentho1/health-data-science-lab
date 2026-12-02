source("R/engine.R")
source("R/insights.R")
# Each emitted script must regenerate exactly the displayed computations.
for (m in 1:4) for (mechanism in c("MCAR","MAR","MNAR")) {
  s <- list(module=m,n=500,b=.6,mechanism=mechanism,B=8,seed=2026)
  set.seed(s$seed)
  expected <- simulate(m,s$n,s$b,mechanism)
  e <- new.env(parent=globalenv())
  eval(parse(text=experiment_code(s)),e)
  stopifnot(identical(expected,e$result))
  expected_mc <- do.call(mc,s)
  eval(parse(text=experiment_code(s,TRUE)),e)
  stopifnot(identical(expected_mc,e$result))
  stopifnot(grepl("not Monte Carlo empirical bias",single_insight(expected$fits,truth(m),m),fixed=TRUE))
  expected_mc$settings <- s
  stopifnot(grepl("empirical bias",mc_insight(expected_mc),fixed=TRUE))
  stopifnot(nchar(scenario_path(m,mechanism))>10)
}
# Definitional checks, including valid-replicate handling.
z <- mc(2,500,.6,"MAR",20,2026)
for(i in seq_len(nrow(z$summary))) {
  x <- z$raw[z$raw$method == z$summary$method[i],]
  stopifnot(isTRUE(all.equal(z$summary$bias[i],mean(x$est-truth(2)))))
  stopifnot(z$summary$valid[i]+z$summary$failed[i]==20)
}
cat("v1.1 scientific and reproducibility tests passed\n")

source('R/engine.R')
set.seed(2026)
for(m in 1:4) for(k in c('MCAR','MAR','MNAR')) {
 z<-simulate(m,2000,.6,k); stopifnot(nrow(z$data)==2000,all(is.finite(z$fits$est)),all(z$fits$se>=0))
}
for(m in 1:4) { z<-mc(m,500,.6,'MAR',20,2026); stopifnot(all(z$summary$coverage>=0 & z$summary$coverage<=1),all(z$summary$valid==20)) }
cat('Smoke tests passed\n')

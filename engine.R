# All outcomes are synthetic. Continuous outcomes except big-data proportion proxy.
scenarios <- c('Big data & systematic bias','Confounding','Collider bias','Missing data (MCAR / MAR / MNAR)')
# Exact population targets under specified structural equations.
truth <- function(module) if(module==1) 20 else if(module==4) 7.2 else -0.5
fit_coef <- function(formula, d, term='A') {
  f <- lm(formula, data=d); s <- coef(summary(f))[term,]
  c(est=unname(s[1]), se=unname(s[2]))
}
mean_est <- function(x) c(est=mean(x),se=sd(x)/sqrt(length(x)))
simulate <- function(module,n,b,mechanism='MAR') {
  C <- rnorm(n); e <- rnorm(n)
  if(module==1) {
    Y <- 20 + b*10 + 50*e
    d <- data.frame(Y=Y)
    fits <- rbind('Observed mean'=mean_est(Y),'Oracle bias correction'=mean_est(Y-b*10))
  } else if(module==2) {
    A <- rbinom(n,1,plogis(3*b*C)); Y <- -.5*A+2*C+e
    d <- data.frame(C,A,Y); fits <- rbind('Crude'=fit_coef(Y~A,d),'Adjusted C'=fit_coef(Y~A+C,d))
  } else if(module==3) {
    A <- rbinom(n,1,.5); U <- C; Y <- -.5*A+U+e
    K <- 2*b*A+2*b*U+rnorm(n)
    d <- data.frame(A,U,K,Y); fits <- rbind('Crude'=fit_coef(Y~A,d),'Adjusted collider K'=fit_coef(Y~A+K,d))
  } else {
    Y <- 7.2+.8*C+e
    p <- plogis(-.8 + if(mechanism=='MCAR') 0 else if(mechanism=='MAR') 3*b*C else 3*b*(Y-7.2))
    R <- rbinom(n,1,1-p); O <- ifelse(R==1,Y,NA)
    d <- data.frame(C,Y,R,O)
    # Regression standardization with delta-method SE accounting for random covariate distribution.
    f <- lm(O~C,d); X <- cbind(1,C); xm <- colMeans(X)
    pred <- as.vector(X%*%coef(f)); se <- sqrt(as.numeric(t(xm)%*%vcov(f)%*%xm)+var(pred)/n)
    fits <- rbind('Complete case'=mean_est(O[R==1]),'MAR standardization'=c(est=mean(pred),se=se),'Oracle full data'=mean_est(Y))
  }
  list(data=d, fits=data.frame(method=rownames(fits),est=fits[,1],se=fits[,2],row.names=NULL))
}
mc <- function(module,n,b,mechanism,B,seed) {
  set.seed(seed); target <- truth(module)
  z <- lapply(seq_len(B),function(i) tryCatch({x<-simulate(module,n,b,mechanism)$fits; x$rep<-i; x},error=function(e) NULL))
  d <- do.call(rbind,z); if(is.null(d)) stop('All simulations failed')
  d <- d[is.finite(d$est)&is.finite(d$se),]; d$covered <- abs(d$est-target)<=1.96*d$se
  s <- do.call(rbind,lapply(split(d,d$method),function(x) data.frame(method=x$method[1],valid=nrow(x),failed=B-nrow(x),bias=mean(x$est-target),empirical_SE=sd(x$est),mean_model_SE=mean(x$se),RMSE=sqrt(mean((x$est-target)^2)),coverage=mean(x$covered),MCSE_coverage=sqrt(mean(x$covered)*(1-mean(x$covered))/nrow(x)),MCSE_bias=sd(x$est)/sqrt(nrow(x)))))
  list(raw=d,summary=s)
}
dag_spec <- function(m,mechanism) {
  switch(m,'dag { T -> Y; B -> Y }','dag { C -> A; C -> Y; A -> Y }','dag { A -> Y; A -> K; U -> K; U -> Y }',switch(mechanism,MCAR='dag { C -> Y; R }',MAR='dag { C -> Y; C -> R }',MNAR='dag { C -> Y; Y -> R }'))
}

source("app.R")
shiny::testServer(server, {
  session$setInputs(module="2",n=500,b=.6,mechanism="MAR",B=50,seed=2026,run=0)
  stopifnot(one()$fits$method[1]=="Crude")
  stopifnot(grepl("single-sample",output$singleInsight,fixed=TRUE))
  session$setInputs(run=1)
  stopifnot(result()$settings$n==500)
  sample_before <- one()
  mc_before <- result()
  session$setInputs(language="vi")
  stopifnot(identical(one(),sample_before), identical(result(),mc_before))
  stopifnot(grepl("sai số", output$singleInsight, fixed=TRUE))
  stopifnot(grepl("độ chệch thực nghiệm", output$mcInsight, fixed=TRUE))
  session$setInputs(language="en")
  stopifnot(identical(one(),sample_before), identical(result(),mc_before))
  session$setInputs(n=900)
  stopifnot(result()$settings$n==500)
  stopifnot(grepl("n = 500",output$mcCode,fixed=TRUE))
  stopifnot(grepl("n = 900",output$singleCode,fixed=TRUE))
  for (i in 1:4) {
    session$setInputs(module=as.character(i))
    stopifnot(nrow(one()$data)==900)
    stopifnot(nchar(output$dagPath)>10)
  }
})
cat("v1.1 Shiny server tests passed\n")

# Build each diagram, including each missingness graph, to catch plotting errors.
for (module in 1:4) for (mechanism in c("MCAR","MAR","MNAR")) {
  built <- ggplot2::ggplot_build(dag_plot(module, mechanism))
  stopifnot(length(built$data) > 0)
}
cat("All DAG plots built successfully\n")

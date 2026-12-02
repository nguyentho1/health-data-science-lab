library(shiny)
library(bslib)
library(ggplot2)
library(dagitty)
library(ggdag)
library(DT)
source('R/engine.R')
source('R/ui_components.R')
source('R/dag_visualization.R')
source('R/insights.R')
ui <- page_sidebar(title='Health Data Science Lab | v1.1',theme=bs_theme(version=5,bootswatch='flatly',primary='#087D80'),
 tags$head(tags$link(rel='stylesheet',href='hdsl.css'),tags$script(src='hdsl.js')),
 sidebar=sidebar(width=300,selectInput('module','Laboratory',setNames(1:4,scenarios)),sliderInput('n','Sample size',200,10000,1000,step=100),sliderInput('b','Bias mechanism strength',0,1,.6,step=.05),conditionalPanel('input.module == "4"',selectInput('mechanism','Missingness mechanism',c('MCAR','MAR','MNAR'),selected='MAR')),numericInput('seed','Random seed',2026,min=1,max=2147483646),sliderInput('B','Monte Carlo replications',50,1000,200,step=50),actionButton('run','Run Monte Carlo',class='btn-primary'),hr(),helpText('Synthetic data only. Single experiment updates automatically. Monte Carlo uses a snapshot of settings.')),
 div(tags$button(type='button',class='btn btn-outline-secondary',`data-hdsl-teaching`='',`aria-pressed`='false','Teaching mode')),
 navset_card_tab(nav_panel('Overview & DAG',uiOutput('intro'),uiOutput('kpis'),div(class='hdsl-insight',textOutput('singleInsight')),div(class='hdsl-chart-stack',chart_card('Structural DAG','dag'),chart_card('Single experiment: estimate and 95% Wald CI','effects')),div(class='hdsl-insight',textOutput('dagPath')),card(card_header('Estimates'),div(class='table-responsive',tableOutput('estimates')))),
 nav_panel('Data explorer',chart_card('Synthetic data','dataPlot',360),DTOutput('data'),downloadButton('csv','Download synthetic data')),
 nav_panel('Monte Carlo',textOutput('mcSettings'),div(class='hdsl-insight',textOutput('mcInsight')),chart_card('Sampling distributions','mcPlot',350),DTOutput('metrics'),downloadButton('mcCSV','Download simulation results')),
 nav_panel('Reproducible R',p('Current settings reproduce the single experiment. Monte Carlo code uses the captured settings from the most recent run.'),h4('Current experiment'),verbatimTextOutput('singleCode'),h4('Monte Carlo snapshot'),verbatimTextOutput('mcCode')),
 nav_panel('Teaching notes',uiOutput('notes'),hr(),p('References: Gillen (2026), DOI 10.1002/lrh2.70128; Morris, White & Crowther (2019), DOI 10.1002/sim.8086.'),p('DAGs are assumed structural models, not learned from data. Confidence intervals are asymptotic; oracle estimators are teaching benchmarks, not feasible estimators in real data.'))))
server <- function(input,output,session){
 m <- reactive(as.integer(input$module)); mech <- reactive(if(is.null(input$mechanism)) 'MAR' else input$mechanism)
 one <- reactive({req(input$seed); set.seed(input$seed); simulate(m(),input$n,input$b,mech())})
 output$intro <- renderUI({tagList(h3(scenarios[m()]),p(c('Can larger samples make a biased answer more precise?','Can a beneficial intervention appear harmful?','Can adjustment create bias?','Can missing outcomes invalidate a complete-case analysis?')[m()]),p(paste('Population truth:',truth(m()))))})
 output$dag <- renderPlot({dag_plot(m(),mech())}, height=300)
 output$dagPath <- renderText(scenario_path(m(),mech()))
 output$kpis <- renderUI({f<-one()$fits; div(class='hdsl-kpis',kpi('Population target',sprintf('%.3f',truth(m()))),kpi('Sample size',format(input$n,big.mark=',')),kpi(f$method[1],sprintf('%.3f',f$est[1])),kpi('Single-sample error',sprintf('%+.3f',f$est[1]-truth(m()))))})
 output$singleInsight <- renderText(single_insight(one()$fits,truth(m()),m()))
 current_settings <- reactive(list(module=m(),n=input$n,b=input$b,mechanism=mech(),B=input$B,seed=input$seed))
 output$singleCode <- renderText(experiment_code(current_settings()))
 output$mcCode <- renderText({if(input$run==0) return('Run Monte Carlo to capture a snapshot.'); experiment_code(result()$settings,TRUE)})
 output$mcInsight <- renderText({if(input$run==0) return('Run Monte Carlo to estimate empirical bias and coverage.'); mc_insight(result())})
 output$effects <- renderPlot({d<-one()$fits; ggplot(d,aes(est,method))+geom_vline(xintercept=truth(m()),linetype=2,colour='#008577')+geom_errorbar(aes(xmin=est-1.96*se,xmax=est+1.96*se),width=.15,orientation='y')+geom_point(size=3,colour='#234f75')+theme_minimal()+labs(x='Estimate (dashed = population truth)',y=NULL)}, height=300)
 output$estimates <- renderTable({d<-one()$fits; transform(d,lower=est-1.96*se,upper=est+1.96*se,single_sample_error=est-truth(m()))},digits=3)
 output$dataPlot <- renderPlot({d<-one()$data; if(m()==1) ggplot(d,aes(Y))+geom_histogram(bins=35,fill='#234f75')+geom_vline(xintercept=20,colour='#008577')+theme_minimal() else if(m()==4) ggplot(d,aes(Y,fill=factor(R)))+geom_histogram(bins=35,position='identity',alpha=.55)+theme_minimal()+labs(fill='Observed (1=yes)',subtitle='Oracle view: true values shown even when missing') else ggplot(d,aes(factor(A),Y,fill=factor(A)))+geom_boxplot()+theme_minimal()+labs(x='Treatment',fill='Treatment')}, height=360)
 output$data <- renderDT({datatable(head(one()$data,1000),options=list(pageLength=10,scrollX=TRUE))})
 output$csv <- downloadHandler(filename=function() 'synthetic-data.csv',content=function(file) write.csv(one()$data,file,row.names=FALSE))
 result <- eventReactive(input$run,{withProgress(message='Running Monte Carlo',value=.2,{settings<-list(module=m(),n=input$n,b=input$b,mechanism=mech(),B=input$B,seed=input$seed); z<-do.call(mc,settings); z$settings<-settings; z})},ignoreInit=FALSE)
 output$mcSettings <- renderText({if(input$run==0) return('Click Run Monte Carlo to generate actual simulation results.'); s<-result()$settings; paste(scenarios[s$module], '| n =',s$n,'| strength =',s$b,'| mechanism =',s$mechanism,'| B =',s$B,'| seed =',s$seed)})
 output$mcPlot <- renderPlot({z<-result(); ggplot(z$raw,aes(est,fill=method))+geom_histogram(bins=35,alpha=.65)+facet_wrap(~method,scales='free_y')+geom_vline(xintercept=truth(z$settings$module),linetype=2)+theme_minimal()+theme(legend.position='none')+labs(x='Replicate estimate',y='Count')}, height=350)
 output$metrics <- renderDT({datatable(result()$summary,options=list(scrollX=TRUE)) |> formatRound(columns=3:9,digits=4)})
 output$mcCSV <- downloadHandler(filename=function() 'monte-carlo.csv',content=function(file) write.csv(result()$raw,file,row.names=FALSE))
 output$notes <- renderUI({tagList(h3(scenarios[m()]),p(c('Y = 20 + 10b + 50e. Y is a continuous measurement, not a bounded proportion. T is the fixed true mean; B is systematic measurement offset. Increasing n shrinks standard error, not bias.','C ~ N(0,1); A ~ Bernoulli(logit inverse(3bC)); Y = -0.5A + 2C + e. Adjusting for C blocks the backdoor path under this SCM.','A is randomized; K = 2bA + 2bU + noise; Y = -0.5A + U + e. Adjusting K opens A → K ← U → Y.','Y = 7.2 + 0.8C + e. R indicates observation; missingness depends on C (MAR), Y (MNAR), or neither (MCAR). MAR regression standardization may fail under MNAR.')[m()]),p('Try setting strength to zero, then increase it and compare crude, adjusted and oracle estimates. Run Monte Carlo and inspect bias, RMSE and coverage.'),p('The strength parameter is scenario-specific; values are not directly comparable across modules.'))})
}
shinyApp(ui,server)

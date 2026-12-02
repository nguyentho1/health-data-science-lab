chart_card <- function(title, output_id, height=300) {
  bslib::card(fill=FALSE, class="chart-fullscreen hdsl-chart",
    bslib::card_header(title,
      tags$button(type="button", class="btn btn-sm btn-outline-secondary float-end",
        `data-hdsl-fullscreen`="", "Full screen")),
    bslib::card_body(fill=FALSE, fillable=FALSE,
      plotOutput(output_id, height=paste0(height, 'px'))))
}
kpi <- function(label, value) div(class="hdsl-kpi",span(label),strong(value))

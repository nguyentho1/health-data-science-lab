# Deterministic node roles for the assumed structural diagrams.
dag_plot <- function(m, mechanism, lang='en') {
  graph <- ggdag::tidy_dagitty(dagitty::dagitty(dag_spec(m,mechanism)))
  roles <- switch(as.character(m),
    "1"=c(T="Target", B="Bias", Y="Outcome"),
    "2"=c(C="Confounder", A="Exposure", Y="Outcome"),
    "3"=c(A="Exposure", K="Collider", U="Common cause", Y="Outcome"),
    "4"=c(C="Covariate", Y="Outcome", R="Observation"))
  graph$data$role <- unname(roles[graph$data$name])
  ggplot(graph, aes(x=x,y=y,xend=xend,yend=yend)) +
    ggdag::geom_dag_edges() +
    ggdag::geom_dag_point(aes(colour=role),size=16) +
    ggdag::geom_dag_text(colour="white") +
    scale_colour_manual(values=c("Target"="#087D80","Bias"="#D97706","Outcome"="#142E43",
      "Confounder"="#D97706","Exposure"="#087D80","Collider"="#D97706",
      "Common cause"="#7E5A9B","Covariate"="#7E5A9B","Observation"="#D97706"),drop=TRUE, labels=function(x) if(lang=='vi') unname(c('Target'='Giá trị đích','Bias'='Sai lệch','Outcome'='Kết cục','Confounder'='Gây nhiễu','Exposure'='Phơi nhiễm','Collider'='Collider','Common cause'='Nguyên nhân chung','Covariate'='Đồng biến','Observation'='Quan sát')[x]) else x) +
    ggdag::theme_dag() + labs(colour=if(lang=="vi") "Vai trò biến" else "Node role")
}

library(shiny)
library(bslib)

ui <- page_sidebar(
  title = "Tabsets",
  sidebar = sidebar(
    resizable = FALSE,
    sliderInput("n", "Number of observations:",
                min = 1, max = 1000, value = 500),
    radioButtons("dist", "Distribution type:",
      c("Normal" = "norm", "Uniform" = "unif",
        "Log-normal" = "lnorm", "Exponential" = "exp"))
  ),
  navset_card_underline(
    title = "Visualizations",
    nav_spacer(),
    nav_panel("Plot", plotOutput("plot", height = 300)),
    nav_panel("Summary", verbatimTextOutput("summary")),
    nav_panel("Table", tableOutput("table"))
  )
)

server <- function(input, output, session) {
  datos <- reactive({
    set.seed(123)
    switch(input$dist, norm = rnorm(input$n), unif = runif(input$n),
           lnorm = rlnorm(input$n), exp = rexp(input$n))
  })
  output$plot <- renderPlot({
    hist(datos(), breaks = 30, col = "#75AADB", border = "white",
         main = paste0("r", input$dist, "(", input$n, ")"), xlab = "")
  })
  output$summary <- renderPrint(summary(datos()))
  output$table <- renderTable(data.frame(Value = head(datos(), 8)))
}

shinyApp(ui, server)

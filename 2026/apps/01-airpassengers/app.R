library(shiny)
library(bslib)

ui <- page_sidebar(
  sidebar = sidebar(
    sliderInput("meses", "Meses visibles", 12, 144, 48, step = 12),
    selectInput("color", "Color", c("Azul" = "steelblue", "Coral" = "coral3")),
    checkboxInput("log", "Escala logarítmica", FALSE)
  ),
  card(plotOutput("serie"))
)

server <- function(input, output, session) {
  output$serie <- renderPlot({
    serie <- window(AirPassengers, end = time(AirPassengers)[input$meses])
    plot(serie, col = input$color, log = if (input$log) "y" else "",
         lwd = 2, xlab = "Año", ylab = "Pasajeros (miles)")
  })
}

shinyApp(ui, server)

library(shiny)
library(bslib)


ui <- page_sidebar(
  sidebar = sidebar(
    sliderInput("a", "Amplitud", 0.1, 2, 1,
                step = 0.1),
    sliderInput("f", "Frecuencia", 1, 10, 2,
                step = 1, animate = TRUE)
  ),
  plotOutput("onda")
)

server <- function(input, output, session) {
  output$onda <- renderPlot({
    x <- seq(0, 2 * pi, length.out = 500)
    plot(x, input$a * sin(input$f * x),
         type = "l", ylim = c(-2, 2))
  })
}

app <- shinyApp(ui, server)

# Se inicia la app.
runApp(app)

library(shiny)
library(bslib)

ui <- page_sidebar(
  title = "Hello Shiny!",
  sidebar = sidebar(
    resizable = FALSE,
    sliderInput("bins", "Number of bins:",
                min = 1, max = 50, value = 30)
  ),
  plotOutput("distPlot", height = 300)
)

server <- function(input, output, session) {
  output$distPlot <- renderPlot({
    x <- faithful$waiting
    limites <- seq(min(x), max(x), length.out = input$bins + 1)
    hist(x, breaks = limites, col = "#75AADB", border = "white",
         main = "Histogram of waiting times",
         xlab = "Waiting time to next eruption (in mins)")
  })
}

shinyApp(ui, server)

library(shiny)
library(bslib)
library(forecast)

ui <- page_sidebar(
  title = "Pasajeros aéreos",
  sidebar = sidebar(
    sliderInput("horizonte", "Meses de pronóstico",
                min = 1, max = 24, value = 12, step = 1, ticks = TRUE),
    selectInput("color", "Color",
                c("Azul" = "steelblue", "Coral" = "coral3", "Verde" = "seagreen"))
  ),
  card(
    card_header("Pasajeros y pronóstico"),
    plotOutput("serie")
  )
)

server <- function(input, output, session) {

  output$serie <- renderPlot({

    pronostico <- forecast(AirPassengers, h = input$horizonte)

    plot(pronostico, fcol = input$color, flwd = 4, shadecols = grey(c(.94, .85)),
         xlab = "Año", ylab = "Pasajeros (miles)")
  })

}

shinyApp(ui, server)

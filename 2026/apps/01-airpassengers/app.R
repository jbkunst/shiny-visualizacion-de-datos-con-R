library(shiny)
library(bslib)
library(forecast)

pasajeros <- read.csv("https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/datos/passengers.csv")
serie <- ts(pasajeros$internacional, start = c(2010, 1), frequency = 12)

ui <- page_sidebar(
  title = "Pasajeros aéreos",
  sidebar = sidebar(resizable = FALSE,
    sliderInput("horizonte", "Meses de pronóstico",
                min = 6, max = 48, value = 12, step = 6, ticks = TRUE),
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

    pronostico <- forecast(serie, h = input$horizonte)

    plot(pronostico, fcol = input$color, flwd = 4, shadecols = grey(c(.94, .85)),
         xlab = "Año", ylab = "Pasajeros")
  })

}

shinyApp(ui, server)

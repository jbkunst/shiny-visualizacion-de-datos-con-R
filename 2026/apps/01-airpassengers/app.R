library(shiny)
library(bslib)
library(forecast)

url <- paste0(
  "https://jkunst.com/",
  "shiny-visualizacion-de-datos-con-R/",
  "2026/datos/passengers.csv"
)
pasajeros <- read.csv(url)
serie <- ts(
  pasajeros$internacional,
  start = c(2010, 1),
  frequency = 12
)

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

    pronostico <- forecast(serie, h = input$horizonte)

    plot(pronostico, fcol = input$color, flwd = 4, shadecols = grey(c(.94, .85)),
         xlab = "Año", ylab = "Pasajeros")
  })

}

shinyApp(ui, server)

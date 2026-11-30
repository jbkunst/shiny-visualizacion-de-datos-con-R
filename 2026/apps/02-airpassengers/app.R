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
    sliderInput("nivel", "Nivel del intervalo de predicción",
                min = 80, max = 95, value = 95, step = 5, post = "%"),
    selectInput("color", "Color",
                c("Azul" = "steelblue", "Coral" = "coral3", "Verde" = "seagreen"))
  ),
  card(
    card_header("Pasajeros y pronóstico"),
    plotOutput("serie")
  ),
  card(
    card_header("Pronóstico por mes"),
    tableOutput("pronosticos")
  )
)

server <- function(input, output, session) {
  output$serie <- renderPlot({
    ajuste <- forecast(serie, h = input$horizonte,
                       level = input$nivel)
    plot(ajuste, fcol = input$color, flwd = 4, shadecols = "grey90",
         xlab = "Año", ylab = "Pasajeros")
  })

  output$pronosticos <- renderTable({
    ajuste <- forecast(serie, h = input$horizonte,
                       level = input$nivel)
    as.data.frame(ajuste)
  })
}

shinyApp(ui, server)

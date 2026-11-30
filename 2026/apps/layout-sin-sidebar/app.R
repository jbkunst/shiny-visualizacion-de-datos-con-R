library(shiny)
library(bslib)
library(forecast)

ui <- page_fillable(
  card(
    fill = FALSE,
    card_header("Pasajeros aéreos · Controles"),
    sliderInput("horizonte", "Meses de pronóstico",
                min = 6, max = 48, value = 12, step = 6)
  ),
  layout_columns(
    card(card_header("Pronóstico"), plotOutput("serie")),
    card(card_header("Por mes"), tableOutput("tabla")),
    col_widths = c(8, 4)
  )
)

server <- function(input, output, session) {
  pronostico <- reactive({
    forecast(AirPassengers, h = input$horizonte, level = 95)
  })
  output$serie <- renderPlot({ plot(pronostico()) })
  output$tabla <- renderTable({ as.data.frame(pronostico()) })
}

shinyApp(ui, server)

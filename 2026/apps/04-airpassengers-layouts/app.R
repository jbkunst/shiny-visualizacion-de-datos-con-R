library(shiny)
library(bslib)
library(forecast)

pasajeros <- read.csv("https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/datos/passengers.csv")
serie <- ts(pasajeros$internacional, start = c(2010, 1), frequency = 12)

# Layout
ui <- page_sidebar(
  title = "La app de pasajeros",
  # Controles
  sidebar = sidebar(
    resizable = FALSE,
    sliderInput("horizonte", "Meses de pronóstico", 6, 48, 12, step = 6),
    sliderInput("nivel", "Nivel del intervalo", 80, 99, 95,
                step = 5, post = "%")
  ),
  # Distribución
  layout_columns(
    # Indicadores
    layout_columns(
      layout_columns(
        value_box("Pasajeros previstos acumulados", textOutput("acumulado"),
          showcase = bsicons::bs_icon("people", size = "2rem")),
        value_box("Mes del máximo esperado", textOutput("mes_maximo"),
          showcase = bsicons::bs_icon("calendar-event", size = "2rem")),
        col_widths = c(12, 12), gap = 16
      ),
      # Tarjetas
      card(card_header("Pasajeros y pronóstico"), plotOutput("serie", height = "100%")),
      col_widths = c(4, 8)
    ),
    layout_columns(
      card(card_header("Pronóstico por mes"), tableOutput("pronosticos")),
      card(card_header("Pasajeros previstos por mes"), plotOutput("barras", height = "100%")),
      col_widths = c(6, 6)
    ),
    col_widths = c(12, 12),
    row_heights = "minmax(0, 1fr)"
  )
)

# Servidor
server <- function(input, output, session) {
  # Pronóstico
  pronostico <- reactive({
    forecast(serie, h = input$horizonte, level = input$nivel)
  })

  # Resumen
  resumen <- reactive({
    as.data.frame(pronostico()) |>
      tibble::as_tibble(rownames = "mes") |>
      setNames(c("mes", "pasajeros", "inferior", "superior"))
  })

  # Acumulado
  output$acumulado <- renderText({
    format(round(sum(resumen()$pasajeros)),
           big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
  })

  # Máximo
  output$mes_maximo <- renderText({
    datos <- resumen()
    datos$mes[which.max(datos$pasajeros)]
  })

  # Outputs del gráfico y la tabla
  output$serie <- renderPlot({
    plot(pronostico(), fcol = "#52717D", flwd = 3, shadecols = "grey90",
         main = "", xlab = "Año", ylab = "Pasajeros")
  })
  # Gráfico de barras
  output$barras <- renderPlot({
    datos <- resumen()
    barplot(datos$pasajeros, names.arg = seq_len(nrow(datos)),
            xlab = "Mes del horizonte", ylab = "Pasajeros")
  })

  # Tabla
  output$pronosticos <- renderTable({
    resumen()
  }, digits = 1)
}

shinyApp(ui, server)

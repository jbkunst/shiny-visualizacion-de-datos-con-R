library(shiny)
library(bslib)
library(forecast)
library(highcharter)
library(DT)

url <- "https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/datos/passengers.csv"
pasajeros <- read.csv(url)
serie <- ts(pasajeros$internacional, start = c(2010, 1), frequency = 12)

tema_curso <- bs_theme(
  version = 5,
  bg = "#F4F4F1",
  fg = "#172B4D",
  primary = "#0E4F5A",
  secondary = "#607D84",
  "navbar-bg" = "#0E4F5A",
  "card-bg" = "#FFFFFF",
  base_font = font_google("IBM Plex Sans", local = FALSE),
  heading_font = "IBM Plex Sans",
  "border-radius" = "0.65rem"
)

hc_set_theme("bslib")

# Layout
ui <- page_sidebar(
  title = "La app de pasajeros",
  theme = tema_curso,
  # Controles
  sidebar = sidebar(
    sliderInput("horizonte", "Meses de pronóstico", 6, 48, 12, step = 6),
    sliderInput("nivel", "Nivel del intervalo", 80, 95, 95,
                step = 5, post = "%")
  ),
  # Indicadores
  layout_columns(
    layout_columns(
      value_box("Pasajeros previstos acumulados", textOutput("acumulado"),
        showcase = tags$span(class = "text-primary",
          bsicons::bs_icon("people", size = "2rem"))),
      value_box("Mes del máximo esperado", textOutput("mes_maximo"),
        showcase = tags$span(class = "text-primary",
          bsicons::bs_icon("calendar-event", size = "2rem"))),
      col_widths = c(12, 12), gap = 16
    ),
    # Tarjetas
    card(card_header("Pasajeros y pronóstico"), highchartOutput("serie", height = "100%"), full_screen = TRUE),
    col_widths = c(4, 8)
  ),
  layout_columns(
    card(card_header("Pronóstico por mes"), DTOutput("pronosticos"), full_screen = TRUE),
    card(card_header("Pasajeros previstos por mes"), highchartOutput("barras", height = "100%"), full_screen = TRUE),
    col_widths = c(6, 6)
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
  output$serie <- renderHighchart({
    hchart(pronostico())
  })

  # Gráfico de barras
  output$barras <- renderHighchart({
    hchart(resumen(), "column", hcaes(x = mes, y = pasajeros))
  })

  # Tabla
  output$pronosticos <- renderDT({
    datatable(resumen(), rownames = FALSE, class = "compact stripe hover", options = list(pageLength = 6, dom = "tp")) |>
      formatRound(columns = 2:4, digits = 1) |>
      formatStyle(columns = 1:4, padding = "3px 8px")
  }, server = FALSE)
}

shinyApp(ui, server)

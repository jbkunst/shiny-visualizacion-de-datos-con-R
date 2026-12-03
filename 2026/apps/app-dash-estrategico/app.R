library(shiny)
library(bslib)
library(dplyr)

anual <- modeldata::ames |>
  filter(Year_Sold <= 2009) |>
  group_by(anio = Year_Sold) |>
  summarise(ventas = n(), monto = sum(Sale_Price), .groups = "drop")
numero <- function(x, decimales = 0) {
  formatC(x, format = "f", digits = decimales, big.mark = ".", decimal.mark = ",")
}
indicador <- value_box_theme(bg = "#edf2f5", fg = "#174a70")

ui <- page_fillable(
  title = "Ames · Balance anual",
  theme = bs_theme(version = 5, primary = "#174a70", base_font = "system-ui"),
  tags$style("body { font-size: 14px; } h3 { margin-top: .4rem; } .value-box-area { padding: 1rem 1.25rem; } .value-box-value { font-size: 2rem; } .value-box-value small { font-size: .85rem; display: block; margin-top: .4rem; } .shiny-plot-output > img { display: block; width: 100%; height: 100%; object-fit: contain; }"),
  layout_columns(
    tags$div(h3("Ames · Balance anual"), p("Resumen del monto transado · millones de USD nominales")),
    selectInput("anio", "Año del resumen", anual$anio, selected = 2009),
    col_widths = c(9, 3), fill = FALSE, fillable = FALSE
  ),
  layout_columns(
    layout_columns(
      value_box(textOutput("titulo_actual", inline = TRUE),
        textOutput("monto", inline = TRUE),
        theme = indicador, fill = TRUE, min_height = 0),
      value_box(textOutput("titulo_anterior", inline = TRUE),
        textOutput("monto_anterior", inline = TRUE),
        theme = indicador, fill = TRUE, min_height = 0),
      value_box("Variación frente al año anterior",
        tags$div(textOutput("variacion", inline = TRUE),
          tags$small(textOutput("cambio_monto", inline = TRUE))),
        theme = indicador, fill = TRUE, min_height = 0),
      col_widths = c(12, 12, 12), row_heights = "minmax(0, 1fr)"
    ),
    card(
      card_header("Monto transado por año · millones de USD nominales"),
      plotOutput("evolucion", height = "100%"),
      card_footer(
        textOutput("alcance"),
        a("Datos: modeldata::ames", href = "https://modeldata.tidymodels.org/reference/ames.html",
          target = "_blank", rel = "noopener"),
        " · Se usan años completos de 2006–2009."
      ),
      min_height = 0
    ),
    col_widths = c(3, 9),
    row_heights = "minmax(0, 1fr)"
  )
)

server <- function(input, output, session) {
  balance <- reactive({
    req(input$anio)
    filter(anual, anio == as.integer(input$anio))
  })
  anterior <- reactive(filter(anual, anio == as.integer(req(input$anio)) - 1L))
  output$titulo_actual <- renderText(paste("Monto transado ·", input$anio))
  output$titulo_anterior <- renderText(paste("Monto transado ·", as.integer(input$anio) - 1L))
  output$monto <- renderText(numero(balance()$monto / 1e6, 1))
  output$monto_anterior <- renderText({
    if (!nrow(anterior())) return("Sin referencia")
    numero(anterior()$monto / 1e6, 1)
  })
  output$variacion <- renderText({
    if (!nrow(anterior())) return("—")
    diferencia <- (balance()$monto - anterior()$monto) / 1e6
    paste0(if (diferencia > 0) "+" else "", numero(diferencia, 1))
  })
  output$cambio_monto <- renderText({
    if (!nrow(anterior())) return("Sin año anterior en la base")
    porcentaje <- 100 * (balance()$monto / anterior()$monto - 1)
    paste0(if (porcentaje > 0) "+" else "", numero(porcentaje, 1), " %")
  })
  output$alcance <- renderText({
    paste0(numero(balance()$ventas), " ventas registradas en ", input$anio,
      ". El monto suma sus precios; corresponde a transacciones de la base.")
  })
  output$evolucion <- renderPlot({
    par(mar = c(3.5, 4, 2, 1), mgp = c(2.4, .7, 0), cex = 1)
    barras <- barplot(anual$monto / 1e6, names.arg = anual$anio,
      col = ifelse(anual$anio == as.integer(req(input$anio)), "#326d91", "#b8c4cb"),
      border = NA, xlab = "Año", ylab = "Millones de USD",
      ylim = c(0, max(anual$monto / 1e6) * 1.18))
    text(barras, anual$monto / 1e6, labels = numero(anual$monto / 1e6, 1),
      pos = 3, col = "#174a70")
  }, res = 96)
}

shinyApp(ui, server)

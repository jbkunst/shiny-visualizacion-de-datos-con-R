library(shiny)
library(bslib)
library(dplyr)

casas <- modeldata::ames |>
  filter(Year_Sold <= 2009) |>
  transmute(barrio = gsub("_", " ", Neighborhood), anio = Year_Sold,
    trimestre = (Mo_Sold - 1L) %/% 3L + 1L, precio = Sale_Price)
numero <- function(x) {
  ifelse(is.na(x), "—", formatC(x, format = "f", digits = 0, big.mark = ".", decimal.mark = ","))
}
periodos <- expand.grid(trimestre = 1:4, anio = 2007:2009) |>
  mutate(indice = anio * 4L + trimestre - 1L,
    etiqueta = paste0(anio, " · Trimestre ", trimestre))

ui <- page_sidebar(
  title = "Ames · Comparación trimestral por barrio",
  theme = bs_theme(version = 5, primary = "#174a70", base_font = "system-ui"),
  tags$style("body { font-size: 14px; } .sidebar .shiny-input-container { margin-bottom: 0; } .sidebar p { margin: 0; }"),
  sidebar = sidebar(
    width = 240, resizable = FALSE, gap = "12px", padding = 12,
    selectInput("periodo", "Período del resumen",
      setNames(periodos$indice, periodos$etiqueta), selected = 2009 * 4 + 1),
    selectInput("referencia", "Período de comparación",
      c("Trimestre anterior" = "trimestre", "Mismo trimestre del año anterior" = "anio")),
    radioButtons("medida", "Medida", c("Ventas registradas" = "ventas", "Mediana del precio" = "mediana")),
    sliderInput("cantidad", "Barrios con más ventas en el período", 5, 10, 8, step = 1),
    textOutput("periodos_comparados"),
    p("La comparación trimestral puede reflejar estacionalidad."),
    a("Datos: modeldata::ames", href = "https://modeldata.tidymodels.org/reference/ames.html",
      target = "_blank", rel = "noopener")
  ),
  layout_columns(
    card(
      card_header(textOutput("titulo")),
      plotOutput("comparacion", height = "100%"),
      card_footer("El orden de los barrios se mantiene al cambiar la medida.")
    ),
    card(card_header("Actual y referencia"), tableOutput("resumen")),
    col_widths = c(8, 4)
  )
)

server <- function(input, output, session) {
  periodos_elegidos <- reactive({
    req(input$periodo, input$referencia)
    actual <- as.integer(input$periodo)
    anterior <- actual - if (input$referencia == "anio") 4L else 1L
    list(actual = actual, anterior = anterior)
  })
  etiqueta_periodo <- function(indice) {
    paste0(indice %/% 4L, " · T", indice %% 4L + 1L)
  }
  resumen_periodo <- function(indice) {
    casas |>
      filter(anio * 4L + trimestre - 1L == indice) |>
      group_by(barrio) |>
      summarise(ventas = n(), mediana = median(precio), .groups = "drop")
  }
  comparacion <- reactive({
    req(input$cantidad)
    periodos <- periodos_elegidos()
    actual <- resumen_periodo(periodos$actual)
    anterior <- resumen_periodo(periodos$anterior)
    actual |>
      arrange(desc(ventas), barrio) |>
      slice_head(n = as.integer(input$cantidad)) |>
      left_join(anterior, by = "barrio", suffix = c("_actual", "_anterior")) |>
      mutate(ventas_anterior = coalesce(ventas_anterior, 0L))
  })
  output$periodos_comparados <- renderText({
    periodos <- periodos_elegidos()
    paste(etiqueta_periodo(periodos$actual), "frente a", etiqueta_periodo(periodos$anterior))
  })
  output$titulo <- renderText({
    periodos <- periodos_elegidos()
    paste(etiqueta_periodo(periodos$actual), "frente a", etiqueta_periodo(periodos$anterior))
  })
  output$comparacion <- renderPlot({
    x <- comparacion()
    medida <- req(input$medida)
    escala <- if (medida == "mediana") 1000 else 1
    valores <- rbind(x[[paste0(medida, "_anterior")]], x[[paste0(medida, "_actual")]]) / escala
    par(mar = c(3.5, 8, 2, 1), mgp = c(2.2, .6, 0), cex = .95)
    barplot(valores[, ncol(valores):1, drop = FALSE], beside = TRUE, horiz = TRUE,
      names.arg = rev(x$barrio), las = 1, col = c("#b8c4cb", "#326d91"), border = NA,
      xlab = if (medida == "mediana") "Mediana del precio · miles de USD" else "Ventas registradas")
    legend("bottomright", c("Período de comparación", "Período seleccionado"),
      fill = c("#b8c4cb", "#326d91"), bty = "n", cex = .85)
  }, res = 96)
  output$resumen <- renderTable({
    x <- comparacion()
    medida <- req(input$medida)
    actual <- x[[paste0(medida, "_actual")]]
    anterior <- x[[paste0(medida, "_anterior")]]
    data.frame(Barrio = x$barrio, Actual = numero(actual), Anterior = numero(anterior),
      check.names = FALSE)
  }, striped = FALSE, bordered = FALSE, spacing = "s", rownames = FALSE)
}

shinyApp(ui, server)

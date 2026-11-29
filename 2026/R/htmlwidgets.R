# Examples follow the widget sequence used in slides-02.Rmd (2025).
estilo_widgets <- paste(estilo_pasajeros,
  ".bslib-page-main > .bslib-grid { flex: 1 1 0; min-height: 0; }",
  "#pronosticos { font-size: 13px; line-height: 1.3; }",
  "#pronosticos .paginate_button { padding: 4px 8px; }",
  "#pronosticos table.dataTable td { padding: 4px 6px; }")

codigo_iris <- c(
  "ggplot(iris, aes(Sepal.Length, Sepal.Width)) +",
  "  geom_point(aes(color = Species), size = 2.5) +",
  "  scale_color_viridis_d(end = .9) +",
  "  geom_smooth(method = \"lm\") +",
  "  facet_wrap(vars(Species)) +",
  "  theme_minimal()"
)

grafico_iris <- function(paso = 6L) {
  lineas <- codigo_iris[seq_len(paso)]
  lineas[length(lineas)] <- sub(" \\+$", "", tail(lineas, 1L))
  eval(parse(text = lineas))
}

codigo_ggplot <- function(paso) {
  lineas <- codigo_iris[seq_len(paso)]
  lineas[length(lineas)] <- sub(" \\+$", "", tail(lineas, 1L))
  cat(sprintf('```{.r code-line-numbers="%d"}', paso), lineas, "```", sep = "\n")
}

codigo_widget <- function(tipo) {
  codigo <- switch(tipo,
    plotly = c("library(ggplot2)", "library(plotly)", "", "p <-",
               paste0("  ", codigo_iris), "", "ggplotly(p)"),
    highcharter = c("library(highcharter)", "library(forecast)", "",
      "modelo <- forecast(auto.arima(AirPassengers))", "",
      "hchart(modelo) |>", "  hc_add_theme(hc_theme(preset = \"hcrt\")) |>",
      "  hc_navigator(enabled = TRUE) |>", "  hc_rangeSelector(enabled = TRUE) |>",
      "  hc_title(text = \"Proyección\")"),
    DT = c("library(DT)", "", "datatable(", "  paises, rownames = FALSE,",
      "  filter = \"top\",", "  options = list(pageLength = 6,", "                 lengthChange = FALSE)", ")"),
    leaflet = c("library(leaflet)", "", "leaflet(paises_mapa) |>", "  addTiles() |>",
      "  addMarkers(", "    lng = ~longitud, lat = ~latitud,",
      "    popup = ~paste(pais, esperanza_de_vida, \"años\"),", "    label = ~pais", "  ) |>",
      "  addProviderTiles(\"Esri.WorldImagery\")")
  )
  cat("```r", codigo, "```", sep = "\n")
}

mostrar_widget <- function(tipo) {
  switch(tipo,
    plotly = plotly::ggplotly(grafico_iris(), height = 470),
    highcharter = highcharter::hchart(forecast::forecast(forecast::auto.arima(AirPassengers))) |>
      highcharter::hc_add_theme(highcharter::hc_theme(preset = "hcrt")) |>
      highcharter::hc_navigator(enabled = TRUE) |>
      highcharter::hc_rangeSelector(enabled = TRUE) |>
      highcharter::hc_title(text = "Proyección") |>
      highcharter::hc_size(height = 470),
    DT = DT::datatable(paises, rownames = FALSE, filter = "top",
                      options = list(pageLength = 6, lengthChange = FALSE)),
    leaflet = leaflet::leaflet(paises_mapa, height = 470) |>
      leaflet::addTiles() |>
      leaflet::addMarkers(lng = ~longitud, lat = ~latitud,
                          popup = ~paste(pais, esperanza_de_vida, "años"), label = ~pais) |>
      leaflet::addProviderTiles("Esri.WorldImagery")
  )
}

codigo_widget_shiny <- function(paso = "base") {
  serie <- paso != "base"
  tabla <- paso %in% c("tabla", "barras")
  barras <- paso == "barras"
  codigo <- c("# UI simplificada",
    if (serie) 'card(highchartOutput("serie"))' else 'card(plotOutput("serie"))',
    if (tabla) 'card(DTOutput("pronosticos"))' else 'card(tableOutput("pronosticos"))',
    if (barras) 'card(highchartOutput("barras"))' else 'card(plotOutput("barras"))',
    rep("", 3L), "# Server simplificado",
    if (serie) "output$serie <- renderHighchart({" else "output$serie <- renderPlot({",
    if (serie) "  hchart(pronostico())" else "  plot(pronostico())", "})", "",
    if (tabla) "output$pronosticos <- renderDT({" else "output$pronosticos <- renderTable({",
    "  resumen()", "})", "",
    if (barras) "output$barras <- renderHighchart({" else "output$barras <- renderPlot({",
    if (barras) c('  hchart(resumen(), "column",', '         hcaes(x = mes, y = pasajeros))')
      else '  barplot(resumen()$pasajeros)', "})")
  lineas <- switch(paso, base = "", serie = "2,9-11", tabla = "3,13-15", barras = "4,17-20")
  cat(sprintf('```{.r .numberLines data-id="widgets-app-code" data-widget-highlight-lines="%s"}', lineas),
      codigo, "```", sep = "\n")
}

repaso_widgets <- function() {
  ruta <- "apps/06-airpassengers-widgets/app.R"
  fuente <- readLines(ruta, encoding = "UTF-8")
  rango <- function(desde, hasta) {
    a <- which(grepl(desde, fuente, fixed = TRUE))[1L]
    b <- which(grepl(hasta, fuente, fixed = TRUE))[1L]
    paste(a, b, sep = "-")
  }
  notas <- c("Highcharter y DT aportan las funciones Output de la UI y render del servidor.",
    "La UI conserva la distribución y conecta las tarjetas con los nuevos outputs.",
    "pronostico() y resumen() conservan los mismos cálculos reactivos.",
    "hchart() recibe el forecast para la serie y el dataframe para las barras.",
    "renderDT() devuelve la tabla interactiva de resumen().")
  names(notas) <- c("4-5", rango("# Indicadores", "col_widths = c(6, 6)"),
    rango("# Pronóstico", "# Acumulado"), rango("output$serie", "# Tabla"),
    rango("output$pronosticos", "}, server = FALSE)"))
  code_block(ruta, notas)
}

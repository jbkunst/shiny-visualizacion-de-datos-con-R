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

# El script descargable contiene los mismos ejemplos que se muestran y ejecutan.
ejemplo_widget <- function(tipo) {
  lineas <- readLines("R/script-htmlwidgets.R", encoding = "UTF-8")
  marcas <- grep("^## ---- ", lineas)
  i <- match(paste("## ----", tipo, "----"), lineas[marcas])
  fin <- c(marcas[-1] - 1L, length(lineas))[i]
  codigo <- lineas[(marcas[i] + 1L):fin]
  head(codigo, max(which(nzchar(codigo))))
}

codigo_widget <- function(tipo) {
  codigo <- switch(tipo,
    plotly = c("library(ggplot2)", "library(plotly)", "", "p <-",
               paste0("  ", codigo_iris), "", "ggplotly(p)"),
    highcharter = c("library(highcharter)", "library(forecast)", "",
      "modelo <- forecast(auto.arima(serie))", "",
      "hchart(modelo) |>", "  hc_add_theme(hc_theme(\"hcrt\")) |>",
      "  hc_rangeSelector(enabled = TRUE) |>",
      "  hc_navigator(enabled = FALSE) |>",
      "  hc_scrollbar(enabled = FALSE) |>",
      "  hc_title(text = \"Proyección\")"),
    DT = c(ejemplo_widget("Ames"), "", ejemplo_widget(tipo)),
    leaflet = ejemplo_widget(tipo)
  )
  cat("```r", codigo, "```", sep = "\n")
}

mostrar_widget <- function(tipo) {
  switch(tipo,
    plotly = plotly::ggplotly(grafico_iris(), height = 470),
    highcharter = highcharter::hchart(forecast::forecast(forecast::auto.arima(serie))) |>
      highcharter::hc_add_theme(highcharter::hc_theme("hcrt")) |>
      highcharter::hc_rangeSelector(enabled = TRUE) |>
      highcharter::hc_navigator(enabled = FALSE) |>
      highcharter::hc_scrollbar(enabled = FALSE) |>
      highcharter::hc_title(text = "Proyección") |>
      highcharter::hc_size(height = 470),
    DT =, leaflet = eval(parse(text = c(ejemplo_widget("Ames"), ejemplo_widget(tipo))))
  )
}

codigo_widget_shiny <- function(paso = "base") {
  serie <- paso != "base"
  tabla <- paso %in% c("tabla", "barras")
  barras <- paso == "barras"
  bibliotecas <- c("library(shiny)", "library(bslib)", "library(forecast)",
                   if (serie) "library(highcharter)", if (tabla) "library(DT)")
  codigo <- c(bibliotecas, "", "# UI simplificada",
    if (serie) 'card(highchartOutput("serie"))' else 'card(plotOutput("serie"))',
    if (tabla) 'card(DTOutput("pronosticos"))' else 'card(tableOutput("pronosticos"))',
    if (barras) 'card(highchartOutput("barras"))' else 'card(plotOutput("barras"))',
    "", "# Server simplificado",
    if (serie) "output$serie <- renderHighchart({" else "output$serie <- renderPlot({",
    if (serie) "  hchart(pronostico())" else "  plot(pronostico())", "})", "",
    if (tabla) "output$pronosticos <- renderDT({" else "output$pronosticos <- renderTable({",
    "  resumen()", "})", "",
    if (barras) "output$barras <- renderHighchart({" else "output$barras <- renderPlot({",
    if (barras) c('  hchart(resumen(), "column",', '         hcaes(x = mes, y = pasajeros))')
      else '  barplot(resumen()$pasajeros)', "})")
  lineas <- switch(paso, base = "", serie = "4,7,12-14", tabla = "5,9,17-19", barras = "10,21-24")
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

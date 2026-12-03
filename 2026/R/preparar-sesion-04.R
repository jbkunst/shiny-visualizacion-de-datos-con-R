# Preparación inicial; se ejecuta una vez desde 2026/.
paquetes <- c(
  "shiny", "bslib", "ellmer", "shinychat", "querychat", "duckdb",
  "dplyr", "modeldata", "leaflet", "ggplot2", "scales", "bsicons", "htmltools",
  "forecast", "DT", "tibble", "httr2"
)
faltantes <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltantes)) install.packages(faltantes, repos = "https://cloud.r-project.org")
if (!requireNamespace("highcharter", quietly = TRUE) ||
    !"hc_set_theme" %in% getNamespaceExports("highcharter")) {
  install.packages("highcharter", repos = c(
    jbkunst = "https://jbkunst.r-universe.dev", CRAN = "https://cloud.r-project.org"
  ))
}

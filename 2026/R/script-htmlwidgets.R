# Ejemplos de HTMLWidgets · curso 2026
# Ejecutar desde la carpeta 2026.
# install.packages(c("ggplot2", "plotly", "forecast", "DT", "leaflet", "dplyr", "modeldata", "remotes"))
# remotes::install_github("jbkunst/highcharter")
library(ggplot2)
library(plotly)
library(highcharter)
library(forecast)

# ggplot2 y plotly
p <- ggplot(iris, aes(Sepal.Length, Sepal.Width)) +
  geom_point(aes(color = Species), size = 2.5) +
  scale_color_viridis_d(end = .9) +
  geom_smooth(method = "lm") +
  facet_wrap(vars(Species)) +
  theme_minimal()
p
ggplotly(p)

# highcharter: serie y pronóstico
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

modelo <- forecast(auto.arima(serie))
hchart(modelo) |>
  hc_add_theme(hc_theme("hcrt")) |>
  hc_rangeSelector(enabled = TRUE) |>
  hc_navigator(enabled = FALSE) |>
  hc_scrollbar(enabled = FALSE) |>
  hc_title(text = "Proyección")

## ---- Ames ----
library(dplyr)

set.seed(2026)
casas <- modeldata::ames |>
  slice_sample(n = 1000) |>
  select(
    barrio = Neighborhood,
    precio = Sale_Price,
    lat = Latitude,
    lon = Longitude
  )

## ---- DT ----
library(DT)

datatable(
  casas,
  rownames = FALSE,
  options = list(
    pageLength = 10
  )
) |>
  formatCurrency(
    "precio",
    currency = "$",
    digits = 0,
    mark = "."
  ) |>
  formatRound(
    c("lat", "lon"),
    digits = 4
  )

## ---- leaflet ----
library(leaflet)

color <- colorNumeric(
  "viridis",
  casas$precio
)

leaflet(casas) |>
  addProviderTiles(
    "Esri.WorldGrayCanvas"
  ) |>
  addCircleMarkers(
    lng = ~lon,
    lat = ~lat,
    radius = 4,
    stroke = FALSE,
    fillColor = ~color(precio),
    fillOpacity = 0.85,
    label = ~paste(
      barrio,
      "· USD",
      precio
    )
  ) |>
  addLegend(
    pal = color,
    values = ~precio,
    title = "Precio (USD)"
  )

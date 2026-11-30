# Ejemplos de HTMLWidgets · curso 2026
# Ejecutar desde la carpeta 2026.
# install.packages(c("ggplot2", "plotly", "highcharter", "forecast", "DT", "leaflet"))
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
  hc_add_theme(hc_theme(preset = "hcrt")) |>
  hc_navigator(enabled = TRUE) |>
  hc_rangeSelector(enabled = TRUE) |>
  hc_title(text = "Proyección")

## ---- DT ----
library(DT)

paises <- read.csv(
  "apps/02-paises/paises.csv",
  fileEncoding = "UTF-8"
)

datatable(
  paises,
  rownames = FALSE,
  filter = "top",
  options = list(
    pageLength = 10,
    lengthChange = FALSE
  )
)

## ---- leaflet ----
library(leaflet)

paises <- read.csv(
  "datos/paises-mapa.csv",
  fileEncoding = "UTF-8"
)

leaflet(paises) |>
  addProviderTiles(
    "Esri.WorldGrayCanvas"
  ) |>
  addMarkers(
    lng = ~longitud,
    lat = ~latitud,
    label = ~pais,
    popup = ~paste(
      pais,
      esperanza_de_vida,
      "años"
    )
  )

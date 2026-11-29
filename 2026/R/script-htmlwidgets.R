# Ejemplos de HTMLWidgets · curso 2026
# Ejecutar desde la raíz del repositorio o desde la carpeta 2026.
# install.packages(c("ggplot2", "plotly", "highcharter", "forecast", "DT", "leaflet"))
library(ggplot2)
library(plotly)
library(highcharter)
library(forecast)
library(DT)
library(leaflet)

carpeta <- if (file.exists("apps/02-paises/paises.csv")) "." else "2026"
paises <- read.csv(file.path(carpeta, "apps/02-paises/paises.csv"),
                   fileEncoding = "UTF-8")
paises_mapa <- read.csv(file.path(carpeta, "datos/paises-mapa.csv"),
                        fileEncoding = "UTF-8")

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
modelo <- forecast(auto.arima(AirPassengers))
hchart(modelo) |>
  hc_add_theme(hc_theme(preset = "hcrt")) |>
  hc_navigator(enabled = TRUE) |>
  hc_rangeSelector(enabled = TRUE) |>
  hc_title(text = "Proyección")

# DT: búsqueda por país, filtros por columna y ordenamiento
datatable(paises, rownames = FALSE, filter = "top",
          options = list(pageLength = 6, lengthChange = FALSE))

# leaflet: países de 2007 con coordenadas de referencia añadidas
leaflet(paises_mapa) |>
  addTiles() |>
  addMarkers(
    lng = ~longitud, lat = ~latitud,
    popup = ~paste(pais, esperanza_de_vida, "años"),
    label = ~pais
  ) |>
  addProviderTiles("Esri.WorldImagery")

# Las funciones Output/render de Shiny se aplican en:
# apps/06-airpassengers-widgets/app.R

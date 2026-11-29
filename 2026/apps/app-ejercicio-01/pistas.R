# Se puede ejecutar este script en la consola desde la carpeta del ejercicio.
library(sf)
library(highcharter)
library(mapgl)

url_paises <- "https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/apps/app-ejercicio-01/paises.geojson"
paises <- sf::st_read(url_paises, quiet = TRUE)

grafico_burbujas <- function(datos) {
  hchart(st_drop_geometry(datos), "bubble",
         hcaes(x = pib_per_capita, y = esperanza_de_vida, z = poblacion,
               group = continente, name = pais)) |>
    hc_xAxis(type = "logarithmic", title = list(text = "PIB per cápita")) |>
    hc_yAxis(title = list(text = "Esperanza de vida (años)")) |>
    hc_tooltip(pointFormat = "{point.name}<br>PIB per cápita: {point.x:,.0f}<br>Esperanza de vida: {point.y:.1f} años<br>Población: {point.z:,.0f}")
}

mapa_paises <- function(datos, variable = "esperanza_de_vida") {
  # La escala se fija sobre los 142 países para comparar distintas datoses.
  cortes <- as.numeric(quantile(paises[[variable]], c(0, 0.5, 1)))
  colores <- c("#e0f3db", "#66c2a4", "#005824")
  mapa <- maplibre(style = openfreemap_style("bright"), center = c(10, 15), zoom = 0.6)
  if (!nrow(datos)) return(mapa)

  datos$etiqueta <- paste0(datos$pais, ": ", format(round(datos[[variable]], 1)))
  titulo <- switch(variable, esperanza_de_vida = "Esperanza de vida (años)",
                   pib_per_capita = "PIB per cápita")
  mapa |>
    add_fill_layer(
      id = "paises", source = datos,
      fill_color = interpolate(column = variable, values = cortes, stops = colores),
      fill_outline_color = "#ffffff", fill_opacity = 0.85, tooltip = "etiqueta"
    ) |>
    add_legend(legend_title = titulo, values = round(cortes, 1), colors = colores,
               position = "bottom-left")
}

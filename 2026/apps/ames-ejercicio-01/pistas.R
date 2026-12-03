library(dplyr)

# Ayuda 1: se eligen y renombran los campos.
casas <- modeldata::ames |>
  select(
    precio = Sale_Price,
    barrio = Neighborhood,
    plazas_garaje = Garage_Cars,
    chimeneas = Fireplaces,
    lat = Latitude,
    lon = Longitude
  )

# Ayuda 2: se prueba el rango con valores fijos.
rango <- c(100000, 200000)
datos <- filter(casas, precio >= rango[1], precio <= rango[2])

# Ayuda 3: se combinan las condiciones de garaje y chimenea.
datos <- filter(datos, plazas_garaje > 0, chimeneas == 0)
DT::datatable(datos, rownames = FALSE)

# Ayuda 4: se ubican los resultados.
leaflet::leaflet(datos) |>
  leaflet::addProviderTiles("Esri.WorldGrayCanvas") |>
  leaflet::addCircleMarkers(
    lng = ~lon,
    lat = ~lat,
    label = ~paste(barrio, precio)
  )

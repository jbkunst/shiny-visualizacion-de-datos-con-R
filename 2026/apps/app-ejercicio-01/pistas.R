# Se prueban los filtros con valores fijos.
library(dplyr)
casas <- modeldata::ames |>
  select(barrio = Neighborhood, precio = Sale_Price,
         plazas_garaje = Garage_Cars)

precio_maximo <- 200000
solo_garaje <- TRUE

datos <- filter(casas, precio <= precio_maximo)
if (solo_garaje) {
  datos <- filter(datos, plazas_garaje > 0)
}

nrow(datos)
DT::datatable(datos, rownames = FALSE)

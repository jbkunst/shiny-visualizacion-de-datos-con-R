# Run from the repository root. Coordinates are representative country points,
# not observation locations or administrative boundaries.
# Source: https://developers.google.com/public-data/docs/canonical/countries_csv
Sys.setlocale("LC_CTYPE", ".UTF-8")
paises <- read.csv("2026/apps/02-paises/paises.csv", fileEncoding = "UTF-8")
coordenadas <- read.csv("work/countries-google.csv", na.strings = "")
iso <- countrycode::countrycode(paises$pais, "country.name.es", "iso2c",
  custom_match = c("República Democrática del Congo" = "CD",
                   "República del Congo" = "CG", "Swazilandia" = "SZ"))
indice <- match(iso, coordenadas$country)
stopifnot(!anyNA(indice))
paises$latitud <- coordenadas$latitude[indice]
paises$longitud <- coordenadas$longitude[indice]
stopifnot(!anyNA(paises[c("latitud", "longitud")]))
write.csv(paises, "2026/datos/paises-mapa.csv", row.names = FALSE, fileEncoding = "UTF-8")

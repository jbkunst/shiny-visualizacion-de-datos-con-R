# Ejercicio 01 · Explorador de países

El punto de partida incluye la interfaz y un servidor vacío. En clase se conectan los filtros con tres indicadores, un gráfico de burbujas, un mapa coroplético y una tabla plegada. Los paneles de resultados aparecen vacíos hasta que se escriben sus salidas.

Se guarda [app.R](https://raw.githubusercontent.com/jbkunst/shiny-visualizacion-de-datos-con-R/main/2026/apps/app-ejercicio-01/app.R) en una carpeta y se abre en RStudio con **Run App**. Al iniciar, la app lee el [GeoJSON del curso](https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/apps/app-ejercicio-01/paises.geojson) por internet.

```r
# Instalación inicial
install.packages(c("shiny", "bslib", "highcharter", "mapgl", "DT", "sf"))

# Ejemplos independientes en la consola
# Se ejecutan los bloques de pistas.R que se quieran probar.
america <- subset(paises, continente == "Américas")
bslib::value_box("Países", nrow(america))
grafico_burbujas(america)
mapa_paises(america, "esperanza_de_vida")
mapa_paises(america, "pib_per_capita")
DT::datatable(sf::st_drop_geometry(america), rownames = FALSE)

# Aplicación inicial
shiny::runApp()
```

En el servidor se crea una sola selección reactiva a partir de `input$continente` y del intervalo `input$vida`. Los IDs de los tres indicadores son `cantidad`, `poblacion` y `mediana`. Se calculan el número de filas, la suma de población y la mediana de esperanza de vida entre los países seleccionados. Para una selección vacía, los dos primeros muestran cero y la mediana muestra un guion.

Las otras salidas son `burbujas`, `mapa` y `detalle`. Se conectan con `renderHighchart()`, `renderMaplibre()` y `renderDT()`, respectivamente. En la cabecera de la tarjeta del mapa se elige «Colorear por». Al cambiar `input$indicador`, cambia la variable coloreada en el mapa. La escala va de verde claro (mínimo global) a verde oscuro (máximo global), con la mediana global como tono intermedio. Al pasar el cursor se muestra el valor del país.

## Datos

`paises.geojson` reúne las 142 observaciones de 2007 del [CSV del curso](../02-paises/paises.csv) y polígonos simplificados de [Natural Earth 1:50m](https://www.naturalearthdata.com/downloads/50m-cultural-vectors/). Para Francia y Reunión se usaron unidades cartográficas separadas. El ejercicio usa una fila por país o territorio y su geometría. El fondo de OpenFreeMap se carga por internet.

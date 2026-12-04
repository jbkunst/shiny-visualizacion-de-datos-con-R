# Dashboard de viviendas sin chat

La versión inicial usa siete controles para seleccionar
ventas históricas de `modeldata::ames`. Presenta tres indicadores, un mapa y dos
gráficos. Los datos, el tema, las dimensiones y las salidas visuales son los mismos que
en [la versión con querychat](../ames-querychat/). Cambian el origen de las variables reactivas y el sidebar.
Se incluyen dormitorios y año de construcción para las consultas posteriores.

Prueba los siete filtros en [la demo de Shinylive](https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/live/ames-dashboard/).

Para ejecutar la app localmente, abre R en la raíz del repositorio o en la carpeta extraída que contiene `2026/`.

```r
shiny::runApp("2026/apps/ames-dashboard")
```

Esta versión no necesita API key. `datos()` filtra las viviendas en R y
`titulo()` describe la selección. No se genera ni se muestra SQL.
El precio está en USD nominales y la superficie, en m². Los dormitorios corresponden
a los ubicados sobre el nivel del suelo. Las ventas no son anuncios actuales.

## Datos y controles

Se conservan las 74 columnas de Ames y se agregan `superficie`,
`superficie_terreno` y `superficie_sotano` en m²: 77 columnas en total.
Los factores se convierten a texto y los nombres quedan en minúsculas.
Además de las variables principales, quedan disponibles baños, calidad,
estado, climatización, materiales, sótano y condiciones de venta.

Los siete controles son rango de precio, barrios, dormitorios mínimos, superficie mínima, rango de años, garaje y chimenea. No se genera ni se muestra SQL en esta versión.

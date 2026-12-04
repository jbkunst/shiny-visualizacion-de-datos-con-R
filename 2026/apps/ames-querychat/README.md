# Dashboard de viviendas con querychat

Caso final de la sesión 04 de 2026. La interfaz conserva tres value boxes (cantidad,
precio mediano y superficie mediana), un mapa y dos gráficos. Las ventas históricas
de `modeldata::ames` simulan la interacción de un buscador inmobiliario; no representan
ofertas actuales. La superficie se convierte de pies cuadrados a m².

## Ejecución

Configura `OPENAI_API_KEY` en `.Renviron`, reinicia R y ejecuta la app desde la raíz del repositorio:

```r
shiny::runApp("2026/apps/ames-querychat")
```

El cliente usa `openai/gpt-5.6-luna`. Al abrir la app, el mapa y los gráficos
muestran las 2.930 ventas. En «SQL de la selección» aparece la consulta inicial
`SELECT * FROM viviendas`.

## Recorrido

1. «Muestra viviendas de hasta 200000 USD con garaje y chimenea».
2. Revisar los tres indicadores, las marcas del mapa y los dos gráficos.
3. Abrir «SQL de la selección» para comprobar la consulta aplicada.
4. «Calcula el precio mediano por barrio». Esta consulta devuelve un resumen al chat.
5. «Restablece todas las viviendas».

`tools = c("filter", "query")` habilita selección y consulta. `update_dashboard`
conserva las columnas originales y actualiza `consulta$df()`, `consulta$sql()` y
`consulta$title()`. La herramienta `query` devuelve resultados al modelo para su
interpretación. Ninguna de estas acciones modifica los registros originales.
La selección es propia de cada sesión; el historial está desactivado en este ejemplo.

querychat registra los datos en DuckDB en memoria. No es necesaria una
base externa ni se guardan cambios de precios. La cartografía utiliza
`Esri.WorldGrayCanvas` y conserva su atribución. Una selección vacía limpia las marcas
y presenta un mensaje en los gráficos.

## Publicación

En Positron se abre esta carpeta, se selecciona `app.R` en Posit Publisher, se
incluye el paquete `querychat` entre las dependencias y se configura `OPENAI_API_KEY`
en Secrets. El servidor R utiliza la credencial al recibir las preguntas.

## Referencias

- [Construcción de apps con querychat](https://posit-dev.github.io/querychat/r/articles/build.html)
- [Herramientas](https://posit-dev.github.io/querychat/r/articles/tools.html)
- [Modelos y clientes](https://posit-dev.github.io/querychat/r/articles/models.html)
- [Referencia visual del dashboard de alojamientos](https://posit-dev.github.io/querychat/r/index.html)

## Integración con el dashboard inicial

`apps/ames-dashboard/app.R` contiene la versión sin chat. Se conservan el
tema, las dimensiones, los tres indicadores, el mapa y los dos gráficos.
Se reemplaza el sidebar de filtros por `qc$sidebar()` y se inicializa
`consulta <- qc$server(history = FALSE)`. Las variables reactivas `datos()`,
`sql()` y `titulo()` toman los valores de esa consulta. Los indicadores, los gráficos
y el observer del mapa son idénticos en las dos versiones. El detalle del SQL y
su salida se agregan únicamente en la versión con querychat.

Las columnas `dormitorios` y `anio_construccion` amplían las consultas disponibles.

## Datos y controles

Se conservan las 74 columnas de Ames y se agregan `superficie`,
`superficie_terreno` y `superficie_sotano` en m²: 77 columnas en total.
Los factores se convierten a texto y los nombres quedan en minúsculas.
Además de las variables principales, quedan disponibles baños, calidad,
estado, climatización, materiales, sótano y condiciones de venta.

El detalle SQL y su salida se agregan en esta versión, junto con querychat.

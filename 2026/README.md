# Edición 2026

Las cuatro presentaciones de Quarto/reveal.js cubren dos sesiones:

- **Dashboards interactivos con R/Shiny:** slides 1 y 2.
- **Dashboards y diseño de reportes:** slides 3 y 4.
- Material complementario: [Presentación 05 · Reportes con Quarto](https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/slides-05.html).

## Mapa de las presentaciones

Uso interno. ✅ indica contenido de 2025 que se mantiene o se actualizó. Los paréntesis indican qué cambió.

### [Slide 01 · Interfaz, servidor y primera app](slides-01.qmd)

- ✅ Antes de partir y ayuda.
- ✅ Shiny, aplicaciones web y ejemplos para motivarse (la definición reúne los motivos para usar Shiny y se renovaron las apps).
- ✅ Interfaz y servidor (se agregó la comparación entre R y Python).
- ✅ Pronóstico en consola y construcción de la App 01 (AirPassengers reemplaza la simulación con `rnorm()`).
- ✅ Elementos de la app y repaso (capturas y código destacado reemplazan el recorrido visual de 2025).
- ✅ Más inputs y outputs en la App 02 (nivel del intervalo y tabla mensual del pronóstico).
- ✅ Inputs y outputs (el recorrido por los componentes pasa a galerías y ejemplos 2 × 2).
- ✅ Reactividad y App 03 (la expresión `reactive()` que se explicaba en la Slide 04 de 2025 se introduce con un pronóstico).

### [Slide 02 · Layouts, gráficos y mapas](slides-02.qmd)

- ✅ Layouts con `bslib` (sidebar, tarjetas, columnas, navegación y acordeón).
- ✅ Galería visual de layouts con miniaturas de la documentación oficial.
- Cada ejemplo de layout muestra código e imagen y, en la lámina siguiente, una demo Shinylive: sidebar, navbar, pestañas, página sin sidebar, acordeón, filas, columnas, anchos, alturas y anidación.
- ✅ Distribución de outputs: App 04 y App 05 de pasajeros, con acumulado y mes del máximo en value boxes. `resumen()` es el dataframe del forecast. Secuencia con auto-animate, anidaci?n con proporciones y navegaci?n por pills, demos Shinylive y repaso de la reactividad.
- ✅ HTMLWidgets (ggplot2, Plotly y Highcharts, con AirPassengers como enlace con la primera clase).
- ✅ Tema claro y oscuro con `bs_theme()` (el tema de la Slide 03 de 2025 se adelanta para comparar el gráfico base con Highcharts).
- ✅ App de países (los sismos de 2025 dan paso a `paises.csv`, un gráfico de PIB per cápita y esperanza de vida, filtro por continente, tabla y mapa).
- ✅ DT, Leaflet y ejercicios de integración de HTMLWidgets.

### [Slide 03 · Diseño visual y reportes](slides-03.qmd)

- ✅ Repaso y ejercicio de inputs, layouts y HTMLWidgets.
- ✅ Temas con Bootswatch, `bs_theme()` y thematic.
- Dos composiciones para la app de países (jerarquía visual, indicadores, color y elección entre gráfico, mapa y tabla).
- Reporte de una página junto al dashboard (pregunta, titular, gráfico, hallazgo, período y fuente).
- ✅ Publicación por IP local, shinyapps.io y Shinylive.
- ✅ Shiny para Python (comparación con R e histograma reactivo).

### [Slide 04 · Reactividad y chat](slides-04.qmd)

- ✅ Dos recorridos reactivos en la app de países (el continente actualiza la selección y sus vistas, la escala actualiza el gráfico).
- Diagnóstico con reactlog en R local y ejercicio del contador de países.
- ✅ Orden de ejecución (una vez al iniciar la app, una vez por sesión y en cada actualización pertinente).
- ✅ Extensiones de Shiny (se suma un chat con shinychat y ellmer para preguntar por los países visibles).
- ✅ Temas para seguir explorando (`bindCache()`, bookmarking y proxies de HTMLWidgets).

### [Slide 05 · Reportes con Quarto](slides-05.qmd)

El material de apoyo usa los datos de Ames para construir un dashboard estático y una ficha por barrio en HTML, Word y PDF con Typst. Los tres archivos fuente están en [quarto/](quarto/).

Con Quarto CLI y los paquetes de R `rmarkdown`, `modeldata` y `ggplot2`, se pueden reproducir las salidas desde `2026/quarto/`:

```sh
quarto render
quarto render ficha.qmd --to html -P barrio:Old_Town -o old-town.html
```

### Material de 2025 que salió o cambió de lugar

- El repaso y la primera app con simulación de normales se reemplazaron por el pronóstico de pasajeros. Se retiraron el ejercicio independiente de la primera app y la lámina «Si quieres más ejemplos».
- El catálogo de sismos se reemplazó por los datos de países.
- La introducción a `reactive()` pasó de la Slide 04 a la Slide 01. La Slide 04 mantiene la reactividad como tema y la comprueba con reactlog.

### Propuestas para la revisión

- **Slide 01.** En clase, recorrer sidebar, selector y salida. Dejar las demás láminas de elementos y las galerías como referencia.
- **Slide 02.** Usar AirPassengers para practicar sidebar, tarjetas y columnas. Llamar «App de países» a la demo para distinguirla de la App 02 de pasajeros.
- **Slide 03.** Presentar `brand.yml` junto con las decisiones de diseño.

## Preparación de los ejemplos

La instalación de «Antes de partir» prepara los paquetes del curso: Shiny, layouts, gráficos, HTMLWidgets, datos de los ejercicios y chat. En Python incluye `shiny`, `numpy`, `pandas`, `matplotlib`, `statsmodels`, `shinywidgets[plotly,ipyleaflet]`, `shinychat` y `chatlas[openai]`. `statsmodels` se utiliza en `apps/airpassengers_python.py` para ajustar el modelo ETS. La versión de países en `apps/paises-python/` solo necesita Shiny y pandas.

La siguiente tabla identifica los paquetes usados por tema. `maps`, `countrycode`, `quarto` y `rsconnect` quedan fuera de la instalación inicial y se instalan solo si se ejecutan los ejemplos específicos que los utilizan.

| Ejemplos en R | Paquetes utilizados directamente |
|---|---|
| Gráficos de outputs y acordeón | `ggplot2`, `palmerpenguins` |
| Layouts de pasajeros | `bsicons`, `tibble` |
| HTMLWidgets y ejercicios con Ames | `ggplot2`, `dplyr`, `modeldata`, `plotly`, `DT`, `leaflet`, `highcharter` |
| Mapas de países de `apps/02-paises/` y `apps/03-diseno/` | `maps`, `countrycode` |
| Marca compartida y reportes | `brand.yml`, `quarto` y Quarto CLI |
| Inspección del grafo reactivo | `reactlog` |
| Publicación y exportación | `rsconnect`, `shinylive` |
| Borrador opcional del dashboard de países | `ellmer` |
| App de chat opcional de `apps/04-chat/` | `ellmer`, `shinychat` |

Los paquetes de CRAN se instalan con `install.packages()`. Para usar la versión de highcharter del curso:

```r
install.packages("remotes")
remotes::install_github("jbkunst/highcharter")
```

`maps` aporta los polígonos de los dos ejemplos indicados y no se necesita para cualquier mapa Leaflet. `janitor` no se utiliza en los ejemplos actuales. Se instalan `dplyr` y `ggplot2` cuando corresponde, sin exigir el conjunto completo `tidyverse`. Las dependencias internas de los paquetes se resuelven durante la instalación.

En Python, `shinywidgets` permite integrar los gráficos de Plotly y los mapas de ipyleaflet; `shinychat` aporta la interfaz de chat y `chatlas` la conexión con el modelo. Parquet y las consultas con DuckDB no se usan en las apps actuales, por lo que `pyarrow` y `duckdb` quedan fuera de la instalación inicial. Positron incluye Quarto CLI y Posit Publisher; las llamadas explícitas a `quarto::quarto_render()` y `rsconnect::deployApp()` siguen requiriendo sus respectivos paquetes de R cuando se utilizan.

## Notas para preparar las clases

Los ejemplos están en `apps/`. Cada carpeta tiene instrucciones de ejecución. Las demos de navegador reutilizan su código con Shinylive. Reactlog y el chat con ellmer se ejecutan en R local.

Las quince demos Shinylive embebidas tienen un enlace junto al título para abrirlas en otra pestaña. Sus versiones independientes se generan desde `2026/` con `Rscript R/exportar-apps.R`: cada app queda en `live/<carpeta>/` y todas comparten el runtime y los paquetes en `live/shinylive/`. El script usa los fuentes de `apps/` y conserva los manifiestos de dependencias. El atributo `data-app-url` del encabezado de la demo define el destino del icono. Se debe volver a exportar al cambiar el código de una app. [Exportación de varias apps con recursos compartidos](https://posit-dev.github.io/r-shinylive/#multiple-applications).

Las apps `app-dash-*` usan Ames para contrastar un dashboard operacional, uno táctico, uno estratégico y uno analítico. La numeración queda reservada para el recorrido de pasajeros. El operacional tiene dos inputs, calendario de corte, barras y tabla fechada en una columna con dos filas. El táctico tiene cuatro controles y compara períodos trimestrales. El estratégico tiene un único selector anual y value boxes de igual altura en una fila de 150 px; el gráfico ocupa el espacio restante. El analítico tiene ocho controles, matriz de correlaciones, ajuste lineal o cuadrático y grupos por cuantiles. La selección rectangular filtra todo el análisis y un doble clic la restablece, conservando el contexto global del gráfico. Se usan ventas históricas de 2006–2009; Ames solo registra mes y año, por lo que los días del operacional y su meta mensual se declaran como parte del ejercicio. Cada carpeta documenta los filtros y las referencias. Para exportar solo estas demos desde `2026/`, se ejecuta `Rscript R/exportar-apps.R app-dash-operacional app-dash-tactico app-dash-estrategico app-dash-analitico`. Sin argumentos se exportan todas las apps.

Para preparar el render más adelante, instala R, Quarto y los paquetes que indica cada app. Desde `2026/`, ejecuta `quarto add quarto-ext/shinylive` si la extensión falta y luego `quarto render`.

La slide 1 usa el [fork de flipbookr para Quarto](https://kjhealy.github.io/flipbookr-quarto/). Instálalo una vez desde R con `remotes::install_github("kjhealy/flipbookr@078523610e44afdf5d3b0d705b8e0b6753920636", upgrade = "never")`.

Las imágenes didácticas proceden de la edición 2025. El tema, la portada visual, el helper de código y `paises.csv` proceden de [shiny-chat-patterns](https://github.com/jbkunst/shiny-chat-patterns).

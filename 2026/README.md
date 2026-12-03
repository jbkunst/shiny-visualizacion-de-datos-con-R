# Edición 2026

Las cuatro presentaciones de Quarto/reveal.js cubren dos sesiones:

- **Dashboards interactivos con R/Shiny:** slides 1 y 2.
- **Dashboards y diseño de reportes:** slides 3 y 4.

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
- Los ejemplos de sidebar, navbar, pestañas y acordeón muestran el código y la imagen, seguidos de una demo Shinylive. La secuencia de grillas usa tarjetas para ilustrar filas, columnas, anchos, alturas y anidación.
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

### [Slide 04 · Publicación de apps e integración de IA](slides-04.qmd)

- Publicación con Connect Cloud mediante Posit Publisher o GitHub, Shinylive, red local y servidor de organización.
- ellmer, proveedores y configuración de la credencial del proveedor elegido en `.Renviron`.
- Una conversación y una herramienta meteorológica con Open-Meteo, adaptadas de shiny-chat-patterns.
- App 09 de pasajeros: shinychat en un acordeón cerrado, una tool modifica controles y otra devuelve el data frame del pronóstico.
- Dashboard de Ames: primero filtros convencionales; luego querychat, conservando los tres indicadores, el mapa y los dos gráficos. `datos()`, `sql()` y `titulo()` cambian de origen para conectar la selección del chat sin reescribir las salidas.

### Material de 2025 que salió o cambió de lugar

- El repaso y la primera app con simulación de normales se reemplazaron por el pronóstico de pasajeros. Se retiraron el ejercicio independiente de la primera app y la lámina «Si quieres más ejemplos».
- El catálogo de sismos se reemplazó por los datos de países.
- La introducción a `reactive()` pasó de la Slide 04 a la Slide 01. La Slide 04 mantiene la reactividad como tema y la comprueba con reactlog.

### Propuestas para la revisión

- **Slide 01.** En clase, recorrer sidebar, selector y salida. Dejar las demás láminas de elementos y las galerías como referencia.
- **Slide 02.** Usar AirPassengers para practicar sidebar, tarjetas y columnas. Llamar «App de países» a la demo para distinguirla de la App 02 de pasajeros.
- **Slide 03.** Presentar `brand.yml` junto con las decisiones de diseño.

## Preparación de los ejemplos

Los repasos de las App 01 a 06 y «La estructura de una ShinyApp» usan la extensión pública [quarto-codeblock](https://jkunst.com/quarto-codeblock/), incluida en `_extensions/codeblock/`. Se actualizó desde el commit `3bf8f4cea72bfc960a93eeb46576d4730b9b4d0a` (versión declarada `0.1.0`), con sus fuentes y licencias. El filtro se configura en `_quarto.yml` para las cuatro presentaciones. Las presentaciones 03 y 04 no contienen usos del visor actualmente.

Cada visor declara `.codeblock`, `file` y una lista de rangos con sus notas. Se usan los valores predeterminados de la extensión: Codewindow, numeración visible, desplazamiento suave al rango activo y tooltip blanco con texto oscuro y aparición gradual. Las animaciones respetan la preferencia de movimiento reducido. Se puede avanzar y retroceder con las flechas o pulsar los marcadores numerados. Los QMD solo añaden `marker="highlight"` y el tamaño de código del curso. La composición compartida en `assets/curso.css` mantiene el amarillo `#FFF2B8` para todo el rango, incluidas sus líneas vacías, y el gris `#A5AFB2` para los números. La copia de la extensión se conserva sin parches locales.

El filtro `assets/codeblock-resources.lua` copia las dos fuentes de la extensión y sus licencias a la dependencia HTML para que carguen desde el servidor local.

El script `R/sincronizar-codeblock.R`, configurado como `post-render`, sincroniza JavaScript, CSS y fuentes en `libs/quarto-contrib/codeblock/`. Las URLs de los recursos del visor y los estilos compartidos incluyen una huella de su contenido para invalidar la caché al cambiarlos. Evita que Quarto o el navegador conserven una copia antigua al actualizar la extensión.

Los repasos usan únicamente Codeblock. Se retiraron Codefrag, el helper `code_block()`, sus controladores de resaltado y tooltips y los estilos anteriores. `R/shiny-demo.R` conserva el helper de las demos embebidas. `assets/app-code.js` mantiene las marcas estáticas y la correspondencia de IDs en las láminas de anatomía de la app, sin controlar las anotaciones de Codeblock.

Con las presentaciones servidas localmente, `Rscript R/verificar-codeblock.R` comprueba los siete visores en Chromium a 1600 × 900 y 1280 × 720. Usa Page Down y Page Up para recorrer cada anotación, comprueba su aparición gradual y los rangos resaltados, y verifica el modo de movimiento reducido. Requiere `chromote` y `jsonlite`; guarda el registro en `.interno/`.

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

En `apps/`, las carpetas `airpassengers-01-start` a `airpassengers-09-chat` siguen el recorrido numerado de las láminas. Las carpetas `ames-*` reúnen el ejercicio inmobiliario y los ejemplos de chat y filtros. Las cuatro carpetas `app-dash-*` ilustran los tipos de dashboard. Cada carpeta de ejemplo incluye instrucciones de ejecución. Las demos de navegador reutilizan su código con Shinylive. La App 09 y las dos demos de Ames se pueden usar directamente en las láminas de la sesión 04 con Shinylive. El chat se habilita al ejecutar la app en R con `OPENAI_API_KEY`. Reactlog también se ejecuta en R local.

Las demos Shinylive embebidas tienen un enlace junto al título para abrirlas en otra pestaña. Sus versiones independientes se generan desde `2026/` con `Rscript R/exportar-apps.R`: cada app conserva su URL en `live/<id-publicado>/` y todas comparten el runtime y los paquetes en `live/shinylive/`. El script asocia el identificador publicado con su carpeta fuente en `apps/`. El atributo `data-app-url` del encabezado de la demo define el destino del icono. Se debe volver a exportar al cambiar el código de una app. [Exportación de varias apps con recursos compartidos](https://posit-dev.github.io/r-shinylive/#multiple-applications).

Las apps 06–09 utilizan highcharter instalado desde `https://jbkunst.r-universe.dev`. Esa fuente conserva los metadatos de procedencia para Posit Publisher y ofrece el binario WebAssembly de la misma versión para Shinylive. Ya no se necesitan los manifiestos de dependencias antiguos ni `R/compat-highcharter.R`. Las instrucciones de instalación y publicación están en `apps/airpassengers-08-custom-theme/README.md`. Las nueve carpetas numeradas de pasajeros contienen solo `app.R` y `README.md`, sin helpers, lockfiles ni configuraciones previas de Publisher.

Las apps `app-dash-*` usan Ames para contrastar un dashboard operacional, uno táctico, uno estratégico y uno analítico. La numeración queda reservada para el recorrido de pasajeros. El operacional tiene dos inputs, calendario de corte, barras y tabla fechada en una columna con dos filas. El táctico tiene cuatro controles y compara períodos trimestrales. El estratégico tiene un único selector anual y value boxes de igual altura en una fila de 150 px; el gráfico ocupa el espacio restante. El analítico tiene ocho controles, matriz de correlaciones, ajuste lineal o cuadrático y grupos por cuantiles. La selección rectangular filtra todo el análisis y un doble clic la restablece, conservando el contexto global del gráfico. Se usan ventas históricas de 2006–2009; Ames solo registra mes y año, por lo que los días del operacional y su meta mensual se declaran como parte del ejercicio. Cada carpeta documenta los filtros y las referencias. Para exportar solo estas demos desde `2026/`, se ejecuta `Rscript R/exportar-apps.R app-dash-operacional app-dash-tactico app-dash-estrategico app-dash-analitico`. Sin argumentos se exportan todas las apps.

Para preparar el render más adelante, instala R, Quarto y los paquetes que indica cada app. Desde `2026/`, ejecuta `quarto add quarto-ext/shinylive` si la extensión falta y luego `quarto render`.

La slide 1 usa el [fork de flipbookr para Quarto](https://kjhealy.github.io/flipbookr-quarto/). Instálalo una vez desde R con `remotes::install_github("kjhealy/flipbookr@078523610e44afdf5d3b0d705b8e0b6753920636", upgrade = "never")`.

Las imágenes didácticas proceden de la edición 2025. El tema, la portada visual, el helper de código y `paises.csv` proceden de [shiny-chat-patterns](https://github.com/jbkunst/shiny-chat-patterns).

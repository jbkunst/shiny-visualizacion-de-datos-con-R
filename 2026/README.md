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

### Material de 2025 que salió o cambió de lugar

- El repaso y la primera app con simulación de normales se reemplazaron por el pronóstico de pasajeros. Se retiraron el ejercicio independiente de la primera app y la lámina «Si quieres más ejemplos».
- El catálogo de sismos se reemplazó por los datos de países.
- La introducción a `reactive()` pasó de la Slide 04 a la Slide 01. La Slide 04 mantiene la reactividad como tema y la comprueba con reactlog.

### Propuestas para la revisión

- **Slide 01.** En clase, recorrer sidebar, selector y salida. Dejar las demás láminas de elementos y las galerías como referencia.
- **Slide 02.** Usar AirPassengers para practicar sidebar, tarjetas y columnas. Llamar «App de países» a la demo para distinguirla de la App 02 de pasajeros.
- **Slide 03.** Presentar `brand.yml` junto con las decisiones de diseño.

## Notas para preparar las clases

Los ejemplos están en `apps/`. Cada carpeta tiene instrucciones de ejecución. Las demos de navegador reutilizan su código con Shinylive. Reactlog y el chat con ellmer se ejecutan en R local.

Las once demos Shinylive embebidas tienen un enlace junto al título para abrirlas en otra pestaña. Sus versiones independientes se generan desde `2026/` con `Rscript R/exportar-apps.R`: cada app queda en `live/<carpeta>/` y todas comparten el runtime y los paquetes en `live/shinylive/`. El script usa los fuentes de `apps/` y conserva los manifiestos de dependencias. El atributo `data-app-url` del encabezado de la demo define el destino del icono. Se debe volver a exportar al cambiar el código de una app. [Exportación de varias apps con recursos compartidos](https://posit-dev.github.io/r-shinylive/#multiple-applications).

Para preparar el render más adelante, instala R, Quarto y los paquetes que indica cada app. Desde `2026/`, ejecuta `quarto add quarto-ext/shinylive` si la extensión falta y luego `quarto render`.

La slide 1 usa el [fork de flipbookr para Quarto](https://kjhealy.github.io/flipbookr-quarto/). Instálalo una vez desde R con `remotes::install_github("kjhealy/flipbookr@078523610e44afdf5d3b0d705b8e0b6753920636", upgrade = "never")`.

Las imágenes didácticas proceden de la edición 2025. El tema, la portada visual, el helper de código y `paises.csv` proceden de [shiny-chat-patterns](https://github.com/jbkunst/shiny-chat-patterns).

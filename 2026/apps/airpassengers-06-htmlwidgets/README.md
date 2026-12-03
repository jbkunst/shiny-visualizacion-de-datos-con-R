App 06 transforma los gráficos y la tabla de la App 04 en HTMLWidgets.

Ejecutar con `shiny::runApp("2026/apps/airpassengers-06-htmlwidgets")`. Requiere shiny, bslib, forecast, tibble, bsicons, highcharter y DT.

Los cálculos reactivos y la distribución se conservan. Serie y barras usan highcharter; la tabla usa DT con seis filas por página para ajustarse a la tarjeta.

La exportación Shinylive utiliza el highcharter actual de `https://jbkunst.r-universe.dev`, que incluye su binario WebAssembly y las dependencias declaradas por el paquete. No requiere un manifiesto adicional por app.

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

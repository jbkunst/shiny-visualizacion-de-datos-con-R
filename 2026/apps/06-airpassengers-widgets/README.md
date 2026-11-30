App 06 transforma los gráficos y la tabla de la App 04 en HTMLWidgets.

Ejecutar con `shiny::runApp("2026/apps/06-airpassengers-widgets")`. Requiere shiny, bslib, forecast, tibble, bsicons, highcharter y DT.

Los cálculos reactivos y la distribución se conservan. Serie y barras usan highcharter; la tabla usa DT con seis filas por página para ajustarse a la tarjeta.

`_shinylive-dependencies.R` es un manifiesto de exportación para la versión de highcharter disponible en WebR. No se ejecuta como parte de la app ni se muestra en su repaso.

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

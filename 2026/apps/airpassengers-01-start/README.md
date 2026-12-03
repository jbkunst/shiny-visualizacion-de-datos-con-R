# App 01 · Pronóstico de pasajeros

Pronóstico de pasajeros con horizonte y color controlados desde la UI.

Paquetes: shiny, bslib, forecast.

Desde `2026/`: `shiny::runApp("apps/airpassengers-01-start")`.

Desde la raíz del repositorio, ejecuta `Rscript 2026/R/capturar-airpassengers.R` para regenerar las capturas de la presentación. El script requiere Chrome o Chromium, `chromote` y `processx`. Abre la app localmente y agrega los bordes solo en el navegador que toma las capturas.

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

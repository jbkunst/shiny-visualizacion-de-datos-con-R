# 01-airpassengers

Pronóstico de pasajeros con horizonte y color controlados desde la UI.

Paquetes: shiny, bslib, forecast.

Desde `2026/`: `shiny::runApp("apps/01-airpassengers")`.

El ejemplo equivalente de un input y una salida en Python está en `app.py`. Con Shiny para Python instalado, ejecuta `python -m shiny run apps/01-airpassengers/app.py` desde `2026/`.

Desde la raíz del repositorio, ejecuta `Rscript 2026/R/capturar-airpassengers.R` para regenerar las capturas de la presentación. El script requiere Chrome o Chromium, `chromote` y `processx`. Abre la app localmente y agrega los bordes solo en el navegador que toma las capturas.

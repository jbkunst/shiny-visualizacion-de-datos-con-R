# 01-airpassengers

Pronóstico de pasajeros con horizonte y color controlados desde la UI.

Paquetes: shiny, bslib, forecast.

Desde `2026/`: `shiny::runApp("apps/01-airpassengers")`.

La versión en Python usa los mismos datos de pasajeros internacionales del diplomado y un modelo ETS con statsmodels. Desde `2026/apps/`:

```powershell
python -m pip install -r requirements-python.txt
python -m shiny run 01-airpassengers/app.py
```

Desde la raíz del repositorio, ejecuta `Rscript 2026/R/capturar-airpassengers.R` para regenerar las capturas de la presentación. El script requiere Chrome o Chromium, `chromote` y `processx`. Abre la app localmente y agrega los bordes solo en el navegador que toma las capturas.

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

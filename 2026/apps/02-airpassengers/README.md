# App 02 · Pronóstico por mes

Elige el horizonte, el color y el nivel del intervalo. El deslizador del nivel va de 80 % a 95 %, con pasos de 5. El gráfico y la tabla muestran el pronóstico mensual de pasajeros internacionales del diplomado.

Desde `2026/`, ejecuta en R:

```r
shiny::runApp("apps/02-airpassengers")
```

Para la versión en Python, desde `2026/apps/`:

```powershell
python -m pip install -r requirements-python.txt
python -m shiny run 02-airpassengers/app.py
```

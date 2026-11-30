# App 03 · Pronóstico

El gráfico y la tabla usan la misma expresión reactiva. Cambiar el horizonte o el nivel recalcula el pronóstico. Cambiar el color vuelve a dibujar el gráfico con el resultado disponible.

Desde `2026/`, ejecuta en R:

```r
shiny::runApp("apps/03-airpassengers")
```

La versión en Python usa `@reactive.calc`. Desde `2026/apps/`:

```powershell
python -m pip install -r requirements-python.txt
python -m shiny run 03-airpassengers/app.py
```

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

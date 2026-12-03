# App 02 · Pronóstico por mes

Elige el horizonte, el color y el nivel del intervalo. El nivel permite elegir 80 %, 85 %, 90 %, 95 % y 99 %. El gráfico y la tabla muestran el pronóstico mensual de pasajeros internacionales del diplomado.

Desde `2026/`, ejecuta en R:

```r
shiny::runApp("apps/airpassengers-02-components")
```

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

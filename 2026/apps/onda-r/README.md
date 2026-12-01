# Onda interactiva en R

Ejercicio de primera ejecución de la presentación 01. Los controles cambian la amplitud y la frecuencia de una onda; la frecuencia también se puede animar.

En la consola de R se instalan las dependencias:

```r
install.packages(c("shiny", "bslib"))
```

El código completo de `app.R` se ejecuta en la consola de R, desde RStudio o Positron. `app <- shinyApp(ui, server)` crea la aplicación y `runApp(app)` la inicia. Este ejercicio incluye el arranque explícito para copiar y ejecutar el mismo código mostrado en la presentación.

La versión Python está en `../onda-python/`. Ambas usan los mismos rangos, pasos y valores iniciales de los controles.

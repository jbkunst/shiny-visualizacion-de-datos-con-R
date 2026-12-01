# Onda interactiva en R

Ejercicio de primera ejecución de la presentación 01. Los controles cambian la amplitud y la frecuencia de una onda; la frecuencia también se puede animar.

En la consola de R se instalan las dependencias:

```r
install.packages(c("shiny", "bslib"))
```

Se abre `app.R` en RStudio y se ejecuta con Run App. Desde la raíz del repositorio también se puede ejecutar `shiny::runApp("2026/apps/onda-r")`.

La versión Python está en `../onda-python/`. Ambas usan los mismos rangos, pasos y valores iniciales de los controles.

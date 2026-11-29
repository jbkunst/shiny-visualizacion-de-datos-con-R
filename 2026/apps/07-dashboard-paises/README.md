# Dashboard y reporte de países

Se descomprime la carpeta completa y se abre `app.R` con Run App en RStudio. La app usa shiny, bslib (0.9.0 o posterior) y los datos incluidos. La descarga del reporte requiere Quarto CLI, quarto, knitr y rmarkdown. Se comparte el HTML descargado como un archivo autónomo.

```r
install.packages(c("shiny", "bslib", "quarto", "knitr", "rmarkdown"))
```

El borrador opcional usa ellmer y la variable de entorno OPENAI_API_KEY. Sin proveedor se muestra el resumen calculado en R. El reporte descargado siempre usa las cifras de R. Para ver el grafo en una sesión local se ejecuta `reactlog::reactlog_enable()` antes de iniciar la app.

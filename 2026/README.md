# Edición 2026

Cuatro borradores Quarto/reveal.js. Desde esta carpeta, con Quarto, R, knitr, rmarkdown y shinylive instalados, añadir la extensión para la primera demo y renderizar:

```sh
quarto add quarto-ext/shinylive
quarto render slides-01.qmd
quarto render slides-02.qmd
quarto render slides-03.qmd
quarto render slides-04.qmd
```

Las apps se ejecutan por separado siguiendo su README. La demo Shinylive de la presentación 1 reproduce el código de App 01. La integración con ellmer se presenta como ejemplo para una sesión con proveedor configurado.

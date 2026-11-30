# Inputs y valores en R

App de apoyo a la presentación 01. Cada fila muestra el código de UI, el control
interactivo y la estructura del valor que recibe el servidor. La página se recorre
con scroll vertical, sin pestañas ni paginación.

La consola usa `verbatimTextOutput()` y `renderPrint({ str(input[[id]]) })`.
El código mostrado se obtiene de la llamada que crea el control, por lo que ambos
corresponden al mismo ejemplo. Las selecciones numéricas de `radioButtons()`
llegan como texto; los botones y enlaces de acción muestran su contador entero
con la clase `shinyActionButtonValue`.

Desde `2026/`, se ejecuta con:

```r
shiny::runApp("apps/app-inputs-showcase")
```

Dependencias: `shiny` y `bslib`.

Referencias: [valores de salida de texto](https://shiny.posit.co/r/reference/shiny/latest/renderprint.html),
[botones y enlaces de acción](https://shiny.posit.co/r/reference/shiny/latest/actionbutton.html)
y [switch de bslib](https://rstudio.github.io/bslib/reference/input_switch.html).

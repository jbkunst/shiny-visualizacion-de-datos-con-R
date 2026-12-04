# App 09 · Chat sobre el pronóstico

La App 09 conserva la interfaz, el tema, los gráficos, los indicadores y la tabla
de la App 08. Se agregan ellmer y shinychat y un acordeón dedicado al chat dentro
del sidebar. El acordeón comienza cerrado con `open = FALSE`.
La tabla conserva seis filas por página y usa padding vertical de 2 px para que
el contenido quepa también con 48 meses de pronóstico.
El indicador acumulado se expresa en millones para mantener completo el valor
al usar 48 meses. El data frame conserva los valores en las unidades originales.

## Ejecución

Configura `OPENAI_API_KEY` en `.Renviron`, reinicia R y ejecuta la app desde la raíz del repositorio:

```r
shiny::runApp("2026/apps/airpassengers-09-chat")
```

El cliente de ellmer se crea en `server` para cada sesión y usa
`chat_openai(model = "gpt-5.6-luna")`. El chat permite consultar el pronóstico y
actualizar sus controles.

Las dependencias son shiny, bslib, forecast, highcharter, DT, tibble, bsicons,
ellmer y shinychat. highcharter se instala desde `https://jbkunst.r-universe.dev`.

## Herramientas

- `actualizar_controles(horizonte = NULL, nivel = NULL)` modifica los controles.
  El horizonte admite 6 a 48 meses en pasos de 6; el nivel, 80, 85, 90 o 95.
  Un argumento omitido conserva su valor actual.
- `obtener_pronostico()` devuelve el mismo data frame que utilizan las salidas:
  `mes`, `pasajeros`, `inferior` y `superior`.

La herramienta utiliza la `session` de `server` para llamar a `updateSliderInput()`.
El pronóstico depende directamente de `input$horizonte` e `input$nivel`, como en la
app anterior. Los argumentos `NULL` no cambian el slider correspondiente.
Shiny envía la actualización al navegador y recibe los nuevos valores después.
Por eso, el chat confirma el cambio y consulta las cifras en el siguiente mensaje
del usuario, cuando los inputs ya están actualizados.

## Recorrido

1. Abrir el acordeón Chat.
2. «Usa 24 meses y un nivel de 90 por ciento».
3. «Muestra el pronóstico mensual y resume el mes del máximo».
4. Modificar manualmente el horizonte y consultar nuevamente los valores.

La carpeta contiene únicamente `app.R` y este README; no requiere helpers ni una
configuración de publicación preexistente.

## Referencias

- [ellmer y herramientas](https://ellmer.tidyverse.org/articles/tool-calling.html)
- [shinychat](https://posit-dev.github.io/shinychat/r/)
- [Acordeones de bslib](https://rstudio.github.io/bslib/reference/accordion.html)
- [Actualización de sliders](https://shiny.posit.co/r/reference/shiny/latest/updateSliderInput.html)

Al abrir el acordeón, el chat ocupa el espacio que queda bajo los controles. En pantallas pequeñas, el sidebar se abre con el botón de la app.
`stream = "content"` muestra también las llamadas a las herramientas y sus resultados.

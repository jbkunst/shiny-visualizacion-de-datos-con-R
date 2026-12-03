library(shiny)
library(bslib)
library(ellmer)
library(shinychat)

viviendas <- modeldata::ames

ui <- page_sidebar(
  title = "Una herramienta consulta Ames",
  sidebar = sidebar(
    "El chat consulta un resumen calculado en R.",
    "La herramienta devuelve registros y precio mediano."
  ),
  card(chat_ui("chat", greeting = "Se puede consultar el resumen de viviendas por precio máximo."))
)

server <- function(input, output, session) {
  resumir_viviendas <- function(precio_maximo) {
    seleccion <- viviendas[viviendas$Sale_Price <= precio_maximo, ]
    list(
      viviendas = nrow(seleccion),
      precio_mediano = if (nrow(seleccion)) median(seleccion$Sale_Price) else NULL,
      unidad = "USD nominales"
    )
  }

  chat <- chat_openai(
    system_prompt = paste(
      "Responde brevemente en español sobre las ventas históricas de Ames.",
      "Usa la herramienta para consultar cifras; no inventes valores."
    )
  )
  chat$register_tool(tool(
    resumir_viviendas,
    description = "Resume las ventas hasta un precio máximo en USD.",
    arguments = list(precio_maximo = type_number("Precio máximo de venta en USD."))
  ))

  observeEvent(input$chat_user_input, {
    stream <- chat$stream_async(input$chat_user_input)
    chat_append("chat", stream)
  })
}

shinyApp(ui, server)

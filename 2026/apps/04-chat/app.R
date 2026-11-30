library(shiny)
library(bslib)
library(ellmer)
library(shinychat)

paises <- read.csv("paises.csv", fileEncoding = "UTF-8")
ui <- page_sidebar(
  title = "App 04 · Preguntas sobre países",
  sidebar = sidebar(selectInput("continente", "Continente",
                                c("Todos", sort(unique(paises$continente))))),
  card(card_header("Preguntas"), chat_ui("chat", greeting = "¿Cuántos países hay en la selección?")),
  card(card_header("Países visibles"), style = "max-height: 240px; overflow: auto;",
       tableOutput("tabla"))
)

server <- function(input, output, session) {
  seleccion <- reactive({
    if (input$continente == "Todos") paises else subset(paises, continente == input$continente)
  })
  output$tabla <- renderTable(seleccion())
  chat <- ellmer::chat("openai/gpt-5-nano", system_prompt = paste(
    "Responde brevemente en español sobre la selección actual de países (Gapminder 2007).",
    "Consulta la herramienta en cada pregunta sobre datos. No inventes cifras."
  ))
  consultar_seleccion <- function() {
    isolate(list(continente = input$continente, paises = seleccion()))
  }
  chat$register_tool(ellmer::tool(
    consultar_seleccion,
    "Devuelve solo los países visibles y sus indicadores."
  ))
  observeEvent(input$chat_user_input, {
    stream <- chat$stream_async(!!!input$chat_user_input, stream = "content")
    chat_append("chat", stream)
  })
}

shinyApp(ui, server)

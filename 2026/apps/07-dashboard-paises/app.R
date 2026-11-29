library(shiny)
library(bslib)
source("datos.R", local = TRUE)

ui <- page_sidebar(
  title = "Esperanza de vida por continente · 2007",
  theme = bs_theme(brand = "_brand.yml"),
  sidebar = sidebar(
    selectInput("continente", "Continente", sort(unique(paises$continente)),
                selected = "Europa"),
    downloadButton("reporte", "Descargar reporte HTML")
  ),
  layout_columns(
    value_box("Países incluidos", textOutput("cantidad")),
    value_box("Mediana entre países", textOutput("mediana")),
    col_widths = c(5, 7)
  ),
  card(card_header("Mayor esperanza de vida · hasta cinco países"),
       plotOutput("ranking", height = 230)),
  accordion(
    accordion_panel("Detalle por país", tableOutput("detalle")),
    accordion_panel("Borrador del hallazgo",
      actionButton("redactar", "Redactar con ellmer"), textOutput("borrador")),
    open = FALSE)
)

server <- function(input, output, session) {
  seleccion <- reactive(seleccionar(input$continente))
  output$cantidad <- renderText(nrow(seleccion()))
  output$mediana <- renderText(sprintf("%.1f años", median(seleccion()$esperanza_de_vida)))
  output$ranking <- renderPlot(dibujar_ranking(seleccion()))
  output$detalle <- renderTable({
    datos <- seleccion()
    datos <- datos[order(-datos$esperanza_de_vida), c("pais", "esperanza_de_vida")]
    names(datos) <- c("País", "Esperanza de vida (años)")
    datos
  }, digits = 1)
  borrador <- reactiveVal("")
  observeEvent(input$continente, borrador(""))
  observeEvent(input$redactar, {
    if (!requireNamespace("ellmer", quietly = TRUE) || !nzchar(Sys.getenv("OPENAI_API_KEY"))) {
      borrador(paste("Resumen calculado en R.", hechos(seleccion())))
      return()
    }
    borrador(tryCatch({
      chat <- ellmer::chat_openai(system_prompt = paste(
        "Redacta una frase en español usando solo estos hechos.",
        "Conserva país, año, cifra y unidad. Evita explicaciones causales."))
      chat$chat(hechos(seleccion()))
    }, error = function(e) paste("Resumen calculado en R.", hechos(seleccion()))))
  })
  output$borrador <- renderText(borrador())
  output$reporte <- downloadHandler(
    filename = function() paste0("reporte-", input$continente, "-2007.html"),
    content = function(file) {
      carpeta <- tempfile("reporte-")
      dir.create(carpeta)
      on.exit(unlink(carpeta, recursive = TRUE), add = TRUE)
      archivos <- c("ficha.qmd", "datos.R", "paises.csv", "_brand.yml")
      stopifnot(all(file.copy(archivos, carpeta)))
      quarto::quarto_render(file.path(carpeta, "ficha.qmd"),
                            execute_params = list(continente = input$continente),
                            quiet = TRUE)
      stopifnot(file.copy(file.path(carpeta, "ficha.html"), file, overwrite = TRUE))
    }
  )
}

shinyApp(ui, server)

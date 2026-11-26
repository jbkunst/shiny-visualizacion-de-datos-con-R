library(shiny)
library(bslib)
library(highcharter)

paises <- read.csv("paises.csv", fileEncoding = "UTF-8")
ui <- page_sidebar(
  sidebar = sidebar(selectInput("continente", "Continente",
                                c("Todos", sort(unique(paises$continente))))),
  card(highchartOutput("grafico")),
  card(card_header("Mayor esperanza de vida · cinco países (años)"), tableOutput("detalle"))
)

server <- function(input, output, session) {
  seleccion <- reactive({
    if (input$continente == "Todos") return(paises)
    subset(paises, continente == input$continente)
  })

  output$grafico <- renderHighchart({
    hchart(seleccion(), "scatter",
           hcaes(x = pib_per_capita, y = esperanza_de_vida,
                 group = continente, name = pais)) |>
      hc_xAxis(title = list(text = "PIB per cápita"), type = "logarithmic") |>
      hc_yAxis(title = list(text = "Esperanza de vida (años)")) |>
      hc_tooltip(pointFormat = "{point.name}: {point.y:.1f} años")
  })
  output$detalle <- renderTable({
    head(seleccion()[order(-seleccion()$esperanza_de_vida),
                     c("pais", "esperanza_de_vida")], 5)
  }, colnames = FALSE)
}

shinyApp(ui, server)

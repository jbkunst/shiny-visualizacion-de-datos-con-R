library(shiny)
library(bslib)
library(highcharter)
library(mapgl)
library(DT)

url_paises <- "https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/apps/app-ejercicio-01/paises.geojson"
paises <- sf::st_read(url_paises, quiet = TRUE)

ui <- page_sidebar(
  title = "Explorador de países · 2007",
  sidebar = sidebar(
    selectInput("continente", "Continente",
                c("Todos", sort(unique(paises$continente)))),
    sliderInput("vida", "Esperanza de vida (años)",
                min = 35, max = 85, value = c(35, 85))
  ),
  layout_columns(
    value_box("Países", textOutput("cantidad")),
    value_box("Población total", textOutput("poblacion")),
    value_box("Esperanza de vida mediana (años)", textOutput("mediana")),
    col_widths = c(4, 4, 4)
  ),
  layout_columns(
    card(card_header("PIB per cápita y esperanza de vida"),
         highchartOutput("burbujas", height = "420px")),
    card(card_header(
           "Distribución por país",
           selectInput(
             "indicador", "Colorear por",
             choices = c("Esperanza de vida (años)" = "esperanza_de_vida",
                         "PIB per cápita" = "pib_per_capita")
           )
         ),
         maplibreOutput("mapa", height = "420px")),
    col_widths = c(7, 5)
  ),
  accordion(
    accordion_panel("Datos de los países", DTOutput("detalle")),
    open = FALSE
  )
)

server <- function(input, output, session) {
  # En clase se crea la selección reactiva con input$continente e input$vida.
  # Los tres indicadores, las burbujas, el mapa y la tabla leen esa selección.
  # input$indicador determina la variable que se pinta en el mapa.
}

shinyApp(ui, server)

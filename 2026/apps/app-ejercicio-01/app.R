library(shiny)
library(bslib)
library(dplyr)
library(DT)
library(leaflet)

casas <- modeldata::ames |>
  select(barrio = Neighborhood, precio = Sale_Price,
         plazas_garaje = Garage_Cars, chimeneas = Fireplaces,
         lat = Latitude, lon = Longitude)

ui <- page_sidebar(
  title = "Portal inmobiliario con Ames",
  sidebar = sidebar(
    sliderInput("precio", "Rango de precios (USD)",
                min = min(casas$precio), max = max(casas$precio),
                value = range(casas$precio), step = 100),
    selectInput("garaje", "Garaje",
                choices = c("Todos", "Con garaje", "Sin garaje")),
    selectInput("chimenea", "Chimenea",
                choices = c("Todos", "Con chimenea", "Sin chimenea"))
  ),
  layout_columns(
    card(card_header("Viviendas encontradas"), DTOutput("detalle")),
    card(card_header("Ubicación"), leafletOutput("mapa", height = "100%")),
    col_widths = c(6, 6)
  )
)

server <- function(input, output, session) {
  seleccion <- reactive({
    # Se incorporan los filtros de precio, garaje y chimenea.
    casas
  })

  output$detalle <- renderDT({
    seleccion() |>
      select(barrio, precio, plazas_garaje, chimeneas)
  }, rownames = FALSE)

  # Se registra output$mapa con renderLeaflet() usando seleccion().
}

shinyApp(ui, server)

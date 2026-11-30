library(shiny)
library(bslib)
library(dplyr)
library(DT)

casas <- modeldata::ames |>
  select(barrio = Neighborhood, precio = Sale_Price,
         plazas_garaje = Garage_Cars)

ui <- page_sidebar(
  title = "Ventas de viviendas en Ames",
  sidebar = sidebar(
    sliderInput("precio", "Precio máximo (USD)",
                min = min(casas$precio), max = max(casas$precio),
                value = max(casas$precio), step = 100),
    checkboxInput("garaje", "Solo viviendas con garaje")
  ),
  value_box("Viviendas seleccionadas", textOutput("cantidad")),
  card(card_header("Detalle de las ventas"), DTOutput("detalle"))
)

server <- function(input, output, session) {
  seleccion <- reactive({
    # Se incorporan aquí los filtros de precio y garaje.
    casas
  })

  output$cantidad <- renderText(nrow(seleccion()))
  output$detalle <- renderDT(seleccion(), rownames = FALSE)
}

shinyApp(ui, server)

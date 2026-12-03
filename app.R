library(shiny)
library(bslib)
library(dplyr)
library(forecast)
library(leaflet)
library(DT)

casas <- tibble(modeldata::ames)
casas <- casas |> 
  sample_n(100) |> 
  select(Sale_Price, Garage_Cars)

# Layout
ui <- page_sidebar(
  title = "Casas Ames",
  sidebar = sidebar(
    sliderInput("precio_maximo", "Precio Máximo", min(casas$Sale_Price), max(casas$Sale_Price), median(casas$Sale_Price)),
    checkboxInput("tiene_garage", "Tiene Garage", value = TRUE)
  ),
  layout_columns(
    card(card_header("Casas"), DTOutput("casas_filtradas")),
    card(card_header("Mapas"), ),
    col_widths = c(6, 6)
  )
  )

# Servidor
server <- function(input, output, session) {
  
  casas_f <- reactive({
    out <- casas |> 
      filter(Sale_Price <= input$precio_maximo)

    if(input$tiene_garage){
      out <- filter(out, Garage_Cars > 0)
    }

    print("asdasd")

    out
  })
  
  output$casas_filtradas <- renderDT({
    casas_f()
  })

}

shinyApp(ui, server)

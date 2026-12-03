library(shiny)
library(bslib)
library(dplyr)
library(leaflet)
library(ggplot2)

viviendas <- modeldata::ames |>
  rename(
    barrio = Neighborhood,
    precio = Sale_Price,
    superficie_pies2 = Gr_Liv_Area,
    garaje = Garage_Cars,
    chimeneas = Fireplaces,
    dormitorios = Bedroom_AbvGr,
    anio_construccion = Year_Built,
    latitud = Latitude,
    longitud = Longitude
  ) |>
  rename_with(tolower) |>
  mutate(
    across(where(is.factor), as.character),
    superficie = round(superficie_pies2 * 0.092903, 1),
    superficie_terreno = round(lot_area * 0.092903, 1),
    superficie_sotano = round(total_bsmt_sf * 0.092903, 1)
  )

tema <- bs_theme(
  version = 5, bg = "#F4F4F1", fg = "#172B4D",
  primary = "#0E4F5A", secondary = "#607D84",
  base_font = font_google("IBM Plex Sans", local = FALSE),
  "card-bg" = "#FFFFFF", "border-radius" = ".65rem"
)

ui <- page_sidebar(
  title = "Viviendas de Ames",
  theme = tema,
  sidebar = sidebar(
    width = 350,
    sliderInput("rango_precio", "Rango de precio · USD",
                min = min(viviendas$precio), max = max(viviendas$precio),
                value = range(viviendas$precio), step = 1000),
    selectizeInput("filtro_barrios", "Barrios", choices = sort(unique(viviendas$barrio)),
                   selected = NULL, multiple = TRUE,
                   options = list(placeholder = "Todos los barrios")),
    layout_columns(
      numericInput("dormitorios_min", "Dormitorios mín.", 0, min = 0, max = 8, step = 1),
      numericInput("superficie_min", "Superficie mín. · m²", 0, min = 0, step = 10),
      col_widths = c(6, 6)
    ),
    sliderInput("anio", "Año de construcción",
                min = min(viviendas$anio_construccion),
                max = max(viviendas$anio_construccion),
                value = range(viviendas$anio_construccion), sep = ""),
    layout_columns(
      checkboxInput("garaje", "Con garaje", FALSE),
      checkboxInput("chimenea", "Con chimenea", FALSE),
      col_widths = c(6, 6)
    )
  ),
  layout_columns(
    value_box("Viviendas", textOutput("cantidad"),
              showcase = bsicons::bs_icon("houses"), theme = "text-primary"),
    value_box("Precio mediano · USD", textOutput("precio"),
              showcase = bsicons::bs_icon("currency-dollar"), theme = "text-primary"),
    value_box("Superficie mediana · m²", textOutput("superficie"),
              showcase = bsicons::bs_icon("rulers"), theme = "text-primary"),
    card(
      full_screen = TRUE,
      card_header(textOutput("seleccion")),
      leafletOutput("mapa", height = "100%")
    ),
    layout_columns(
      card(full_screen = TRUE, card_header("Distribución de precios"),
           plotOutput("precios", height = "100%")),
      card(full_screen = TRUE, card_header("Barrios con más viviendas"),
           plotOutput("barrios", height = "100%")),
      col_widths = 12,
      row_heights = c(1, 1)
    ),
    col_widths = c(4, 4, 4, 6, 6),
    row_heights = c(1, 4)
  )
)

server <- function(input, output, session) {
  datos <- reactive({
    viviendas |>
      filter(
        between(precio, input$rango_precio[1], input$rango_precio[2]),
        length(input$filtro_barrios) == 0 | barrio %in% input$filtro_barrios,
        dormitorios >= input$dormitorios_min,
        superficie >= input$superficie_min,
        anio_construccion >= input$anio[1],
        anio_construccion <= input$anio[2],
        !input$garaje | garaje > 0,
        !input$chimenea | chimeneas > 0
      )
  })
  titulo <- reactive("Viviendas seleccionadas")

  formato <- function(x) {
    if (!length(x) || !is.finite(x)) return("—")
    format(round(x), big.mark = ".", decimal.mark = ",", trim = TRUE)
  }
  output$cantidad <- renderText(formato(nrow(datos())))
  output$precio <- renderText(formato(median(datos()$precio, na.rm = TRUE)))
  output$superficie <- renderText(formato(median(datos()$superficie, na.rm = TRUE)))
  output$seleccion <- renderText({
    if (is.null(titulo())) "Todas las viviendas" else titulo()
  })


  marcar_viviendas <- function(mapa, casas) {
    casas <- filter(casas, is.finite(latitud), is.finite(longitud))
    if (nrow(casas) == 0) return(mapa)
    addCircleMarkers(
      mapa, data = casas, lng = ~longitud, lat = ~latitud, radius = 4,
      color = "#0E4F5A", stroke = FALSE, fillOpacity = 0.65,
      popup = ~paste0(htmltools::htmlEscape(barrio), " · USD ",
                      format(precio, big.mark = ".", decimal.mark = ",", trim = TRUE))
    )
  }

  output$mapa <- renderLeaflet({
    leaflet() |>
      addProviderTiles(providers$Esri.WorldGrayCanvas) |>
      setView(lng = -93.63, lat = 42.03, zoom = 12) |>
      marcar_viviendas(isolate(datos()))
  })
  observeEvent(datos(), {
    leafletProxy("mapa") |> clearMarkers() |> marcar_viviendas(datos())
  }, ignoreInit = TRUE)

  output$precios <- renderPlot({
    validate(need(nrow(datos()), "La selección no contiene viviendas."))
    ggplot(datos(), aes(precio)) +
      geom_histogram(bins = 25, fill = "#0E4F5A", color = "white") +
      scale_x_continuous(labels = scales::label_number(scale = .001),
                         breaks = scales::breaks_pretty(n = 4)) +
      labs(x = "Precio · miles de USD", y = "Viviendas") +
      theme_minimal(base_size = 11)
  }, res = 110)
  output$barrios <- renderPlot({
    validate(need(nrow(datos()), "La selección no contiene viviendas."))
    datos() |>
      count(barrio, sort = TRUE) |>
      slice_head(n = 6) |>
      ggplot(aes(n, reorder(barrio, n))) +
      geom_col(fill = "#607D84", width = .65) +
      labs(x = "Viviendas", y = NULL) +
      theme_minimal(base_size = 11) +
      theme(axis.text.y = element_text(size = 8))
  }, res = 110)
}

shinyApp(ui, server)

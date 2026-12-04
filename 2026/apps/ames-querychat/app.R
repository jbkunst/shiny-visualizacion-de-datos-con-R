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

# El chat se ejecuta solo en un servidor R que tiene la credencial.
en_navegador <- identical(R.version$platform, "wasm32-unknown-emscripten")
chat_activo <- !en_navegador && nzchar(Sys.getenv("OPENAI_API_KEY"))
qc <- if (chat_activo) {
  QueryChat <- getExportedValue("querychat", "QueryChat")
  QueryChat$new(
    viviendas,
    table_name = "viviendas",
    client = "openai/gpt-5.6-luna",
    tools = c("filter", "query"),
    greeting = paste(
      "Exploramos ventas de viviendas en Ames.",
      "Se puede filtrar por precio, barrio, superficie, construcción, dormitorios y otras características.",
      "Por ejemplo: muestra viviendas de menos de 200000 USD con garaje."
    ),
    data_description = paste(
      "Ventas históricas de modeldata::ames; no son anuncios vigentes.",
      "precio está en USD nominales; superficie, en metros cuadrados.",
      "garaje es la cantidad de plazas; chimeneas, su cantidad.",
      "dormitorios cuenta los dormitorios sobre el nivel del suelo; anio_construccion es el año de construcción.",
      "Se conservan todas las columnas de Ames, con nombres en minúsculas y categorías como texto.",
      "superficie_terreno y superficie_sotano están en m²; superficie_pies2, lot_area y las columnas originales _sf están en pies cuadrados.",
      "Las otras columnas incluyen baños, calidad, estado, climatización, materiales y condiciones de venta.",
      "latitud y longitud ubican cada vivienda."
    ),
    extra_instructions = paste(
      "Responde en español. Para modificar las vistas usa update_dashboard.",
      "Conserva todas las columnas al filtrar o ordenar viviendas.",
      "Para responder con un cálculo utiliza query.",
      "No presentes las ventas históricas como viviendas en oferta."
    )
  )
}

tema <- bs_theme(
  version = 5, bg = "#F4F4F1", fg = "#172B4D",
  primary = "#0E4F5A", secondary = "#607D84",
  base_font = font_google("IBM Plex Sans", local = FALSE),
  "card-bg" = "#FFFFFF", "border-radius" = ".65rem"
)

ui <- page_sidebar(
  title = "Viviendas de Ames",
  theme = tema,
  sidebar = if (chat_activo) {
    qc$sidebar(width = 350)
  } else {
    sidebar(
      width = 350, title = "Consultas sobre viviendas",
      p("El mapa y los gráficos muestran las 2.930 ventas de Ames."),
      p("Para consultar los datos con el chat, abre la app en R y configura OPENAI_API_KEY antes de iniciar la sesión.")
    )
  },
  layout_columns(
    value_box("Viviendas", textOutput("cantidad"),
              showcase = bsicons::bs_icon("houses"), theme = "text-primary"),
    value_box("Precio mediano · USD", textOutput("precio"),
              showcase = bsicons::bs_icon("currency-dollar"), theme = "text-primary"),
    value_box("Superficie mediana · m²", textOutput("superficie"),
              showcase = bsicons::bs_icon("rulers"), theme = "text-primary"),
    card(
      full_screen = TRUE,
      card_header(tags$details(tags$summary("Título de la selección"),
                               textOutput("seleccion"))),
      leafletOutput("mapa", height = "100%"),
      card_footer(tags$details(tags$summary("SQL de la selección"),
                               verbatimTextOutput("sql")))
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
  if (chat_activo) {
    consulta <- qc$server(history = FALSE)
    datos <- reactive(consulta$df())
    sql <- reactive(consulta$sql())
    titulo <- reactive(consulta$title())
  } else {
    datos <- reactive(viviendas)
    sql <- reactive(NULL)
    titulo <- reactive(NULL)
  }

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
  output$sql <- renderText({
    if (is.null(sql())) "SELECT * FROM viviendas" else sql()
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

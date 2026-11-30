library(shiny)
library(bslib)
library(highcharter)
library(leaflet)
library(countrycode)
library(maps)

paises <- read.csv("paises.csv", fileEncoding = "UTF-8")
iso <- countrycode(paises$pais, "country.name.es", "iso3c", warn = FALSE,
                   custom_match = c("República Democrática del Congo" = "COD",
                                    "República del Congo" = "COG"))
regiones <- maps::iso3166[!is.na(maps::iso3166$ISO3), ]
mapa_mundial <- maps::map("world", fill = TRUE, plot = FALSE)
region_iso <- regiones$ISO3[match(sub(":.*", "", mapa_mundial$names),
                                  regiones$mapname)]
paleta <- setNames(c("#176575", "#a34530", "#635193", "#826311", "#416936"),
                   sort(unique(paises$continente)))

grafico_paises <- function(datos, escala) {
  hchart(datos, "scatter",
         hcaes(x = pib_per_capita, y = esperanza_de_vida,
               group = continente, name = pais)) |>
    hc_colors(unname(paleta[sort(unique(datos$continente))])) |>
    hc_xAxis(title = list(text = "PIB per cápita"), type = escala) |>
    hc_yAxis(title = list(text = "Esperanza de vida (años)")) |>
    hc_tooltip(pointFormat = "{point.name}: {point.y:.1f} años")
}

mapa_paises <- function(datos) {
  regiones_visibles <- mapa_mundial$names[region_iso %in% iso[match(datos$pais, paises$pais)] &
                                          !is.na(region_iso)]
  mapa <- leaflet() |> addTiles()
  if (!length(regiones_visibles)) return(mapa)
  visibles <- maps::map("world", regions = regiones_visibles, exact = TRUE,
                        fill = TRUE, plot = FALSE)
  mapa |> addPolygons(data = visibles, color = "#176575", weight = 1, fillOpacity = 0.6)
}

filtro <- selectInput("continente", "Continente", c("Todos", sort(unique(paises$continente))))
escala <- selectInput("escala", "Escala del PIB", c("Lineal" = "linear",
                                                  "Logarítmica" = "logarithmic"))
seleccionar <- function(region) {
  if (region == "Todos") paises else subset(paises, continente == region)
}

filtro <- selectInput("continente", "Continente", c("Todos", sort(unique(paises$continente))),
                      selected = "Europa")

ui <- page_sidebar(
  title = "App 03 · Dashboard y reporte",
  sidebar = sidebar(filtro, radioButtons("composicion", "Composición",
                    c("Comparar países" = "grafico", "Ubicar países" = "mapa"))),
  layout_columns(
    card(card_header("Dashboard"), uiOutput("dashboard")),
    card(card_header("Reporte de una página"), uiOutput("reporte")),
    col_widths = c(7, 5)
  )
)

server <- function(input, output, session) {
  seleccion <- reactive(seleccionar(input$continente))
  output$indicadores <- renderUI({
    datos <- seleccion()
    layout_columns(
      value_box("Países", nrow(datos), theme = "primary"),
      value_box("Esperanza de vida media", sprintf("%.1f años", mean(datos$esperanza_de_vida)))
    )
  })
  output$dashboard <- renderUI({
    grafico <- card(card_header("PIB y esperanza de vida"),
                    highchartOutput("grafico", height = "230px"))
    mapa <- card(card_header("Ubicación"), leafletOutput("mapa", height = "230px"))
    tagList(uiOutput("indicadores"),
            layout_columns(grafico, mapa, col_widths = if (input$composicion == "grafico")
              c(8, 4) else c(4, 8)),
            card(card_header("Detalle"), style = "max-height: 160px; overflow: auto;",
                 tableOutput("tabla")))
  })
  output$reporte <- renderUI({
    datos <- seleccion()
    minimo <- datos[which.min(datos$esperanza_de_vida), ]
    maximo <- datos[which.max(datos$esperanza_de_vida), ]
    brecha <- maximo$esperanza_de_vida - minimo$esperanza_de_vida
    tags$article(
      tags$p(sprintf("¿Cuánto varía la esperanza de vida entre los países visibles (%s)?",
                     input$continente)),
      tags$h3(sprintf("%.1f años separan los extremos de la selección", brecha)),
      highchartOutput("grafico_reporte", height = "255px"),
      tags$p(sprintf("%s registra %.1f años y %s, %.1f. Es una comparación descriptiva.",
                     minimo$pais, minimo$esperanza_de_vida,
                     maximo$pais, maximo$esperanza_de_vida)),
      tags$small("Período: 2007. Fuente: Gapminder, paises.csv de shiny-chat-patterns.")
    )
  })
  output$grafico <- renderHighchart(grafico_paises(seleccion(), "logarithmic"))
  output$grafico_reporte <- renderHighchart(grafico_paises(seleccion(), "logarithmic"))
  output$mapa <- renderLeaflet(mapa_paises(seleccion()))
  output$tabla <- renderTable(
    seleccion()[c("pais", "pib_per_capita", "esperanza_de_vida")],
    digits = 1
  )
}

shinyApp(ui, server)

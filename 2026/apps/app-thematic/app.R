library(shiny)
library(bslib)
library(ggplot2)
library(thematic)

pasajeros <- data.frame(
  anio = as.numeric(time(AirPassengers)),
  pasajeros = as.numeric(AirPassengers)
)
ui <- page_sidebar(
  title = "El tema en los gráficos R",
  theme = bs_theme(version = 5, base_font = font_google("IBM Plex Sans", local = FALSE)),
  sidebar = sidebar(
    width = 220,     radioButtons("tema", "Tema", c("Claro", "Oscuro")),
    p("Los dos gráficos conservan los mismos datos y código de dibujo.")
  ),
  layout_columns(
    card(card_header("ggplot2"), plotOutput("ggplot", height = "100%"), full_screen = TRUE),
    card(card_header("Gráficos base"), plotOutput("base", height = "100%"), full_screen = TRUE),
    col_widths = c(6, 6), row_heights = "minmax(0, 1fr)"
  ),
  tags$head(tags$style(":root{--bslib-page-main-min-height:0px}.shiny-plot-output>img{display:block;width:100%;height:100%;object-fit:contain}"))
)
server <- function(input, output, session) {
  thematic_shiny(font = "auto")
  observe({
    session$setCurrentTheme(if (input$tema == "Oscuro") {
      bs_theme(version = 5, bg = "#10243A", fg = "#F2F5F8", primary = "#63CEBF", base_font = font_google("IBM Plex Sans", local = FALSE))
    } else {
      bs_theme(version = 5, primary = "#2196F3", base_font = font_google("IBM Plex Sans", local = FALSE))
    })
  })
  output$ggplot <- renderPlot({
    ggplot(pasajeros, aes(anio, pasajeros)) +
      geom_line() +
      labs(x = "Año", y = "Pasajeros · miles")
  }, res = 96)
  output$base <- renderPlot({
    par(mar = c(4, 4, 1, 1))
    plot(pasajeros$anio, pasajeros$pasajeros, type = "l",
      xlab = "Año", ylab = "Pasajeros · miles")
  }, res = 96)
}
shinyApp(ui, server)

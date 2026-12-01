library(shiny)
library(bslib)

ui <- page_sidebar(sidebar = sidebar())

server <- function(input, output, session) {
}

app <- shinyApp(ui, server)

# Se inicia la app.
runApp(app)

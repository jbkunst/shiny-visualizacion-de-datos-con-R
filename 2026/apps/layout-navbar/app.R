library(shiny)
library(bslib)

ui <- page_navbar(
  title = "My App",
  navbar_options = navbar_options(bg = "#2D89C8", theme = "dark"),
  nav_panel("One", p("First page content.")),
  nav_panel("Two", plotOutput("histograma", height = 300)),
  nav_panel("Three", tableOutput("tabla")),
  nav_spacer(),
  nav_menu("Links",
    nav_item(tags$a("Posit", href = "https://posit.co")),
    nav_item(tags$a("Shiny", href = "https://shiny.posit.co"))
  )
)

server <- function(input, output, session) {
  output$histograma <- renderPlot({
    hist(faithful$waiting, col = "#75AADB", border = "white",
         main = "Waiting times", xlab = "Minutes")
  })
  output$tabla <- renderTable(head(faithful, 8))
}

shinyApp(ui, server)

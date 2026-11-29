library(shiny)
library(bslib)
library(ggplot2)
library(palmerpenguins)

ui <- page_sidebar(
  title = "Penguins dashboard",
  sidebar = sidebar(
    resizable = FALSE,
    accordion(
      accordion_panel("Primary controls",
        selectInput("grupo", "Color by",
                    c("species", "island", "sex"))),
      accordion_panel("Other controls", "...")
    )
  ),
  accordion(
    multiple = FALSE,
    accordion_panel("Bill Length",
                    plotOutput("p1", height = 250)),
    accordion_panel("Bill Depth",
                    plotOutput("p2", height = 250)),
    accordion_panel("Body Mass",
                    plotOutput("p3", height = 250))
  )
)

densidad <- function(variable, grupo) {
  ggplot(penguins, aes(x = .data[[variable]], fill = .data[[grupo]])) +
    geom_density(alpha = 0.25, na.rm = TRUE) +
    labs(x = NULL, y = NULL) + theme_bw()
}

server <- function(input, output, session) {
  output$p1 <- renderPlot(densidad("bill_length_mm", input$grupo))
  output$p2 <- renderPlot(densidad("bill_depth_mm", input$grupo))
  output$p3 <- renderPlot(densidad("body_mass_g", input$grupo))
}

shinyApp(ui, server)

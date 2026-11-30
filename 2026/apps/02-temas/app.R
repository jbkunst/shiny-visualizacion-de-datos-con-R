library(shiny)
library(bslib)
library(highcharter)

serie <- data.frame(anio = as.numeric(time(AirPassengers)),
                    pasajeros = as.numeric(AirPassengers))
tema_claro <- bs_theme(version = 5)
tema_oscuro <- bs_theme(version = 5, bg = "#10243A", fg = "#F2F5F8",
                       primary = "#63CEBF", base_font = "Georgia, serif")
tema_actual <- function(tema) {
  valores <- bs_get_variables(tema, c("body-bg", "body-color", "primary", "font-family-base"))
  hc_theme(
    colors = unname(valores["primary"]),
    chart = list(backgroundColor = valores[["body-bg"]],
                 style = list(color = valores[["body-color"]],
                              fontFamily = valores[["font-family-base"]])),
    xAxis = list(labels = list(style = list(color = valores[["body-color"]]))),
    yAxis = list(labels = list(style = list(color = valores[["body-color"]])))
  )
}

ui <- page_sidebar(
  theme = tema_claro,
  sidebar = sidebar(radioButtons("estilo", "Tema", c("Claro", "Oscuro"))),
  layout_columns(
    card(card_header("plot()"), plotOutput("base")),
    card(card_header("hchart()"), highchartOutput("widget"))
  )
)
server <- function(input, output, session) {
  tema <- reactive(if (input$estilo == "Claro") tema_claro else tema_oscuro)
  observeEvent(tema(), session$setCurrentTheme(tema()))
  output$base <- renderPlot(plot(AirPassengers, xlab = "Año", ylab = "Pasajeros (miles)"))
  output$widget <- renderHighchart({
    hchart(serie, "line", hcaes(anio, pasajeros), name = "Pasajeros (miles)") |>
      hc_xAxis(title = list(text = "Año")) |>
      hc_yAxis(title = list(text = "Pasajeros (miles)")) |>
      hc_add_theme(tema_actual(tema()))
  })
}
shinyApp(ui, server)

library(shiny)
library(bslib)
library(forecast)
library(highcharter)
library(DT)
library(ellmer)
library(shinychat)

url <- "https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/datos/passengers.csv"
pasajeros <- read.csv(url)
serie <- ts(pasajeros$internacional, start = c(2010, 1), frequency = 12)

tema_curso <- bs_theme(
  version = 5,
  bg = "#F4F4F1",
  fg = "#172B4D",
  primary = "#0E4F5A",
  secondary = "#607D84",
  "navbar-bg" = "#0E4F5A",
  "card-bg" = "#FFFFFF",
  base_font = font_google("IBM Plex Sans", local = FALSE),
  heading_font = "IBM Plex Sans",
  "border-radius" = "0.65rem"
)

hc_set_theme("bslib")

# Layout
ui <- page_sidebar(
  title = "La app de pasajeros",
  theme = tema_curso,
  tags$head(tags$style(HTML("
    .chat-sidebar > .sidebar-content {
      display: flex; flex-direction: column; height: 100%;
    }
    .chat-sidebar .shiny-input-container { flex: 0 0 auto; }
    .chat-accordion, .chat-accordion > .accordion-item {
      display: flex; flex-direction: column; flex: 1 1 0; min-height: 0;
    }
    .chat-accordion .accordion-header { flex: 0 0 auto; }
    .chat-accordion .accordion-collapse.show,
    .chat-accordion .accordion-body {
      display: flex; flex-direction: column; flex: 1 1 0; min-height: 0;
    }
  "))),
  # Controles
  sidebar = sidebar(
    class = "chat-sidebar",
    sliderInput("horizonte", "Meses de pronóstico", 6, 48, 12, step = 6),
    sliderInput("nivel", "Nivel del intervalo", 80, 95, 95,
                step = 5, post = "%"),
    accordion(
      accordion_panel(
        "Chat",
        chat_ui(
          "chat",
          greeting = "Consulta el pronóstico o modifica horizonte y nivel.",
          placeholder = "Mensaje...",
          height = "100%", width = "100%", fill = TRUE,
          show_history = FALSE, allow_attachments = FALSE
        )
      ),
      open = FALSE, class = "chat-accordion"
    )
  ),
  # Indicadores
  layout_columns(
    layout_columns(
      value_box("Acumulado previsto · millones", textOutput("acumulado"),
        showcase = tags$span(class = "text-primary",
          bsicons::bs_icon("people", size = "2rem"))),
      value_box("Mes del máximo esperado", textOutput("mes_maximo"),
        showcase = tags$span(class = "text-primary",
          bsicons::bs_icon("calendar-event", size = "2rem"))),
      col_widths = c(12, 12), gap = 16
    ),
    # Tarjetas
    card(card_header("Pasajeros y pronóstico"), highchartOutput("serie", height = "100%"), full_screen = TRUE),
    col_widths = c(4, 8)
  ),
  layout_columns(
    card(card_header("Pronóstico por mes"), DTOutput("pronosticos"), full_screen = TRUE),
    card(card_header("Pasajeros previstos por mes"), highchartOutput("barras", height = "100%"), full_screen = TRUE),
    col_widths = c(6, 6)
  )
)

# Servidor
server <- function(input, output, session) {
  # Pronóstico
  pronostico <- reactive({
    forecast(serie, h = input$horizonte, level = input$nivel)
  })

  # Resumen
  resumen <- reactive({
    as.data.frame(pronostico()) |>
      tibble::as_tibble(rownames = "mes") |>
      setNames(c("mes", "pasajeros", "inferior", "superior"))
  })

  # Herramienta 1: actualiza los sliders de esta sesión.
  actualizar_controles <- function(horizonte = NULL, nivel = NULL) {
    updateSliderInput(session, "horizonte", value = horizonte)
    updateSliderInput(session, "nivel", value = nivel)
    "Actualización enviada. El pronóstico se puede consultar en el siguiente mensaje."
  }

  # Herramienta 2: devuelve el mismo data frame que usan las salidas.
  obtener_pronostico <- function() {
    isolate(resumen())
  }

  chat <- NULL
  if (nzchar(Sys.getenv("OPENAI_API_KEY"))) {
    chat <- chat_openai(
      model = "gpt-5.6-luna",
      system_prompt = paste(
        "Responde brevemente en español sobre la app de pasajeros.",
        "Usa actualizar_controles para cambiar los sliders y obtener_pronostico para consultar cifras.",
        "Después de cambiar los controles, confirma el cambio y consulta las cifras en el siguiente mensaje del usuario.",
        "No inventes cifras; conserva las fechas y las unidades de los datos."
      )
    )
    chat$register_tool(tool(
      actualizar_controles,
      description = "Modifica horizonte y nivel de la app; conserva los argumentos omitidos.",
      arguments = list(
        horizonte = type_integer("Meses: 6, 12, 18, 24, 30, 36, 42 o 48.", required = FALSE),
        nivel = type_integer("Nivel porcentual: 80, 85, 90 o 95.", required = FALSE)
      )
    ))
    chat$register_tool(tool(
      obtener_pronostico,
      description = "Devuelve el data frame actual: mes, pasajeros, inferior y superior."
    ))
  }

  observeEvent(input$chat_user_input, {
    if (is.null(chat)) {
      chat_append("chat", "La app funciona sin API key. Para activar el chat se configura OPENAI_API_KEY en .Renviron y se reinicia R.")
      return()
    }
    stream <- chat$stream_async(!!!input$chat_user_input, stream = "content")
    chat_append("chat", stream)
  })

  # Acumulado
  output$acumulado <- renderText({
    format(round(sum(resumen()$pasajeros) / 1e6, 1),
           big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
  })

  # Máximo
  output$mes_maximo <- renderText({
    datos <- resumen()
    datos$mes[which.max(datos$pasajeros)]
  })

  # Outputs del gráfico y la tabla
  output$serie <- renderHighchart({
    hchart(pronostico())
  })

  # Gráfico de barras
  output$barras <- renderHighchart({
    hchart(resumen(), "column", hcaes(x = mes, y = pasajeros))
  })

  # Tabla
  output$pronosticos <- renderDT({
    datatable(resumen(), rownames = FALSE, class = "compact stripe hover", options = list(pageLength = 6, dom = "tp")) |>
      formatRound(columns = 2:4, digits = 1) |>
      formatStyle(columns = 1:4, padding = "2px 8px")
  }, server = FALSE)
}

shinyApp(ui, server)

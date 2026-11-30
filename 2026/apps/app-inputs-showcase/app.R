library(shiny)
library(bslib)

if (.Platform$OS.type == "windows") Sys.setlocale("LC_CTYPE", ".UTF-8")

# El codigo mostrado se obtiene de la misma llamada que crea el control.
fila_input <- function(titulo, control) {
  llamada <- substitute(control)
  id <- as.character(llamada[[2]])
  argumentos <- as.list(llamada)[-1L]
  nombres <- names(argumentos)
  lineas <- lapply(seq_along(argumentos), function(i) {
    texto <- deparse(argumentos[[i]], width.cutoff = 28L)
    if (!is.null(nombres) && nzchar(nombres[i])) {
      texto[1] <- paste0(nombres[i], " = ", texto[1])
    }
    if (i < length(argumentos)) texto[length(texto)] <- paste0(tail(texto, 1L), ",")
    paste0("  ", texto)
  })
  codigo <- paste(c(paste0(llamada[[1]], "("), unlist(lineas), ")"), collapse = "\n")

  tags$section(
    class = "input-row",
    `aria-label` = titulo,
    tags$div(
      class = "input-code",
      tags$h2(titulo),
      tags$pre(HTML(paste0("<code>", htmltools::htmlEscape(codigo), "</code>")))
    ),
    tags$div(class = "input-control", control),
    tags$div(
      class = "input-value",
      tags$code(class = "server-expression", paste0("str(input$", id, ")")),
      verbatimTextOutput(paste0("valor_", id))
    )
  )
}

ui <- page_fluid(
  title = "Inputs y valores en R",
  lang = "es",
  theme = bs_theme(version = 5, primary = "#245574"),
  tags$head(tags$style(HTML("
    body { background: #f5f7fa; color: #243746; }
    .showcase { max-width: 1440px; margin: auto; padding: 32px 24px 64px; }
    .showcase h1 { font-size: 34px; font-weight: 500; margin: 0 0 12px; }
    .showcase-intro { font-size: 18px; color: #586b79; margin-bottom: 28px; }
    .column-headings, .input-row {
      display: grid;
      grid-template-columns: minmax(0, 1.25fr) minmax(0, 1fr) minmax(0, 1fr);
      gap: 32px;
    }
    .column-headings {
      position: sticky; top: 0; z-index: 10;
      padding: 16px 0; background: #f5f7fa;
      border-block: 1px solid #cbd5df;
      color: #245574; font-size: 16px; font-weight: 500;
    }
    .input-row { padding: 28px 0; border-bottom: 1px solid #dce3e9; }
    .input-row > div { min-width: 0; }
    .input-row h2 { font-size: 19px; font-weight: 500; margin: 0 0 14px; }
    .input-code pre {
      margin: 0; padding: 0; background: transparent; border: 0;
      font-size: 15px; line-height: 1.5; white-space: pre;
    }
    .input-control { padding-top: 36px; }
    .input-control .form-group { width: 100%; margin-bottom: 0; }
    .input-control .shiny-input-radiogroup,
    .input-control .shiny-input-checkboxgroup { margin-top: 0; }
    .server-expression {
      display: block; margin: 0 0 12px; font-size: 15px; color: #245574;
    }
    .input-value pre {
      margin: 0; padding: 16px; background: #fff; color: #243746;
      border: 1px solid #dce3e9; border-radius: 6px;
      font-size: 15px; line-height: 1.5; white-space: pre-wrap;
      overflow-wrap: anywhere;
    }
    @media (max-width: 900px) {
      .showcase { padding: 24px 16px 48px; }
      .column-headings { display: none; }
      .input-row { grid-template-columns: minmax(0, 1fr); gap: 20px; }
      .input-control { padding-top: 0; }
      .input-code pre { white-space: pre-wrap; overflow-wrap: anywhere; }
    }
  "))),
  tags$main(
    class = "showcase",
    tags$h1("Inputs y valores en R"),
    tags$p(
      class = "showcase-intro",
      "Cada control entrega un valor a ", tags$code("input$id"), ". ",
      tags$code("str()"), " muestra su tipo, su longitud y su contenido."
    ),
    tags$div(
      class = "column-headings", `aria-hidden` = "true",
      tags$span("C\u00f3digo de UI"), tags$span("Control interactivo"),
      tags$span("Valor en el servidor")
    ),
    fila_input("Casilla", checkboxInput("casilla", "Activo", value = TRUE)),
    fila_input("Interruptor", input_switch("interruptor", "Activo", value = FALSE)),
    fila_input("N\u00famero", numericInput("numero", "Cantidad", value = 10, min = 0, max = 100)),
    fila_input("Deslizador", sliderInput("deslizador", "Cantidad", min = 0, max = 100, value = 25)),
    fila_input("Rango num\u00e9rico", sliderInput("rango", "Intervalo", min = 0, max = 100, value = c(20, 80))),
    fila_input("Texto", textInput("texto", "Nombre", value = "Shiny")),
    fila_input("\u00c1rea de texto", textAreaInput("area", "Comentario", value = "Texto de prueba", rows = 3)),
    fila_input("Selector", selectInput("selector", "Color", choices = c("Azul", "Verde"))),
    fila_input("Botones de opci\u00f3n", radioButtons("opcion", "Nivel", choices = c(80, 95, 99), selected = 95)),
    fila_input("Selector m\u00faltiple", selectInput("multiple", "Variables", choices = c("Ventas", "Costos", "Margen"), selected = c("Ventas", "Margen"), multiple = TRUE)),
    fila_input("Grupo de casillas", checkboxGroupInput("grupo", "Variables", choices = c("Ventas", "Costos", "Margen"), selected = c("Ventas", "Costos"))),
    fila_input("Bot\u00f3n de acci\u00f3n", actionButton("boton", "Actualizar")),
    fila_input("Enlace de acci\u00f3n", actionLink("enlace", "Actualizar")),
    fila_input("Fecha", dateInput("fecha", "Fecha", value = "2026-01-01", language = "es")),
    fila_input("Rango de fechas", dateRangeInput("fechas", "Fechas", start = "2026-01-01", end = "2026-01-31", language = "es", separator = " a "))
  )
)

server <- function(input, output, session) {
  ids <- c(
    "casilla", "interruptor", "numero", "deslizador", "rango", "texto", "area",
    "selector", "opcion", "multiple", "grupo", "boton", "enlace", "fecha", "fechas"
  )

  lapply(ids, function(id) {
    output[[paste0("valor_", id)]] <- renderPrint({
      str(input[[id]])
    })
  })
}

shinyApp(ui, server)

library(shiny)
library(bslib)
library(dplyr)
library(DT)

# Ames registra mes y año. El día se asigna de forma reproducible para esta demo.
casas <- modeldata::ames |>
  mutate(registro = row_number()) |>
  filter(Year_Sold <= 2009) |>
  mutate(
    inicio_mes = as.Date(sprintf("%d-%02d-01", Year_Sold, Mo_Sold)),
    siguiente_mes = as.Date(sprintf("%d-%02d-01",
      Year_Sold + (Mo_Sold == 12L), Mo_Sold %% 12L + 1L)),
    dias_mes = as.integer(siguiente_mes - inicio_mes),
    fecha = inicio_mes + (registro * 17L) %% dias_mes
  ) |>
  transmute(registro, fecha, barrio = gsub("_", " ", Neighborhood),
    periodo = format(inicio_mes, "%Y-%m"), precio = Sale_Price)
numero <- function(x, decimales = 0) {
  formatC(x, format = "f", digits = decimales, big.mark = ".", decimal.mark = ",")
}

ui <- page_sidebar(
  title = "Ames · Seguimiento diario de ventas",
  theme = bs_theme(version = 5, primary = "#174a70", base_font = "system-ui"),
  tags$style("body { font-size: 14px; }"),
  sidebar = sidebar(
    width = 240, resizable = FALSE,
    dateInput("fecha", "Calendario · fecha de corte",
      value = "2009-06-15", min = "2006-01-01", max = "2009-12-31",
      format = "dd/mm/yyyy", language = "es", weekstart = 1),
    numericInput("meta", "Meta mensual · ventas", value = 120, min = 1, step = 10),
    p("El calendario reproduce el seguimiento al cierre de cada día."),
    p("Días simulados dentro del mes real de cada venta. La meta se define para el ejercicio."),
    a("Datos: modeldata::ames", href = "https://modeldata.tidymodels.org/reference/ames.html",
      target = "_blank", rel = "noopener")
  ),
  layout_columns(
    card(
      card_header(textOutput("titulo_diario")),
      plotOutput("ventas_diarias", height = "100%"),
      card_footer(textOutput("estado"))
    ),
    card(
      card_header(textOutput("titulo_registros"),
        tags$span(" · días simulados", class = "text-muted")),
      DTOutput("registros")
    ),
    col_widths = c(12, 12),
    row_heights = c("minmax(0, 1.2fr)", "minmax(0, 1fr)")
  )
)

server <- function(input, output, session) {
  corte <- reactive({
    fecha <- as.Date(req(input$fecha))
    req(!is.na(fecha), fecha >= as.Date("2006-01-01"), fecha <= as.Date("2009-12-31"))
    fecha
  })
  meta <- reactive({
    valor <- req(input$meta)
    validate(need(is.finite(valor) && valor > 0, "La meta debe ser mayor que cero."))
    valor
  })
  ventas_mes <- reactive({
    filter(casas, periodo == format(corte(), "%Y-%m"), fecha <= corte())
  })
  registros <- reactive(filter(ventas_mes(), fecha == corte()))
  serie_diaria <- reactive({
    inicio <- as.Date(format(corte(), "%Y-%m-01"))
    fin <- seq(inicio, by = "month", length.out = 2)[2] - 1
    data.frame(fecha = seq(inicio, fin, by = "day")) |>
      left_join(count(ventas_mes(), fecha, name = "ventas"), by = "fecha") |>
      mutate(ventas = if_else(fecha <= corte(), coalesce(ventas, 0L), NA_integer_))
  })
  output$titulo_diario <- renderText(paste("Ventas por día ·", format(corte(), "%m/%Y")))
  output$titulo_registros <- renderText(paste("Ventas del", format(corte(), "%d/%m/%Y")))
  output$estado <- renderText({
    paste0(nrow(registros()), " ventas en el día · ", nrow(ventas_mes()),
      " acumuladas de una meta mensual de ", numero(meta()), " (",
      numero(100 * nrow(ventas_mes()) / meta(), 1), " %).")
  })
  output$ventas_diarias <- renderPlot({
    x <- serie_diaria()
    ritmo <- meta() / nrow(x)
    par(mar = c(2.8, 3.6, .8, .6), mgp = c(1.8, .5, 0), cex = .95)
    barras <- barplot(x$ventas,
      col = ifelse(x$fecha == corte(), "#326d91", "#b8c4cb"), border = NA,
      ylim = c(0, max(x$ventas, ritmo, na.rm = TRUE) * 1.2),
      xlab = "Día del mes · ventas hasta el corte", ylab = "Ventas registradas")
    dias <- sort(unique(c(1L, seq(5L, nrow(x), by = 5L), as.integer(format(corte(), "%d")))))
    axis(1, at = barras[dias], labels = dias)
    abline(h = ritmo, col = "#71858e", lty = 2)
    legend("topright", "Meta mensual / días del mes", lty = 2, col = "#71858e",
      bty = "n", cex = .85)
  }, res = 96)
  output$registros <- renderDT({
    registros() |>
      transmute(Registro = registro, Fecha = format(fecha, "%d/%m/%Y"),
        Barrio = barrio, `Precio (USD)` = precio) |>
      datatable(rownames = FALSE, selection = "none", class = "compact", options = list(
        pageLength = 3, lengthChange = FALSE, searching = FALSE,
        ordering = FALSE, dom = "tp", language = list(
          emptyTable = "Sin ventas en el día seleccionado", info = "_START_ a _END_ de _TOTAL_",
          infoEmpty = "Sin ventas", paginate = list(previous = "Anterior", `next` = "Siguiente")
        )
      )) |>
      formatRound("Precio (USD)", digits = 0, mark = ".")
  }, server = FALSE)
}

shinyApp(ui, server)

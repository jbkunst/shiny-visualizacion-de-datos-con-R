library(shiny)
library(bslib)
library(dplyr)
library(DT)

casas <- modeldata::ames |>
  mutate(registro = row_number()) |>
  filter(Year_Sold <= 2009) |>
  transmute(registro, barrio = gsub("_", " ", Neighborhood), anio = Year_Sold,
    condicion = as.character(Sale_Condition),
    superficie = Gr_Liv_Area * 0.09290304, terreno = Lot_Area * 0.09290304,
    garaje = Garage_Area * 0.09290304, construccion = Year_Built,
    precio = Sale_Price, precio_miles = precio / 1000)
variables <- c("Superficie habitable · m²" = "superficie", "Terreno · m²" = "terreno",
  "Garaje · m²" = "garaje", "Año de construcción" = "construccion")
numero <- function(x, decimales = 2) {
  ifelse(is.finite(x), formatC(x, format = "f", digits = decimales,
    big.mark = ".", decimal.mark = ","), "—")
}
correlacion <- function(x, y, metodo) {
  ok <- is.finite(x) & is.finite(y)
  if (sum(ok) < 3 || sd(x[ok]) == 0 || sd(y[ok]) == 0) return(NA_real_)
  cor(x[ok], y[ok], method = metodo)
}

ui <- page_sidebar(
  title = "Ames · Variables asociadas al precio",
  theme = bs_theme(version = 5, primary = "#174a70", base_font = "system-ui"),
  tags$link(rel = "stylesheet", href = "analitico.css"),
  sidebar = sidebar(
    width = 300, gap = "16px", padding = 16,
    tags$div(accordion(
      accordion_panel("Selección de ventas",
        sliderInput("anios", "Años registrados", 2006, 2009,
          value = c(2006, 2009), step = 1, sep = ""),
        selectInput("barrio", "Barrio", c("Todos", sort(unique(casas$barrio)))),
        sliderInput("precios", "Precio de venta · miles de USD",
          0, 800, value = c(0, 800), step = 25),
        checkboxInput("normales", "Solo ventas de condición normal", FALSE),
        value = "ventas"
      ),
      accordion_panel("Análisis",
        selectInput("variable", "Variable explicativa", variables),
        selectInput("metodo", "Correlación", c("Pearson" = "pearson", "Spearman" = "spearman")),
        value = "analisis"
      ),
      open = "ventas", multiple = FALSE
    ), class = "analitico-controles"),
    textOutput("alcance"),
    a("Datos: modeldata::ames", href = "https://modeldata.tidymodels.org/reference/ames.html",
      target = "_blank", rel = "noopener")
  ),
  layout_columns(
    card(
      card_header(
        layout_columns(
          tags$div(textOutput("titulo_relacion"),
            tags$div(textOutput("estadisticas"), class = "text-muted")),
          selectInput("modelo", "Ajuste al precio",
            c("Lineal" = "lineal", "Cuadrático" = "cuadratico", "Sin ajuste" = "ninguno"),
            width = "100%"),
          col_widths = c(7, 5), fill = FALSE, fillable = FALSE,
          class = "analitico-encabezado"
        )
      ),
      plotOutput("relacion", height = "100%",
        brush = brushOpts("seleccion", resetOnNew = FALSE),
        dblclick = "restablecer"),
      card_footer(textOutput("interpretacion"),
        tags$div("Selección rectangular · doble clic para restablecer. Asociación sin causalidad.",
          class = "text-muted")),
      min_height = 0
    ),
    navset_card_underline(
      nav_panel("Matriz",
        plotOutput("matriz", height = "100%"),
        card_footer(textOutput("alcance_matriz"))),
      nav_panel("Grupos",
        sliderInput("grupos", "Grupos por cuantiles", 2, 5, value = 3, step = 1,
          width = "100%"),
        textOutput("titulo_grupos"), tableOutput("grupos"),
        p("Cortes por cuantiles de la variable elegida. Los empates pueden reducir el número de grupos.",
          class = "text-muted")),
      nav_panel("Detalle",
        textOutput("titulo_detalle"), DTOutput("detalle"))
    ),
    col_widths = c(7, 5), row_heights = "minmax(0, 1fr)"
  )
)

server <- function(input, output, session) {
  rectangulo <- reactiveVal(NULL)
  observeEvent(input$seleccion, {
    rectangulo(input$seleccion)
  }, ignoreNULL = FALSE)
  observeEvent(list(input$anios, input$barrio, input$precios, input$normales, input$variable), {
    rectangulo(NULL)
    session$resetBrush("seleccion")
  }, ignoreInit = TRUE)
  observeEvent(input$restablecer, {
    rectangulo(NULL)
    session$resetBrush("seleccion")
  })
  seleccion_global <- reactive({
    req(input$anios, input$barrio, input$precios)
    x <- filter(casas, anio >= input$anios[1], anio <= input$anios[2],
      precio_miles >= input$precios[1], precio_miles <= input$precios[2])
    if (input$barrio != "Todos") x <- filter(x, barrio == input$barrio)
    if (isTRUE(input$normales)) x <- filter(x, condicion == "Normal")
    x
  })
  datos_analisis <- reactive({
    req(input$variable %in% unname(variables))
    seleccion_global() |>
      mutate(explicativa = .data[[input$variable]]) |>
      filter(is.finite(explicativa), is.finite(precio_miles))
  })
  ventas_analizadas <- reactive({
    x <- datos_analisis()
    if (is.null(rectangulo())) return(x)
    brushedPoints(x, rectangulo(), xvar = "explicativa", yvar = "precio_miles")
  })
  diagnostico <- reactive({
    x <- ventas_analizadas()
    metodo <- req(input$metodo)
    tipo <- req(input$modelo)
    r <- correlacion(x$explicativa, x$precio_miles, metodo)
    modelo <- NULL
    if (is.finite(r) && tipo == "lineal") {
      modelo <- lm(precio_miles ~ explicativa, data = x)
    }
    if (is.finite(r) && tipo == "cuadratico" && nrow(x) >= 4 &&
        length(unique(x$explicativa)) >= 3) {
      modelo <- lm(precio_miles ~ explicativa + I(explicativa^2), data = x)
    }
    list(modelo = modelo, r = r,
      r2 = if (is.null(modelo)) NA_real_ else summary(modelo)$r.squared)
  })
  matriz_correlaciones <- reactive({
    x <- ventas_analizadas() |> select(all_of(unname(variables)), precio_miles)
    metodo <- req(input$metodo)
    n <- ncol(x)
    matriz <- matrix(NA_real_, n, n)
    for (i in seq_len(n)) {
      for (j in seq_len(n)) matriz[i, j] <- correlacion(x[[i]], x[[j]], metodo)
    }
    dimnames(matriz) <- list(c("Habitable", "Terreno", "Garaje", "Construcción", "Precio"),
      c("Habitable", "Terreno", "Garaje", "Construcción", "Precio"))
    matriz
  })
  resumen_grupos <- reactive({
    x <- ventas_analizadas()
    req(input$grupos)
    if (!nrow(x)) return(data.frame())
    cortes <- unique(quantile(x$explicativa, probs = seq(0, 1, length.out = input$grupos + 1L)))
    x$grupo <- if (length(cortes) == 1) rep("Único", nrow(x)) else
      cut(x$explicativa, breaks = cortes, include.lowest = TRUE,
        labels = paste0("G", seq_len(length(cortes) - 1L)))
    x |>
      group_by(grupo) |>
      summarise(desde = min(explicativa), hasta = max(explicativa), ventas = n(),
        mediana = median(precio), .groups = "drop")
  })
  detalle <- reactive(ventas_analizadas())
  output$alcance <- renderText({
    paste(nrow(ventas_analizadas()), "de", nrow(datos_analisis()), "ventas en el análisis.")
  })
  output$alcance_matriz <- renderText({
    paste(nrow(ventas_analizadas()), "ventas · correlaciones entre −1 y 1")
  })
  output$titulo_relacion <- renderText({
    paste("Precio y", tolower(names(variables)[match(input$variable, variables)]))
  })
  output$estadisticas <- renderText({
    d <- diagnostico()
    metodo <- if (input$metodo == "pearson") "Pearson r" else "Spearman ρ"
    paste0(metodo, ": ", numero(d$r), " · R² del ajuste: ", numero(100 * d$r2, 1), " %")
  })
  output$interpretacion <- renderText({
    d <- diagnostico()
    if (input$modelo == "ninguno") return("Sin ajuste. La correlación usa las ventas seleccionadas.")
    if (is.null(d$modelo)) return("La selección no tiene suficientes ventas o variación para este ajuste.")
    if (input$modelo == "cuadratico") return("Ajuste cuadrático en la muestra. Su R² no evalúa predicciones en datos nuevos.")
    pendiente <- unname(coef(d$modelo)["explicativa"]) * 1000
    unidad <- if (input$variable == "construccion") "año de construcción" else "m²"
    paste0("Pendiente lineal: ", if (pendiente > 0) "+" else "",
      numero(pendiente, 0), " USD por ", unidad, ". Descripción de esta muestra.")
  })
  output$titulo_grupos <- renderText(names(variables)[match(input$variable, variables)])
  output$grupos <- renderTable({
    x <- resumen_grupos()
    validate(need(nrow(x) > 0, "Sin ventas para la selección."))
    transmute(x, Grupo = grupo,
      Rango = paste(numero(desde, 0), numero(hasta, 0), sep = "–"),
      Ventas = ventas, `Mediana USD` = numero(mediana, 0))
  }, rownames = FALSE, spacing = "s")
  output$titulo_detalle <- renderText(paste("Detalle ·", nrow(detalle()), "ventas"))
  output$relacion <- renderPlot({
    x <- datos_analisis()
    validate(need(nrow(x) > 0, "Sin ventas para la selección."))
    par(mar = c(3.5, 4, 2, 1), mgp = c(2.4, .7, 0), cex = .95)
    elegidas <- ventas_analizadas()
    colores <- if (is.null(rectangulo())) adjustcolor("#326d91", .4) else
      ifelse(x$registro %in% elegidas$registro, "#326d91", "#dbe2e6")
    plot(x$explicativa, x$precio_miles, pch = 16, col = colores,
      xlab = names(variables)[match(input$variable, variables)], ylab = "Precio · miles de USD")
    modelo <- diagnostico()$modelo
    if (!is.null(modelo)) {
      nuevos <- data.frame(explicativa = seq(min(elegidas$explicativa), max(elegidas$explicativa), length.out = 200))
      lines(nuevos$explicativa, predict(modelo, newdata = nuevos), col = "#174a70", lwd = 2, lty = 2)
    }
  }, res = 96)
  output$matriz <- renderPlot({
    x <- matriz_correlaciones()
    n <- ncol(x)
    par(mar = c(6, 6, 2, 1), cex = .85)
    image(seq_len(n), seq_len(n), t(x[n:1, ]),
      col = colorRampPalette(c("#a67b4c", "#f7f8f8", "#326d91"))(101),
      zlim = c(-1, 1), axes = FALSE, xlab = "", ylab = "")
    axis(1, at = seq_len(n), labels = colnames(x), las = 2, tick = FALSE)
    axis(2, at = seq_len(n), labels = rev(rownames(x)), las = 2, tick = FALSE)
    for (i in seq_len(n)) {
      for (j in seq_len(n)) text(j, n + 1L - i, numero(x[i, j]),
        col = if (is.finite(x[i, j]) && abs(x[i, j]) > .65) "white" else "#283b45")
    }
  }, res = 96)
  output$detalle <- renderDT({
    detalle() |>
      select(Registro = registro, Barrio = barrio,
        `Variable elegida` = explicativa, `Precio (USD)` = precio) |>
      datatable(rownames = FALSE, selection = "none", options = list(
        pageLength = 4, lengthChange = FALSE, searching = FALSE, dom = "tip",
        language = list(emptyTable = "Sin ventas seleccionadas", info = "_START_ a _END_ de _TOTAL_",
          infoEmpty = "Sin ventas", paginate = list(previous = "Anterior", `next` = "Siguiente"))
      )) |>
      formatRound("Precio (USD)", digits = 0, mark = ".") |>
      formatRound("Variable elegida", digits = 1, mark = ".", dec.mark = ",")
  }, server = FALSE)
}

shinyApp(ui, server)

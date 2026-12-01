codigo_ui_layout <- function(path, resaltar = NULL, foco = NULL) {
  fuente <- readLines(path, encoding = "UTF-8")
  expresiones <- parse(text = fuente, keep.source = TRUE)
  indice <- which(vapply(expresiones, function(x) {
    is.call(x) && identical(x[[1]], as.name("<-")) &&
      identical(x[[2]], as.name("ui"))
  }, logical(1)))
  stopifnot(length(indice) == 1L)
  rango <- attr(expresiones, "srcref")[[indice]]
  inicio <- as.integer(rango[1])
  fin <- as.integer(rango[3])
  if (!is.null(foco)) {
    primera <- which(fuente == foco) - inicio + 1L
    stopifnot(length(primera) == 1L)
    resaltar <- paste(primera, fin - inicio, sep = "-")
  }
  if (is.null(resaltar)) resaltar <- paste0("1-", fin - inicio + 1L)
  cat(sprintf('```{.r code-line-numbers="%s"}', resaltar),
      fuente[inicio:fin], "```", sep = "\n")
}

galeria_layouts <- function() {
  imagenes <- c("sidebar-left", "sidebar-right", "navbar-top", "tabset-tab-card",
                "two-cards", "accordion", "grid-layout", "column-nesting")
  nombres <- c("Sidebar izquierdo", "Sidebar derecho", "Barra de navegación", "Tarjeta con pestañas",
               "Tarjetas", "Acordeón", "Grilla de columnas", "Columnas anidadas")
  destinos <- c("sidebars/#sidebar-on-the-left", "sidebars/#sidebar-on-the-right",
                "navbars/#navbar-at-top", "tabs/#card-with-a-tabbed-tabset",
                "panels-cards/#content-divided-by-cards", "tabs/#collapsing-accordion-panels",
                "arrange/#grid-layouts", "arrange/#column-nesting")
  cat("```{=html}", '<div class="galeria-componentes galeria-layouts">', sep = "\n")
  for (i in seq_along(imagenes)) {
    cat(sprintf(paste0('<a class="componente-miniatura" href="https://shiny.posit.co/r/layouts/%s" ',
                       'target="_blank" rel="noopener"><img src="assets/layouts/%s.png" ',
                       'alt="%s"><span>%s</span></a>'),
                destinos[i], imagenes[i], nombres[i], nombres[i]), "\n")
  }
  cat("</div>", "```", sep = "\n")
}

# Los pasos muestran fragmentos de la app ejecutable.
bloque_pasajeros <- function(desde, hasta, app = "04", resaltar = NULL) {
  fuente <- readLines(paste0("apps/", app, "-airpassengers-layouts/app.R"), encoding = "UTF-8")
  inicio <- which(trimws(fuente) == trimws(desde))
  fin <- which(trimws(fuente) == trimws(hasta))
  stopifnot(length(inicio) == 1L, length(fin) == 1L, fin > inicio)
  lineas <- fuente[(inicio + 1L):(fin - 1L)]
  while (length(lineas) && !nzchar(tail(lineas, 1))) lineas <- head(lineas, -1L)
  if (hasta == "shinyApp(ui, server)") lineas <- head(lineas, -1L)
  fence <- if (is.null(resaltar)) "```r" else sprintf('```{.r code-line-numbers="%s"}', resaltar)
  cat(fence, lineas, "```", sep = "\n")
}

# Presentation sizing is separate from the UI steps shown in class.
estilo_pasajeros <- paste(
  ".bslib-value-box .value-box-value { font-size: 1.8rem; }",
  "#pronosticos table { font-size: 13px; line-height: 1.3; }",
  "#pronosticos td, #pronosticos th { padding: 4px 6px; }"
)

ui_pasajeros <- function() {
  codigo <- parse("apps/04-airpassengers-layouts/app.R", keep.source = FALSE)
  asignacion <- Filter(function(x) is.call(x) && identical(x[[1]], as.name("<-")) && identical(x[[2]], as.name("ui")), as.list(codigo))
  asignacion[[1]][[3]]
}

llamadas_ui <- function(x, nombre) {
  if (!is.call(x)) return(list())
  if (identical(x[[1]], as.name(nombre))) return(list(x))
  unlist(lapply(as.list(x)[-1], llamadas_ui, nombre = nombre), recursive = FALSE)
}

resumir_componente <- function(x) {
  if (!is.call(x)) return(x)
  if (identical(x[[1]], as.name("value_box"))) {
    return(as.call(list(as.name("value_box"), quote(...), x[[3]])))
  }
  if (identical(x[[1]], as.name("card"))) {
    return(as.call(list(as.name("card"), tail(as.list(x), 1)[[1]])))
  }
  as.call(c(list(x[[1]]), lapply(as.list(x)[-1], resumir_componente)))
}

formato_layout <- function(x, nivel = 0L) {
  espacio <- paste(rep(" ", nivel), collapse = "")
  contenedor <- is.call(x) && any(vapply(c("page_sidebar", "layout_columns"), function(n) identical(x[[1]], as.name(n)), logical(1)))
  if (!contenedor) return(paste0(espacio, deparse1(x)))
  argumentos <- as.list(x)[-1]
  nombres <- names(argumentos)
  salida <- paste0(espacio, as.character(x[[1]]), "(")
  for (i in seq_along(argumentos)) {
    lineas <- formato_layout(argumentos[[i]], nivel + 2L)
    if (!is.null(nombres) && nzchar(nombres[i])) lineas[1] <- paste0(espacio, "  ", nombres[i], " = ", trimws(lineas[1]))
    if (i < length(argumentos)) lineas[length(lineas)] <- paste0(tail(lineas, 1), ",")
    salida <- c(salida, lineas)
  }
  c(salida, paste0(espacio, ")"))
}

layout_pasajeros <- function(paso) {
  ui <- ui_pasajeros()
  tarjetas <- llamadas_ui(ui, "card")
  indicadores <- llamadas_ui(ui, "value_box")
  grilla <- tail(as.list(ui), 1L)[[1L]]
  filas <- Filter(function(x) is.call(x) && identical(x[[1]], as.name("layout_columns")), as.list(grilla)[-1L])
  if (paso == "anidado") {
    contenido <- list(grilla)
  } else if (paso == "superior") {
    contenido <- c(list(filas[[1L]]), tarjetas[2:3])
  } else {
    contenido <- switch(paso,
      inicial = tarjetas[1:2],
      indicadores = c(indicadores, tarjetas[1:2]),
      barras = c(indicadores, tarjetas),
      stop("Paso de UI desconocido")
    )
  }
  pagina <- as.call(c(list(as.name("page_sidebar")), list(sidebar = quote(sidebar(...))), lapply(contenido, resumir_componente)))
  codigo <- formato_layout(pagina)
  codigo[1] <- paste0("ui <- ", codigo[1])
  inicio_inferior <- tail(which(codigo == "    layout_columns("), 1L) + 1L
  rango <- switch(paso, inicial = "true", indicadores = "4-5", barras = "8",
                  superior = "4-5,8-9,12", anidado = paste0(inicio_inferior, "-", length(codigo)))
  cat(sprintf('```{.r code-line-numbers="%s"}', rango), "# version simplificada", codigo, "```", sep = "\n")
}

esquema_pasajeros <- function(paso) {
  ids <- switch(paso,
    inicial = c("serie", "tabla"),
    indicadores = c("acumulado", "maximo", "serie", "tabla"),
    c("acumulado", "maximo", "serie", "tabla", "barras")
  )
  etiquetas <- c(acumulado = "Acumulado", maximo = "Mes de mayor demanda prevista", serie = "Serie y pronóstico", tabla = "Tabla mensual", barras = "Barras por mes")
  cat("```{=html}", sprintf('<div class="distribucion-pasajeros distribucion-%s">', paso), sep = "\n")
  for (id in ids) cat(sprintf('<div data-id="%s" class="pieza-%s">%s</div>', id, id, etiquetas[[id]]), "\n")
  cat("</div>", "```", sep = "\n")
}

# The review uses the same annotated source-code helper as slides-01.
repaso_pasajeros <- function(app = "04", parte = "ui") {
  ruta <- paste0("apps/", app, "-airpassengers-layouts/app.R")
  fuente <- readLines(ruta, encoding = "UTF-8")
  linea <- function(texto) {
    indice <- which(trimws(fuente) == trimws(texto))
    stopifnot(length(indice) == 1L)
    indice
  }
  cierre <- tail(which(fuente == "}"), 1L)
  if (parte == "ui") {
    inicio <- 1L
    fin <- linea("# Servidor") - 1L
    cortes <- list(c(linea("# Controles") + 1L, linea("# Indicadores") - 1L),
                   c(linea("# Indicadores") + 1L, linea("# Tarjetas") - 1L),
                   c(if (app == "04") which(grepl("^    col_widths =", fuente)) else linea("    navset_card_pill("), fin))
    notas <- c("El sidebar conserva horizonte y nivel.",
               "Los value boxes se crean directamente dentro de la UI.",
               if (app == "04") "La grilla interior apila los indicadores. La exterior distribuye 4/8 columnas arriba y 6/6 debajo."
               else "navset_card_pill agrupa las vistas Serie, Por mes y Tabla. Los indicadores permanecen fuera de los paneles.")
  } else if (parte == "calculos") {
    inicio <- linea("  # Pronóstico") + 1L
    fin <- linea("  # Outputs del gráfico y la tabla") - 1L
    cortes <- list(c(inicio, linea("  # Resumen") - 1L),
                   c(linea("  # Resumen") + 1L, linea("  # Acumulado") - 1L),
                   c(linea("  # Acumulado") + 1L, fin))
    notas <- c("pronostico() obtiene el forecast según horizonte y nivel.",
               "resumen() transforma el forecast en el dataframe mensual.",
               "El acumulado suma los pasajeros previstos; which.max() localiza el mes de mayor demanda prevista.")
  } else {
    inicio <- linea("  # Outputs del gráfico y la tabla") + 1L
    fin <- cierre - 1L
    cortes <- list(c(inicio, linea("  # Gráfico de barras") - 1L),
                   c(linea("  # Gráfico de barras") + 1L, linea("  # Tabla") - 1L),
                   c(linea("  # Tabla") + 1L, fin))
    notas <- c("El gráfico principal representa la historia y el pronóstico.",
               "Las barras leen los pasajeros previstos de resumen().",
               "La tabla muestra el mismo dataframe mediante renderTable().")
  }
  rangos <- vapply(cortes, function(x) paste(x - inicio + 1L, collapse = "-"), character(1))
  code_block(ruta, setNames(notas, rangos), line_range = c(inicio, fin))
}

outputs_pasajeros <- function(paso) {
  fuente <- readLines("apps/04-airpassengers-layouts/app.R", encoding = "UTF-8")
  pos <- function(x) which(trimws(fuente) == x)
  bloque <- function(a, b) {
    x <- fuente[(pos(a) + 1L):(pos(b) - 1L)]
    x <- x[!grepl("^\\s*#", x)]
    while (length(x) && !nzchar(trimws(tail(x, 1)))) x <- head(x, -1L)
    x
  }
  partes <- list(bloque("# Pronóstico", "# Resumen"),
                 bloque("# Resumen", "# Acumulado"),
                 bloque("# Acumulado", "# Máximo"),
                 bloque("# Máximo", "# Outputs del gráfico y la tabla"),
                 bloque("# Gráfico de barras", "# Tabla"))
  cierre <- tail(which(fuente == "}"), 1L)
  tabla <- fuente[(pos("# Tabla") + 1L):(cierre - 1L)]
  while (length(tabla) && !nzchar(trimws(tail(tabla, 1)))) tabla <- head(tabla, -1L)
  partes <- c(partes, list(bloque("# Outputs del gráfico y la tabla", "# Gráfico de barras"), tabla))
  cantidad <- if (paso %in% c("servidor", "existentes")) length(partes) else match(paso, c("pronostico", "resumen", "acumulado", "maximo", "barras", "grafico", "tabla"))
  piezas <- partes[seq_len(cantidad)]
  codigo <- head(unlist(lapply(piezas, function(x) c(x, ""))), -1L)
  if (paso == "pronostico") {
    return(cat("```{.r .numberLines}", codigo, "```", sep = "\n"))
  }
  if (paso == "servidor") {
    codigo <- c("server <- function(input, output, session) {", codigo, "}")
    rango <- paste(1L, length(codigo), sep = ",")
  } else {
    # En este paso se agregan juntos el gráfico y la tabla existentes.
    primero <- if (paso == "existentes") cantidad - 1L else cantidad
    inicio <- 1L + sum(lengths(piezas[seq_len(primero - 1L)]) + 1L)
    rango <- paste(inicio, length(codigo), sep = "-")
  }
  cat(sprintf('```{.r code-line-numbers="%s"}', rango), codigo, "```", sep = "\n")
}

interfaz_pasajeros <- function() {
  ui <- ui_pasajeros()
  nuevos <- c(llamadas_ui(ui, "value_box"), llamadas_ui(ui, "card")[3])
  codigo <- c("ui <- page_sidebar(", "  sidebar = sidebar(...),")
  for (i in seq_along(nuevos)) {
    llamada <- nuevos[[i]]
    argumentos <- as.list(llamada)[-1]
    nombres <- names(argumentos)
    codigo <- c(codigo, paste0("  ", as.character(llamada[[1]]), "("))
    for (j in seq_along(argumentos)) {
      lineas <- deparse(argumentos[[j]], width.cutoff = 70)
      if (!is.null(nombres) && nzchar(nombres[j])) lineas[1] <- paste0(nombres[j], " = ", lineas[1])
      if (j < length(argumentos)) lineas[length(lineas)] <- paste0(tail(lineas, 1), ",")
      codigo <- c(codigo, paste0("    ", lineas))
    }
    codigo <- c(codigo, if (i < length(nuevos)) "  )," else "  )")
  }
  cat("```r", codigo, ")", "```", sep = "\n")
}

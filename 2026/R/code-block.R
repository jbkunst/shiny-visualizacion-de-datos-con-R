code_block <- function(path, descriptions = NULL, single_copy = TRUE, line_range = NULL) {
  # Cuidados de mantenimiento (detalle en README.md):
  # - path es relativo a este QMD; los rangos corresponden al código mostrado.
  # - Conservar .workshop-code en ambos modos: aplica fuente de 19 px a los archivos completos.
  #   Todo el código comparte el límite general de altura y los márgenes de assets/theme.scss.
  # - El CSS también define el ancho, fondo y z-index del tooltip para mantenerlo legible.
  # - assets/code-highlights.js resalta un único bloque; single_copy = FALSE recupera las copias de Reveal.
  # - assets/code-tooltips.js mantiene el tooltip encima del marcador y fuera del contenedor con scroll.
  #   Ambos scripts se cargan desde assets/cover.html; z-index por sí solo no corrige el recorte.
  # - Al cambiar fuente, altura o Quarto/codefrag, revisar App 02 (pasos 3 y 4), avance,
  #   retroceso y ventanas de distinto tamaño; comprobar líneas largas y el alto de App 01.
  path <- file.path(dirname(knitr::current_input(dir = TRUE)), path)
  code <- readLines(path, encoding = "UTF-8", warn = FALSE)
  # Un archivo largo puede dividirse: los rangos de anotación se refieren a la parte mostrada.
  if (!is.null(line_range)) {
    stopifnot(length(line_range) == 2L, line_range[1] >= 1L,
              line_range[2] <= length(code), line_range[2] >= line_range[1])
    code <- code[seq.int(line_range[1], line_range[2])]
  }

  # En los repasos se reúnen las expresiones del preámbulo ya presentado.
  inicio <- match("url <- paste0(", code)
  if (!is.na(inicio) && grepl("-airpassengers[^/]*/app[.]R$", path)) {
    lectura <- match("pasajeros <- read.csv(url)", code)
    fin <- lectura + match(")", tail(code, -lectura))
    direccion <- trimws(code[(inicio + 1L):(lectura - 2L)])
    direccion <- gsub('[",]', "", direccion)
    compacto <- c(sprintf('url <- "%s"', paste0(direccion, collapse = "")),
                  code[lectura], deparse1(parse(text = code[(lectura + 1L):fin])[[1]]))
    equivalencia <- c(seq_len(inicio - 1L), rep(inicio, lectura - inicio),
                      inicio + 1L, rep(inicio + 2L, fin - lectura),
                      seq_along(tail(code, -fin)) + inicio + 2L)
    if (length(descriptions)) {
      names(descriptions) <- vapply(strsplit(names(descriptions), "-", fixed = TRUE),
        function(r) paste(equivalencia[as.integer(r)], collapse = "-"), character(1))
    }
    code <- c(head(code, inicio - 1L), compacto, tail(code, -fin))
  }

  if (is.null(descriptions)) {
    return(cat("```{.r .workshop-code}", paste(code, collapse = "\n"), "```", sep = "\n"))
  }

  ranges <- names(descriptions)
  first_lines <- as.integer(sub("-.*", "", ranges))
  code[first_lines] <- paste(code[first_lines], sprintf("# <%d>", seq_along(descriptions)))
  attribute <- if (single_copy) "data-workshop-highlights" else "code-line-numbers"
  steps <- paste(ranges, collapse = "|")
  if (!single_copy) steps <- paste0("|", steps)
  fence <- sprintf('```{.r .workshop-code %s="%s"}', attribute, steps)
  notes <- sprintf("%d. **%d.** %s", seq_along(descriptions), seq_along(descriptions), descriptions)
  cat(fence, paste(code, collapse = "\n"), "```", "", notes, sep = "\n")
}

shiny_demo <- function(path, data = NULL, language = "r", height = 610, viewer_css = NULL) {
  code <- readLines(path, encoding = "UTF-8")
  if (!is.null(data)) {
    csv <- paste(readLines(data, encoding = "UTF-8"), collapse = "\n")
    puntos <- utf8ToInt(csv)
    texto <- intToUtf8(puntos, multiple = TRUE)
    fuera_ascii <- puntos > 127L
    # El filtro recibe código ASCII. R restituye los caracteres al leer el literal.
    texto[fuera_ascii] <- sprintf("\\U%08X", puntos[fuera_ascii])
    texto[puntos == 10L] <- "\\n"
    texto[puntos == 34L] <- '\\"'
    texto[puntos == 92L] <- "\\\\"
    csv_line <- 'paises <- read.csv("paises.csv", fileEncoding = "UTF-8")'
    code[code == csv_line] <- paste0('paises <- read.csv(text = "',
                                     paste0(texto, collapse = ""), '", encoding = "UTF-8")')
  }
  if (!is.null(viewer_css)) {
    arranque <- match("shinyApp(ui, server)", code)
    stopifnot(language == "r", !is.na(arranque))
    estilo <- sprintf("ui <- htmltools::tagList(htmltools::tags$style(%s), ui)",
                      encodeString(viewer_css, quote = '"'))
    code <- append(code, estilo, after = arranque - 1L)
  }
  # The browser can ship a different package version than the local R library.
  # Keep deployment dependency hints separate from the app taught in the review.
  manifest <- file.path(dirname(path), "_shinylive-dependencies.R")
  if (file.exists(manifest)) {
    code <- c("## file: app.R", code, "", "## file: _shinylive-dependencies.R",
              readLines(manifest, encoding = "UTF-8"))
  }
  cat(c(paste0("```{shinylive-", language, "}"), "#| standalone: true",
        "#| components: [viewer]", paste("#| viewerHeight:", height),
        code, "```"), sep = "\n")
}

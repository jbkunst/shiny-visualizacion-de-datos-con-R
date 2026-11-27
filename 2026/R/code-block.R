code_block <- function(path, descriptions = NULL, single_copy = TRUE) {
  # Cuidados de mantenimiento (detalle en README.md):
  # - path es relativo a este QMD; los rangos corresponden al archivo original completo.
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
  cat(c(paste0("```{shinylive-", language, "}"), "#| standalone: true",
        "#| components: [viewer]", paste("#| viewerHeight:", height),
        code, "```"), sep = "\n")
}

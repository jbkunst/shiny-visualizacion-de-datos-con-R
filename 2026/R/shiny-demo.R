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

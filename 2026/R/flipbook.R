flipbook <- function(archivo) {
  if (!requireNamespace("flipbookr", quietly = TRUE) ||
      !"platform" %in% names(formals(flipbookr::chunk_reveal))) {
    stop("Instala el fork de flipbookr para Quarto indicado en 2026/README.md.",
         call. = FALSE)
  }

  fuente <- readLines(archivo, encoding = "UTF-8")
  lineas_con_codigo <- which(nzchar(trimws(fuente)))
  pasos <- lapply(lineas_con_codigo, function(i) fuente[seq_len(i)])

  # El fork evalúa el código de cada estado y entrega sus dos columnas en Markdown.
  invisible(capture.output(salida <- flipbookr::chunk_reveal(
    chunk_name = tools::file_path_sans_ext(basename(archivo)), platform = "quarto",
    code_seq = pasos, func_seq = rep("", length(pasos)),
    title = "Estado del pronóstico", lcolw = "50", rcolw = "50",
    chunk_options = paste(
      "message = FALSE, warning = FALSE, fig.keep = 'last',",
      "fig.width = 7, fig.height = 3.8, comment = NA"
    )
  )))
  estados <- strsplit(paste0("\n", salida), "\n## Estado del pronóstico\n", fixed = TRUE)[[1]][-1]
  stopifnot(length(estados) == length(pasos))

  # Los estados comparten una sola lámina y avanzan con los fragmentos de Reveal.js.
  cat("\n")
  for (i in seq_along(estados)) {
    paneles <- strsplit(trimws(estados[i]), "\n:::: {.column width='50%'}\n", fixed = TRUE)[[1]]
    stopifnot(length(paneles) == 3L)
    codigo <- sub("(^|\n)::::$", "", trimws(paneles[2]))
    consola <- sub("(^|\n)::::[[:space:]]+:::::$", "", trimws(paneles[3]))
    visibilidad <- if (i == 1L) ".vista-inicial" else
      sprintf('.fragment data-fragment-index="%d"', i - 2L)
    cat(
      sprintf(":::::::: {.paso-serie %s}", visibilidad),
      "",
      "::::::: {.ventanas-pronostico}",
      ':::::: {.codewindow .r .codigo-pronostico chrome="none"}',
      basename(archivo),
      "",
      codigo,
      "",
      "::::::",
      "",
      ':::::: {.codewindow .console .consola-pronostico chrome="none"}',
      "Consola",
      "",
      consola,
      "",
      "::::::",
      ":::::::",
      "::::::::",
      "", "",
      sep = "\n"
    )
  }
}

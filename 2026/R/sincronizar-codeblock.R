# Quarto puede reutilizar dependencias sin versión que ya existen en libs/.
# Se distribuyen siempre los mismos archivos que usa la extensión instalada.
origen <- "_extensions/codeblock"
destino <- "libs/quarto-contrib/codeblock"
dir.create(destino, recursive = TRUE, showWarnings = FALSE)
archivos <- list.files(origen, pattern = "^codeblock[.](js|css)$", full.names = TRUE)
stopifnot(length(archivos) == 2L, all(file.copy(archivos, destino, overwrite = TRUE)))
fuentes <- file.path(origen, "fonts")
stopifnot(file.copy(fuentes, destino, recursive = TRUE, overwrite = TRUE))

# Cada cambio de contenido obtiene una URL nueva, incluso con caché del navegador.
recursos <- c(file.path(destino, "codeblock.js"), file.path(destino, "codeblock.css"),
              "assets/curso.css", "assets/app-code.js")
versiones <- unname(tools::md5sum(recursos))
for (html in list.files(pattern = "^slides-[0-9]{2}[.]html$")) {
  contenido <- paste(readLines(html, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  for (i in seq_along(recursos)) {
    ruta <- gsub(".", "[.]", recursos[i], fixed = TRUE)
    patron <- paste0('((?:src|href)="', ruta, ')(?:[?]v=[^"]*)?"')
    contenido <- gsub(patron, paste0('\\1?v=', versiones[i], '"'), contenido, perl = TRUE)
  }
  writeLines(enc2utf8(contenido), html, useBytes = TRUE)
}
message("Codeblock: recursos sincronizados y URLs versionadas por contenido.")

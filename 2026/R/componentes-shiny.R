galeria_componentes <- function(grupo) {
  base <- "assets/componentes"
  catalogo <- read.csv(file.path(base, "catalogo.csv"), encoding = "UTF-8")
  items <- catalogo[catalogo$grupo == grupo, ]
  ruta <- sprintf("%s/%s/%s", base, grupo, items$componente)
  enlaces <- sprintf("https://shiny.posit.co/r/components/%s/%s/", grupo, items$componente)
  tarjetas <- sprintf(
    paste0(
      '<a class="componente-miniatura" href="%s" target="_blank" rel="noopener">',
      '<img src="%s.png" data-animacion="%s.gif" width="450" height="253" alt="">',
      '<span>%s</span></a>'
    ),
    enlaces, ruta, ruta, htmltools::htmlEscape(items$nombre)
  )
  cat(
    "```{=html}",
    sprintf('<div class="galeria-componentes galeria-%s">', grupo),
    tarjetas,
    "</div>",
    "```",
    "",
    sep = "\n"
  )
}

paises <- read.csv("paises.csv", fileEncoding = "UTF-8")

seleccionar <- function(continente) {
  stopifnot(continente %in% paises$continente)
  paises[paises$continente == continente, ]
}

ranking <- function(datos) {
  orden <- order(-datos$esperanza_de_vida, datos$pais)
  head(datos[orden, ], 5)
}

hechos <- function(datos) {
  lider <- ranking(datos)[1, ]
  sprintf("%s, 2007. Se incluyen %d países. %s registra la mayor esperanza de vida del grupo, con %.1f años.",
          lider$continente, nrow(datos), lider$pais, lider$esperanza_de_vida)
}

dibujar_ranking <- function(datos, acento = "#176B68") {
  cinco <- ranking(datos)
  cinco <- cinco[rev(seq_len(nrow(cinco))), ]
  par(mar = c(4, 8, 1, 2))
  barplot(cinco$esperanza_de_vida, names.arg = cinco$pais,
          horiz = TRUE, las = 1, xlim = c(0, 90), border = NA,
          col = c(rep("#C4D7D6", nrow(cinco) - 1), acento),
          xlab = "Esperanza de vida al nacer (años)")
}

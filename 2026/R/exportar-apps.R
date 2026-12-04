# Desde 2026/: Rscript R/exportar-apps.R
# Cada subcarpeta reutiliza el runtime y los paquetes de live/shinylive/.
apps <- c(
  "01-airpassengers" = "App 01 · Pasajeros aéreos",
  "02-airpassengers" = "App 02 · Inputs y outputs",
  "03-airpassengers" = "App 03 · Reactividad",
  "04-airpassengers-layouts" = "App 04 · Distribución de resultados",
  "05-airpassengers-layouts" = "App 05 · Navegación entre resultados",
  "06-airpassengers-widgets" = "App 06 · HTMLWidgets",
  "07-airpassengers-bootswatch" = "App 07 · Bootswatch",
  "08-airpassengers-tema" = "App 08 · Tema jbk",
  "09-airpassengers-chat" = "App 09 · Pronóstico con chat",
  "ames-dashboard" = "Ames · Filtros manuales",
  "ames-querychat" = "Ames · Consultas con querychat",
  "app-thematic" = "Temas en los gráficos R",
  "app-dash-operacional" = "Dashboard operacional con Ames",
  "app-dash-tactico" = "Dashboard táctico con Ames",
  "app-dash-estrategico" = "Dashboard estratégico con Ames",
  "app-dash-analitico" = "Dashboard analítico con Ames",
  "app-inputs-showcase" = "Inputs y valores en R",
  "layout-sidebar" = "page_sidebar()",
  "layout-navbar" = "page_navbar()",
  "layout-navset" = "navset_card_underline()",
  "layout-accordion" = "accordion()"
)

# Las demos de pasajeros usan el identificador numerado en su URL pública.
fuentes <- c(
  "01-airpassengers" = "airpassengers-01-start",
  "02-airpassengers" = "airpassengers-02-components",
  "03-airpassengers" = "airpassengers-03-reactive",
  "04-airpassengers-layouts" = "airpassengers-04-columns",
  "05-airpassengers-layouts" = "airpassengers-05-navigation",
  "06-airpassengers-widgets" = "airpassengers-06-htmlwidgets",
  "07-airpassengers-bootswatch" = "airpassengers-07-bootswatch",
  "08-airpassengers-tema" = "airpassengers-08-custom-theme",
  "09-airpassengers-chat" = "airpassengers-09-chat"
)

seleccion <- commandArgs(trailingOnly = TRUE)
if (length(seleccion)) {
  # Se puede seleccionar una demo por su carpeta o por su nombre en live/.
  for (ruta in names(fuentes)) {
    seleccion[seleccion == fuentes[[ruta]]] <- ruta
  }
  stopifnot(all(seleccion %in% names(apps)))
  apps <- apps[seleccion]
}

exportar_app <- function(app) {
  carpeta <- if (app %in% names(fuentes)) fuentes[[app]] else app
  fuente <- file.path("apps", carpeta)
  # El navegador muestra las vistas sin iniciar un cliente de IA.
  if (app %in% c("09-airpassengers-chat", "ames-querychat")) {
    parche <- normalizePath(file.path("R", "shinylive", paste0(carpeta, ".patch")), mustWork = TRUE)
    temporal <- tempfile("shinylive-")
    dir.create(temporal)
    on.exit(unlink(temporal, recursive = TRUE))
    stopifnot(file.copy(fuente, temporal, recursive = TRUE))
    fuente <- file.path(temporal, carpeta)
    estado <- system2("git", c("-C", shQuote(fuente), "apply", "--", shQuote(parche)))
    if (estado != 0L) stop("Revisa el parche de la demo ", app, ": ", parche)
  }
  message("Exportando ", app)
  shinylive::export(
    appdir = fuente,
    destdir = "live",
    subdir = app,
    template_params = list(title = unname(apps[app]))
  )
}

for (app in names(apps)) exportar_app(app)

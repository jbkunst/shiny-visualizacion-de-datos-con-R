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

seleccion <- commandArgs(trailingOnly = TRUE)
if (length(seleccion)) {
  stopifnot(all(seleccion %in% names(apps)))
  apps <- apps[seleccion]
}

for (app in names(apps)) {
  message("Exportando ", app)
  shinylive::export(
    appdir = file.path("apps", app),
    destdir = "live",
    subdir = app,
    template_params = list(title = unname(apps[app]))
  )
}

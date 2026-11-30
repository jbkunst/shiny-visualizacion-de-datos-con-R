# Desde 2026/: Rscript R/exportar-apps.R
# Cada subcarpeta reutiliza el runtime y los paquetes de live/shinylive/.
apps <- c(
  "01-airpassengers" = "App 01 · Pasajeros aéreos",
  "02-airpassengers" = "App 02 · Inputs y outputs",
  "03-airpassengers" = "App 03 · Reactividad",
  "04-airpassengers-layouts" = "App 04 · Distribución de resultados",
  "05-airpassengers-layouts" = "App 05 · Navegación entre resultados",
  "06-airpassengers-widgets" = "App 06 · HTMLWidgets",
  "app-inputs-showcase" = "Inputs y valores en R",
  "layout-sidebar" = "page_sidebar()",
  "layout-navbar" = "page_navbar()",
  "layout-navset" = "navset_card_underline()",
  "layout-accordion" = "accordion()"
)

for (app in names(apps)) {
  message("Exportando ", app)
  shinylive::export(
    appdir = file.path("apps", app),
    destdir = "live",
    subdir = app,
    template_params = list(title = unname(apps[app]))
  )
}

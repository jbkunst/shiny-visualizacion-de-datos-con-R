# Desde 2026/: Rscript R/generar-vistas-temas.R
if (.Platform$OS.type == "windows") Sys.setlocale("LC_CTYPE", ".UTF-8")
library(shiny)
library(bslib)
library(htmltools)
library(ggplot2)

dir.create("assets/temas", recursive = TRUE, showWarnings = FALSE)
for (nombre in c("santander", "mercadolibre", "falabella", "curso")) {
  source(paste0("R/temas/tema-", nombre, ".R"), local = TRUE)
}
temas <- list(
  santander = tema_santander,
  mercadolibre = tema_mercadolibre,
  falabella = tema_falabella,
  curso = tema_curso
)

vista_tema <- function(tema, nombre) {
  colores <- bs_get_variables(tema, c("primary", "secondary", "body-color"))
  contraste <- bs_get_contrast(tema, "primary")
  nombres <- c(santander = "Santandén", mercadolibre = "Mercado Liebre",
    falabella = "Fabulabella", curso = "Estudio Verde")
  nav_bg <- unname(bs_get_variables(tema, "navbar-bg"))
  nav_fg <- unname(bs_get_contrast(tema, "navbar-bg"))
  icono_neutro <- unname(colores["primary"])
  identidad_css <- paste0(
    ".vista-identidad{font-size:26px!important;font-weight:600!important;line-height:1.1!important;margin:0!important;color:var(--bs-navbar-brand-color)!important}",
    ".navbar{border-bottom:3px solid ", unname(colores["primary"]), "}",
    ".navbar .navbar-nav>li>a,.navbar .navbar-nav>li>a:hover,.navbar .navbar-nav>li>a:focus{color:", nav_fg, "!important;opacity:1}",
    ".btn-primary{--bs-btn-color:", unname(contraste), ";--bs-btn-hover-color:", unname(contraste), ";--bs-btn-active-color:", unname(contraste), ";color:", unname(contraste), "}",
    ".table{--bs-table-color:", unname(colores["body-color"]), ";--bs-table-striped-color:", unname(colores["body-color"]), "}",
    ".irs--shiny .irs-handle{background:", unname(colores["primary"]), ";border:1px solid ", unname(colores["body-color"]), "}",
    "input[type=checkbox]{accent-color:", unname(colores["primary"]), ";width:1rem;height:1rem}"
  )
  tagList(page_navbar(
    title = h1(nombres[[nombre]], class = "vista-identidad"),
    theme = tema,
    navbar_options = navbar_options(class = "navbar-expand", bg = nav_bg,
      theme = if (nav_fg == "#FFFFFF") "dark" else "light", collapsible = FALSE),
    nav_panel("Resumen",
      layout_columns(
        card(
          card_header("Selección · ", tags$span(class = "badge text-bg-success", "Datos disponibles")),
          sliderInput("horizonte", "Meses de pronóstico", 6, 48, 12, step = 6),
          actionButton("aplicar", "Aplicar", class = "btn-primary btn-sm"),
          checkboxInput("intervalo", "Incluir intervalo", value = TRUE),
          class = "vista-controles"
        ),
        layout_columns(
          value_box("Pasajeros previstos", "1.284.500",
            theme = value_box_theme(bg = unname(colores["primary"]), fg = unname(contraste)),
            showcase = tags$span(style = paste0("color:", unname(contraste)),
              bsicons::bs_icon("people", size = "1.6rem")),
            min_height = 0),
          value_box("Mes del máximo", "Jul 2027",
            theme = value_box_theme(bg = "#FFFFFF", fg = unname(colores["body-color"])),
            showcase = tags$span(style = paste0("color:", icono_neutro),
              bsicons::bs_icon("calendar-event", size = "1.6rem")),
            min_height = 0),
          col_widths = c(12, 12), row_heights = "minmax(0, 1fr)", gap = "12px"
        ),
      card(
        card_header("Pronóstico por mes"),
        tags$table(class = "table table-sm table-striped table-hover",
          tags$thead(tags$tr(tags$th("Mes"), tags$th("Pasajeros"), tags$th("Inferior"), tags$th("Superior"))),
          tags$tbody(lapply(seq_len(3), function(i) tags$tr(
            tags$td(paste0("2027-0", i)), tags$td(format(100000 + 2500*i, big.mark = ".")),
            tags$td(format(90000 + 2200*i, big.mark = ".")), tags$td(format(110000 + 2800*i, big.mark = "."))
          )))
        )
      ),
      card(
        card_header("Pasajeros por mes · ggplot2"),
        card_body(tags$img(src = paste0(nombre, "-plot.png"),
          alt = "Serie de pasajeros con el estilo del tema",
          style = "display:block;width:100%;height:100%;object-fit:contain;min-height:0")),
        full_screen = TRUE
      ),
      col_widths = c(6, 6, 6, 6),
      row_heights = c("240px", "minmax(0, 1fr)")
      )
    ),
    nav_panel("Detalle", p("La misma composición permite comparar colores, tipografía y bordes."))),
    tags$head(tags$style(HTML(paste0("body{font-size:14px}.navbar .navbar-nav{width:auto;flex-wrap:nowrap;gap:16px;margin:0;padding:0;align-items:center}.navbar .navbar-nav>li{width:auto;flex:0 0 auto}.navbar .navbar-nav a{white-space:nowrap}.shiny-input-container {width:100%;margin-bottom:0} .card-body {gap:12px} .table {margin-bottom:0} .bslib-page-navbar>.container-fluid {min-height:0} .irs {margin-bottom:8px} .irs--shiny .irs-bar {background:var(--bs-primary);border-color:var(--bs-primary)} .irs--shiny :is(.irs-single,.irs-from,.irs-to){background:var(--bs-primary);color:", unname(contraste), "}")))),
    tags$head(tags$style(HTML(paste0(identidad_css, ".vista-controles .card-body{gap:4px}")))),
    tags$script(HTML("$(function(){ $('#horizonte').ionRangeSlider({skin:'shiny',min:6,max:48,from:12,step:6,grid:true}); });"))
  )
}

for (nombre in names(temas)) {
  colores <- bs_get_variables(temas[[nombre]], c("body-bg", "body-color", "primary"))
  thematic::thematic_on(bg = unname(colores["body-bg"]),
    fg = unname(colores["body-color"]), accent = unname(colores["primary"]))
  png(file.path("assets/temas", paste0(nombre, "-plot.png")), width = 900, height = 450, res = 110)
  print(ggplot(data.frame(mes = 1:6, pasajeros = c(104, 112, 109, 123, 133, 129)), aes(mes, pasajeros)) +
    geom_line(color = unname(colores["primary"]), linewidth = 1.2) +
    geom_point(color = unname(colores["primary"]), size = 2) +
    labs(x = "Mes", y = "Pasajeros · miles"))
  dev.off()
  thematic::thematic_off()
  vista <- renderTags(vista_tema(temas[[nombre]], nombre))
  dependencias <- lapply(vista$dependencies, function(dep) {
    if (dep$name == "bootstrap") dep$name <- paste0("bootstrap-", nombre)
    dep
  })
  pagina <- attachDependencies(
    tagList(tags$head(HTML(vista$head)), HTML(vista$html)),
    dependencias
  )
  save_html(pagina, file.path("assets/temas", paste0(nombre, ".html")), libdir = "lib")
}

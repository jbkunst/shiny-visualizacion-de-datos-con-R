from shiny import App, render, ui

from airpassengers_python import calcular_pronostico, dibujar_pronostico


app_ui = ui.page_sidebar(
    ui.sidebar(
        ui.input_slider("horizonte", "Meses de pronóstico", 6, 48, 12, step=6, ticks=True),
        ui.input_select(
            "color", "Color", {"steelblue": "Azul", "#CD5B45": "Coral", "seagreen": "Verde"},
        ),
    ),
    ui.card(
        ui.card_header("Pasajeros y pronóstico"),
        ui.output_plot("serie"),
    ),
    title="Pasajeros aéreos",
)


def server(input, output, session):
    @render.plot
    def serie():
        ajuste = calcular_pronostico(input.horizonte())
        return dibujar_pronostico(ajuste, input.color())


app = App(app_ui, server)

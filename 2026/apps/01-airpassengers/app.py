from shiny import App, render, ui

app_ui = ui.page_fluid(
    ui.input_slider("n", "Meses", 1, 144, 12),
    ui.output_text("resumen"),
)


def server(input, output, session):
    @render.text
    def resumen():
        return f"{input.n()} meses"


app = App(app_ui, server)

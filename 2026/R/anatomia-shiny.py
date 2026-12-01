from shiny import App, ui


app_ui = ui.page_sidebar(ui.sidebar())

def server(input, output, session):
    pass

app = App(app_ui, server)

# Se inicia desde la terminal.
# shiny run --reload app.py

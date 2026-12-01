from shiny import App, render, ui
import numpy as np
import matplotlib.pyplot as plt

app_ui = ui.page_sidebar(
    ui.sidebar(
        ui.input_slider("a", "Amplitud", 0.1, 2, 1,
                        step=0.1),
        ui.input_slider("f", "Frecuencia", 1, 10, 2,
                        step=1, animate=True),
    ),
    ui.output_plot("onda"),
)

def server(input, output, session):
    @render.plot
    def onda():
        x = np.linspace(0, 2 * np.pi, 500)
        plt.plot(x, input.a() * np.sin(input.f() * x))
        plt.ylim(-2, 2)


app = App(app_ui, server)

# Se inicia desde la terminal.
# shiny run --reload app.py

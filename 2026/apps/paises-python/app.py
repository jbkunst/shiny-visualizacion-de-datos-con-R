from pathlib import Path

import pandas as pd
from shiny import App, reactive, render, ui

paises = pd.read_csv(Path(__file__).with_name("paises.csv"))
continentes = sorted(paises["continente"].unique().tolist())

app_ui = ui.page_sidebar(
    ui.sidebar(ui.input_select("continente", "Continente", continentes, selected="Europa")),
    ui.value_box("Países incluidos", ui.output_text("cantidad")),
    ui.card(ui.card_header("Mayor esperanza de vida · hasta cinco países"),
            ui.output_data_frame("ranking")),
    title="Países · Gapminder 2007",
)


def server(input, output, session):
    @reactive.calc
    def seleccion():
        return paises.loc[paises["continente"] == input.continente()]

    @render.text
    def cantidad():
        return str(len(seleccion()))

    @render.data_frame
    def ranking():
        cinco = seleccion().nlargest(5, "esperanza_de_vida")
        return cinco[["pais", "esperanza_de_vida"]].rename(
            columns={"pais": "País", "esperanza_de_vida": "Esperanza de vida (años)"}
        )


app = App(app_ui, server)

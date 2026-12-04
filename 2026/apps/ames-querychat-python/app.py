import sys
from pathlib import Path

from querychat import QueryChat
from shiny import App, render, ui

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ames_python.vistas import mostrar_vistas, panel, viviendas


qc = QueryChat(
    viviendas,
    "viviendas",
    client="openai/gpt-5.6-luna",
    tools=("filter", "query"),
    greeting="Exploramos ventas de viviendas en Ames. Por ejemplo: muestra viviendas con garaje y chimenea.",
    data_description=(
        "Ventas históricas de modeldata::ames. precio está en USD nominales. superficie, "
        "superficie_terreno y superficie_sotano están en m². superficie_pies2, lot_area y "
        "las columnas originales _sf están en pies cuadrados. garaje cuenta plazas, chimeneas "
        "cuenta chimeneas y dormitorios cuenta habitaciones sobre el nivel del suelo. "
        "anio_construccion es el año de construcción; latitud y longitud ubican cada vivienda."
    ),
    extra_instructions=(
        "Responde en español. Para filtrar el dashboard usa update_dashboard y conserva todas "
        "las columnas. Para responder con un cálculo utiliza query."
    ),
)

pie_mapa = ui.card_footer(ui.tags.details(ui.tags.summary("SQL de la selección"), ui.output_text_verbatim("sql")))


def server(input, output, session):
    consulta = qc.server(history=False)
    mostrar_vistas(consulta.df, lambda: consulta.title() or "Todas las viviendas")

    @render.text
    def sql():
        return consulta.sql() or "SELECT * FROM viviendas"


app = App(panel(qc.sidebar(width=350), pie_mapa), server)

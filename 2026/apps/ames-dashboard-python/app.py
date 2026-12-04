import sys
from pathlib import Path

from shiny import App, reactive, ui

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ames_python.vistas import mostrar_vistas, panel, viviendas


rango_precio = (int(viviendas["precio"].min()), int(viviendas["precio"].max()))
rango_anio = (int(viviendas["anio_construccion"].min()), int(viviendas["anio_construccion"].max()))

filtros = ui.sidebar(
    ui.input_slider("rango_precio", "Rango de precio · USD", *rango_precio, value=rango_precio, step=1000),
    ui.input_selectize("filtro_barrios", "Barrios", sorted(viviendas["barrio"].unique()),
                       multiple=True, options={"placeholder": "Todos los barrios"}),
    ui.layout_columns(
        ui.input_numeric("dormitorios_min", "Dormitorios mín.", 0, min=0, max=8, step=1),
        ui.input_numeric("superficie_min", "Superficie mín. · m²", 0, min=0, step=10),
        col_widths=(6, 6),
    ),
    ui.input_slider("anio", "Año de construcción", *rango_anio, value=rango_anio, sep=""),
    ui.layout_columns(ui.input_checkbox("garaje", "Con garaje"), ui.input_checkbox("chimenea", "Con chimenea"),
                      col_widths=(6, 6)),
    width=350,
)


def server(input, output, session):
    @reactive.calc
    def datos():
        seleccion = viviendas[
            viviendas["precio"].between(*input.rango_precio())
            & viviendas["anio_construccion"].between(*input.anio())
            & (viviendas["dormitorios"] >= input.dormitorios_min())
            & (viviendas["superficie"] >= input.superficie_min())
        ]
        if input.filtro_barrios():
            seleccion = seleccion[seleccion["barrio"].isin(input.filtro_barrios())]
        if input.garaje():
            seleccion = seleccion[seleccion["garaje"] > 0]
        if input.chimenea():
            seleccion = seleccion[seleccion["chimeneas"] > 0]
        return seleccion

    mostrar_vistas(datos, lambda: "Viviendas seleccionadas")


app = App(panel(filtros), server)

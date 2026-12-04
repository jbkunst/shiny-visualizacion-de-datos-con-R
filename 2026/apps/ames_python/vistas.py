from html import escape
from pathlib import Path

import pandas as pd
from faicons import icon_svg
from ipyleaflet import GeoJSON, Map, basemaps
from ipywidgets import HTML, Layout
from plotnine import (
    aes, annotate, coord_flip, element_text, geom_col, geom_histogram, ggplot,
    labs, scale_x_continuous, theme, theme_minimal, theme_void,
)
from shiny import reactive, render, ui
from shinywidgets import output_widget, render_widget


viviendas = pd.read_csv(Path(__file__).with_name("viviendas.csv.gz"), keep_default_na=False)

tema = ui.Theme(preset="bootstrap").add_defaults(
    body_bg="#F4F4F1", body_color="#172B4D", primary="#0E4F5A", secondary="#607D84",
    card_bg="#FFFFFF", border_radius=".65rem",
    font_family_sans_serif="'IBM Plex Sans', system-ui, sans-serif",
)


def panel(sidebar, pie_mapa=None):
    return ui.page_sidebar(
        sidebar,
        ui.head_content(ui.tags.link(
            rel="stylesheet",
            href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&display=swap",
        )),
        ui.layout_columns(
            ui.value_box("Viviendas", ui.output_text("cantidad"),
                         showcase=icon_svg("house"), theme="text-primary"),
            ui.value_box("Precio mediano · USD", ui.output_text("precio"),
                         showcase=icon_svg("dollar-sign"), theme="text-primary"),
            ui.value_box("Superficie mediana · m²", ui.output_text("superficie"),
                         showcase=icon_svg("ruler"), theme="text-primary"),
            ui.card(
                ui.card_header(ui.output_text("seleccion")),
                output_widget("mapa", height="100%"),
                pie_mapa,
                full_screen=True,
            ),
            ui.layout_columns(
                ui.card(ui.card_header("Distribución de precios"),
                        ui.output_plot("precios", height="100%"), full_screen=True),
                ui.card(ui.card_header("Barrios con más viviendas"),
                        ui.output_plot("barrios", height="100%"), full_screen=True),
                col_widths=(12, 12), row_heights=(1, 1),
            ),
            col_widths=(4, 4, 4, 6, 6), row_heights=(1, 4),
        ),
        title="Viviendas de Ames", lang="es", theme=tema, fillable=True,
    )


def formato(valor):
    return "—" if pd.isna(valor) else f"{valor:,.0f}".replace(",", ".")


def grafico_vacio():
    return ggplot() + annotate("text", x=0, y=0, label="La selección no contiene viviendas.") + theme_void()


def mostrar_vistas(datos, titulo):
    @render.text
    def cantidad():
        return formato(len(datos()))

    @render.text
    def precio():
        return formato(datos()["precio"].median())

    @render.text
    def superficie():
        return formato(datos()["superficie"].median())

    @render.text
    def seleccion():
        return titulo()

    marcas = GeoJSON(
        data={"type": "FeatureCollection", "features": []},
        point_style={"radius": 4, "color": "#0E4F5A", "stroke": False, "fillOpacity": 0.65},
    )
    mapa_base = Map(center=(42.03, -93.63), zoom=12, basemap=basemaps.Esri.WorldGrayCanvas,
                    scroll_wheel_zoom=True, layout=Layout(height="100%"))
    mapa_base.add(marcas)
    etiqueta = HTML()
    marcas.popup = etiqueta

    def mostrar_precio(feature, **kwargs):
        casa = feature["properties"]
        etiqueta.value = f'{escape(casa["barrio"])} · USD {formato(casa["precio"])}'

    marcas.on_click(mostrar_precio)

    @render_widget
    def mapa():
        return mapa_base

    @reactive.effect
    def actualizar_marcas():
        casas = datos()[["latitud", "longitud", "barrio", "precio"]].dropna()
        marcas.data = {
            "type": "FeatureCollection",
            "features": [
                {"type": "Feature", "geometry": {"type": "Point", "coordinates": [c.longitud, c.latitud]},
                 "properties": {"barrio": c.barrio, "precio": c.precio}}
                for c in casas.itertuples()
            ],
        }

    @render.plot
    def precios():
        casas = datos()
        if casas.empty:
            return grafico_vacio()
        return (
            ggplot(casas, aes("precio")) + geom_histogram(bins=25, fill="#0E4F5A", color="white")
            + scale_x_continuous(labels=lambda xs: [f"{x / 1000:g}" for x in xs])
            + labs(x="Precio · miles de USD", y="Viviendas") + theme_minimal(base_size=11)
        )

    @render.plot
    def barrios():
        casas = datos()
        if casas.empty:
            return grafico_vacio()
        conteo = (casas.groupby("barrio").size().rename("n").reset_index()
                  .sort_values(["n", "barrio"], ascending=[False, True]).head(6))
        return (
            ggplot(conteo, aes("reorder(barrio, n)", "n")) + geom_col(fill="#607D84", width=.65)
            + coord_flip() + labs(x="", y="Viviendas") + theme_minimal(base_size=11)
            + theme(axis_text_y=element_text(size=8))
        )

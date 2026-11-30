import pandas as pd
from matplotlib.figure import Figure
from numpy.random import default_rng
from statsmodels.tsa.exponential_smoothing.ets import ETSModel


PASAJEROS = pd.read_csv(
    "https://jkunst.com/shiny-visualizacion-de-datos-con-R/2026/datos/passengers.csv",
    index_col="fecha",
    parse_dates=["fecha"],
)["internacional"].asfreq("MS")


def calcular_pronostico(horizonte: int, nivel: int | None = None) -> pd.DataFrame:
    """Ajusta ETS(M,Ad,M). Sin nivel explícito, devuelve bandas de 80 % y 95 %."""
    modelo = ETSModel(
        PASAJEROS, error="mul", trend="add", damped_trend=True,
        seasonal="mul", seasonal_periods=12,
    )
    ajuste = modelo.fit(disp=False)
    prediccion = ajuste.get_prediction(
        start=len(PASAJEROS), end=len(PASAJEROS) + horizonte - 1, rng=default_rng(2026),
    )

    alpha = 1 - (95 if nivel is None else nivel) / 100
    tabla = prediccion.summary_frame(alpha=alpha).rename(columns={
        "mean": "Pronóstico", "pi_lower": "Inferior", "pi_upper": "Superior",
    })[["Pronóstico", "Inferior", "Superior"]]
    if nivel is None:
        intervalo = prediccion.pred_int(alpha=0.20)
        tabla["Inferior 80 %"] = intervalo.iloc[:, 0]
        tabla["Superior 80 %"] = intervalo.iloc[:, 1]
    return tabla


def dibujar_pronostico(pronostico: pd.DataFrame, color: str) -> Figure:
    figura = Figure(figsize=(8, 4), layout="constrained")
    eje = figura.subplots()
    eje.plot(PASAJEROS.index, PASAJEROS, color="#273746", linewidth=1)
    eje.fill_between(
        pronostico.index, pronostico["Inferior"], pronostico["Superior"], color="#e9e9e9",
    )
    if "Inferior 80 %" in pronostico:
        eje.fill_between(
            pronostico.index, pronostico["Inferior 80 %"], pronostico["Superior 80 %"],
            color="#d9d9d9",
        )
    if len(pronostico) == 1:
        eje.vlines(
            pronostico.index, pronostico["Inferior"], pronostico["Superior"],
            color="#d9d9d9", linewidth=4,
        )
    eje.plot(
        pronostico.index, pronostico["Pronóstico"], color=color, linewidth=2.5,
        marker="o", markersize=2,
    )
    eje.set(xlabel="Año", ylabel="Pasajeros")
    return figura

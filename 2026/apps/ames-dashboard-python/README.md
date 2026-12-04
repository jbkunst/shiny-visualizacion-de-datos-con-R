# Viviendas de Ames · filtros manuales en Python

Desde la raíz del repositorio, en una terminal:

```sh
python -m pip install -r 2026/apps/ames-dashboard-python/requirements.txt
python -m shiny run --launch-browser 2026/apps/ames-dashboard-python/app.py
```

Los siete controles filtran 2.930 ventas históricas de `modeldata::ames`. Marca **Con garaje** y **Con chimenea** para ver 1.493 ventas con un precio mediano de USD 195.000. La [versión con querychat](../ames-querychat-python/) permite pedir la misma selección en el chat.

Los [datos y las vistas compartidas](../ames_python/) incluyen las 74 columnas originales y las tres superficies en m² del [ejemplo en R](../ames-dashboard/app.R). El mapa usa ipyleaflet y los gráficos, plotnine.

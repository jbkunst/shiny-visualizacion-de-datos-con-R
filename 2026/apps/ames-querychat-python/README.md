# Viviendas de Ames · querychat en Python

Configura `OPENAI_API_KEY` en el entorno de la terminal e inicia la app desde la raíz del repositorio:

```sh
python -m pip install -r 2026/apps/ames-querychat-python/requirements.txt
python -m shiny run --launch-browser 2026/apps/ames-querychat-python/app.py
```

Escribe **Muestra las viviendas con garaje y chimenea** y abre **SQL de la selección** bajo el mapa. La selección contiene 1.493 ventas con un precio mediano de USD 195.000. **Calcula el precio mediano por barrio** devuelve un resumen al chat.

`qc.server()` crea la consulta de cada sesión. `consulta.df()` alimenta las mismas [vistas](../ames_python/vistas.py) que la [app de filtros manuales](../ames-dashboard-python/). El cliente usa `openai/gpt-5.6-luna`. [Versión en R](../ames-querychat/app.R).

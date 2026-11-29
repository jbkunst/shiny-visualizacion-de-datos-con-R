# La app de pasajeros

Ejecutar desde R con `shiny::runApp("2026/apps/04-airpassengers-layouts")`. Requiere shiny, bslib, forecast, bsicons y tibble.

El acumulado suma únicamente los meses pronosticados y convierte los miles de AirPassengers a pasajeros. El máximo corresponde al máximo puntual dentro del horizonte seleccionado; si hay empate, se muestra el primer mes. `resumen()` es el dataframe completo del pronóstico con mes y límites del intervalo.

La distribución anida los dos indicadores en el tercio izquierdo y asigna dos tercios al gráfico principal. Debajo, tabla y barras ocupan mitades iguales. Los únicos controles son horizonte y nivel; la apariencia se mantiene neutra para concentrar la comparación en layouts.

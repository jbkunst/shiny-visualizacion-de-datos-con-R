# La app de pasajeros

Ejecutar desde R con `shiny::runApp("2026/apps/airpassengers-05-navigation")`. Requiere shiny, bslib, forecast, bsicons y tibble.

El acumulado suma únicamente los meses pronosticados. El máximo corresponde al máximo puntual dentro del horizonte seleccionado; si hay empate, se muestra el primer mes. `resumen()` es el dataframe completo del pronóstico con mes y límites del intervalo.

Los indicadores permanecen a la izquierda. `navset_card_pill()` alterna Serie, Por mes y Tabla a la derecha, con los mismos cálculos y outputs de la App 04. Los únicos controles son horizonte y nivel; la apariencia se mantiene neutra para concentrar la comparación en layouts.

El horizonte de pronóstico va de 6 a 48 meses, en pasos de 6, con 12 meses como valor inicial.

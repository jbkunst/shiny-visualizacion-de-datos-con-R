# Visualización de datos con R y Shiny · Programa 2026

Diplomado en Data Science UC. Clases online con demostraciones en vivo sobre la serie internacional de Passengers y las ventas de viviendas de Ames.

## Martes 1 de diciembre · Dashboards interactivos con R/Shiny

### 1. De un script de R a una app Shiny

Mostrar dos apps de referencia. Graficar la serie internacional de Passengers en consola, ajustar un modelo y comparar plot(pronostico) con autoplot(pronostico) y theme_minimal(). Llevar el mismo gráfico a renderPlot() y conectar horizonte y color. Seguir el recorrido de un input desde la interfaz al servidor.

### 2. De la app al dashboard interactivo

Distribuir controles, gráfico y tabla con bslib. Pasar de autoplot() a hchart() para consultar meses individuales. Compartir el pronóstico entre gráfico y tabla con reactive(). Mostrar qué se recalcula al cambiar el horizonte y al cambiar el color.

## Jueves 3 de diciembre · Dashboards y diseño de reportes

### 3. Diseño de dashboards y jerarquía visual

Se retoma el ejercicio de países de 2007 para comparar la dispersión y el ranking. Se aplican jerarquía visual, indicadores, bs_theme() y una marca compartida con la ficha HTML.

### 4. Del dashboard al reporte con ellmer

Se sigue el cambio de continente con reactlog y se descarga una ficha Quarto con año, ranking y fuente. En la demo opcional se contrasta el borrador de ellmer con las cifras calculadas en R.

## Mapa de revisión del material de 2025

| Presentación de origen | Secciones actuales | Tratamiento para 2026 |
|---|---|---|
| 1 | Antes de partir, ayuda, por qué Shiny, aplicación web, inspiración | Fusionar logística y ayuda. Mostrar dos apps y la vista previa del caso. |
| 1 | Repaso de R, estructura de Shiny, primera app | Empezar en consola con la serie internacional de Passengers en lugar de la simulación normal. Mostrar la estructura después de conocer el script. |
| 1 | App, layout, elementos, inputs, outputs, recorrido UI–servidor y código resaltado | Conservar el recorrido del horizonte con una sola captura anotada y una demostración en vivo. |
| 1 | Más ejemplos, más outputs, calculadora y soluciones, reactividad | Dejar los enlaces en referencias, añadir la tabla, retirar la calculadora y plantear qué se recalcula al cambiar el color. |
| 2 | Layouts, sidebar, navbar, pestañas, acordeón, filas, anchos y altos | Enseñar sidebar y dos composiciones con el mismo gráfico y tabla. Dejar las variantes para consulta. |
| 2 | Distribuir outputs y solución | Reordenar la UI en vivo manteniendo el servidor. |
| 2 | HTMLWidgets, ggplot2, plotly y highcharter | Mover autoplot a la primera presentación. Enseñar highcharter con el mismo pronóstico y dejar plotly como alternativa. |
| 2 | Datos de sismos, DT y leaflet | Aplicar DT al detalle mensual. Conservar el ejemplo geográfico en el archivo 2025. |
| 2 | Integrar uno y varios widgets, ejercicios y soluciones | Sustituir faithful y las simulaciones por un gráfico y una tabla con el mismo pronóstico reactivo. |
| 3 | Repaso y ejercicio integrado de inputs, layouts y widgets | Abrir el jueves con la app del martes y comparar dos composiciones de los mismos datos de países. |
| 3 | Temas, Bootswatch, bs_theme, recursos y thematic | Mostrar un antes y un después. Usar bs_theme para aplicar las decisiones de diseño y dejar thematic como referencia. |
| 3 | Publicación por IP, shinyapps.io, shinylive y Shiny en Python | Dejar en material de apoyo. Dedicar la clase a audiencia, jerarquía visual, indicadores e incertidumbre. |
| 4 | Revisar la app, expresiones reactivas, ejemplo mejorado, ejercicio y bindCache | Adelantar la reactividad a la primera clase. Compartir el pronóstico entre dos outputs y dejar la caché como profundización. |
| 4 | Orden de ejecución | Explicar en contexto qué se ajusta una vez, qué cambia con el horizonte y cuándo se solicita el resumen. |
| 4 | Extensiones y temas adicionales | Pasar el catálogo a referencias y cerrar con diseño del reporte y una integración demostrada de ellmer. |

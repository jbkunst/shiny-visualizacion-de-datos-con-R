# Visualización de datos con R y Shiny · Programa 2026

Diplomado en Data Science UC. Clases online con demostraciones en vivo sobre la serie internacional de Passengers y las ventas de viviendas de Ames.

## Martes 1 de diciembre · Dashboards interactivos con R/Shiny

### 1. Interfaz, servidor y primera app

Mostrar dos apps de referencia. Graficar la serie internacional de Passengers en consola, ajustar un modelo y comparar plot(pronostico) con autoplot(pronostico) y theme_minimal(). Llevar el mismo gráfico a renderPlot() y conectar horizonte y color. Seguir el recorrido de un input desde la interfaz al servidor.

### 2. Layouts, gráficos y mapas

Distribuir controles, gráfico y tabla con bslib. Pasar de autoplot() a hchart() para consultar meses individuales. Compartir el pronóstico entre gráfico y tabla con reactive(). Mostrar qué se recalcula al cambiar el horizonte y al cambiar el color.

## Jueves 3 de diciembre · Dashboards y diseño de reportes

### 3. Dashboards y temas visuales

Se comparan cuatro dashboards con ventas de viviendas de Ames. En cada uno cambian el usuario, los indicadores y el nivel de detalle. Las apps de pasajeros muestran cómo aplicar los colores y la tipografía con `bs_theme()` y thematic.

### 4. Publicación de apps e integración de IA

Se publica una app con Posit Connect Cloud o Shinylive. En la app de pasajeros, el chat consulta el pronóstico y cambia los controles. En el dashboard de Ames, `querychat` permite filtrar las ventas y consultar sus resultados.

### 5. Reportes con Quarto

El archivo `.qmd` combina YAML, Markdown y código. Con las ventas de Ames se construyen un dashboard HTML y una ficha por barrio que se puede descargar en Word y PDF.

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
| 2 | Datos de sismos, DT y leaflet | Mostrar viviendas de Ames en una tabla DT y en un mapa Leaflet. |
| 2 | Integrar uno y varios widgets, ejercicios y soluciones | Sustituir faithful y las simulaciones por un gráfico y una tabla con el mismo pronóstico reactivo. |
| 3 | Repaso y ejercicio integrado de inputs, layouts y widgets | Comparar el dashboard operacional, táctico, analítico y estratégico con los mismos datos de viviendas de Ames. |
| 3 | Temas, Bootswatch, bs_theme, recursos y thematic | Mostrar un antes y un después. Usar bs_theme para aplicar las decisiones de diseño y dejar thematic como referencia. |
| 3 | Publicación por IP, shinyapps.io, shinylive y Shiny en Python | Dejar en material de apoyo. Dedicar la clase a audiencia, jerarquía visual, indicadores e incertidumbre. |
| 4 | Revisar la app, expresiones reactivas, ejemplo mejorado, ejercicio y bindCache | Adelantar la reactividad a la primera clase. Compartir el pronóstico entre dos outputs y dejar la caché como profundización. |
| 4 | Orden de ejecución | Explicar en contexto qué se ajusta una vez, qué cambia con el horizonte y cuándo se solicita el resumen. |
| 4 | Extensiones y temas adicionales | Mostrar las herramientas de ellmer en la app de pasajeros y las consultas con querychat en el dashboard de Ames. |

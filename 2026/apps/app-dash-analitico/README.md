# Dashboard analítico con Ames

Exploración del precio, superficie habitable, terreno, garaje y año de construcción. Los ocho inputs se distribuyen según su alcance. El sidebar de 300 px contiene dos paneles de acordeón, con uno abierto a la vez y la selección de ventas visible al entrar:

- Selección: años, barrio, rango de precios y ventas de condición normal.
- Análisis: variable explicativa y Pearson o Spearman.
- Gráfico: ajuste lineal/cuadrático/sin ajuste, junto al resultado que modifica.
- Pestaña Grupos: cantidad de grupos por cuantiles, junto a su tabla.

El sidebar conserva los filtros y las opciones generales. Las instrucciones de selección rectangular acompañan al gráfico. Los estilos se mantienen en `www/analitico.css`, compartido por la app local y la exportación Shinylive.

El resumen sobre el gráfico muestra la correlación y el R² del ajuste en la muestra. Las pestañas permiten comparar una matriz de correlaciones, grupos de la variable y los registros. Por defecto se usan tres grupos; los límites proceden de cuantiles y los empates pueden reducir su número. Las filas se asignan por valor, sin dividir valores idénticos entre grupos.

Los filtros recalculan toda la app. El rectángulo del gráfico agrega un filtro al análisis: recalcula la correlación, la matriz, el ajuste, el R² y las tablas con las ventas seleccionadas. El gráfico conserva los puntos y los ejes de la selección global como contexto y destaca las ventas elegidas. Sin rectángulo se usa toda la selección global. Un doble clic o un cambio de filtro global o variable restablece el rectángulo. Se usa `brushOpts(resetOnNew = FALSE)` para conservarlo cuando cambia el ajuste y `session$resetBrush()` para limpiarlo explícitamente.

Las correlaciones usan pares completos y se muestran como ausentes cuando no hay al menos tres observaciones o variación. El ajuste cuadrático requiere cuatro ventas y tres valores distintos de la variable. El R² en la muestra no evalúa predicciones en datos nuevos ni demuestra causalidad.

Desde `2026/`: `shiny::runApp("apps/app-dash-analitico")`.

Requiere shiny, bslib, dplyr, DT y modeldata. Se usan ventas de 2006–2009 de [Ames](https://modeldata.tidymodels.org/reference/ames.html), con superficies convertidas de pies cuadrados a m². Referencias: [cor()](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/cor.html), [lm()](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/lm.html), [quantile()](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/quantile.html) y [brushedPoints()](https://shiny.posit.co/r/reference/shiny/latest/brushedpoints.html).

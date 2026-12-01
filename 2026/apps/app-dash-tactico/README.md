# Dashboard táctico con Ames

Resumen trimestral por barrio, con cuatro inputs: período completo de 2007–2009, referencia, medida y cantidad de barrios. La referencia predeterminada es el trimestre anterior, también al cruzar de enero a diciembre del año previo. Se puede elegir el mismo trimestre del año anterior para conservar la estación del año. Se alterna entre número de ventas y mediana del precio. El conjunto y orden de barrios se determina por ventas del período actual y se conserva al cambiar la medida.

Desde `2026/`: `shiny::runApp("apps/app-dash-tactico")`.

Requiere shiny, bslib, dplyr y modeldata. La referencia procede de [Ames](https://modeldata.tidymodels.org/reference/ames.html). Los precios son USD nominales; un guion indica ausencia de ventas al calcular la mediana del período anterior.

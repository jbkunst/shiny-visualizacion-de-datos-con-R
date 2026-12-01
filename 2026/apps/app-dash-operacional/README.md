# Dashboard operacional con Ames

Seguimiento diario con dos inputs: calendario de corte (`dateInput()`) y meta mensual del ejercicio. El contenido se distribuye en una columna con dos tarjetas: gráfico arriba y tabla debajo. El gráfico muestra ventas por día hasta el corte, con eje desde cero; la tabla contiene solo las ventas de la fecha elegida y muestra su fecha y precio, con tres filas por página. El pie del gráfico resume el avance mensual sin value boxes.

Ames solo registra mes y año. El día simulado se asigna mediante `1 + (registro * 17) %% dias_mes`, de forma reproducible dentro del mes original, incluidos los febreros de años bisiestos. Se conservan los precios y los totales mensuales. La meta tampoco procede de Ames: es una referencia modificable del ejercicio, distribuida uniformemente entre los días del mes en la línea del gráfico. La app declara ambas decisiones y reproduce cortes de datos históricos, sin una conexión en vivo.

Desde `2026/`: `shiny::runApp("apps/app-dash-operacional")`.

Requiere shiny, bslib, dplyr, DT y modeldata. Se usan ventas de 2006–2009 de [Ames](https://modeldata.tidymodels.org/reference/ames.html). El número de registro es la posición original en la base. El calendario usa [dateInput()](https://shiny.posit.co/r/reference/shiny/latest/dateinput.html).

# Dashboard estratégico con Ames

Balance anual centrado en montos, con un único input: el año del resumen. Tres value boxes comparan el monto transado actual, el anterior y su variación absoluta y porcentual. Se apilan en una columna que ocupa un cuarto del ancho; el gráfico usa los tres cuartos restantes y comparte toda la altura disponible mediante `minmax(0, 1fr)`. El encabezado conserva su altura natural. Elegir un año modifica los indicadores y la barra destacada; el gráfico conserva los cuatro años y su eje parte de cero. Todos los montos se expresan en millones de USD nominales.

Desde `2026/`: `shiny::runApp("apps/app-dash-estrategico")`.

Requiere shiny, bslib, dplyr y modeldata. Se usan 2006–2009 de [Ames](https://modeldata.tidymodels.org/reference/ames.html); 2010 solo contiene enero a julio. El monto transado suma precios en USD nominales y no mide ingresos de una empresa. Para 2006 se muestra la ausencia de referencia de 2005.

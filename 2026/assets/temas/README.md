# Vistas de temas

Se regeneran desde `2026/` con `Rscript R/generar-vistas-temas.R`.

Cada HTML contiene la misma UI fija de bslib, sin servidor: navbar y una grilla 2×2 con slider y botón, value box, tabla HTML y un gráfico ggplot2 prerenderizado. El slider y la navegación funcionan con JavaScript en el navegador; las cifras de muestra no se recalculan. Las slides muestran el código de `bs_theme()` a la izquierda (30 %) y el HTML dentro de un iframe a la derecha (70 %).

Los fuentes de temas se mantienen en `R/temas/`. Las vistas se llaman Santandén, Mercado Liebre, Fabulabella y Estudio Verde. Usan Open Sans, Montserrat, Outfit e IBM Plex Sans, respectivamente. `tema_curso` utiliza el verde #0E4F5A de CensoLab y la misma familia tipográfica observada en aEstudio, y se aplica a la App 08 con sidebar. Los fondos de página, tarjetas y navbar se configuran en `bs_theme()` con `bg`, `card-bg` y `navbar-bg`. Fabulabella usa `navbar-light-brand-color` para el nombre verde sobre la navbar clara. Cada vista contiene un indicador con fondo de acento y otro neutro. El CSS de Bootstrap compilado se identifica por tema; fuentes y scripts comparten `lib/`.

Referencias: https://rstudio.github.io/bslib/articles/theming/ y https://bootswatch.com/.

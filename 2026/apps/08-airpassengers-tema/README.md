# App 08

La app de pasajeros incorpora tema_curso antes de ui y lo aplica en theme de page_sidebar(). La definición coincide con R/temas/tema-curso.R. El servidor y los outputs se conservan. `hc_set_theme("bslib")` activa el preset que hereda las variables CSS de Bootstrap.

`app.R` activa `hc_set_theme("bslib")` después de definir el tema y antes de crear la UI y los gráficos. La versión actual se instala desde el R-universe del autor, que publica tanto paquetes nativos como el binario WebAssembly. No se necesitan funciones de compatibilidad ni manifiestos de dependencias adicionales para Shinylive.

```r
install.packages(
  "highcharter",
  repos = c(jbkunst = "https://jbkunst.r-universe.dev",
            CRAN = "https://cloud.r-project.org")
)
```

La carpeta contiene únicamente `app.R` y este README, sin helpers, lockfile ni configuración previa de publicación. Para iniciar un despliegue nuevo se abre esta carpeta en Positron y se selecciona `app.R` en Posit Publisher, que detecta las dependencias y genera su configuración de publicación.

Una instalación manual con `R CMD INSTALL` puede carecer de los metadatos `Repository` y `RemoteSha` que permiten a Publisher identificar la fuente. Instalar desde R-universe conserva esos metadatos y evita el error de escaneo «packages installed from an unknown source: highcharter». Después de reinstalar se reinicia la sesión de R y se vuelve a publicar.

La página conserva `page_sidebar()` y la distribución de App 07. Los iconos usan `text-primary`. La tabla conserva seis filas por página y usa clases compactas y padding de 3 px para caber en el visor. Estos cambios están señalados en el repaso.

Las tres tarjetas usan `full_screen = TRUE` para ampliar cada gráfico o la tabla y regresar al dashboard. Esta funcionalidad se introduce en el repaso de App 07 y se conserva en App 08.

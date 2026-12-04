# Material del curso en PDF

Desde la raíz del repositorio, instala las dependencias una vez con Python 3.10 o posterior.

```sh
python -m pip install -r herramientas/libro/requirements.txt
python -m playwright install chromium
```

Genera el PDF A4 de la edición que vas a entregar.

```sh
python herramientas/libro/generar.py 2026
```

El resultado es `libro-2026.pdf` en el directorio actual. El índice enlaza los capítulos y los marcadores del PDF permiten navegar por los temas. El texto, el código y las imágenes incluidas se pueden leer sin conexión.

## Láminas para los alumnos

Genera un PDF horizontal 16:9 a partir de los mismos capítulos y anotaciones.

```sh
python herramientas/libro/generar.py 2026 --formato laminas
```

El archivo de salida es `laminas-2026.pdf`. El índice lleva a cada clase. Los ejemplos mantienen el código como texto seleccionable y las demos se abren con su enlace. Para conservar también las láminas en un único HTML, añade `--html`.

## Actualizar el contenido

Edita los archivos `slides-01.qmd`, `slides-02.qmd`, etc. en la carpeta de la edición. Para regenerar las presentaciones y el libro en una sola ejecución:

```sh
python herramientas/libro/generar.py 2026 --renderizar
```

Este paso utiliza Quarto y el entorno de R/Python habitual de esa edición. Sin la opción `--renderizar`, el script reutiliza los HTML de RevealJS ya generados y ejecuta Quarto solo cuando falta el HTML de un capítulo. Descubre los capítulos por el patrón `slides-NN.qmd` y los ordena por número. Puedes combinar `--renderizar` con `--formato laminas`. Para una edición futura, cambia `2026` por el nombre de su carpeta.

## Opciones de entrega

- Añade `--html` para conservar también la versión de lectura en HTML autocontenido con el mismo nombre que el PDF.
- Usa `--salida carpeta/archivo.pdf` para elegir el destino.
- Si publicas la edición en otra ubicación, usa `--url-base https://dominio/ruta/` para que las referencias y las demos apunten a ella.
- Si Chromium ya está instalado, puedes indicarlo con `--chromium RUTA`.

El libro reúne los pasos consecutivos de una misma animación. Los repasos incluyen el código y sus anotaciones. Las demos se abren mediante enlaces a la versión pública. Puedes indicar una captura local en una lámina con `data-print-src="assets/captura.png"`. Los widgets y los ejemplos HTML locales que se pueden renderizar incorporan una vista estática. Las demos interactivas y los enlaces externos requieren conexión cuando se abren.

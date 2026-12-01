# Onda interactiva en Python

Ejercicio de primera ejecución de la presentación 01 con Shiny Core, NumPy y Matplotlib.

En la terminal se instalan las dependencias:

```bash
python -m pip install shiny numpy matplotlib
```

El código se guarda en `app.py`. `app = App(app_ui, server)` crea la aplicación; Shiny la inicia desde la terminal, que puede ser la integrada en Positron.

Desde esta carpeta se ejecuta:

```bash
shiny run --reload app.py
```

La dirección que imprime se abre en el navegador. Al guardar cambios en el archivo, la app se recarga. Ctrl + C detiene el servidor.

Los controles cambian la amplitud y la frecuencia de una onda; la frecuencia también se puede animar. La versión R está en `../onda-r/`. Ambas usan los mismos rangos, pasos y valores iniciales de los controles.

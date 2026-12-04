"""Convierte los elementos interactivos de una presentación en vistas de lectura."""

from html import escape
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import unquote, urljoin, urlsplit

from bs4 import BeautifulSoup
from playwright.sync_api import Error as ErrorNavegador


BLOQUES_LIVE = "pre.shinylive-r, pre.shinylive-python"
FORMATOS_IMAGEN = (".png", ".webp", ".jpg", ".svg")


def _archivo_local(raiz, referencia):
    ruta = urlsplit(referencia)
    if ruta.scheme or ruta.netloc or ruta.path.startswith("/"):
        return None
    archivo = (raiz / unquote(ruta.path)).resolve()
    if archivo.is_relative_to(raiz) and archivo.is_file():
        return archivo
    return None


def _miniatura(raiz, seccion, referencia):
    indicada = _archivo_local(raiz, seccion.get("data-print-src", ""))
    if indicada:
        return indicada
    nombre = Path(unquote(urlsplit(referencia).path)).stem
    nombres = [nombre]
    # La captura histórica del ejemplo 09 se distribuye como app09-chat.png.
    partes = nombre.split("-", 2)
    if len(partes) == 3 and partes[0].isdigit():
        nombres.append(f"app{partes[0]}-{partes[2]}")
    for base in nombres:
        for extension in FORMATOS_IMAGEN:
            imagen = raiz / "assets" / "publicacion" / (base + extension)
            if imagen.is_file():
                return imagen
    return None


def _figura(destino, etiqueta, imagen=None):
    fragmento = BeautifulSoup("", "html.parser")
    enlace = fragmento.new_tag("a", href=destino, attrs={"class": "enlace-visual"})
    enlace.string = etiqueta
    if imagen:
        bloque = fragmento.new_tag("figure", attrs={"class": "visual-impreso"})
        bloque.append(fragmento.new_tag("img", src=Path(imagen).resolve().as_uri(), alt=etiqueta))
        pie = fragmento.new_tag("figcaption")
        pie.append(enlace)
        bloque.append(pie)
    else:
        bloque = fragmento.new_tag("p", attrs={"class": "enlace-demo"})
        bloque.append(enlace)
    return bloque


def preparar_visuales(raiz, seccion, url, directorio, capturas=None):
    """Sustituye in situ visores, iframes y widgets; los enlaces sirven sin capturas."""
    raiz = Path(raiz).resolve()
    capturas = capturas or {}
    identificador = seccion.get("id", "")
    lamina = url.split("#", 1)[0] + "#/" + identificador
    app = seccion.get("data-app-url")
    titulo = seccion.find(["h1", "h2", "h3"])
    titulo = titulo.get_text(" ", strip=True) if titulo else "ejemplo"

    for visor in seccion.select(BLOQUES_LIVE + ", iframe"):
        referencia = visor.get("data-src") or visor.get("src") or app
        destino = urljoin(url, referencia) if referencia else lamina
        etiqueta = visor.get("title") or titulo
        imagen = capturas.get(referencia) or _miniatura(raiz, seccion, referencia or "")
        bloque = visor.find_parent(class_="code-copy-outer-scaffold") if visor.name == "pre" else None
        (bloque or visor).replace_with(_figura(destino, f"Abrir {etiqueta}", imagen))

    for widget in seccion.select(".html-widget"):
        imagen = capturas.get(widget.get("id"))
        etiqueta = f"Ver {titulo} en la presentación"
        widget.replace_with(_figura(lamina, etiqueta, imagen))
    for script in seccion.select('script[type="application/json"][data-for]'):
        script.decompose()


def _mapa_listo(pagina, locator):
    """Si la cartografía remota falla, muestra las ubicaciones que contiene el widget."""
    mapa = locator.element_handle()
    try:
        pagina.wait_for_function("""mapa => {
            const teselas = [...mapa.querySelectorAll('.leaflet-tile-pane img')];
            return teselas.length && teselas.every(img => img.complete && img.naturalWidth);
        }""", arg=mapa, timeout=2500)
        return True
    except ErrorNavegador:
        return locator.evaluate("""mapa => {
            const vector = [...mapa.querySelectorAll('.leaflet-overlay-pane path')]
                .some(path => path.getAttribute('d')?.length > 8);
            const marcador = [...mapa.querySelectorAll('.leaflet-marker-icon')]
                .some(icono => icono.tagName !== 'IMG' || icono.naturalWidth);
            if (!vector && !marcador) return false;
            mapa.querySelector('.leaflet-tile-pane')?.setAttribute('hidden', '');
            mapa.style.backgroundColor = '#f1f3f3';
            const nota = document.createElement('span');
            nota.textContent = 'Ubicaciones sin cartografía base';
            nota.style.cssText = 'position:absolute;bottom:6px;left:6px;z-index:999;'
                + 'background:white;padding:3px 7px;font:12px sans-serif;color:#263838';
            mapa.append(nota);
            return true;
        }""")


def capturar_visuales(pagina, archivo_html, directorio):
    """Renderiza los widgets y HTML embebidos locales con la página Playwright dada."""
    archivo = Path(archivo_html).resolve()
    carpeta = Path(directorio).resolve()
    carpeta.mkdir(parents=True, exist_ok=True)
    fuente = BeautifulSoup(archivo.read_text(encoding="utf-8"), "html.parser")
    resultados = {}
    pagina.set_viewport_size({"width": 920, "height": 500})

    # La edición incluye ejemplos HTML estáticos. Los enlaces a apps Shiny
    # siguen vivos en el PDF y no hacen falta sesiones de webR para imprimirlo.
    for iframe in fuente.select("section iframe"):
        referencia = iframe.get("data-src") or iframe.get("src") or ""
        local = _archivo_local(archivo.parent, referencia)
        if not local or local.suffix.lower() != ".html" or referencia in resultados:
            continue
        if iframe.find_parent("section", attrs={"data-app-url": True}):
            continue
        salida = carpeta / f"{archivo.stem}-marco-{len(resultados) + 1}.png"
        try:
            pagina.goto(local.as_uri(), wait_until="load", timeout=10000)
            pagina.evaluate("document.fonts.ready")
            if pagina.locator("body").inner_text().strip():
                pagina.screenshot(path=salida, animations="disabled")
                resultados[referencia] = salida
        except ErrorNavegador:
            continue

    widgets = fuente.select("section .html-widget[id]")
    if not widgets or not fuente.head:
        return resultados
    recursos = []
    for tag in fuente.head.select("script[src], link[rel~=stylesheet][href]"):
        ruta = tag.get("src") or tag.get("href")
        # Usa las mismas versiones de los widgets que el render de Quarto.
        if _archivo_local(archivo.parent, ruta):
            recursos.append(str(tag))
    if not any("htmlwidgets.js" in r for r in recursos):
        return resultados
    elementos = []
    for widget in widgets:
        datos = fuente.find("script", attrs={"data-for": widget["id"], "type": "application/json"})
        if datos:
            elementos.append(str(widget) + str(datos))
    estilo = ("body{margin:0;background:white;font:16px Arial,sans-serif} "
              ".html-widget{width:900px!important;max-width:100%;background:white}")
    documento = ('<!doctype html><html><head><meta charset="utf-8"><base href="'
                 + escape(archivo.as_uri(), quote=True) + '">' + "".join(recursos)
                 + "<style>" + estilo + "</style></head><body>" + "".join(elementos)
                 + "</body></html>")

    with TemporaryDirectory(dir=carpeta) as temporal:
        muestra = Path(temporal) / "widgets.html"
        muestra.write_text(documento, encoding="utf-8")
        try:
            pagina.goto(muestra.as_uri(), wait_until="domcontentloaded", timeout=15000)
        except ErrorNavegador:
            return resultados
        for numero, widget in enumerate(widgets, 1):
            identidad = widget["id"]
            locator = pagina.locator("id=" + identidad)
            salida = carpeta / f"{archivo.stem}-widget-{numero}.png"
            try:
                locator.locator("svg, canvas, table tbody tr, .leaflet-tile-loaded").first.wait_for(
                    state="attached", timeout=4000
                )
                if "highchart" in widget.get("class", []):
                    pagina.wait_for_function("""el => {
                        const grafico = window.Highcharts?.charts.find(c => c?.renderTo === el);
                        return grafico && grafico.series.every(s => !s.visible || !s.animate
                            || !s.options.animation || s.finishedAnimating);
                    }""", arg=locator.element_handle(), timeout=5000)
                if "leaflet" in widget.get("class", []) and not _mapa_listo(pagina, locator):
                    continue
                locator.scroll_into_view_if_needed(timeout=4000)
                locator.screenshot(path=salida, animations="disabled", timeout=6000)
                resultados[identidad] = salida
            except ErrorNavegador:
                continue
    return resultados

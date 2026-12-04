"""Genera un PDF de lectura a partir de los capítulos de Quarto de una edición."""
import argparse
import base64
import copy
import mimetypes
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import unquote, urljoin, urlsplit
from urllib.request import url2pathname

from bs4 import BeautifulSoup
from playwright.sync_api import sync_playwright

from codigo import convertir_codigo
from imprimir import imprimir
from secuencias import agrupar
from visuales import capturar_visuales, preparar_visuales

AQUI = Path(__file__).resolve().parent
SITIO = "https://jkunst.com/shiny-visualizacion-de-datos-con-R/"


def capitulos(edicion, renderizar):
    patron = re.compile(r"slides-(\d+)")
    fuentes = [p for p in edicion.glob("slides-*.qmd") if patron.fullmatch(p.stem)]
    fuentes.sort(key=lambda p: (int(patron.fullmatch(p.stem)[1]), p.name))
    if not fuentes:
        raise ValueError(f"No se encontraron capítulos slides-NN.qmd en {edicion}.")
    for fuente in fuentes:
        if renderizar or not fuente.with_suffix(".html").is_file():
            subprocess.run(["quarto", "render", fuente.name, "--to", "revealjs"], cwd=edicion, check=True)
    return [p.with_suffix(".html") for p in fuentes]


def texto(tag):
    return tag.get_text(" ", strip=True) if tag else ""


def datos_portada(deck):
    portada = deck.select_one("#title-slide")
    titulo = texto(portada.select_one("h1")) if portada else texto(deck.title)
    subtitulo = copy.copy(portada.select_one(".subtitle")) if portada else None
    firma = subtitulo.select_one(".cover-byline") if subtitulo else None
    autor = texto(firma).split("·")[0].strip() if firma else ""
    if firma:
        firma.decompose()
    institucion = texto(portada.select_one(".quarto-title-author-name")) if portada else ""
    return titulo, texto(subtitulo), autor, institucion


def uri_archivo(ruta):
    tipo = mimetypes.guess_type(ruta.name)[0] or "application/octet-stream"
    datos = base64.b64encode(ruta.read_bytes()).decode("ascii")
    return f"data:{tipo};base64,{datos}"


def fuentes_css(edicion):
    carpeta = edicion / "_extensions/codeblock/fonts"
    reglas = []
    for familia, nombre, peso in [
        ("IBM Plex Sans", "ibm-plex-sans-light.woff2", 300),
        ("IBM Plex Mono", "plex-mono-400.ttf", 400),
    ]:
        ruta = carpeta / nombre
        if ruta.exists():
            reglas.append(f"@font-face {{font-family:'{familia}';src:url('{uri_archivo(ruta)}');font-weight:{peso};}}")
    return "\n".join(reglas)


def imagenes(seccion, soup, edicion, cache, url):
    for img in seccion.select("img"):
        recurso = img.get("src") or img.get("data-src") or ""
        if recurso.startswith("data:"):
            img["src"] = recurso
        else:
            u = urlsplit(recurso)
            if u.scheme == "file":
                ruta = Path(url2pathname(u.path))
            elif u.scheme or u.netloc:
                ruta = None
            else:
                ruta = edicion / unquote(u.path)
            if ruta and ruta.is_file():
                if ruta not in cache:
                    cache[ruta] = uri_archivo(ruta)
                img["src"] = cache[ruta]
            else:
                enlace = soup.new_tag("a", href=urljoin(url, recurso))
                enlace.string = img.get("alt") or "Ver imagen en línea"
                if img.parent.name == "a":
                    img.replace_with(enlace.string)
                else:
                    img.replace_with(enlace)
                continue
        for atr in ("data-src", "srcset", "sizes", "loading", "width", "height"):
            img.attrs.pop(atr, None)


def limpiar(seccion):
    for basura in seccion.select("aside.notes, .notes, .quarto-figure-caption-number, script, style, button, .anchorjs-link, .code-annotation-anchor, .code-copy-button, .app-standalone-link, .slide-number, nav.programa-presentaciones"):
        if basura.name != "style" or not basura.find_parent("svg"):
            basura.decompose()
    for etiqueta in seccion.select("[style], [hidden], [aria-hidden], [data-fragment-index]"):
        if etiqueta.find_parent("svg"):
            continue
        # La distribución de las tarjetas es parte del ejemplo de layout.
        declaraciones = etiqueta.attrs.pop("style", "").split(";")
        estructura = [d.strip() for d in declaraciones if d.partition(":")[0].strip()
                      in {"grid-area", "grid-column", "grid-row", "grid-template-rows", "grid-template-columns", "text-align"}]
        if estructura:
            etiqueta["style"] = "; ".join(estructura)
        for atr in ("hidden", "aria-hidden", "data-fragment-index"):
            etiqueta.attrs.pop(atr, None)
    for token in seccion.select(".tema-codigo .st"):
        color = token.get_text(strip=True).strip("\"'")
        if re.fullmatch(r"#[0-9a-fA-F]{6}", color):
            token["class"] = [*token.get("class", []), "muestra-color"]
            token["style"] = "--muestra-color: " + color
    for a in seccion.select("pre a:empty"):
        a.decompose()
    for comentario in seccion.select(".fragment"):
        comentario["class"] = [c for c in comentario.get("class", []) if c != "fragment"]


def destinos(soup, archivos, bases):
    # Cada HTML de Reveal tiene su propio espacio de IDs, incluido el de sus SVG.
    for cap, archivo in zip(soup.select("main > section.capitulo"), archivos):
        prefijo = cap["id"]
        for el in cap.select("[id]"):
            el["id"] = prefijo + "-" + el["id"]
        for css in cap.select("svg style"):
            css.string = css.get_text().replace("url(#", f"url(#{prefijo}-")
        for el in cap.select("svg, svg *"):
            for atributo in ("aria-labelledby", "aria-describedby"):
                if el.has_attr(atributo):
                    el[atributo] = " ".join(f"{prefijo}-{id_}" for id_ in el[atributo].split())
            for atributo, valor in list(el.attrs.items()):
                if isinstance(valor, str) and "url(#" in valor:
                    el[atributo] = valor.replace("url(#", f"url(#{prefijo}-")
            for atributo in ("href", "xlink:href"):
                if el.get(atributo, "").startswith("#"):
                    el[atributo] = f"#{prefijo}-{el[atributo][1:]}"
    ids = {el["id"] for el in soup.select("[id]")}
    for cap, archivo in zip(soup.select("main > section.capitulo"), archivos):
        url = bases[archivo.name][1]
        for a in cap.select("a[href]"):
            if a.find_parent("svg") or "enlace-visual" in a.get("class", []):
                continue
            href = a["href"]
            if not href or href.startswith("javascript:"):
                a.unwrap()
                continue
            absoluto = urljoin(url, href)
            parsed = urlsplit(absoluto)
            nombre = Path(parsed.path).name
            local = bases.get(nombre)
            if local and absoluto.split("#")[0] == local[1]:
                frag = unquote(parsed.fragment.lstrip("/"))
                candidato = local[0] + ("-" + frag if frag else "")
                if frag == "programa":
                    absoluto = "#indice"
                elif candidato in ids:
                    absoluto = "#" + candidato
            a["href"] = absoluto


def libro(archivos, edicion, base, temp, navegador):
    soup = BeautifulSoup('<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head><body><main></main></body></html>', "html.parser")
    def crear(padre, etiqueta, contenido=None, **attrs):
        tag = soup.new_tag(etiqueta, attrs=attrs)
        if contenido is not None:
            tag.string = contenido
        padre.append(tag)
        return tag

    estilo = crear(soup.head, "style")
    estilo.string = fuentes_css(edicion) + (AQUI / "libro.css").read_text(encoding="utf-8")
    portada = crear(soup.main, "header", **{"class": "portada"})
    indice = crear(soup.main, "nav", id="indice", **{"class": "indice", "aria-label": "Índice"})
    crear(indice, "h2", "Contenido")
    lista = crear(indice, "ol")
    bases = {}
    cache = {}
    for idx, archivo in enumerate(archivos, 1):
        print(f"Leyendo {archivo.name}", flush=True)
        raw = BeautifulSoup(archivo.read_text(encoding="utf-8"), "html.parser")
        titulo, tema, autor, institucion = datos_portada(raw)
        if idx == 1:
            crear(soup.head, "title", titulo)
            crear(soup.head, "meta", name="author", content=autor or institucion)
            crear(portada, "p", f"Edición {edicion.name}", **{"class": "edicion"})
            crear(portada, "h1", titulo)
            crear(portada, "p", " · ".join(x for x in [autor, institucion] if x), **{"class": "autor"})
        sec = raw.select_one(".reveal .slides")
        if not sec:
            raise ValueError(f"{archivo.name} no contiene una presentación Reveal.")
        folio = archivo.stem.removeprefix("slides-")
        cap_id = "cap-" + folio
        url = urljoin(base, archivo.name)
        bases[archivo.name] = (cap_id, url)
        cap = crear(soup.main, "section", id=cap_id, **{"class": "capitulo"})
        head = crear(cap, "header", **{"class": "cabecera-capitulo"})
        label = tema or titulo
        crear(head, "p", f"Capítulo {folio}", **{"class": "numero-capitulo"})
        crear(head, "h1", label)
        enlace = crear(crear(lista, "li"), "a", href="#" + cap_id)
        crear(enlace, "span", label)
        crear(enlace, "span", **{"class": "pagina-indice", "data-capitulo": cap_id})
        capturas = capturar_visuales(navegador, archivo, temp)
        secciones = []
        listados_marcados = set()
        for original in sec.select("section"):
            if original.find("section", recursive=False) or original.get("id") in ("title-slide", "programa") or "portada-cierre" in original.get("class", []):
                continue
            s = copy.copy(original)
            heading = s.find(["h1", "h2", "h3"], recursive=False)
            if not heading:
                continue
            heading.name = "h2"
            convertir_codigo(s, soup, listados_marcados)
            preparar_visuales(edicion, s, url, temp, capturas)
            limpiar(s)
            if not any(x.name and x != heading and (texto(x) or x.find(["img", "svg"]) or x.name in ("img", "svg")) for x in s.children):
                continue
            s["class"] = ["seccion", *[c for c in s.get("class", []) if c not in ("slide", "title-slide")]]
            secciones.append((original, s))
        for s in agrupar(secciones):
            imagenes(s, soup, edicion, cache, url)
            cap.append(s)
    destinos(soup, archivos, bases)
    return str(soup)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("edicion", type=Path, help="Carpeta de la edición, por ejemplo 2026.")
    p.add_argument("--formato", choices=("libro", "laminas"), default="libro", help="Libro A4 o láminas horizontales 16:9.")
    p.add_argument("--salida", type=Path, help="Ruta del PDF (predeterminado: <formato>-<edición>.pdf).")
    p.add_argument("--html", action="store_true", help="Conservar también el HTML autocontenido junto al PDF.")
    p.add_argument("--renderizar", action="store_true", help="Volver a renderizar todos los QMD con Quarto antes de armar el libro.")
    p.add_argument("--url-base", help="URL pública de la edición, para demos, enlaces e imágenes externas.")
    p.add_argument("--chromium", help="Ruta opcional a un ejecutable de Chromium.")
    args = p.parse_args()
    edicion = args.edicion.resolve()
    archivos = capitulos(edicion, args.renderizar)
    salida = (args.salida or Path(f"{args.formato}-{edicion.name}.pdf")).resolve()
    if salida.suffix.lower() != ".pdf":
        p.error("--salida debe tener extensión .pdf")
    base = (args.url_base or SITIO + edicion.name).rstrip("/") + "/"
    with TemporaryDirectory() as directorio:
        temp = Path(directorio)
        with sync_playwright() as pw:
            browser = pw.chromium.launch(executable_path=args.chromium)
            pagina = browser.new_page(viewport={"width": 1440, "height": 900})
            resultado = libro(archivos, edicion, base, temp, pagina)
            browser.close()
        intermedio = temp / "libro.html"
        intermedio.write_text(resultado, encoding="utf-8")
        imprimir(intermedio, salida, args.chromium, args.formato, salida.with_suffix(".html") if args.html else None)
    print(salida)


if __name__ == "__main__":
    main()

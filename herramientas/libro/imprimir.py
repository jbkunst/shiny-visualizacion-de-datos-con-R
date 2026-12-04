"""Impresión de los formatos de lectura con Chromium."""

from io import BytesIO
from pathlib import Path
from tempfile import TemporaryDirectory

from playwright.sync_api import sync_playwright
from pypdf import PdfReader

AQUI = Path(__file__).resolve().parent


def paginas_de_capitulos(contenido: bytes, capitulos: list[str]) -> dict[str, int]:
    lector = PdfReader(BytesIO(contenido))
    destinos = {nombre.lstrip("/"): destino for nombre, destino in lector.named_destinations.items()}
    folios = {}
    for capitulo in capitulos:
        if capitulo not in destinos:
            raise ValueError(f"Falta el destino del índice en el PDF: {capitulo}")
        posicion = lector.get_destination_page_number(destinos[capitulo])
        if posicion < 0:
            raise ValueError(f"No se pudo localizar en el PDF: {capitulo}")
        folios[capitulo] = posicion + 1
    return folios


def esperar_recursos(pagina):
    faltantes = pagina.evaluate("""async () => {
        await document.fonts.ready;
        const faltantes = [];
        for (const imagen of document.images) {
            if (imagen.complete && imagen.naturalWidth > 0) continue;
            imagen.loading = "eager";
            try {
                await imagen.decode();
            } catch {
                faltantes.push(imagen.alt || imagen.getAttribute("src")?.slice(0, 100) || "img");
            }
        }
        return faltantes;
    }""")
    if faltantes:
        raise ValueError("No se pudieron imprimir estas imágenes: " + ", ".join(faltantes))


def componer_laminas(pagina):
    pagina.add_style_tag(content=(AQUI / "laminas.css").read_text(encoding="utf-8"))
    # Las funciones solo intervienen en la compilación. El HTML de entrega queda estático.
    for nombre in ("ejemplos", "fragmentos", "paginar"):
        script = pagina.add_script_tag(content=(AQUI / f"{nombre}.js").read_text(encoding="utf-8"))
        script.evaluate("elemento => elemento.remove()")
    pagina.evaluate("() => window.prepararEjemplosLaminas(document)")
    esperar_recursos(pagina)
    return pagina.evaluate("() => window.paginarLaminas()")


def imprimir(html: Path, pdf: Path, chromium: str | None = None, formato="libro", html_salida=None) -> None:
    """Genera el PDF y, opcionalmente, su versión HTML de lectura."""
    horizontal = formato == "laminas"
    with sync_playwright() as playwright:
        with playwright.chromium.launch(executable_path=chromium) as navegador:
            pagina = navegador.new_page(offline=True, viewport={"width": 1280, "height": 720})
            pagina.emulate_media(media="print")
            pagina.goto(html.resolve().as_uri(), wait_until="load")
            esperar_recursos(pagina)
            capitulos = pagina.locator("main > .capitulo").evaluate_all("nodos => nodos.map(n => n.id)")
            maquetacion = componer_laminas(pagina) if horizontal else None
            opciones = dict(prefer_css_page_size=True, print_background=True, tagged=True, outline=True)
            contenido = pagina.pdf(**opciones)
            if horizontal:
                lector = PdfReader(BytesIO(contenido))
                folios = paginas_de_capitulos(contenido, capitulos)
                if len(lector.pages) != maquetacion["paginas"] or folios != maquetacion["capitulos"]:
                    raise ValueError("El PDF impreso no coincide con las láminas o el índice.")
                if any(abs(float(p.mediabox.width / p.mediabox.height) - 16/9) > .005 for p in lector.pages):
                    raise ValueError("La impresión no respetó el formato horizontal 16:9.")
            elif capitulos:
                folios = paginas_de_capitulos(contenido, capitulos)
                entradas = pagina.locator(".pagina-indice[data-capitulo]")
                entradas.evaluate_all("""(nodos, folios) => {
                    for (const n of nodos) n.textContent = folios[n.dataset.capitulo];
                }""", folios)
                contenido = pagina.pdf(**opciones)
                if folios != paginas_de_capitulos(contenido, capitulos):
                    raise ValueError("La paginación cambió al numerar el índice.")
            if html_salida is not None:
                html_final = pagina.content() if horizontal else html.read_text(encoding="utf-8")

    pdf.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=pdf.parent) as temporal:
        ruta_temporal = Path(temporal) / pdf.name
        ruta_temporal.write_bytes(contenido)
        if html_salida is not None:
            copia = ruta_temporal.with_suffix(".html")
            copia.write_text(html_final, encoding="utf-8")
            copia.replace(html_salida)
        ruta_temporal.replace(pdf)

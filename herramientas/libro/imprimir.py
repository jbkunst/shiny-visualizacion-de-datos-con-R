"""Impresión del HTML de lectura con Chromium."""

from io import BytesIO
from pathlib import Path
from tempfile import TemporaryDirectory

from playwright.sync_api import sync_playwright
from pypdf import PdfReader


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


def imprimir(html: Path, pdf: Path, chromium: str | None = None) -> None:
    """Genera un PDF A4 con texto seleccionable, enlaces y marcadores."""
    with sync_playwright() as playwright:
        with playwright.chromium.launch(executable_path=chromium) as navegador:
            pagina = navegador.new_page(offline=True)
            pagina.emulate_media(media="print")
            pagina.goto(html.resolve().as_uri(), wait_until="load")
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
            opciones = dict(
                format="A4", prefer_css_page_size=True, print_background=True,
                tagged=True, outline=True,
            )
            contenido = pagina.pdf(**opciones)
            entradas = pagina.locator(".pagina-indice[data-capitulo]")
            capitulos = entradas.evaluate_all("nodos => nodos.map(n => n.dataset.capitulo)")
            if capitulos:
                folios = paginas_de_capitulos(contenido, capitulos)
                entradas.evaluate_all("""(nodos, folios) => {
                    for (const n of nodos) n.textContent = folios[n.dataset.capitulo];
                }""", folios)
                contenido = pagina.pdf(**opciones)
                if folios != paginas_de_capitulos(contenido, capitulos):
                    raise ValueError("La paginación cambió al numerar el índice.")

    pdf.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=pdf.parent) as temporal:
        ruta_temporal = Path(temporal) / "libro.pdf"
        ruta_temporal.write_bytes(contenido)
        ruta_temporal.replace(pdf)

"""Reúne pasos contiguos de Reveal sin repetir el código acumulado en cada paso."""

from difflib import SequenceMatcher
from itertools import groupby
import re
from textwrap import dedent

from bs4 import Tag


def _texto_codigo(pre):
    return dedent(pre.get_text().strip("\n")).splitlines()


def _balance(lineas):
    # Los ejemplos de R y Python usan las mismas parejas de delimitadores.
    texto = "\n".join(lineas)
    texto = re.sub(r'''"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|#[^\n]*''', "", texto)
    return sum(c in "([{" for c in texto) - sum(c in ")]}" for c in texto)


def _version_anterior(lineas, posteriores):
    """Selecciona las líneas que cambian o desaparecen en la versión más parecida."""
    comparaciones = [SequenceMatcher(None, lineas, otra, autojunk=False)
                     for otra in posteriores]
    if not comparaciones:
        return [lineas]
    pareja = max(comparaciones, key=lambda comparacion: comparacion.ratio())
    if pareja.ratio() < 0.50:
        return [lineas]  # Dos ejemplos distintos se leen completos.

    rangos = []
    for accion, inicio, fin, _, _ in pareja.get_opcodes():
        if accion not in ("replace", "delete") or not any(s.strip() for s in lineas[inicio:fin]):
            continue
        # Mantén los argumentos que continúan en la línea siguiente y los cierres.
        # Así, por ejemplo, una llamada a plot() conserva también sus etiquetas.
        for siguiente in lineas[fin:]:
            cierre = siguiente.strip() and all(c in "})],;" for c in siguiente.strip())
            if not (cierre or lineas[fin - 1].rstrip().endswith(",")):
                break
            if _balance(lineas[inicio:fin]) <= 0:
                break
            fin += 1
        if rangos and inicio <= rangos[-1][1]:
            rangos[-1] = (rangos[-1][0], fin)
        else:
            rangos.append((inicio, fin))
    return [lineas[inicio:fin] for inicio, fin in rangos]


def _abreviar_codigo(pasos):
    posteriores = []
    for _, paso in reversed(pasos):
        bloques = [pre for pre in paso.find_all("pre") if not pre.find_parent(
            class_=["codigo-anotado", "secuencia-codigo", "salida-codigo", "ventana-codigo"])]
        actuales = [_texto_codigo(pre) for pre in bloques]
        for pre, lineas in zip(bloques, actuales):
            partes = _version_anterior(lineas, posteriores)
            if partes == [lineas]:
                continue
            for parte in partes:
                extracto = Tag(name="pre", attrs={"class": ["extracto-codigo"]})
                codigo = Tag(name="code")
                codigo.string = dedent("\n".join(parte)).strip("\n")
                extracto.append(codigo)
                pre.insert_before(extracto)
            pre.decompose()
        posteriores.extend(actuales)


def _clave(par):
    original, seccion = par
    titulo = seccion.find("h2", recursive=False)
    if titulo is None:
        return (None, id(seccion))
    return (titulo.get_text(" ", strip=True), original.get("data-auto-animate-id"))


def agrupar(secciones):
    """Agrupa títulos sucesivos, conservando los destinos internos de cada lámina."""
    resultado = []
    for (_, animacion), pares in groupby(secciones, key=_clave):
        pasos = list(pares)
        primero = pasos[0][1]
        if len(pasos) > 1:
            if animacion or all(raw.has_attr("data-auto-animate") for raw, _ in pasos):
                _abreviar_codigo(pasos)
            for _, paso in pasos[1:]:
                titulo = paso.find("h2", recursive=False)
                if titulo.has_attr("id") and titulo["id"] != paso.get("id"):
                    titulo.replace_with(Tag(name="span", attrs={"id": titulo["id"]}))
                else:
                    titulo.decompose()
                paso.name = "div"
                paso["class"] = ["paso"]
                primero.append(paso)
        resultado.append(primero)
    return resultado

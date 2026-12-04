"""Representaciones de lectura de las extensiones de código de Quarto."""

import json
import re

from bs4 import BeautifulSoup


def _etiqueta(soup, texto, clase):
    p = soup.new_tag("p", attrs={"class": clase})
    p.string = texto
    return p


def _bloque(soup, codigo, lenguaje=None):
    pre = soup.new_tag("pre")
    code = soup.new_tag("code")
    if lenguaje:
        code["class"] = [f"language-{lenguaje}"]
    code.string = codigo
    pre.append(code)
    return pre


def _anotaciones(visor, soup):
    original = visor.find("pre")
    if original is None:
        raise ValueError("El visor codeblock no contiene el código fuente.")
    # Pandoc separa las líneas con saltos reales y deja vacíos los enlaces de numeración.
    lineas = original.get_text().split("\n")
    fin_a_notas = {}
    for nota in visor.select(".cb-note"):
        inicio, fin = int(nota["data-first"]), int(nota["data-last"])
        if not 1 <= inicio <= fin <= len(lineas):
            raise ValueError(f"Anotación {inicio}–{fin} fuera del rango de {len(lineas)} líneas.")
        etiqueta = f"Línea {inicio}" if inicio == fin else f"Líneas {inicio}–{fin}"
        texto = nota.get_text(" ", strip=True)
        fin_a_notas.setdefault(fin, []).append(f"{etiqueta}. {texto}")

    resultado = soup.new_tag("div", attrs={"class": "codigo-anotado"})
    titulo = visor.select_one(".file, .cb-title")
    if titulo:
        resultado.append(_etiqueta(soup, titulo.get_text(" ", strip=True), "nombre-archivo"))
    inicio = 0
    for fin in sorted(set(fin_a_notas) | {len(lineas)}):
        resultado.append(_bloque(soup, "\n".join(lineas[inicio:fin])))
        for texto in fin_a_notas.get(fin, []):
            resultado.append(_etiqueta(soup, texto, "nota-codigo"))
        inicio = fin
    visor.replace_with(resultado)


def _flipbook(visor, soup):
    libro = json.loads(visor["data-book"])
    # El hermano contiene las mismas instrucciones acumuladas para cada paso de Reveal.
    duplicados = visor.find_next_sibling()
    if duplicados and "fb-source-steps" in duplicados.get("class", []):
        duplicados.decompose()

    resultado = soup.new_tag("div", attrs={"class": "secuencia-codigo"})
    if libro.get("code_title"):
        resultado.append(_etiqueta(soup, libro["code_title"], "nombre-archivo"))
    pendientes = []
    salida_anterior = None
    for paso in libro["steps"]:
        pendientes.append(paso["code"])
        salida = paso["output"]
        if salida is None or salida == salida_anterior:
            continue
        resultado.append(_bloque(soup, "".join(pendientes).strip("\n"), libro.get("language")))
        pendientes.clear()
        salida_anterior = salida
        panel = soup.new_tag("div", attrs={"class": "salida-codigo"})
        if libro.get("output_title"):
            panel.append(_etiqueta(soup, libro["output_title"], "nombre-salida"))
        contenido = BeautifulSoup(libro["outputs"][salida], "html.parser")
        for hijo in list(contenido.contents):
            panel.append(hijo.extract())
        resultado.append(panel)
    final = "".join(pendientes).strip("\n")
    if final:
        resultado.append(_bloque(soup, final, libro.get("language")))
    visor.replace_with(resultado)


def _destacar_lineas(bloque):
    rangos = bloque["data-code-line-numbers"]
    # Una página impresa puede mostrar los rangos de los distintos avances a la vez.
    code = bloque.find("code")
    if code is None:
        return
    lineas = code.find_all("span", recursive=False)
    for rango in re.split(r"[,|]", rangos):
        limites = re.fullmatch(r"(\d+)(?:\s*-\s*(\d+))?", rango.strip())
        if limites:
            inicio = int(limites[1])
            fin = int(limites[2] or limites[1])
            for linea in lineas[max(inicio - 1, 0):fin]:
                if "linea-destacada" not in linea.get("class", []):
                    linea["class"] = [*linea.get("class", []), "linea-destacada"]


def _anatomia(bloque, soup, vistos):
    # Los números proceden de data-app-marks, la misma selección que usa app-code.js.
    code = bloque.select_one("pre > code")
    if code is None:
        return
    lineas = code.find_all("span", recursive=False)
    marcas = set()
    for token in bloque["data-app-marks"].split():
        numero = token.partition(":")[0]
        if numero.isdecimal() and 1 <= int(numero) <= len(lineas):
            marcas.add(int(numero) - 1)
    if not marcas:
        return
    listado = code.get_text()
    for i in marcas:
        lineas[i]["class"] = [*lineas[i].get("class", []), "linea-destacada"]
    if listado not in vistos:
        vistos.add(listado)
        return

    # Una llamada repartida en varias líneas debe conservar sus argumentos.
    mostrar = marcas.copy()
    for i in marcas:
        texto = lineas[i].get_text().rstrip()
        if i + 1 in marcas or not texto.endswith((",", "(", "{")):
            continue
        sangria = len(texto) - len(texto.lstrip())
        for j in range(i + 1, len(lineas)):
            siguiente = lineas[j].get_text().rstrip()
            if not siguiente:
                continue
            if len(siguiente) - len(siguiente.lstrip()) <= sangria:
                break
            mostrar.update(range(i + 1, j + 1))
            if not texto.endswith(",") or not siguiente.endswith(","):
                break

    extracto = soup.new_tag("div", attrs={"class": "extracto-app"})
    for i in sorted(mostrar):
        if i - 1 in mostrar:
            continue
        fin = i
        while fin + 1 in mostrar:
            fin += 1
        etiqueta = f"Línea {i + 1}" if i == fin else f"Líneas {i + 1}–{fin + 1}"
        extracto.append(_etiqueta(soup, etiqueta, "nombre-archivo"))
        pre = soup.new_tag("pre")
        parte = soup.new_tag("code")
        for j in range(i, fin + 1):
            if j != i:
                parte.append("\n")
            parte.append(lineas[j].extract())
        pre.append(parte)
        extracto.append(pre)
    bloque.replace_with(extracto)


def convertir_codigo(nodo, soup, listados_marcados):
    """Convierte el código de una sección Reveal a HTML estático en el mismo árbol."""
    for visor in nodo.select(".flipbook[data-book]"):
        _flipbook(visor, soup)
    for visor in nodo.select(".cb-viewer"):
        _anotaciones(visor, soup)
    for ventana in nodo.select(".codewindow"):
        rotulo = ventana.find("p", recursive=False)
        titulo = ventana.get("name") or (rotulo.get_text(" ", strip=True) if rotulo else None)
        if rotulo:
            rotulo.decompose()
        if titulo:
            ventana.insert(0, _etiqueta(soup, titulo, "nombre-archivo"))
        ventana["class"] = ["ventana-codigo"]
    for bloque in nodo.select("[data-code-line-numbers]"):
        _destacar_lineas(bloque)
    for bloque in nodo.select("[data-app-marks]"):
        _anatomia(bloque, soup, listados_marcados)

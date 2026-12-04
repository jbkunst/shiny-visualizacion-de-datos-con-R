// Divide el HTML de lectura sin convertir el código a imágenes. Cada posible
// corte se evalúa al final de una línea, respetando las expresiones y las notas.
window.fragmentosCodigo = (() => {
  const selector = "pre, div.sourceCode, .codigo-anotado, .ventana-codigo, .extracto-app";

  function lineasDOM(raiz) {
    const lineas = [document.createDocumentFragment()];
    const ancestros = [];
    let padre = lineas[0];
    function recorrer(nodo) {
      if (nodo.nodeType === Node.TEXT_NODE) {
        nodo.textContent.split("\n").forEach((texto, i) => {
          if (i) {
            padre = document.createDocumentFragment();
            lineas.push(padre);
            for (const ancestro of ancestros) {
              const copia = ancestro.cloneNode(false);
              copia.removeAttribute("id");
              padre.append(copia);
              padre = copia;
            }
          }
          if (texto) padre.append(texto);
        });
      } else if (nodo.nodeType === Node.ELEMENT_NODE) {
        const copia = nodo.cloneNode(false);
        padre.append(copia);
        padre = copia;
        ancestros.push(nodo);
        for (const hijo of nodo.childNodes) recorrer(hijo);
        ancestros.pop();
        padre = padre.parentNode;
      }
    }
    for (const hijo of raiz.childNodes) recorrer(hijo);
    return lineas;
  }

  // Preferir la salida de una función o llamada, dejar su comentario de cabecera
  // con el cuerpo y no cortar una cadena, una tubería ni una lista de argumentos.
  function costesDeCorte(lineas, limite) {
    let comilla = "";
    const abiertos = [], llamadas = Array(lineas.length + 1).fill(0);
    const costos = [0];
    for (let i = 0; i < lineas.length; i++) {
      const actual = lineas[i].textContent;
      const siguiente = lineas[i + 1]?.textContent || "";
      let limpio = "";
      for (let j = 0; j < actual.length; j++) {
        const c = actual[j];
        if (comilla) {
          if (c === "\\") j++;
          else if (c === comilla) comilla = "";
        } else if (c === "#") {
          break;
        } else if (c === "'" || c === '"' || c === "`") {
          comilla = c;
          limpio += "x";
        } else {
          limpio += c;
          if ("([{".includes(c)) abiertos.push(i);
          if (")]}".includes(c) && abiertos.length) {
            const inicio = abiertos.pop();
            // Una llamada que cabe entera, por ejemplo addCircleMarkers(...),
            // tiene prioridad sobre repartir sus argumentos en dos grupos.
            if (i - inicio < limite) {
              for (let k = inicio + 1; k <= i; k++) llamadas[k] += 70;
            }
          }
        }
      }
      let costo = abiertos.length * 8;
      if (comilla || /(?:[(\[{,=:+]|<-|\\)\s*$/.test(limpio)) costo += 15;
      if (/^\s*#/.test(actual)) costo += 12;
      if (!siguiente.trim() || /^\s*#/.test(siguiente)) costo -= 2;
      if (!actual.trim()) costo -= 3;
      // La sangría identifica también el cuerpo de un def en Python.
      if (siguiente.trim()) costo += Math.min(8, siguiente.search(/\S/)) * .45;
      costos.push(costo);
    }
    return costos.map((costo, k) => costo + llamadas[k]);
  }

  function cortes(lineas, notas, limite) {
    const n = lineas.length;
    const bordes = costesDeCorte(lineas, limite);
    // Los cierres pertenecen a la llamada anterior, incluso si el formateador
    // los deja en su propia línea, por ejemplo «),» o «) |>».
    const cierre = Array(n + 1).fill(false);
    for (let k = n - 1; k >= 0; k--) {
      const texto = lineas[k].textContent.trim();
      cierre[k] = texto ? /^[)\]}]/.test(texto) : cierre[k + 1];
    }
    const costo = Array(n + 1).fill(Infinity);
    const anterior = Array(n + 1).fill(-1);
    costo[0] = 0;
    for (const nota of notas) {
      // Los índices son de base cero y el extremo derecho es exclusivo.
      for (let k = Math.max(1, nota.desde + 1); k < nota.hasta; k++) {
        if (nota.hasta - nota.desde <= limite) bordes[k] += 60;
      }
      bordes[nota.hasta] -= 3;
    }
    for (let ini = 0; ini < n; ini++) {
      let maxFin = Math.min(n, ini + limite);
      while (cierre[maxFin]) maxFin++;
      for (let fin = ini + 1; fin <= maxFin; fin++) {
        if (cierre[fin]) continue;
        const longitud = fin - ini;
        const pesoNotas = notas.filter(nota => ini < nota.hasta && nota.hasta <= fin)
          .reduce((suma, nota) => suma + 1 + Math.ceil(nota.nodo.textContent.length / 76), 0);
        const filas = longitud + pesoNotas;
        const espacio = Math.max(0, (limite - filas) / limite);
        let propuesta = costo[ini] + 7 + 3 * espacio ** 2 + 2 * Math.max(0, filas - limite);
        if (fin < n) propuesta += Math.max(0, bordes[fin]);
        if (propuesta < costo[fin]) {
          costo[fin] = propuesta;
          anterior[fin] = ini;
        }
      }
    }
    const grupos = [];
    for (let fin = n; fin > 0; fin = anterior[fin]) grupos.push([anterior[fin], fin]);
    return grupos.reverse();
  }

  function bloque(pre, lineas, inicio, fin) {
    const copia = pre.cloneNode(false);
    const codigo = pre.querySelector(":scope > code");
    const destino = codigo ? codigo.cloneNode(false) : copia;
    if (codigo) copia.append(destino);
    for (let i = inicio; i < fin; i++) {
      if (i > inicio) destino.append("\n");
      destino.append(lineas[i].cloneNode(true));
    }
    return copia;
  }

  function anotados(elemento, limite) {
    const nombre = elemento.querySelector(":scope > .nombre-archivo");
    const original = elemento.querySelector(":scope > pre");
    if (!original) return [elemento.cloneNode(true)];
    const lineas = [], notas = [];
    const primera = Number(elemento.dataset.lineaInicial || 1);
    for (const hijo of elemento.children) {
      if (hijo.matches("pre")) {
        lineas.push(...lineasDOM(hijo.querySelector(":scope > code") || hijo));
      } else if (hijo.matches(".nota-codigo")) {
        const referencia = hijo.textContent.match(/^L[ií]neas?\s+(\d+)(?:\s*[–-]\s*(\d+))?/i);
        const desde = referencia ? Number(referencia[1]) - primera : lineas.length - 1;
        const hasta = referencia ? Number(referencia[2] || referencia[1]) - primera + 1 : lineas.length;
        notas.push({desde: Math.max(0, desde), hasta: Math.min(lineas.length, hasta), nodo: hijo});
      }
    }
    return cortes(lineas, notas, limite).map(([ini, fin]) => {
      const grupo = elemento.cloneNode(false);
      grupo.dataset.lineaInicial = primera + ini;
      if (nombre) grupo.append(nombre.cloneNode(true));
      grupo.append(bloque(original, lineas, ini, fin));
      for (const nota of notas) {
        if (ini < nota.hasta && nota.hasta <= fin) grupo.append(nota.nodo.cloneNode(true));
      }
      return grupo;
    });
  }

  function otros(elemento, limite) {
    const bloques = elemento.matches("pre") ? [elemento] : Array.from(elemento.querySelectorAll("pre"));
    if (!bloques.length) return [elemento.cloneNode(true)];
    return bloques.flatMap(pre => {
      const lineas = lineasDOM(pre.querySelector(":scope > code") || pre);
      return cortes(lineas, [], limite).map(([ini, fin]) => {
        let parte = bloque(pre, lineas, ini, fin);
        for (let actual = pre; actual !== elemento; actual = actual.parentElement) {
          const padre = actual.parentElement.cloneNode(false);
          const rotulo = actual.previousElementSibling;
          if (rotulo?.matches(".nombre-archivo")) padre.append(rotulo.cloneNode(true));
          padre.append(parte);
          parte = padre;
        }
        return parte;
      });
    });
  }

  return (elemento, maxLineas = 15) => {
    if (!elemento.matches(selector)) return null;
    const limite = Math.max(1, Math.floor(maxLineas));
    const resultado = elemento.matches(".codigo-anotado")
      ? anotados(elemento, limite) : otros(elemento, limite);
    // Los envoltorios pueden repetirse, pero cada destino de enlace es único.
    const ids = new Set();
    for (const pieza of resultado) {
      for (const nodo of [pieza, ...pieza.querySelectorAll("[id]")]) {
        if (!nodo.id) continue;
        if (ids.has(nodo.id)) nodo.removeAttribute("id");
        else ids.add(nodo.id);
      }
    }
    return resultado;
  };
})();

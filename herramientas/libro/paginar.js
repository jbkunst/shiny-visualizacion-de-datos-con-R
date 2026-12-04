// El navegador mide los bloques con la misma tipografía y ancho con que los imprime.
window.paginarLaminas = function paginarLaminas() {
  const fuente = document.querySelector("main");
  const portada = fuente.querySelector(".portada");
  const indice = fuente.querySelector(".indice");
  const capitulos = Array.from(fuente.querySelectorAll(":scope > .capitulo"));
  const destino = document.createElement("main");
  destino.className = "laminario";
  fuente.replaceWith(destino);
  const paginas = [];
  const paginasCapitulos = {};
  const curso = portada.querySelector("h1").textContent.trim();

  function crear(tag, clase, texto) {
    const el = document.createElement(tag);
    if (clase) el.className = clase;
    if (texto) el.textContent = texto;
    return el;
  }

  function pagina(contexto, titulo, clase = "") {
    const lamina = crear("section", "lamina " + clase);
    const encabezado = crear("header", "lamina-meta", contexto);
    const h = crear(clase.includes("lamina-portada") ? "h1" : "h2", "lamina-titulo");
    if (typeof titulo === "string") {
      h.textContent = titulo;
    } else {
      for (const n of titulo.childNodes) h.append(n.cloneNode(true));
      h.querySelectorAll("[id]").forEach(e => e.removeAttribute("id"));
    }
    const cuerpo = crear("div", "lamina-cuerpo");
    const flujo = crear("div", "lamina-flujo");
    cuerpo.append(flujo);
    const pie = crear("footer", "lamina-pie");
    const nombre = crear("span", "lamina-curso", curso);
    const nav = crear("nav", "lamina-navegacion");
    if (paginas.length) {
      const link = crear("a", "", "Índice");
      link.setAttribute("href", "#indice");
      nav.append(link);
    }
    nav.append(crear("span", "folio"));
    pie.append(nombre, nav);
    lamina.append(encabezado, h, cuerpo, pie);
    destino.append(lamina);
    const p = { lamina, encabezado, cuerpo, flujo, nav };
    paginas.push(p);
    return p;
  }

  function cabe(p) {
    if (p.flujo.offsetHeight > p.cuerpo.clientHeight + 1 ||
        p.flujo.scrollWidth > p.cuerpo.clientWidth + 1) return false;
    return Array.from(p.flujo.querySelectorAll("pre")).every(pre =>
      !pre.clientWidth || pre.scrollWidth <= pre.clientWidth + 1);
  }

  function encajar(p) {
    if (cabe(p)) return true;
    if (p.lamina.classList.contains("lamina-ajustada")) return false;
    p.lamina.classList.add("lamina-ajustada");
    if (cabe(p)) return true;
    p.lamina.classList.remove("lamina-ajustada");
    return false;
  }

  function unidad(nodos) {
    const div = crear("div", "lamina-unidad");
    div.append(...nodos);
    return div;
  }

  // Grillas extensas mantienen su número de columnas; las tablas repiten el encabezado.
  function grupos(el, hijos, tam, contenedor) {
    const partes = [];
    for (let i = 0; i < hijos.length; i += tam) {
      const bloque = el.cloneNode(false);
      if (i) bloque.removeAttribute("id");
      const padre = contenedor ? contenedor(bloque, i) : bloque;
      padre.append(...hijos.slice(i, i + tam));
      partes.push(bloque);
    }
    return partes;
  }

  function dividir(el) {
    const hijos = Array.from(el.children);
    if (el.matches("table")) {
      const filas = Array.from(el.tBodies[0]?.rows || []);
      if (filas.length < 2) return [];
      return grupos(el, filas, Math.ceil(filas.length / 2), (tabla, i) => {
        for (const h of hijos.filter(h => !h.matches("tbody,tfoot"))) {
          const copia = h.cloneNode(true);
          if (i) {
            copia.removeAttribute("id");
            copia.querySelectorAll("[id]").forEach(n => n.removeAttribute("id"));
          }
          tabla.append(copia);
        }
        const contenido = tabla.createTBody();
        if (el.tFoot && i) tabla.append(el.tFoot.cloneNode(true));
        return contenido;
      });
    }
    if (el.matches("ol,ul,.galeria-componentes,.ejemplos-componentes,.ayudas-ames-grid")) {
      if (hijos.length < 2) return [];
      const partes = grupos(el, hijos, Math.ceil(hijos.length / 2));
      if (el.matches("ol")) partes[1].start = (el.start || 1) + partes[0].children.length;
      return partes;
    }
    if (el.matches("pre,.sourceCode,.codigo-anotado,.ventana-codigo,.extracto-app")) {
      for (const max of [14, 9, 5, 2, 1]) {
        const partes = window.fragmentosCodigo(el, max);
        if (partes?.length > 1) return partes;
      }
    }
    if (el.matches("div,section,article,aside,blockquote,li") && hijos.length) {
      // Un contenedor con texto intercalado (por ejemplo una etiqueta) se conserva entero.
      if (Array.from(el.childNodes).some(n => n.nodeType === Node.TEXT_NODE && n.textContent.trim())) return [];
      return hijos;
    }
    return [];
  }

  // Una explicación corta puede acompañar al ejemplo de la página contigua.
  // Ensayamos las dos disposiciones con los nodos reales y aceptamos solo la que cabe.
  function reunirBreves(primera) {
    for (let i = primera + 1; i < paginas.length; i++) {
      const a = paginas[i - 1], b = paginas[i];
      const corta = p => !p.flujo.querySelector("pre,img,svg,table") && p.flujo.offsetHeight < 148;
      if (!corta(a) && !corta(b)) continue;
      const textoPrimero = corta(a);
      const parrafosA = Array.from(a.flujo.children);
      const parrafosB = Array.from(b.flujo.children);
      const borrar = () => {
        b.lamina.remove();
        paginas.splice(i, 1);
        i--;
      };
      a.flujo.append(...parrafosB);
      if (encajar(a)) { borrar(); continue; }
      const par = crear("div", "lamina-columnas lamina-explicacion");
      par.style.gridTemplateColumns = textoPrimero ? "minmax(0,1fr) minmax(0,1.85fr)" : "minmax(0,1.85fr) minmax(0,1fr)";
      par.append(unidad(parrafosA), unidad(parrafosB));
      a.flujo.replaceChildren(par);
      if (encajar(a)) { borrar(); continue; }
      a.flujo.replaceChildren(...parrafosA);
      b.flujo.append(...parrafosB);

      // Si el código llena la página, reparte sus expresiones para que la explicación
      // acompañe el inicio o el final del bloque y se conserve el orden de lectura.
      const ejemplo = textoPrimero ? b : a;
      const breve = textoPrimero ? a : b;
      const pre = ejemplo.flujo.querySelector("pre");
      if (!pre || pre.textContent.trim() !== ejemplo.flujo.textContent.trim()) continue;
      const original = pre.closest("div.sourceCode") || pre;
      const partes = window.fragmentosCodigo(original, Math.ceil(pre.textContent.split("\n").length / 2));
      if (!partes || partes.length < 2) continue;
      const marcador = document.createComment("");
      original.replaceWith(marcador, ...partes);
      if (textoPrimero) breve.flujo.append(partes[0]);
      else breve.flujo.prepend(partes.at(-1));
      if (!encajar(breve) || !encajar(ejemplo)) {
        partes.forEach(parte => parte.remove());
        marcador.replaceWith(original);
      } else {
        marcador.remove();
      }
    }
  }

  function unidades(seccion, heading) {
    const resultado = [];
    let inicial = [];
    function cerrar() {
      if (inicial.length) {
        resultado.push(unidad(inicial));
        inicial = [];
      }
    }
    for (const nodo of Array.from(seccion.children)) {
      if (nodo === heading) continue;
      if (nodo.matches(".paso")) {
        cerrar();
        resultado.push(nodo);
      } else {
        inicial.push(nodo);
      }
    }
    cerrar();
    return resultado;
  }

  function preservaIds(ids, lamina) {
    // Los envoltorios y títulos descartados pueden ser el destino de un enlace en otro capítulo.
    for (const id of ids.filter(id => !document.getElementById(id))) {
      const ancla = crear("span", "destino-lamina");
      ancla.id = id;
      lamina.querySelector(".lamina-meta").append(ancla);
    }
  }

  const inicio = pagina(portada.querySelector(".edicion")?.textContent, curso,
                         "lamina-portada lamina-indice");
  const firma = portada.querySelector(".autor");
  if (firma) inicio.flujo.append(firma);
  inicio.flujo.append(indice);
  for (const cap of capitulos) {
    const cabecera = cap.querySelector(".cabecera-capitulo");
    const etiqueta = cabecera.querySelector(".numero-capitulo").textContent;
    const tema = cabecera.querySelector("h1").textContent;
    const apertura = pagina(etiqueta, tema, "lamina-portada lamina-capitulo");
    apertura.lamina.id = cap.id;
    paginasCapitulos[cap.id] = paginas.length;
    const secciones = Array.from(cap.querySelectorAll(":scope > .seccion"));
    for (const sec of secciones) {
      const heading = sec.querySelector(":scope > h2");
      if (!heading) continue;
      const ids = [sec.id, ...Array.from(sec.querySelectorAll("[id]"), n => n.id)].filter(Boolean);
      const contenido = Array.from(sec.children).filter(n => n !== heading);
      if (contenido.length === 1 && contenido[0].matches(".enlace-demo") &&
          paginas.at(-1) !== apertura) {
        const anterior = paginas.at(-1);
        for (const a of contenido[0].querySelectorAll("a")) anterior.nav.prepend(a);
        preservaIds(ids, anterior.lamina);
        continue;
      }

      const primera = paginas.length;
      const contexto = etiqueta + " · " + tema;
      const nueva = () => {
        const p = pagina(contexto, heading);
        for (const [href, etiqueta] of [[sec.dataset.codigo, "Ver código"], [sec.dataset.demo, "Abrir la app"]]) {
          if (href) {
            const enlace = crear("a", "", etiqueta);
            enlace.setAttribute("href", href);
            p.nav.prepend(enlace);
          }
        }
        return p;
      };
      let actual = nueva();
      actual.lamina.id = sec.id;
      const cola = unidades(sec, heading);
      while (cola.length) {
        const bloque = cola.shift();
        // Un ancla vacía ocupa cero espacio y puede acompañar al siguiente bloque.
        const yaHabia = Boolean(actual.flujo.querySelector("pre, img, svg") || actual.flujo.textContent.trim());
        actual.flujo.append(bloque);
        if (encajar(actual)) continue;
        bloque.remove();
        if (yaHabia) {
          actual = nueva();
          actual.flujo.append(bloque);
          if (encajar(actual)) continue;
          bloque.remove();
        }
        const partes = dividir(bloque);
        if (!partes.length) {
          throw new Error("No cabe «" + heading.textContent.trim() + "» (" +
                          bloque.localName + "." + bloque.className + "): " +
                          bloque.textContent.trim().slice(0, 90));
        }
        cola.unshift(...partes);
      }
      reunirBreves(primera);
      const conjunto = paginas.slice(primera);
      conjunto.forEach((p, i) => {
        if (i > 0) {
          const titulo = p.lamina.querySelector(".lamina-titulo");
          const continuacion = crear("p", "lamina-titulo");
          continuacion.append(...titulo.childNodes);
          titulo.replaceWith(continuacion);
        }
        if (conjunto.length > 1) {
          p.encabezado.append(crear("span", "lamina-parte", (i + 1) + " / " + conjunto.length));
        }
      });
      preservaIds(ids, conjunto[0].lamina);
    }
  }
  destino.querySelectorAll(".pagina-indice").forEach(el => {
    el.textContent = paginasCapitulos[el.dataset.capitulo] || "";
  });
  paginas.forEach((p, i) => {
    p.nav.querySelector(".folio").textContent = (i + 1) + " / " + paginas.length;
    if (!cabe(p)) throw new Error("Desborde en lámina " + (i + 1));
  });
  return { paginas: paginas.length, capitulos: paginasCapitulos };
};

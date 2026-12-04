// Vista de lectura para los flipbooks y para la secuencia de reactividad.
// Cada captura, fragmento de código y anotación procede del capítulo.
window.prepararEjemplosLaminas = async function (raiz = document) {
  function elemento(nombre, clase, texto) {
    const nodo = document.createElement(nombre);
    if (clase) nodo.className = clase;
    if (texto) nodo.textContent = texto;
    return nodo;
  }

  function comentario(vista) {
    const parrafo = vista.querySelector(".comentario-elemento p")?.cloneNode(true);
    if (parrafo?.firstChild?.nodeType !== Node.TEXT_NODE) return null;

    const partes = parrafo.firstChild.textContent.match(/^\s*\d+\s*·\s*([^.]+)\.\s*(.*)$/s);
    if (!partes) return null;
    parrafo.firstChild.textContent = partes[2];
    return { titulo: partes[1], parrafo };
  }

  async function recortar(original) {
    const imagen = original.cloneNode(false);
    // El marco de las capturas del curso señala el detalle que se explica.
    try {
      await original.decode();
      const lienzo = document.createElement("canvas");
      lienzo.width = original.naturalWidth;
      lienzo.height = original.naturalHeight;
      const contexto = lienzo.getContext("2d", { willReadFrequently: true });
      contexto.drawImage(original, 0, 0);

      const pixeles = contexto.getImageData(0, 0, lienzo.width, lienzo.height).data;
      let izquierda = lienzo.width;
      let derecha = -1;
      let arriba = lienzo.height;
      let abajo = -1;
      let conteo = 0;
      for (let i = 0; i < pixeles.length; i += 4) {
        if (pixeles[i] !== 230 || pixeles[i + 1] !== 173 || pixeles[i + 2] !== 22) continue;
        const x = (i / 4) % lienzo.width;
        const y = Math.floor(i / 4 / lienzo.width);
        izquierda = Math.min(izquierda, x);
        derecha = Math.max(derecha, x);
        arriba = Math.min(arriba, y);
        abajo = Math.max(abajo, y);
        conteo++;
      }

      const ancho = derecha - izquierda + 1;
      const alto = abajo - arriba + 1;
      if (ancho < 25 || alto < 18 || conteo < 2 * (ancho + alto)) return imagen;

      const corte = document.createElement("canvas");
      corte.width = ancho;
      corte.height = alto;
      corte.getContext("2d").drawImage(original, izquierda, arriba, ancho, alto, 0, 0, ancho, alto);
      imagen.src = corte.toDataURL();
      await imagen.decode();
    } catch {
      // Un recurso externo puede no permitir la lectura de sus píxeles.
    }
    return imagen;
  }

  // Recortar un intervalo del código con sus mismos colores de sintaxis.
  function textoResaltado(linea, desde, hasta) {
    const trozos = [];
    let posicion = 0;
    for (const nodo of linea.childNodes) {
      const inicio = Math.max(desde - posicion, 0);
      const fin = Math.min(hasta - posicion, nodo.textContent.length);
      if (inicio < fin) {
        const segmento = nodo.cloneNode(false);
        segmento.textContent = nodo.textContent.slice(inicio, fin);
        if (segmento.nodeType === Node.ELEMENT_NODE) segmento.removeAttribute("id");
        trozos.push(segmento);
      }
      posicion += nodo.textContent.length;
    }
    return trozos;
  }

  function comasDelCodigo(linea) {
    const comas = [];
    let posicion = 0;
    let nivel = 0;
    for (const nodo of linea.childNodes) {
      // El texto de un literal pertenece a un span de sintaxis.
      if (nodo.nodeType === Node.TEXT_NODE) {
        for (const [i, caracter] of [...nodo.textContent].entries()) {
          if ("([{".includes(caracter)) nivel++;
          if (")]}".includes(caracter)) nivel--;
          if (caracter === ",") comas.push({ posicion: posicion + i + 1, nivel });
        }
      }
      posicion += nodo.textContent.length;
    }
    return comas;
  }

  function codigo(lineas, nombre, ids) {
    const caja = elemento("div", "ventana-codigo");
    const pre = elemento("pre");
    const contenido = elemento("code");
    caja.append(elemento("p", "nombre-archivo", nombre), pre);
    pre.append(contenido);

    const sangria = lineas[0].textContent.match(/^\s*/)[0].length;
    for (const linea of lineas.filter(el => el.textContent.trim())) {
      const texto = linea.textContent;
      const margen = texto.match(/^\s*/)[0].length;
      const margenRelativo = Math.max(0, margen - sangria);
      const margenContinuacion = nombre.startsWith("Interfaz") ? 2 : 4;
      const base = margenRelativo > 5 ? margenContinuacion : margenRelativo;
      const salida = elemento("span");
      if (ids.has(texto)) salida.id = ids.get(texto);

      let inicio = margen;
      let fin = texto.length;
      let indentacion = base;
      if (linea === lineas.at(-1) && texto.endsWith(",")) fin--;
      const comas = comasDelCodigo(linea);

      while (inicio < fin) {
        let hasta = fin;
        if (fin - inicio + indentacion > 45) {
          // Preferir el corte entre argumentos de la llamada más externa.
          const posibles = comas.filter(c =>
            c.posicion > inicio && c.posicion - inicio + indentacion <= 45);
          const nivelMinimo = Math.min(...posibles.map(c => c.nivel));
          const corte = posibles.filter(c => c.nivel === nivelMinimo).at(-1);
          if (corte) hasta = corte.posicion;
        }
        salida.append(" ".repeat(indentacion), ...textoResaltado(linea, inicio, hasta));
        if (hasta < fin) salida.append("\n");
        inicio = hasta;
        while (inicio < fin && texto[inicio] === " ") inicio++;
        indentacion = margenRelativo > 5 ? base : base + 2;
      }
      if (contenido.childNodes.length) contenido.append("\n");
      contenido.append(salida);
    }
    return caja;
  }

  // Cada paso del flipbook permanece junto a la salida que produjo.
  function anchoTexto(bloque) {
    return Math.max(0, ...bloque.textContent.split("\n").map(linea => linea.length));
  }

  for (const secuencia of raiz.querySelectorAll(".secuencia-codigo")) {
    const nombre = secuencia.querySelector(":scope > .nombre-archivo");
    const salidas = Array.from(secuencia.children).filter(el => el.matches(".salida-codigo"));
    const pares = salidas.filter(el => el.previousElementSibling?.matches("pre"));
    if (!pares.length) continue;

    for (const salida of pares) {
      const pre = salida.previousElementSibling;
      const consola = salida.querySelector("pre");
      const anchoCodigo = anchoTexto(pre);
      const anchoSalida = consola ? anchoTexto(consola) : 0;
      const fraccion = anchoSalida
        ? Math.max(36, Math.min(50, Math.round(100 * anchoCodigo / (anchoCodigo + anchoSalida))))
        : 45;
      const paso = elemento("div", "paso-flipbook");
      if (Math.max(anchoCodigo, anchoSalida) > 72) paso.classList.add("apilado");
      paso.style.setProperty("--col-codigo", fraccion + "%");
      pre.before(paso);

      const vista = elemento("div", "codigo-flipbook");
      if (nombre) {
        const titulo = nombre.cloneNode(true);
        titulo.removeAttribute("id");
        vista.append(titulo);
      }
      vista.append(pre);
      paso.append(vista, salida);
    }
    if (nombre && !secuencia.querySelector(":scope > pre")) nombre.remove();
  }

  for (const seccion of raiz.querySelectorAll(".captura-app[data-input-id]")) {
    const vistas = [...seccion.querySelectorAll(".secuencia-reactiva > .app-vista-imagen")];
    const extractos = [...seccion.querySelectorAll(".extracto-app pre code")];
    if (vistas.length !== 3 || extractos.length !== 2 || vistas.some(v => !v.querySelector("img"))) continue;
    const [inicio, calculo, salida] = vistas.map(comentario);
    if (!inicio || !calculo || !salida) continue;

    const interfaz = [...extractos[0].children];
    const servidor = [...extractos[1].children];
    if (!interfaz[0]?.textContent.includes("sliderInput(")) continue;
    if (!servidor[0]?.textContent.includes("renderPlot({")) continue;

    // Recuperar el cierre de renderPlot() del listado completo de esta misma app.
    const capitulo = seccion.closest(".capitulo");
    let lineasServidor;
    for (const bloque of capitulo.querySelectorAll(".captura-app [data-app-marks] pre code")) {
      if (!(seccion.compareDocumentPosition(bloque) & Node.DOCUMENT_POSITION_PRECEDING)) continue;
      const lineas = [...bloque.children];
      const desde = lineas.findIndex(el => el.textContent === servidor[0].textContent);
      const hasta = lineas.findIndex((el, i) => i > desde && el.textContent.trim() === "})");
      if (desde < 0 || hasta <= desde) continue;
      if (servidor.every((el, i) => el.textContent === lineas[desde + i]?.textContent)) {
        lineasServidor = lineas.slice(desde, hasta + 1);
      }
    }
    if (!lineasServidor) continue;

    const imagenes = await Promise.all(vistas.map(v => recortar(v.querySelector("img"))));
    const ids = new Map([...interfaz, ...servidor]
      .filter(el => el.id && el.textContent.trim())
      .map(el => [el.textContent, el.id]));
    const figuras = imagenes.map((imagen, i) => {
      const figura = elemento("figure");
      const leyenda = elemento("figcaption");
      if (i < 2) {
        leyenda.textContent = i === 0 ? "Al abrir la app" : calculo.titulo;
      } else {
        leyenda.append(...salida.parrafo.childNodes);
      }
      figura.append(imagen, leyenda);
      return figura;
    });

    const secciones = [seccion.cloneNode(false), seccion.cloneNode(false)];
    secciones[1].id = seccion.id + "-resultado";
    const horizonte = calculo.titulo.match(/\b\d+ meses\b/i)?.[0];
    const titulos = [
      seccion.querySelector(".app-subtitulo")?.textContent || inicio.titulo,
      horizonte ? "El gráfico se actualiza al elegir " + horizonte : salida.titulo,
    ];
    const completo = [...capitulo.querySelectorAll(".repaso-codeblock")]
      .find(el => seccion.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING);
    const demo = [...capitulo.querySelectorAll("a.enlace-visual")]
      .filter(el => seccion.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_PRECEDING).at(-1);

    for (const [i, nueva] of secciones.entries()) {
      nueva.classList.add("ejemplo-reactivo");
      nueva.removeAttribute("data-input-id");
      if (demo) nueva.dataset.demo = demo.href;
      if (completo) nueva.dataset.codigo = "#" + completo.id;
      const idea = [inicio, calculo][i].parrafo;
      idea.className = "idea-ejemplo";

      const fila = elemento("div", "app-vista-codigo ejemplo-en-columnas");
      const esInterfaz = i === 0;
      const ventana = esInterfaz
        ? codigo(interfaz, "Interfaz · app.R", ids)
        : codigo(lineasServidor, "Servidor · app.R", ids);
      const imagen = elemento("div", "app-vista-imagen");
      if (esInterfaz) {
        imagen.classList.add("comparacion-controles");
        imagen.append(...figuras.slice(0, 2));
      } else {
        imagen.append(figuras[2]);
      }
      fila.append(ventana, imagen);
      nueva.append(elemento("h2", null, titulos[i]), idea, fila);
    }
    seccion.replaceWith(...secciones);
  }
};

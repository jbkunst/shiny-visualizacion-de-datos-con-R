(() => {
  const introduccion = document.querySelector("#animacion-componentes");
  const miniaturas = document.querySelectorAll("img[data-animacion]");
  if (!introduccion || !miniaturas.length) return;

  const movimientoReducido = matchMedia("(prefers-reduced-motion: reduce)");
  const recursos = new Map();
  const animacion = window.lottie?.loadAnimation({
    container: introduccion,
    renderer: "svg",
    loop: false,
    autoplay: false,
    path: "assets/componentes/animacion.json",
  });

  function cargarGif(url) {
    if (!recursos.has(url)) {
      const descarga = fetch(url, { priority: "low" })
        .then((respuesta) => respuesta.ok ? respuesta.blob() : null)
        .catch(() => null);
      recursos.set(url, descarga);
    }
    return recursos.get(url);
  }

  for (const imagen of miniaturas) {
    const tarjeta = imagen.closest(".componente-miniatura, .ejemplo-componente");
    const portada = imagen.getAttribute("src") ?? imagen.dataset.src;
    let blobUrl;
    let solicitud = 0;

    async function actualizar() {
      const turno = ++solicitud;
      if (movimientoReducido.matches || !tarjeta.matches(":hover, :focus-visible")) {
        if (!blobUrl) return;
        imagen.src = portada;
        URL.revokeObjectURL(blobUrl);
        blobUrl = undefined;
        return;
      }
      if (blobUrl) return;
      const gif = await cargarGif(imagen.dataset.animacion);
      if (!gif || turno !== solicitud) return;
      blobUrl = URL.createObjectURL(gif);
      imagen.src = blobUrl;
    }

    for (const evento of ["pointerenter", "pointerleave", "focus", "blur"]) {
      tarjeta.addEventListener(evento, actualizar);
    }
    movimientoReducido.addEventListener("change", actualizar);
  }

  const pertenece = (slide) =>
    slide?.contains(introduccion) || slide?.querySelector("img[data-animacion]");

  function actualizarLamina() {
    const slide = Reveal.getCurrentSlide();
    if (!movimientoReducido.matches && pertenece(slide)) {
      for (const imagen of miniaturas) {
        cargarGif(imagen.dataset.animacion);
      }
    }
    if (!animacion?.isLoaded) return;
    if (slide?.contains(introduccion) && !movimientoReducido.matches) {
      animacion.goToAndPlay(0, true);
    } else {
      animacion.goToAndStop(0, true);
    }
  }

  function conectar() {
    if (!window.Reveal) {
      requestAnimationFrame(conectar);
      return;
    }
    Reveal.on("ready", actualizarLamina);
    Reveal.on("slidechanged", actualizarLamina);
    animacion?.addEventListener("DOMLoaded", actualizarLamina);
    movimientoReducido.addEventListener("change", actualizarLamina);
    if (Reveal.isReady()) actualizarLamina();
  }

  conectar();
})();

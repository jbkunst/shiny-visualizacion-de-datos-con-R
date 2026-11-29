(() => {
  const container = document.getElementById("animacion-componentes");
  if (!container || !window.lottie) return;
  const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
  const animation = lottie.loadAnimation({
    container,
    renderer: "svg",
    loop: false,
    autoplay: false,
    path: "assets/layouts/animacion.json",
  });

  function update() {
    if (!animation.isLoaded || !window.Reveal?.isReady()) return;
    if (Reveal.getCurrentSlide()?.contains(container) && !reducedMotion.matches) {
      animation.goToAndPlay(0, true);
    } else {
      animation.goToAndStop(reducedMotion.matches ? animation.totalFrames - 1 : 0, true);
    }
  }

  function connect() {
    if (!window.Reveal) return requestAnimationFrame(connect);
    Reveal.on("ready", update);
    Reveal.on("slidechanged", update);
    animation.addEventListener("DOMLoaded", update);
    reducedMotion.addEventListener("change", update);
    update();
  }
  connect();
})();

// En una revisión local, se utiliza el servidor R; el sitio público conserva la captura.
(() => {
  if (!["localhost", "127.0.0.1"].includes(location.hostname)) return;
  const start = () => {
    const load = () => {
      const slide = Reveal.getCurrentSlide();
      slide?.querySelectorAll("[data-native-app]").forEach(container => {
        if (container.dataset.loaded) return;
        const frame = document.createElement("iframe");
        frame.src = `http://127.0.0.1:${container.dataset.nativeApp}/`;
        frame.title = container.dataset.appTitle;
        container.replaceChildren(frame);
        container.dataset.loaded = "true";
      });
    };
    Reveal.on("slidechanged", load); load();
  };
  if (window.Reveal?.isReady()) start();
  else window.addEventListener("load", () => {
    if (window.Reveal?.isReady()) start();
    else window.Reveal?.on("ready", start);
  });
})();

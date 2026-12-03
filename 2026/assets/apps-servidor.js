// Las demos de R se ejecutan en el equipo que presenta.
(() => {
  if (!["localhost", "127.0.0.1"].includes(location.hostname)) return;
  const start = () => {
    const load = () => {
      const slide = Reveal.getCurrentSlide();
      slide?.querySelectorAll("[data-native-app]").forEach(container => {
        if (container.querySelector("object")) return;
        const preview = container.querySelector("img");
        const app = document.createElement("object");
        app.type = "text/html";
        app.data = `http://127.0.0.1:${container.dataset.nativeApp}/`;
        app.setAttribute("aria-label", container.dataset.appTitle);
        app.addEventListener("error", () => {
          const hint = document.createElement("p");
          hint.className = "app-local-command";
          const command = document.createElement("code");
          command.textContent = `shiny::runApp("2026/apps/${container.dataset.appDir}", port = ${container.dataset.nativeApp})`;
          hint.append("Vista previa. Detén la sesión anterior si está abierta y ejecuta desde la raíz ", command);
          container.replaceChildren(preview, hint);
        }, { once: true });
        app.append(preview);
        container.replaceChildren(app);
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

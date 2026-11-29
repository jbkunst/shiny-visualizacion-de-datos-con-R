(() => {
  function highlight() {
    document.querySelectorAll("[data-widget-highlight-lines]").forEach((block) => {
      const code = block.querySelector("pre > code");
      if (!code) return;
      const selected = new Set();
      for (const range of block.dataset.widgetHighlightLines.split(",").filter(Boolean)) {
        const [start, end = start] = range.split("-").map(Number);
        for (let line = start; line <= end; line++) selected.add(line);
      }
      [...code.children].filter((line) => line.tagName === "SPAN")
        .forEach((line, index) => line.classList.toggle("highlight-line", selected.has(index + 1)));
    });
  }
  function connect() {
    if (!window.Reveal) return requestAnimationFrame(connect);
    Reveal.on("ready", highlight);
    Reveal.on("slidechanged", highlight);
    highlight();
  }
  connect();
})();

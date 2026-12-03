// Marcas visuales en los bloques de código de la presentación.
(() => {
  function prepare() {
    for (const token of document.querySelectorAll(".tema-codigo code .st")) {
      const color = token.textContent.match(/^"(#[0-9a-f]{6})"$/i);
      if (color) {
        token.classList.add("muestra-color");
        token.style.setProperty("--muestra-color", color[1]);
      }
    }
    for (const block of document.querySelectorAll("[data-app-marks]")) {
      const lines = block.querySelectorAll("code > span");
      for (const entry of block.dataset.appMarks.split(" ")) {
        const [number, name] = entry.split(":");
        const line = lines[Number(number) - 1];
        if (!line || line.querySelector(":scope > mark")) continue;
        const mark = document.createElement("mark");
        if (name) mark.className = `marca-${name}`;
        mark.append(...line.childNodes);
        line.append(mark);
      }
    }
    for (const slide of document.querySelectorAll("section[data-output-id], section[data-input-id]")) {
      const id = slide.dataset.outputId || slide.dataset.inputId;
      const block = slide.querySelector("[data-app-marks]");
      if (!block) continue;
      const lines = block.querySelectorAll("code > span");
      for (const entry of block.dataset.appMarks.split(" ")) {
        const line = lines[Number(entry.split(":")[0]) - 1];
        if (!line || line.querySelector(".id-compartido")) continue;
        const walker = document.createTreeWalker(line, NodeFilter.SHOW_TEXT);
        while (walker.nextNode()) {
          const node = walker.currentNode;
          const start = node.data.indexOf(id);
          if (start < 0) continue;
          const range = document.createRange();
          range.setStart(node, start);
          range.setEnd(node, start + id.length);
          const token = document.createElement("span");
          token.className = "id-compartido";
          range.surroundContents(token);
          break;
        }
      }
    }
  }
  function connect() {
    if (!window.Reveal) return requestAnimationFrame(connect);
    if (Reveal.isReady()) prepare();
    else Reveal.on("ready", prepare);
  }
  connect();
})();

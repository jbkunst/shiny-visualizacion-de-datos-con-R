(() => {
  const slides = document.querySelector(".reveal .slides");
  if (!slides) return;
  const selector = 'a[href]:not([href=""]):not([href^="#"])';

  function openInNewTab(link) {
    if (link.closest(".programa-presentaciones") || link.getAttribute("role") === "button") return;
    link.setAttribute("target", "_blank");
    link.relList.add("noopener");
  }

  for (const slide of slides.querySelectorAll("section[data-app-url]")) {
    const heading = slide.querySelector(":scope > h2");
    if (!heading || heading.querySelector(".app-standalone-link")) continue;
    const link = document.createElement("a");
    link.className = "app-standalone-link";
    link.href = slide.dataset.appUrl;
    link.title = `Abrir ${heading.textContent.trim()} en una pestaña nueva`;
    link.setAttribute("aria-label", link.title);
    link.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path d="M15 3h6v6M10 14 21 3"/><path d="M21 14v5a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5"/></svg>';
    openInNewTab(link);
    heading.append(link);
  }

  function update(node) {
    if (node.nodeType !== Node.ELEMENT_NODE) return;
    if (node.matches(selector)) openInNewTab(node);
    node.querySelectorAll(selector).forEach(openInNewTab);
  }

  update(slides);

  function syncReferences() {
    for (const slide of slides.querySelectorAll("section.slide:not(.referencias)")) {
      const contentSteps = [...slide.querySelectorAll(".fragment")].filter(step =>
        step.closest("section.slide") === slide && !step.closest(".referencia, .notes")
      );
      const lastStep = Math.max(-1, ...contentSteps.map(step =>
        Number.parseInt(step.dataset.fragmentIndex, 10)
      ).filter(Number.isFinite));
      if (lastStep < 0) continue;

      let changed = false;
      for (const reference of slide.querySelectorAll(".referencia")) {
        if (reference.closest("section.slide") !== slide || reference.closest(".notes")) continue;
        // A reference already inside a fragment keeps the timing of its text.
        if (reference.parentElement.closest(".fragment")) continue;
        reference.classList.add("fragment");
        reference.dataset.fragmentIndex = String(lastStep);
        changed = true;
      }
      if (changed) window.Reveal.syncFragments(slide);
    }
  }

  function prepareReferences() {
    if (!window.Reveal) return;
    if (window.Reveal.isReady()) syncReferences();
    else window.Reveal.on("ready", syncReferences);
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", prepareReferences, { once: true });
  } else {
    prepareReferences();
  }

  // Widgets such as Leaflet add their attribution links after the slide loads.
  new MutationObserver(records => {
    for (const record of records) record.addedNodes.forEach(update);
  }).observe(slides, { childList: true, subtree: true });
})();

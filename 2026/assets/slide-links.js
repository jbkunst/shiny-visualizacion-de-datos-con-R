(() => {
  const slides = document.querySelector(".reveal .slides");
  if (!slides) return;
  const selector = 'a[href]:not([href=""]):not([href^="#"])';

  function openInNewTab(link) {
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
  // Widgets such as Leaflet add their attribution links after the slide loads.
  new MutationObserver(records => {
    for (const record of records) record.addedNodes.forEach(update);
  }).observe(slides, { childList: true, subtree: true });
})();

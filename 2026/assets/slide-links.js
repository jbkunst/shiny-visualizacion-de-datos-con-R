(() => {
  const slides = document.querySelector(".reveal .slides");
  if (!slides) return;
  const selector = 'a[href]:not([href=""]):not([href^="#"])';

  function openInNewTab(link) {
    link.setAttribute("target", "_blank");
    link.relList.add("noopener");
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

(() => {
  if (!document.querySelector("section.demo-layout")) return;
  const frames = new WeakSet();
  const documents = new WeakSet();
  const checks = (window.layoutDemoChecks = {});
  const qa = new URLSearchParams(window.location.search).has("layoutqa");
  const sent = new Map();
  let scheduled = false;

  function style(element, property, value) {
    if (element.style[property] !== value) element.style[property] = value;
  }

  function queue() {
    if (scheduled) return;
    scheduled = true;
    requestAnimationFrame(() => {
      scheduled = false;
      fit();
    });
  }

  function fitApp(frame, report) {
    try {
      const doc = frame.contentDocument;
      if (!doc?.body) return;
      if (!documents.has(doc)) {
        documents.add(doc);
        const sizing = doc.createElement("style");
        sizing.textContent = `
          html { height: 100%; min-height: 0; }
          body { margin: 0; box-sizing: border-box; }
          body.bslib-page-fill { height: 100%; min-height: 0; }
          .bslib-sidebar-layout > .main { min-height: 0; }
          .bslib-page-main { min-height: 0 !important; }
          .shiny-plot-output { min-height: 0; }
          .shiny-plot-output > img {
            max-width: 100%; max-height: 100%; object-fit: contain;
          }


        `;
        doc.head.append(sizing);
        new MutationObserver(queue).observe(doc.body, {
          childList: true,
          subtree: true,
          attributes: true,
          attributeFilter: ["class", "hidden", "src", "width", "height"],
        });
        for (const event of ["shown.bs.tab", "shown.bs.collapse", "hidden.bs.collapse"]) {
          doc.addEventListener(event, queue);
        }
      }
      report.appDocumentAccessible = true;
      report.appBodyClass = doc.body.className;
      report.appViewportHeight = doc.defaultView.innerHeight;
      const root = doc.scrollingElement ?? doc.documentElement;
      const visiblePlots = [...doc.querySelectorAll(".shiny-plot-output")]
        .filter((element) => element.getBoundingClientRect().width > 0 &&
          element.getBoundingClientRect().height > 0);
      report.appScrollHeight = root.scrollHeight;
      report.appClientHeight = root.clientHeight;
      report.appOverflowY = root.scrollHeight > root.clientHeight + 1;
      report.internalOverflow = [...doc.querySelectorAll(".main, .sidebar, .card-body")]
        .filter((element) => element.clientHeight > 0 &&
          element.scrollHeight > element.clientHeight + 1)
        .map((element) => ({
          className: element.className,
          scrollHeight: element.scrollHeight,
          clientHeight: element.clientHeight,
        }));
      report.plotHeights = visiblePlots.map((plot) => ({
        id: plot.id,
        height: plot.getBoundingClientRect().height,
      }));
    } catch {
      report.appDocumentAccessible = false;
    }
  }

  function fit() {
    const slide = document.querySelector("section.demo-layout.present");
    if (!slide) return;
    const rect = slide.getBoundingClientRect();
    if (!rect.width || !slide.offsetWidth) return;
    const scale = rect.width / slide.offsetWidth;
    const paddingBottom = parseFloat(getComputedStyle(slide).paddingBottom);
    for (const wrapper of slide.querySelectorAll(".shinylive-wrapper")) {
      const top = wrapper.getBoundingClientRect().top;
      const available = Math.floor((rect.bottom - top) / scale - paddingBottom - 2);
      if (available < 1) continue;
      const height = available;
      style(wrapper, "height", `${height}px`);
      const report = {
        viewerHeight: height,
        availableHeight: available,
        slideScrollHeight: slide.scrollHeight,
        slideClientHeight: slide.clientHeight,
        slideOverflowY: slide.scrollHeight > slide.clientHeight + 1,
      };
      for (const frame of wrapper.querySelectorAll("iframe.app-frame")) {
        if (!frames.has(frame)) {
          frames.add(frame);
          frame.addEventListener("load", queue);
        }
        fitApp(frame, report);
      }
      checks[slide.id] = report;
      if (qa) {
        const payload = JSON.stringify({ slide: slide.id, ...report });
        if (sent.get(slide.id) !== payload) {
          sent.set(slide.id, payload);
          fetch(`assets/layout-demo.js?layout-metrics=${encodeURIComponent(payload)}`, {
            cache: "no-store",
          }).catch(() => {});
        }
      }
    }
  }

  function connect() {
    if (!window.Reveal) return requestAnimationFrame(connect);
    Reveal.on("ready", queue);
    Reveal.on("slidechanged", queue);
    Reveal.on("resize", queue);
    window.addEventListener("resize", queue);
    new MutationObserver(queue).observe(document.querySelector(".reveal .slides"), {
      childList: true,
      subtree: true,
    });
    queue();
  }
  connect();
})();

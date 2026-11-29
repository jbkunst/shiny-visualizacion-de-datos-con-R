(() => {
  // Preserve existing review links when the old custom anchor no longer exists.
  async function connect() {
    const initialURL = window.location.href;
    const page = window.location.pathname.split("/").pop();
    const response = await fetch("assets/slide-anchors.json");
    if (!response.ok) return;
    const mapping = (await response.json())[page] ?? {};
    function redirect(url) {
      let id;
      try { id = decodeURIComponent(new URL(url).hash.replace(/^#\/?/, "")); }
      catch { return; }
      if (mapping[id] && !document.getElementById(id)) {
        window.location.replace(`#/${mapping[id]}`);
      }
    }
    if (document.readyState === "loading") {
      await new Promise(resolve => document.addEventListener("DOMContentLoaded", resolve, { once: true }));
    }
    redirect(initialURL);
    window.addEventListener("hashchange", event => redirect(event.newURL));
  }
  connect().catch(() => {});
})();

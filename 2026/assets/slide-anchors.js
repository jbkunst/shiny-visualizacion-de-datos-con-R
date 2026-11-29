(() => {
  // Preserve existing review links when the old custom anchor no longer exists.
  async function connect() {
    const page = window.location.pathname.split("/").pop();
    const response = await fetch("assets/slide-anchors.json");
    if (!response.ok) return;
    const mapping = (await response.json())[page] ?? {};
    function redirect() {
      let id;
      try { id = decodeURIComponent(window.location.hash.replace(/^#\/?/, "")); }
      catch { return; }
      if (mapping[id] && !document.getElementById(id)) {
        window.location.replace(`#/${mapping[id]}`);
      }
    }
    redirect();
    window.addEventListener("hashchange", redirect);
  }
  connect().catch(() => {});
})();

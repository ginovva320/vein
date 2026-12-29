// The three things WebAssembly cannot reach by itself: the event stream, the clipboard on plain
// http pages, and keeping a row in view. Everything else is Blood, in ../page.
const jobs = {
  show(id) { document.getElementById(id)?.scrollIntoView({ block: "nearest" }); },
  async copy(text, ctx) {
    let ok = true;
    try { await navigator.clipboard.writeText(text); }
    catch {
      const held = document.activeElement, t = document.createElement("textarea");
      t.value = text; t.className = "offscreen"; document.body.append(t); t.select();
      ok = document.execCommand("copy");
      t.remove();
      held?.focus({ preventScroll: true });
    }
    ctx.push("copied", ok ? "ok" : "failed");
  },
};

function connect(ctx) {
  const source = ctx.source = new EventSource("/api/stream");
  source.addEventListener("open", () => ctx.push("open"));
  for (const kind of ["messages", "link"]) source.addEventListener(kind, (e) => ctx.push(kind, e.data));
  source.addEventListener("error", () => {
    ctx.push("lost");
    // The browser retries by itself, except after a refused response.
    if (source.readyState === EventSource.CLOSED) ctx.retry = setTimeout(connect, 3000, ctx);
  });
}

export default {
  mounted(_el, ctx) { connect(ctx); },
  destroyed(_el, ctx) { clearTimeout(ctx.retry); ctx.source.close(); },
  onPort(_el, data, ctx) {
    const cut = data.indexOf("\n");
    jobs[data.slice(0, cut)]?.(data.slice(cut + 1), ctx);
  },
};

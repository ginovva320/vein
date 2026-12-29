// Runs before the first paint, so a chosen theme never flashes the other one.
try { document.documentElement.dataset.theme = localStorage.getItem("vein.theme") ?? ""; } catch { /* storage is off */ }

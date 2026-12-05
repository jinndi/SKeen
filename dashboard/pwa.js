const fs = require("node:fs");
const path = require("node:path");
const { createHash } = require("node:crypto");

// Both the Firebase site and the embedded dashboard serve the same PWA at /.
function buildPwa(minHtml, version) {
  const head = `
    <link rel="manifest" href="/manifest.webmanifest">
    <link rel="apple-touch-icon" href="/icons/icon-192.png">
    <script>
      if (window.isSecureContext && 'serviceWorker' in navigator) {
        navigator.serviceWorker.register('/sw.js')
          .catch((err) => console.warn('[SW] Registration failed:', err));
      }
    </script>`;
  // HTML minification can omit </head>; </title> is a required closing tag.
  if (!minHtml.includes("</title>")) throw new Error("Dashboard is missing </title>");
  const html = minHtml.replace("</title>", () => `</title>${head}`);

  const assetPaths = ["manifest.webmanifest", "icons/icon-192.png", "icons/icon-512.png", "icons/icon-maskable-512.png"];
  const assets = Object.fromEntries(assetPaths.map((file) => [file, fs.readFileSync(path.join(__dirname, file))]));
  const worker = fs.readFileSync(path.join(__dirname, "sw.js"), "utf8");
  const hash = createHash("sha256").update(html).update(worker);
  for (const asset of Object.values(assets)) hash.update(asset);
  const cacheName = `skeen-v${version}-${hash.digest("hex").slice(0, 12)}`;
  assets["sw.js"] = Buffer.from(worker.replace("__SW_CACHE_NAME__", cacheName));

  return { html, assets, cacheName };
}

module.exports = { buildPwa };

const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { minifyHTML } = require("./build");

async function buildFirebase() {
  console.log("Starting Firebase PWA dashboard build...");

  const dashboardDir = __dirname;
  const distDir = path.join(dashboardDir, "dist");
  const inputHtmlPath = path.join(dashboardDir, "index.html");
  const tempMinHtmlPath = path.join(dashboardDir, "index.min.html");
  const outputHtmlPath = path.join(distDir, "index.html");
  const packageJsonPath = path.join(dashboardDir, "package.json");
  const swSourcePath = path.join(dashboardDir, "sw.js");
  const swOutputPath = path.join(distDir, "sw.js");
  const manifestSourcePath = path.join(dashboardDir, "manifest.webmanifest");
  const manifestOutputPath = path.join(distDir, "manifest.webmanifest");
  const iconsSourceDir = path.join(dashboardDir, "icons");
  const iconsDistDir = path.join(distDir, "icons");

  fs.mkdirSync(distDir, { recursive: true });
  fs.mkdirSync(iconsDistDir, { recursive: true });

  // 1. Minify standalone index.html
  const minHtml = await minifyHTML(inputHtmlPath, tempMinHtmlPath);

  // 2. Read version from package.json and compute content hash
  const { version } = JSON.parse(fs.readFileSync(packageJsonPath, "utf8"));
  const htmlHash = crypto.createHash("md5").update(minHtml).digest("hex").slice(0, 8);
  const cacheName = `skeen-v${version}-${htmlHash}`;

  // 3. Prepare Firebase PWA snippet
  // We replace the inline data: manifest and touch-icon with static files and add SW registration
  const pwaHeadSnippet = `
  <link rel="manifest" href="/manifest.webmanifest">
  <link rel="apple-touch-icon" href="/icons/icon-192.png">
  <script>
    if ('serviceWorker' in navigator) {
      window.addEventListener('load', () => {
        navigator.serviceWorker.register('/sw.js').then((reg) => {
          reg.onupdatefound = () => {
            const installing = reg.installing;
            if (installing) {
              installing.onstatechange = () => {
                if (installing.state === 'installed' && navigator.serviceWorker.controller) {
                  console.log('[SW] New version installed, reloading...');
                  window.location.reload();
                }
              };
            }
          };
        }).catch((err) => console.warn('[SW] Registration failed:', err));
      });
    }
  </script>`;

  // 4. Inject PWA tags into head, replacing the inline data: manifest and apple-touch-icon to avoid duplication
  let pwaHtml = minHtml;
  pwaHtml = pwaHtml.replace(/<link\s+[^>]*rel=["']?manifest["']?[^>]*>/i, "");
  pwaHtml = pwaHtml.replace(/<link\s+[^>]*rel=["']?apple-touch-icon["']?[^>]*>/i, "");

  if (pwaHtml.includes("</head>")) {
    pwaHtml = pwaHtml.replace("</head>", `${pwaHeadSnippet}</head>`);
  } else {
    pwaHtml = `${pwaHeadSnippet}${pwaHtml}`;
  }

  fs.writeFileSync(outputHtmlPath, pwaHtml, "utf8");
  console.log(`PWA index.html saved to ${outputHtmlPath}`);

  // 5. Generate sw.js with updated CACHE_NAME
  const swTemplate = fs.readFileSync(swSourcePath, "utf8");
  const processedSw = swTemplate.replace("__SW_CACHE_NAME__", cacheName);
  fs.writeFileSync(swOutputPath, processedSw, "utf8");
  console.log(`Service Worker saved to ${swOutputPath} (Cache: ${cacheName})`);

  // 6. Copy manifest.webmanifest
  fs.copyFileSync(manifestSourcePath, manifestOutputPath);
  console.log(`Manifest saved to ${manifestOutputPath}`);

  // 7. Copy icons
  if (fs.existsSync(iconsSourceDir)) {
    const iconFiles = fs.readdirSync(iconsSourceDir);
    for (const file of iconFiles) {
      fs.copyFileSync(path.join(iconsSourceDir, file), path.join(iconsDistDir, file));
    }
    console.log(`Copied ${iconFiles.length} icon(s) to ${iconsDistDir}`);
  }

  console.log("Firebase PWA build completed successfully.");
}

if (require.main === module) {
  buildFirebase().catch((err) => {
    console.error("Firebase build failed:", err);
    process.exitCode = 1;
  });
}

module.exports = { buildFirebase };

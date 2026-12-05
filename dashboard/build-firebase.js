const fs = require("fs");
const path = require("path");
const { minifyHTML } = require("./build");
const { buildPwa } = require("./pwa");

async function buildFirebase() {
  console.log("Starting Firebase PWA dashboard build...");

  const dashboardDir = __dirname;
  const distDir = path.join(dashboardDir, "dist");
  const inputHtmlPath = path.join(dashboardDir, "index.html");
  const tempMinHtmlPath = path.join(dashboardDir, "index.min.html");
  const outputHtmlPath = path.join(distDir, "index.html");
  const packageJsonPath = path.join(dashboardDir, "package.json");

  const minHtml = await minifyHTML(inputHtmlPath, tempMinHtmlPath);
  const { version } = JSON.parse(fs.readFileSync(packageJsonPath, "utf8"));
  const { html, assets, cacheName } = buildPwa(minHtml, version);

  fs.mkdirSync(distDir, { recursive: true });
  fs.writeFileSync(outputHtmlPath, html, "utf8");
  for (const [file, contents] of Object.entries(assets)) {
    const output = path.join(distDir, file);
    fs.mkdirSync(path.dirname(output), { recursive: true });
    fs.writeFileSync(output, contents);
  }
  console.log(`Firebase PWA saved to ${distDir} (Cache: ${cacheName})`);
}

if (require.main === module) {
  buildFirebase().catch((err) => {
    console.error("Firebase build failed:", err);
    process.exitCode = 1;
  });
}

module.exports = { buildFirebase };

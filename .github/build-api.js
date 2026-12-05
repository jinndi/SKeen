const fs = require("fs");
const path = require("path");
const zlib = require("node:zlib");
const { createRequire } = require("module");
const { minifyHTML } = require("../dashboard/build");
const { buildPwa } = require("../dashboard/pwa");
const dashboardDir = path.resolve(__dirname, "../dashboard");
const repositoryDir = path.resolve(__dirname, "..");
const dashboardRequire = createRequire(path.join(dashboardDir, "package.json"));
const luamin = dashboardRequire("luamin");

const HTML_GZIP_PLACEHOLDER = "__HTML_GZIP_PLACEHOLDER__";

// Keep the Lua source ASCII. Lua reconstructs the bytes while parsing the
// literal, so serving the gzip payload needs no runtime decoding or copying.
function luaByteString(bytes) {
  const parts = ['"'];
  for (let i = 0; i < bytes.length; i++) {
    const byte = bytes[i];
    if (byte === 0x22 || byte === 0x5c) { // quote or backslash
      parts.push("\\", String.fromCharCode(byte));
    } else if (byte >= 0x20 && byte <= 0x7e) {
      parts.push(String.fromCharCode(byte));
    } else {
      const next = bytes[i + 1];
      // Lua reads up to three digits per escape; pad only before a literal digit.
      const digits = String(byte);
      parts.push("\\", next >= 0x30 && next <= 0x39 ? digits.padStart(3, "0") : digits);
    }
  }
  parts.push('"');
  return parts.join("");
}

async function build() {
  console.log("Starting SKeen API build...");

  const dashboardHtmlPath = path.join(dashboardDir, "index.html");
  const apiTemplatePath = path.join(repositoryDir, "skeen-api.lua");
  const packageJsonPath = path.join(dashboardDir, "package.json");
  const apiOutputPath = path.join(repositoryDir, "dist", "skeen-api");

  if (!fs.existsSync(dashboardHtmlPath)) {
    throw new Error("dashboard/index.html not found!");
  }

  if (!fs.existsSync(apiTemplatePath)) {
    throw new Error("skeen-api.lua not found!");
  }

  if (!fs.existsSync(packageJsonPath)) {
    throw new Error("dashboard/package.json not found!");
  }

  // 1. Minify dashboard HTML in memory so the API build writes only skeen-api.
  const minHtml = await minifyHTML(dashboardHtmlPath);

  const { version } = JSON.parse(fs.readFileSync(packageJsonPath, "utf8"));
  if (typeof version !== "string" || !/^\d+\.\d+\.\d+[A-Za-z0-9.-]*$/.test(version)) {
    throw new Error(`Invalid API version in dashboard/package.json: ${version}`);
  }
  const { html, assets } = buildPwa(minHtml, version);
  const minHtmlBuffer = Buffer.from(html, "utf8");

  // 2. Compress HTML once during build.
  const gzipHtml = zlib.gzipSync(minHtmlBuffer, {
    level: zlib.constants.Z_BEST_COMPRESSION,
    mtime: 0,
  });

  // 3. Embed the precompressed HTML as a Lua byte string.
  const gzipLuaString = luaByteString(gzipHtml);

  console.log(
    `HTML gzip (${minHtmlBuffer.length} -> ${gzipHtml.length} bytes, ` +
    `${((1 - gzipHtml.length / minHtmlBuffer.length) * 100).toFixed(1)}% smaller)`,
  );

  console.log(
    `Gzip Lua literal (${gzipHtml.length} -> ${Buffer.byteLength(gzipLuaString)} bytes)`,
  );

  // Read Lua template and replace the API version placeholder.
  const luaTemplate = fs.readFileSync(apiTemplatePath, "utf8");
  const versionPlaceholder = "__API_VERSION_PLACEHOLDER__";
  const versionPlaceholderCount = luaTemplate.split(versionPlaceholder).length - 1;

  if (versionPlaceholderCount !== 1) {
    throw new Error(
      `Expected exactly one API version placeholder in skeen-api.lua, found ${versionPlaceholderCount}`,
    );
  }

  const versionedLuaTemplate = luaTemplate.replace(versionPlaceholder, version);
  // Minify Lua before inserting the embedded assets.
  console.log("Minifying Lua script...");

  let minifiedLua;

  const shebangMatch = versionedLuaTemplate.match(
    /^#![^\r\n]*(?:\r?\n|$)/,
  );

  const shebang = shebangMatch ? shebangMatch[0] : "";

  const luaCode = shebang
    ? versionedLuaTemplate.slice(shebang.length)
    : versionedLuaTemplate;

  try {
    minifiedLua = luamin.minify(luaCode);
  } catch (err) {
    console.warn(
      "AST minification failed, using fallback cleanup:",
      err.message,
    );

    minifiedLua = luaCode
      .split("\n")
      .map((line) => line.trim())
      .filter((line) => line && !line.startsWith("--"))
      .join("\n");
  }

  // Embed the PWA files without expanding the PNG bytes into decimal escapes.
  const pwaLuaTable = "{" + Object.entries(assets).map(([file, contents]) =>
    `["/${file}"]="${contents.toString("base64")}"`,
  ).join(",") + "}";
  const replacements = {
    [HTML_GZIP_PLACEHOLDER]: gzipLuaString,
    __PWA_ASSETS_PLACEHOLDER__: pwaLuaTable,
  };
  for (const [placeholder, value] of Object.entries(replacements)) {
    const pattern = new RegExp(`(["'])${placeholder}\\1`, "g");
    if ((minifiedLua.match(pattern) || []).length !== 1) {
      throw new Error(`Expected exactly one minified ${placeholder}`);
    }
    minifiedLua = minifiedLua.replace(pattern, () => value);
  }
  const cleanLua = shebang + minifiedLua;

  // Write final Lua script.
  const templateSize = Buffer.byteLength(versionedLuaTemplate);
  const outputSize = Buffer.byteLength(cleanLua);

  console.log(
    `Lua minified (${templateSize} -> ${outputSize} bytes)`,
  );

  fs.mkdirSync(path.dirname(apiOutputPath), { recursive: true });
  fs.writeFileSync(apiOutputPath, cleanLua, "utf8");
  fs.chmodSync(apiOutputPath, 0o755);

  console.log(
    `Done! Release file dist/skeen-api created (${outputSize} bytes).`,
  );
}

build().catch((err) => {
  console.error("Critical build error:", err);
  process.exit(1);
});

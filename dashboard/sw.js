// SKeen Dashboard Service Worker. The cache name is injected at build time.
const CACHE_NAME = "__SW_CACHE_NAME__";
const STATIC_ASSETS = [
  "/manifest.webmanifest",
  "/icons/icon-192.png",
  "/icons/icon-512.png",
  "/icons/icon-maskable-512.png"
];

self.addEventListener("install", (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    await cache.addAll(["/", ...STATIC_ASSETS].map((url) => new Request(url, { cache: "reload" })));
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(names
      .filter((name) => name.startsWith("skeen-v") && name !== CACHE_NAME)
      .map((name) => caches.delete(name)));
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin) return;

  // Allowlist public shell files: authenticated API requests are always network-only.
  if (request.mode === "navigate" && (url.pathname === "/" || url.pathname === "/index.html")) {
    event.respondWith(fetch(request, { cache: "no-cache" }).catch(async () =>
      (await caches.match("/", { cacheName: CACHE_NAME })) || Response.error()
    ));
  } else if (STATIC_ASSETS.includes(url.pathname) && !url.search) {
    event.respondWith(caches.match(request, { cacheName: CACHE_NAME })
      .then((cached) => cached || fetch(request)));
  }
});

// SKeen Dashboard Service Worker
// Injected at build time: CACHE_NAME matches package.json version + build hash
const CACHE_NAME = "__SW_CACHE_NAME__";

const ASSETS_TO_CACHE = [
  "/",
  "/index.html",
  "/manifest.webmanifest",
  "/icons/icon-192.png",
  "/icons/icon-512.png"
];

// 1. Install: Pre-cache app shell assets
self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS_TO_CACHE))
  );
  // Force active immediately without waiting for existing clients to close
  self.skipWaiting();
});

// 2. Activate: Clean up old caches immediately to ensure new deploy takes effect
self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) =>
      Promise.all(
        cacheNames
          .filter((name) => name !== CACHE_NAME)
          .map((name) => {
            console.log("[SW] Deleting outdated cache:", name);
            return caches.delete(name);
          })
      )
    ).then(() => self.clients.claim())
  );
});

// 3. Fetch handler:
// - All API / websocket / non-GET requests bypass the cache completely (network only).
// - HTML navigation uses Network-First: always tries the network first so new deploys
//   are seen immediately; falls back to cache if offline.
// - Static assets (icons, manifest) use Stale-While-Revalidate.
self.addEventListener("fetch", (event) => {
  const request = event.request;
  const url = new URL(request.url);

  // Ignore non-GET requests
  if (request.method !== "GET") {
    return;
  }

  // Never cache requests to external domains, APIs, or local router IP addresses/ports
  if (url.origin !== self.location.origin) {
    return;
  }

  // HTML Navigation request: Network First, fallback to cache
  if (request.mode === "navigate" || request.headers.get("accept")?.includes("text/html")) {
    event.respondWith(
      fetch(request)
        .then((networkResponse) => {
          if (networkResponse && networkResponse.status === 200) {
            const responseClone = networkResponse.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(request, responseClone));
          }
          return networkResponse;
        })
        .catch(() => {
          return caches.match(request).then((cachedResponse) => {
            return cachedResponse || caches.match("/") || caches.match("/index.html");
          });
        })
    );
    return;
  }

  // Same-origin static assets: Stale-While-Revalidate
  event.respondWith(
    caches.match(request).then((cachedResponse) => {
      const fetchPromise = fetch(request)
        .then((networkResponse) => {
          if (networkResponse && networkResponse.status === 200) {
            const responseClone = networkResponse.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(request, responseClone));
          }
          return networkResponse;
        })
        .catch(() => {
          // Ignore network errors when updating cache in background
        });

      return cachedResponse || fetchPromise;
    })
  );
});
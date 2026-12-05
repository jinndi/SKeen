# Web UI Panels Access Guide

This document describes how web browsers interact with sing-box / Clash API control panels and the SKeen built-in web dashboard under different access methods (locally via HTTP vs. remotely via HTTPS).

---

## 1. Architecture and Access Contexts

Users can open the SKeen dashboard in two ways:
1. **Local access via HTTP** (e.g. `http://192.168.1.1:3000` on the home network).
2. **Remote access via HTTPS** (e.g. hosted on Firebase `https://skeen-dash.web.app` or via KeenDNS domain `https://*.keenetic.link`).

### How SKeen Dashboard Works
* Communicates with the router exclusively using standard **REST API** (`fetch` GET/POST requests to `/api/status`, `/api/dash`, etc.).
* **Does not use WebSocket (`ws://`)**.
* As a result, the dashboard functionality works reliably across **all browsers**, both over HTTP and HTTPS.

---

## 2. Types of Control Panels and Their Protocols

Control panels fall into three categories with fundamentally different network behavior:

### A. sing-box Native API (gRPC-Web)
* **Examples:** **SagerNet** (`sing-box-dashboard.sagernet.org`), **SDash** (`sdash.u1.pw`).
* **Protocol:** `gRPC-Web` via standard streaming HTTP POST requests (`application/grpc-web+proto`).
* **Key Feature:** **Does not use `ws://` sockets!** Data streams are transported over ordinary HTTP requests.
* **Compatibility:** Works seamlessly in both Chromium and Firefox, even when the dashboard is loaded over HTTPS.

### B. Clash API (REST + WebSocket)
* **Examples:** **MetaCubeXD** (`metacubexd.pages.dev`, `d.metacubex.one`), **YACD / YACD Meta** (`yacd.haishan.me`, `yacd.metacubex.one`), **Razord** (`clash.razord.top`).
* **Protocol:** REST API for configuration + **pure WebSocket (`ws://`)** for real-time traffic graphs, active connections, and core logs:
  - `ws://192.168.1.1:9090/traffic`
  - `ws://192.168.1.1:9090/connections`
  - `ws://192.168.1.1:9090/logs`
* **Key Feature:** Requires permission to open an unencrypted `ws://` socket.

### C. Local Router Web Panels
* **Examples:** Panels provided by `/api/dash`, served directly on the router (e.g. `http://192.168.1.1:9090`).
* **Protocol:** Plain `http://` without an SSL certificate.
* **Key Feature:** When embedded inside an HTTPS page via `<iframe>`, browsers encounter **Mixed Active Content** security restrictions.

---

## 3. Differences in Browser Behavior

Browser rendering engines handle HTTPS-to-private-network requests differently:

### 1. Chromium-based Browsers (Chrome, Edge, Brave, Yandex, Opera)
* **Technology:** Support the **Private Network Access (PNA)** specification and `allow="local-network; loopback-network"` iframe attribute.
* **Behavior:**
  - On the first request from `https://skeen-dash.web.app` to the local router, the browser displays a prompt:
    > *"Site skeen-dash.web.app wants to access devices on your local network. Allow?"*
  - **Once granted:**
    - Background requests to the local REST API are permitted.
    - WebSocket connections to `ws://192.168.1.1:9090` are permitted.
    - Local panels at `http://192.168.1.1:9090` render directly inside the iframe.
* **Summary for Chromium:** **All panel types** work inside the iframe (gRPC, Clash WS, local HTTP).

### 2. Gecko-based Browsers (Firefox Desktop and Firefox Mobile on Android)
* **Technology:** Firefox does not feature a dedicated PNA prompt (Private Network Access Prompt) like Chromium. Local network requests are not artificially restricted, but follow standard **Mixed Content** and **CORS** rules:
  - **In HTTP context (`http://192.168.1.1:3000`):** Mixed Content restrictions are completely absent — `fetch`, WebSocket (`ws://`), and local HTTP panel iframes work natively without any permission prompts.
  - **In HTTPS context (`https://...`):** standard Mixed Content security rules block insecure `ws://` sockets (`SecurityError: Insecure WebSocket on a secure page`) and embedding insecure `http://` pages into iframes. Standard HTTP requests (`fetch`) remain permitted.
* **Behavior when opening the dashboard via HTTPS:**
  - **HTTP GET/POST requests (`fetch`):** Allowed (SKeen dashboard functions normally).
  - **gRPC-Web panels (SagerNet over HTTPS):** **Work inside the iframe!** (gRPC uses HTTP POST).
  - **Clash API panels (MetaCubeXD, YACD over HTTPS):** The iframe UI loads, but real-time traffic and connection graphs fail due to `ws://192.168.1.1:9090` block.
  - **Local HTTP panels (`http://192.168.1.1:9090`):** Blocked inside the iframe as Mixed Active Content.
* **Solution for Firefox:**
  - Use **gRPC panels (SagerNet / SDash)** when on HTTPS.
  - Or open panels **in a new tab (`↗`)**: in a separate tab, the page operates in an `http://` context and `ws://` is not blocked.
  - Or access the SKeen dashboard itself via local HTTP (`http://192.168.1.1:3000`).

### 3. WebKit (Safari on iOS / macOS)
* Similar to Firefox, lacks a dedicated PNA prompt and relies strictly on standard Mixed Content rules (blocks `ws://` and `http://` iframes on HTTPS pages, but fully permits them in an HTTP context). Opening in a separate tab is supported.


---

## 4. Compatibility Matrix by API Type

| Browser | Where SKeen is Opened | SKeen API (Lua backend) | sing-box gRPC API (`gRPC-Web` HTTP) | Clash API to **Local IP** (`ws://192.168.1.1:9090`) | Clash API to **KeenDNS HTTPS** (`wss://*.keenetic.pro`) | Local Panels in Frame (`/api/dash`) | Open in New Tab (`↗`) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Chromium** (Chrome, Edge) | **HTTP** (`192.168.1.1:3000`) | ✅ Works | ✅ Works | ✅ Works | ✅ Works | ✅ Works | ✅ Works |
| **Chromium** (with PNA) | **HTTPS** (`Firebase/KeenDNS`) | ✅ Works | ✅ Works | ✅ Works (via PNA) | ✅ Works | ✅ Works (via PNA) | ✅ Works |
| **Firefox / Safari** | **HTTP** (`192.168.1.1:3000`) | ✅ Works | ✅ Works | ✅ Works | ✅ Works | ✅ Works | ✅ Works |
| **Firefox / Safari** | **HTTPS** (`Firebase/KeenDNS`) | ✅ Works | ✅ **Works** (HTTP fetch) | ❌ **`ws://` blocked** (Mixed Content) | ✅ **Works** (`wss://` permitted) | ❌ Mixed Content blocked (if HTTP) | ✅ Works |

> **Key API takeaways:**
> 1. **sing-box gRPC API (SagerNet, SDash):** uses gRPC-Web over regular HTTP streaming requests (`POST`). It does not establish unencrypted WebSocket connections, thereby reliably querying the router via local IP across all browsers even from HTTPS pages.
> 2. **Clash API (MetaCubeXD, YACD Meta):** uses REST for configuration and unencrypted WebSockets for live traffic/connections. When connecting to `ws://192.168.1.1:9090` from an HTTPS origin, Firefox/Safari block the socket (Mixed Content). However, when Clash API is proxied via a **4th-level KeenDNS domain with an SSL certificate** (`wss://*.keenetic.pro`), it works flawlessly in all browsers.
> 3. **Local router panels (`/api/dash`):** when served via plain `http://`, Firefox/Safari block embedding them inside an HTTPS iframe (Mixed Active Content), but they work as expected in a new tab (`↗`) or in Chromium (via PNA permission).

---

## 5. SKeen Interface Panel List Filtering Logic

The selector presents **only the panels guaranteed to open and function properly in the current browser's iframe**:

### 1. Chromium Browsers (Chrome, Edge, Brave, Yandex, Opera):
* **When opened via HTTPS (Firebase / KeenDNS):**
  - All **HTTPS panels** are available (SagerNet, SDash, MetaCubeXD, YACD Meta, Sub-Store).
  - **Local router panels** from `/api/dash` (`http://192.168.1.1:9090`) are available, as Chromium allows them in an iframe under the user-granted PNA permission.
* **When opened via HTTP (router local network 192.168.1.1):**
  - **Local router panels** from `/api/dash` are available.
  - **Remote HTTPS panels** (SagerNet, SDash, MetaCubeXD, YACD Meta, etc.) are available.
  - Remote plain HTTP panels are excluded (Chrome PNA blocks `public HTTP -> private network`).

### 2. Non-PNA Browsers (Firefox, Safari, etc.):
Compatibility and protocol rules are strictly applied to avoid connection blocks:
* **When opened via HTTPS (Firebase / KeenDNS):**
  - **ONLY gRPC-compatible panels and Sub-Store:** only panels supporting gRPC (**SagerNet HTTPS**, **SDash HTTPS**) and **Sub-Store** (`allowHttps`) are included. Clash API panels (MetaCubeXD, YACD Meta) are excluded because the browser blocks insecure `ws://` WebSocket connections to the local router.
  - **Local router panels (`/api/dash`):** are not excluded and can be opened in the frame; for full Clash API monitoring they require a secure context (except gRPC, which operates over HTTP fetch).
* **When opened via HTTP (192.168.1.1:3000):**
  - **HTTP panels + Sub-Store:** local router panels (`/api/dash`), remote HTTP panels, and **Sub-Store** (via `allowHttps` flag, since embedding HTTPS inside HTTP is permitted by browsers and Sub-Store does not depend on local router WebSockets).
  - Remote HTTPS Clash API panels are excluded from the selector to avoid protocol mismatch.



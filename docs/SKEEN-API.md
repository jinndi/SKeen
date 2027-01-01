# SKeen REST API Documentation

REST API documentation for the **SKeen** system — a lightweight HTTP configuration and management server for the SKeen utility, written in Lua using the `luasocket` library.

## Table of Contents

1. [Installation & Dependencies](#1-installation--dependencies)

2. [Overview & Architecture](#2-overview--architecture)

3. [Daemon & CLI Management](#3-daemon--cli-management)

4. [API Configuration](#4-api-configuration)

5. [Authentication & Security](#5-authentication--security)

6. [REST API Endpoints](#6-rest-api-endpoints)

   * [GET /](#1-get-)

   * [GET /api/ping](#2-get-apiping)

   * [GET /api/status](#3-get-apistatus)

   * [GET /api/system/status](#4-get-apisystemstatus)

   * [GET /api/files-list](#5-get-apifiles-list)

   * [GET /api/file](#6-get-apifile)

   * [POST /api/file](#7-post-apifile)

   * [POST /api/exec](#8-post-apiexec)

   * [GET /api/dash](#9-get-apidash)

   * [GET /api/updates](#10-get-apiupdates)

   * [POST /api/updates](#11-post-apiupdates)

   * [GET /api/backups](#12-get-apibackups)

   * [POST /api/backups](#13-post-apibackups)

   * [Backup archive transfers](#14-backup-archive-transfers)

7. [HTTP Response Codes](#7-http-response-codes)

## 1. Installation & Dependencies

Starting with SKeen version 5.9.0, `skeen-api` is automatically installed as a required dependency along with SKeen.

Run `npm --prefix dashboard run build:api` to produce the single `dist/skeen-api` file. To install the API manually on a router running SKeen, copy only that file to `/opt/bin/skeen-api`: the HTML, manifest, service worker, and icons are already embedded. Lua and LuaSocket are still required at runtime.

### Disk Space Requirements

Approximate installation footprint:
- **SKeen API (backend, dashboard, and PWA assets)**: ~160 KiB
- **Lua package (`opkg package: lua`)**: ~20 KB
- **LuaSocket package (`opkg package: luasocket`)**: ~250 KB

### Recovering Missing Dependencies

If the dependency check was interrupted during an update, you can run the following command at any time to verify and install missing packages:

```bash
skeen deps
```

## 2. Overview & Architecture

`skeen-api` is a combined module featuring a CLI service/daemon management utility and an embedded single-threaded web server.

### Key Features:

- **Stack**: Lua (verified for compatibility with `/opt/bin/lua`), `luasocket`; `jsonfilter` is used to read JSON files through the API.

- **Architecture & Resilience**:
  - Synchronous HTTP/1.1 request handling.
  - The request line and all headers have a **10-second combined deadline**; reading the request body has a separate **10-second timeout**.
  - Safe request execution wrapped in `pcall` to ensure socket cleanup and prevent file descriptor leaks during connection drops.

- **Performance Optimization & Compression**:
  - The SKeen status cache has a 3-second TTL, and the aggregate system telemetry cache has a 1-second TTL. The default interface name has a separate 5-second cache, while `/opt` disk usage is cached for 30 seconds.
  - **Gzip Compression Support**: The server checks the client's `Accept-Encoding` header. If `gzip` is supported, text responses, JSON, and HTML pages are compressed "on the fly" with a `Content-Encoding: gzip` header to minimize network bandwidth consumption.

- **Data Format**: JSON. JSON files read through `GET /api/file` are parsed and normalized with `jsonfilter`.

- **SKeen CLI Integration**: System command execution via `io.popen`, dynamic fetching of Sing-box configurations via `skeen get_singbox_config --json`, API settings retrieval via `skeen get_api_config`, and dashboard parameters via `skeen dash --json`.

- **Safe File Management**: Atomic writes using temporary `.tmp` files.

## 3. Daemon & CLI Management

The `skeen-api` script includes a CLI interface for background process management powered by `start-stop-daemon`.

### CLI Commands:

```bash
skeen-api {start|stop|restart|run|status|update|version}
```

- `start` — Starts the API server in the background (PID saved to `/tmp/run/skeen-api.pid`).

- `stop` — Stops the background process.

- `restart` — Restarts the service.

- `run` — Runs the server directly in the current terminal (foreground).

- `status` — Displays current status: PID, Uptime (days/hours/minutes), and memory usage (VmRSS/VmHWM from `/proc`).

- `update` — Checks for updates and downloads the latest script version from GitHub.

- `version` (or `-v`) — Prints current script version (e.g., `v1.0.0`).

### Daemon Logs

Look for the `SKeen-API` tag in the router's system log. `daemon.notice` records when the server starts listening or when `stop` or `restart` sends a stop signal. The latter confirms that the signal was sent, not that the process has exited. `daemon.err` records launch, stop, and port binding failures, as well as unexpected request handler errors in daemon mode. Port binding failures are logged in both modes and written to `stderr`. With `skeen-api run`, unexpected request handler errors are written to `stderr`.

## 4. API Configuration

Server settings are dynamically requested from the main CLI system by executing `skeen get_api_config`.

### Default Settings:

```json
{
  "port": 3000,
  "secret": "",
  "cors_origin": ["*"],
  "dashboard": 1
}
```

- **port** (*number*): Port bound on socket `0.0.0.0` (default is `3000`).

- **secret** (*string*): Secret authentication key (`services.api.secret` in `skeen.json`, sent in the `X-API-Key` header). An empty value disables key authentication; endpoints that explicitly require a key remain unavailable.

- **cors_origin** (*array*): Browser origins allowed to read cross-origin API responses. This is not access control; set `secret` to require authentication.
  - `["*"]` — Allows access from any domain.
  - `["http://192.168.1.1:3000", "https://skeen-dash.web.app"]` — Restricts access strictly to specified origins.

- **dashboard** (*number*): `1` — Enables serving the HTML Dashboard page at route `/`, `0` — returns `404 Not Found`.

### API Secret Requirements

A non-empty secret must be at least 8 characters long and contain at least one ASCII letter (`A-Z` or `a-z`) and one digit (`0-9`). Special characters are not required. Predictable patterns such as `Password123!`, `1234567z`, and `Ab3-Ab3-Ab3` are rejected. For actual use, choose a unique, randomly generated key of at least 16 characters. ASCII letters, digits, `-`, and `_` are a browser-compatible choice.

The API checks the configured secret at startup, before opening the port. If the secret fails validation or the API configuration cannot be loaded, the server does not start and reports the error without printing the secret. Replace an existing weak secret before restarting with the updated API.

The dashboard checks the secret when saving the API settings form and trims leading and trailing whitespace. The connection form does not enforce these strength rules, so it can still send an existing key to an older backend that accepts it.

## 5. Authentication & Security

### Rate Protection & DoS Defense

The server incorporates strict system-level limits to protect router memory and execution resources:

1. **Request read timeouts**: The request line and all headers must arrive within a **10-second combined deadline**. Reading the request body has a separate **10-second timeout**.

2. **Request size limits**: The body is limited to **1 MB** (`1024 * 1024` bytes), the request line to **4096 bytes**, each header line to **8192 bytes**, and all headers combined to **16384 bytes**.

3. **Header Slowloris Protection**: A limit of **50 header lines** per connection is enforced. Exceeding a header limit returns `431 Request Header Fields Too Large`; an oversized body is rejected with `413 Payload Too Large`.

4. **Request rate limiting**: Each API instance has three independent limits. Each limit is shared across clients and uses a rolling 60-second window. CORS `OPTIONS` preflight requests do not count toward any limit.

| Requests | Limit per rolling 60 seconds |
| --- | ---: |
| Authorized polling: `GET /api/ping`, `GET /api/status`, `GET /api/system/status`, `GET /api/updates`, and `GET /api/backups` | 100 total |
| All other authorized requests to `/api/*`, including management commands | 100 total |
| Requests to `/api/*` with a missing or invalid `X-API-Key` when a `secret` is configured | 3 total |

Exceeding one limit does not affect the others. The server returns `429 Too Many Requests` with a `Retry-After` header specifying how many whole seconds to wait before retrying. Rejected `429` requests do not extend the wait.

Note: SKeen commands execute synchronously and are not limited by these socket timeouts. While a long-running command is executing, the single-threaded server cannot process other connections.

### API Key (X-API-Key)

If `secret` is configured (non-empty string), all endpoints starting with `/api/` require the header:

```http
X-API-Key: your_secret_key
```

If missing or invalid, the server returns `401 Unauthorized`. Both methods on `/api/updates` and `/api/backups` require a configured `secret`. If it is empty, they return `403 Forbidden` with `{"error":"key_required"}`.

### CORS & Security Headers

For successfully parsed requests, the server adds security and CORS headers. Malformed or oversized requests may receive only minimal HTTP headers; `OPTIONS` preflight requests use a separate response path.

- `Access-Control-Allow-Origin` — Returns `*` for a wildcard or the matching request origin for an explicit allowlist. Otherwise the header is omitted and the browser can block access to the response. This does not authenticate requests or prevent non-browser clients from reaching the API.
- `Vary: Origin` — Added with an allowed `Access-Control-Allow-Origin` header.
- `Vary: Accept-Encoding` — Added to responses from `/` because Dashboard delivery depends on gzip support. When both values apply, the server sends two `Vary` header lines; HTTP treats them as equivalent to one `Vary: Origin, Accept-Encoding`.
- `Access-Control-Allow-Methods: GET, POST, OPTIONS` — Advertises methods allowed for browser CORS preflight; it does not block direct HTTP requests by itself.
- `Access-Control-Allow-Headers: X-API-Key, Content-Type` — Allows browsers to send these headers in CORS requests.
- `X-Content-Type-Options: nosniff` — Prevents browsers from guessing the response MIME type.
- `X-Frame-Options: SAMEORIGIN` — Allows the page to be displayed in a frame only by the same origin.
- `Content-Type` — Response media type, such as `application/json`, `text/html`, or `text/plain`; present on regular responses.
- `Content-Length` — Response body size in bytes; present on regular responses.
- `Content-Encoding: gzip` — Added to the gzip-compressed Dashboard when the client supports it.
- `Connection: close` — The server closes the connection after the response; also sent for `OPTIONS` and some request-parsing errors.
- `Retry-After` and `Access-Control-Expose-Headers: Retry-After` — Sent with `429`; the latter lets browser code read the `Retry-After` value.
- `Cache-Control: no-store, no-cache, must-revalidate` — Added to regular responses; the separate `OPTIONS` response does not include it.

The `OPTIONS` response includes CORS and security headers, but not `Content-Type`, `Content-Length`, or `Cache-Control`. Some early failures (such as a timeout or an overlong request line) close the connection without an HTTP response; other parsing errors return only the status and `Connection: close`.

> **Important when deploying via KeenDNS/CrazeDNS (OS 4.2+):**
> To prevent the router's built-in proxy server from stripping the `Origin` header (provided that specific allowed domain names are specified in `cors_origin`) for requests from the external network, make sure that the corresponding option is enabled in the router's CLI for your application:
>
> ```text
> ip http proxy myapi preserve-origin
> system configuration save
> ```
> Where "myapi" is the 4th-level application DNS name from the KeenDNS/CrazeDNS section.

## 6. REST API Endpoints

### 1. GET /

Requests the main web interface page.

- **Method**: `GET`

- **Authentication**: Not required.

- **Details**: Behavior depends on the `dashboard` parameter in the configuration:
  - If `dashboard: 1`, returns the interface HTML code (`text/html; charset=utf-8`) with optional gzip compression (when requested via `Accept-Encoding: gzip`). In production mode, if the client lacks gzip support, the server returns `406 Not Acceptable`.
  - If `dashboard: 0`, the dashboard and its PWA assets return `404 Not Found`.

#### Dashboard Behavior

Saved connections without a custom name are shown as `Router0`, `Router1`, and so on. Domain names are partially masked in the connection list; IP addresses, single-label hostnames, and `*.localhost` are shown as entered. Editing a connection shows its full URL. This is display-only masking, not protection for stored connection details.

Selecting `skeen.json` in the file picker opens the settings form by default. The JSON editor is still available via the mode switch.

#### Installing the dashboard as a PWA

The dashboard, manifest, service worker, and icons ship in `skeen-api` and are served from the same origin, with no CDN or separate files on the router. At `http://192.168.1.1:3000/` the dashboard remains usable as a web page: browsers block service workers on plain HTTP LAN addresses. To use the PWA, open the dashboard over HTTPS with a trusted certificate via KeenDNS/CrazeDNS or a local HTTPS reverse proxy. Forward the site root and all dashboard paths to `skeen-api`, including `/sw.js`, `/manifest.webmanifest`, `/icons/`, and `/api/`. Use that same HTTPS URL in the dashboard connection settings. The interface can open offline, but router API responses are never cached.

#### Request Example:

```bash
curl -X GET http://192.168.1.1:3000/
```

- **Response**: HTML UI code (`text/html; charset=utf-8`).

### 2. GET /api/ping

Checks server availability and health.

- **Method**: `GET`

- **Authentication**: Required (if `secret` is set).

#### Request Example:

```bash
curl -X GET http://192.168.1.1:3000/api/ping \
     -H "X-API-Key: your_secret_key"
```

#### Successful Response (`200 OK`):

```json
{
  "status": "ok",
  "message": "pong"
}
```

### 3. GET /api/status

Retrieves SKeen system status and API version.

- **Method**: `GET`

- **Authentication**: `X-API-Key` is required if `secret` is configured.

- **Feature**: Data is served from a local TTL cache (3-second lifetime), eliminating redundant system process spawns during high-frequency UI polling.
- `running` indicates whether Sing-box is running: its PID is read from `/tmp/run/skeen.pid` and checked via `/proc/<pid>`.
- If Sing-box is stopped, the remaining data is not queried; `mode`, `version`, and `sb_version` are returned as `"unknown"`.
- If Sing-box is running, `mode` and the SKeen version (`version`) are read from the firewall hook. The Sing-box version (`sb_version`) is read from `/tmp/.skeen/version`; if the cache does not exist yet, `status --json` is called to initialize it.

#### Request Example:

```bash
curl -X GET http://192.168.1.1:3000/api/status \
     -H "X-API-Key: your_secret_key"
```

#### Successful Response (`200 OK`):

```json
{
  "success": true,
  "running": true,
  "mode": "tproxy",
  "version": "5.13.0",
  "sb_version": "1.14.0",
  "api_version": "1.4.0"
}
```

When Sing-box is stopped, the response keeps the same fields, but data requiring the firewall hook or version cache is not queried:

```json
{
  "success": true,
  "running": false,
  "mode": "unknown",
  "version": "unknown",
  "sb_version": "unknown",
  "api_version": "1.4.0"
}
```

### 4. GET /api/system/status

Retrieves hardware metrics and system resource load (CPU, RAM, SWAP, Entware `/opt` disk, network throughput, active connection count).

- **Method**: `GET`

- **Authentication**: `X-API-Key` is required if `secret` is configured.

- **Feature**: The aggregate response is cached for 1 second (TTL) in the Lua daemon. Within it, the default interface name is refreshed at most every 5 seconds, and `/opt` disk usage at most every 30 seconds.

#### Response Field Reference:

| Field | Type | Description |
| ----- | ----- | ----- |
| `device` | *string* | Router model name. |
| `cpu_load` | *number* | CPU load percentage (0 to 100). |
| `cpu_temp` | *number* | CPU temperature in degrees Celsius (°C). |
| `mem_used` | *number* | Used RAM memory size (in kilobytes, KB). |
| `mem_total` | *number* | Total RAM memory size (in kilobytes, KB). |
| `swap_used` | *number* | Used SWAP space (in kilobytes, KB). |
| `swap_total` | *number* | Total SWAP space (in kilobytes, KB; `0` if not configured). |
| `opt_used` | *number* | Used Entware `/opt` partition space (in kilobytes, KB). |
| `opt_total` | *number* | Total Entware `/opt` partition space (in kilobytes, KB). |
| `uptime` | *number* | System uptime in seconds. |
| `loadavg` | *array* | System load average percentage for 1, 5, and 15 minutes `[1m, 5m, 15m]`. |
| `def_iface` | *string* | Primary network interface name (e.g., `br0` or `eth3`). |
| `rx_speed` | *number* | Inbound network traffic speed (in bytes per second, B/s). |
| `tx_speed` | *number* | Outbound network traffic speed (in bytes per second, B/s). |
| `conn_cnt` | *number* | Total tracked active connections count from `/proc/net/nf_conntrack`. |

#### Request Example:

```bash
curl -X GET http://192.168.1.1:3000/api/system/status \
     -H "X-API-Key: your_secret_key"
```

#### Successful Response (`200 OK`):

```json
{
  "cpu_load": 12,
  "def_iface": "br0",
  "rx_speed": 1048576,
  "tx_speed": 524288,
  "conn_cnt": 142,
  "mem_used": 262144,
  "mem_total": 524288,
  "swap_used": 0,
  "swap_total": 0,
  "opt_used": 154200,
  "opt_total": 7771236
}
```

### 5. GET /api/files-list

Retrieves list of configuration files allowed for reading and editing.

- **Method**: `GET`

- **Authentication**: `X-API-Key` is required if `secret` is configured.

On the first request, the API queries SKeen for file paths and structure and stores the resulting map in memory. Subsequent requests use that cached map:

- `skeen`: Primary configuration file `skeen.json`.

- `pure_cidr`: CIDR list (`pure_cidr.list`).

- `singbox` / `sb_file_*`: Sing-box configurations (`config.json` or directory map array) queried via CLI command `skeen get_singbox_config --json`.

- **URL parameter**: The optional `refresh=true` parameter forces the cache to be rebuilt and returns the refreshed list. Use it after changing the location or set of configuration files. Without this parameter (or with another value), the current cache is returned.

#### Request Example:

```bash
curl -X GET http://192.168.1.1:3000/api/files-list \
     -H "X-API-Key: your_secret_key"
```

#### Force a list refresh:

```bash
curl -X GET "http://192.168.1.1:3000/api/files-list?refresh=true" \
     -H "X-API-Key: your_secret_key"
```

#### Successful Response (`200 OK`):

```json
[
  {
    "id": "pure_cidr",
    "name": "pure_cidr.list"
  },
  {
    "id": "skeen",
    "name": "skeen.json"
  },
  {
    "id": "singbox",
    "name": "config.json"
  }
]
```

### 6. GET /api/file

Reads the contents of a configuration file by its identifier (`id`).

- **Method**: `GET`

- **URL Parameters**: `name` (string) — file `id` (e.g., `skeen`, `pure_cidr`, `singbox`, `sb_file_0`). Default: `skeen`.

- **Authentication**: `X-API-Key` is required if `secret` is configured.

#### Request Example:

```bash
curl -X GET "http://192.168.1.1:3000/api/file?name=skeen" \
     -H "X-API-Key: your_secret_key"
```

#### Successful Response for JSON Files (`200 OK`):

All JSON files, including `skeen.json` and Sing-box configurations, are processed with `jsonfilter` and returned as normalized JSON. The `jsonfilter` build used here accepts (deletes) `//` and `/* */` comments.

```json
{
  "success": true,
  "content": {
    "auto_start": {
      "enabled": true
    }
  }
}
```

#### Successful Response for Text File (`200 OK`):

```json
{
  "success": true,
  "content": "192.168.1.0/24\n10.0.0.0/8\n"
}
```

### 7. POST /api/file

Replaces the entire configuration file with `content`; omitted fields are not preserved. While the shared lock is held by an update or backup operation, the API returns `409 Conflict` with `{"error":"An update is in progress"}`.

- **Method**: `POST`

- **Header**: `Content-Type: application/json`

- **Authentication**: `X-API-Key` is required if `secret` is configured.

#### Request Body (JSON):

- `name` (*string*): Target file identifier.

- `content` (*string|object*): New content. Can be passed either as a raw string or as a JSON object. If a string is provided, the server writes it directly without re-encoding; if a JSON object is provided, it is serialized and saved on the server. For text files (`.list`), pass a string.

#### Request Example (updating text file `pure_cidr`):

```bash
curl -X POST http://192.168.1.1:3000/api/file \
     -H "X-API-Key: your_secret_key" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "pure_cidr",
       "content": "192.168.1.0/24\n172.16.0.0/12\n"
     }'
```

#### Request Example (changing a setting in `skeen.json`):

Requires `jq`. The API returns normalized JSON, so this example preserves configuration values but not comments or formatting. Avoid concurrent edits between the read and write.

```bash
api=http://192.168.1.1:3000/api
key=your_secret_key
payload=$(curl -fsS -H "X-API-Key: $key" "$api/file?name=skeen" |
  jq -ce 'select(.success == true and (.content | type == "object")) |
    {name: "skeen", content: (.content | .firewall.trace = 1 | tojson)}') &&
  curl -fsS -H "X-API-Key: $key" -H 'Content-Type: application/json' \
    --data-binary "$payload" "$api/file"
```

#### Successful Response (`200 OK`):

```json
{
  "success": true,
  "message": "File updated"
}
```

### 8. POST /api/exec

Executes allowed CLI commands (`skeen <param>`).

During a normal SKeen startup, a firewall rule application error aborts the startup process. For `start` and `restart` via `/api/exec`, check the command output in the `stdout` field: the API merges standard output and CLI error output, but does not pass through the command exit code. A `200 OK` response with `"success": true` does not confirm that the firewall is configured or that Sing-box is running. The `0` exit code that the netfilter hook returns to NDM even upon failure applies only to the hook invocation itself.

- **Method**: `POST`

- **Header**: `Content-Type: application/json`

- **Authentication**: `X-API-Key` is required if `secret` is configured.

#### Allowed Commands (`param`):

`start`, `stop`, `restart`, `reload`, `kill`, `status`, `version`, `iface`, `connstat`, `test`, `rules`, `deps`, `check`, `format`, `dash`, `clean`, `sync`, `headers`, `sync <url>`, `tun list`, `tun create <ip> <dev>`, `tun delete <dev>`, `areload`, `aupdate`.

- `areload` schedules an API service restart after 2 seconds so the HTTP request can complete. Use it when `GET /api/updates` reports `api.restart_required: true` after an API update.
- `aupdate` checks for and installs an API update synchronously. On successful installation, it returns `"updated": true` and schedules an API service restart after 2 seconds. If the API is already up to date or installation fails, it returns `"updated": false` and leaves the service running. The dashboard uses [POST /api/updates](#11-post-apiupdates) for background updates.

While the shared update and backup lock is held, `POST /api/exec` returns `409 Conflict` with `{"error":"An update is in progress"}` for otherwise valid commands. For backups, use [POST /api/backups](#13-post-apibackups).

#### Response after a successful API update:

```json
{
  "success": true,
  "updated": true,
  "stdout": "[OK] API script updated to v1.2.1"
}
```

#### Request Body (JSON):

```json
{
  "param": "restart"
}
```

#### Request Example:

```bash
curl -X POST http://192.168.1.1:3000/api/exec \
     -H "X-API-Key: your_secret_key" \
     -H "Content-Type: application/json" \
     -d '{"param": "status"}'
```

#### Successful Response (`200 OK`):

```json
{
  "success": true,
  "stdout": "SKeen status: running\nService is active."
}
```

### 9. GET /api/dash

Retrieves the configured list of external APIs and management dashboards (Sing-box API, Clash API, etc.).

- **Method**: `GET`

- **Authentication**: Required (if `secret` is set).

- **Description**: Executes the system command `skeen dash --json` and returns an array of available dashboards along with their URLs.

#### Request Example:

```bash
curl -X GET http://192.168.1.1:3000/api/dash \
     -H "X-API-Key: your_secret_key"
```

#### Successful Response (`200 OK`):

```json
{
  "success": true,
  "data": [
    {
      "type": "api",
      "url": "http://192.168.1.1:9090"
    }
  ]
}
```

### 10. GET /api/updates

> Available starting with SKeen API 1.7.0 and SKeen 5.18.0.

Returns the last known update status for SKeen (`skeen`), sing-box (`singbox`), and SKeen API (`api`). This endpoint reads status only. Use `POST /api/updates` to start a release check.

- **Method**: `GET`
- **Authentication**: A configured `secret` and a valid `X-API-Key` are required.

#### Request Example

```bash
curl http://192.168.1.1:3000/api/updates \
  -H 'X-API-Key: your_secret_key'
```

#### Successful Response (`200 OK`)

```json
{
  "busy": false,
  "skeen": {
    "phase": "done",
    "result": "available",
    "current": "5.16.0",
    "latest": "5.17.0",
    "tag": "SKeen-v5.17.0",
    "url": "https://github.com/jinndi/SKeen/releases/tag/SKeen-v5.17.0",
    "first_install": false
  },
  "singbox": { "phase": "idle" },
  "api": { "phase": "idle", "current": "1.2.0", "restart_required": false }
}
```

| Field | Description |
| ----- | ----- |
| `busy` | The shared update and backup lock (`/opt/var/lib/skeen/updates/lock`) is held, including by a CLI operation. |
| `phase` | `idle` before a status is recorded, `done` on completion, or an active phase such as `check`, `apply`, `download`, `prepare`, `deps`, `install`, or `restart`. The phases depend on the component and operation. |
| `result` | Outcome when `phase` is `done`. `available` and `build_available` indicate an installable release or an alternative sing-box build. `current` means no update is offered, `installed` means the file was installed, and `interrupted` means an operation stopped before a final status was recorded. |
| `current`, `latest` | Installed version and version found by the release check, when known. Values may be absent or empty. |
| `tag`, `url` | Release tag to submit with `apply` and the release page when available. SKeen API reports a tag without a release URL. |
| `first_install` | `true` when the sing-box check or installation targets a first-time install. |
| `api.restart_required` | The installed API version differs from the version running in memory. |

Other terminal results include `disabled` (updates are disabled in SKeen settings), `external` (sing-box is managed externally), `missing` (the existing sing-box target could not be used), and failures such as `check_failed`, `install_failed`, `insufficient_space`, or `deps_failed`. `refresh_failed` means the SKeen script was replaced but its runtime copy could not be refreshed. `restart_failed` means sing-box was installed but the service could not be restarted. `recovery` means the updater could not restore service operation after an error.

### 11. POST /api/updates

> Available starting with SKeen API 1.7.0 and SKeen 5.18.0.

Starts a background release check or installation on the router. An accepted operation continues if the client closes the dashboard or disconnects.

- **Method**: `POST`
- **Header**: `Content-Type: application/json`
- **Authentication**: A configured `secret` and a valid `X-API-Key` are required.
- **Body limit**: 512 bytes.

#### Request Body (JSON)

| Field | Accepted Values |
| ----- | ----- |
| `component` | `skeen`, `singbox`, or `api`. |
| `operation` | `check` to find a release, or `apply` to install the release from a successful check. |
| `tag` | Required for `apply`. Copy the exact tag reported by `GET /api/updates` for the same component. Up to 88 characters using ASCII letters, digits, `.` and `-`. |

#### Request Examples

```bash
curl -X POST http://192.168.1.1:3000/api/updates \
  -H 'X-API-Key: your_secret_key' \
  -H 'Content-Type: application/json' \
  -d '{"component":"skeen","operation":"check"}'
```

Poll `GET /api/updates` about once per second until the component has `phase: "done"` and `busy` is `false`. If the API returns `429`, wait for the interval in `Retry-After`. If the result is `available` or `build_available`, submit the returned tag.

```bash
curl -X POST http://192.168.1.1:3000/api/updates \
  -H 'X-API-Key: your_secret_key' \
  -H 'Content-Type: application/json' \
  -d '{"component":"skeen","operation":"apply","tag":"SKeen-v5.17.0"}'
```

#### Successful Response (`202 Accepted`)

```json
{"accepted": true}
```

Poll `GET /api/updates` for progress and the final result. If the selected release changes and the final result is `release_changed`, run a new check. SKeen checks the candidate script's syntax and dependencies before replacing it and leaves the running service alone. A sing-box update can briefly interrupt the connection if the service was running. After a first sing-box installation, start the service separately when its configuration is ready. After an API update, wait for the lock to clear and use `POST /api/exec` with `{"param":"areload"}` if `api.restart_required` is `true`.

#### Request Errors

| Code | `error` | Description |
| ----- | ----- | ----- |
| `400` | `invalid_request` | Wrong content type, body over 512 bytes, or invalid JSON or fields. |
| `403` | `key_required` | No API key is configured. A missing or invalid request key returns `401` when a key is configured. |
| `409` | `busy`, `check_required` | An operation holds the lock, or `apply` requires a new check and its matching tag. |
| `503` | `missing_flock`, `update_dir_failed`, `update_lock_failed`, `update_state_failed`, `worker_unavailable` | The update process could not be started. |

### 12. GET /api/backups

Lists managed uncompressed `.tar` backups of `/opt/etc/skeen` in `/opt/var/lib/skeen/backups/`, newest first, and reports the last API backup job. Requires a configured `secret` and a valid `X-API-Key`.

```bash
curl http://192.168.1.1:3000/api/backups \
  -H 'X-API-Key: your_secret_key'
```

#### Successful Response (`200 OK`)

```json
{
  "busy": false,
  "limit": 5,
  "items": [
    {"id":"skeen-2026-12-06_174500.tar","kind":"manual","created":1796579100,"size":10240}
  ],
  "job": {"id":"K4mP2s","operation":"create","phase":"done","result":"created"}
}
```

| Field | Description |
| ----- | ----- |
| `busy` | The shared update and backup lock is held, including by a CLI operation. |
| `limit` | Number of regular backups retained. One pre-restore backup is retained separately. |
| `items` | Array of backups, empty when none exist. `id` is the filename, `kind` is `manual` or `safety`, `created` is a Unix timestamp in seconds, and `size` is the archive size in bytes. |
| `job` | Most recent API backup job, omitted if none is recorded. Its `id` matches the value returned by POST. `phase` starts as `create`, `restore`, `delete`, or `import`. Restore and import report `validate`; restore also reports `protect` and `replace`. At `done`, read `result`. |

### 13. POST /api/backups

Starts a background backup operation on the router. Requires `Content-Type: application/json`, a configured `secret`, and a valid `X-API-Key`. The request body limit is 1,024 bytes.

- `operation`: `create`, `restore`, or `delete`.
- `id`: Required for `restore` and `delete`. Pass the exact filename from `items[].id`, without a path. Omit it for `create`.

```bash
curl -X POST http://192.168.1.1:3000/api/backups \
  -H 'X-API-Key: your_secret_key' \
  -H 'Content-Type: application/json' \
  -d '{"operation":"create"}'
```

#### Accepted Response (`202 Accepted`)

```json
{"job":"K4mP2s"}
```

This confirms the job started, not that it succeeded. Poll `GET /api/backups` about every two seconds until the matching `job.id` has `phase: "done"` and `busy` is `false`. On `429`, wait for `Retry-After`. Only the latest job is retained.

Successful results are `created`, `restored`, and `deleted`. `prune_failed` and `restore_prune_failed` mean the backup was created or the files were restored, respectively, but old backups could not be pruned. Other results include `not_found`, `no_config`, `no_space`, `invalid_archive`, `storage_failed`, `create_failed`, `restore_failed`, `delete_failed`, and `interrupted`.

Restore validates and stages the archive before replacing files and saves a pre-restore backup when current configuration exists. Restore does not restart services. Apply restored settings separately. Existing `.tar.gz` files are not managed or migrated.

| Code | `error` | Description |
| ----- | ----- | ----- |
| `400` | `invalid_request` | Invalid content type, body size, JSON, operation, or archive ID. |
| `403` | `key_required` | No API key is configured. A missing or invalid request key returns `401` when configured. |
| `409` | `busy` | Another operation holds the shared lock. |
| `503` | `skeen_unsupported`, `missing_flock`, `storage_failed`, `update_dir_failed`, `update_lock_failed` | The installed SKeen does not support the backup API or the operation could not start. GET can return `skeen_unsupported` if it cannot read the list. |

### 14. Backup archive transfers

Both routes require a configured `secret` and a valid `X-API-Key`:

- `GET /api/backups/archive?id=<archive-id>` streams the archive as `application/x-tar` with `Content-Disposition: attachment`. Use the ID from the backup list.
- `POST /api/backups/archive` accepts a raw, uncompressed TAR body with `Content-Type: application/x-tar` and `Content-Length` between 1 byte and 64 MiB. It returns `202 Accepted` with `{"job":"…"}`; poll `GET /api/backups` for the final result (`imported` on success).

Transfers have a 120-second deadline and time out after 10 seconds without data transfer. Oversized uploads return `413`, and insufficient staging space returns `507`. Import validates the archive before publishing it under a new SKeen filename. It counts toward the regular backup limit but does not restore configuration. The 1 MiB body limit remains unchanged for other routes.

Before a new upload, SKeen removes abandoned upload directories older than 24 hours. This cleanup does not touch completed archives.

## 7. HTTP Response Codes

| Code | Status | Description |
| ----- | ----- | ----- |
| `200` | **OK** | Request completed successfully. |
| `202` | **Accepted** | An update or backup operation started in the background. |
| `204` | **No Content** | Successful response for `OPTIONS` CORS preflight request. |
| `400` | **Bad Request** | Malformed HTTP request, invalid JSON, or unregistered command in `/api/exec`. |
| `401` | **Unauthorized** | Missing or invalid `X-API-Key` header. |
| `403` | **Forbidden** | `/api/updates` and `/api/backups` require a configured API key. |
| `404` | **Not Found** | The route does not exist, the dashboard is disabled, or the archive is unavailable for download. |
| `406` | **Not Acceptable** | The client did not send the required `Accept-Encoding: gzip` header needed to serve the embedded dashboard at `/`. |
| `408` | **Request Timeout** | An archive upload exceeded the 120-second deadline or no data arrived for 10 consecutive seconds. |
| `409` | **Conflict** | The shared update and backup lock is held or an installation requires a matching release check. |
| `413` | **Payload Too Large** | The request body exceeds **64 MiB** for `POST /api/backups/archive` or **1 MiB** for other routes. |
| `429` | **Too Many Requests** | Rate limit exceeded. See the `Retry-After` header. |
| `431` | **Request Header Fields Too Large** | Number of header lines exceeds the **50 line** limit (Slowloris mitigation). |
| `500` | **Internal Server Error** | File write error, or `jsonfilter` could not be started / could not parse a JSON file for `GET /api/file`. |
| `503` | **Service Unavailable** | An update or backup operation is unavailable or could not start, or the server could not read `/proc/uptime` (`System uptime unavailable` or `Rate limiter unavailable`). |
| `507` | **Insufficient Storage** | Not enough disk space to stage the archive upload via `POST /api/backups/archive`. |

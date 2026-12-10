# Sub-Lite — Sing-box Configuration Generator

[🇷🇺 Русский](./README.md) | 🇬🇧 **English**

Online version: [https://sub-lite.web.app](https://sub-lite.web.app)

Sub-Lite is a static SKeen web tool for building Sing-box configurations in the browser from subscriptions and manually added nodes. It has far fewer features compared to Sub-Store, but it is for anyone who finds Sub-Store difficult to set up or wants to build a configuration without installing it.

## Features and Limitations

- **No backend or server-side Node.js:** subscription parsing, country detection, and configuration assembly run entirely in the browser using `proxy-utils.esm.mjs` from [Sub-Store](https://github.com/sub-store-org/Sub-Store) and SKeen's template rules.
- **Flexible template support:** pick a ready-made configuration preset from `sub-store/templates/` (SKeen, SKeen Lite, Android, Linux, Windows), paste your own JSON template, or turn templates off completely to produce a raw list of converted nodes.
- **Visual group rule builder:** configure node selection per `selector` and `urltest` group (all, filter matching, or none), regex and country inclusion/exclusion filters, automatic country `urltest` groups (for 2 or more nodes from the same country), protocol type exclusion, and latency tolerance.
- **Four independent node sources:**
  - *Subscription URLs:* standard HTTP/HTTPS provider links (supports custom headers via `#headers={...}`, obtainable in SKeen via `skeen headers`).
  - *Nodes or subscription content:* manually pasted URIs (`vless://`, `vmess://`, `ss://`, `trojan://`, `hysteria2://`, `tuic://`, `wireguard://`), Surge / Loon / Quantumult X single-line syntax, Clash/mihomo single-line YAML/JSON, or full Base64/Clash YAML subscriptions.
  - *Sing-box subscriptions (JSON):* remote JSON sing-box configuration URLs with automatic extraction of `outbounds` and `endpoints` (service types `selector`, `urltest`, `direct`, `block` are omitted).
  - *Sing-box local nodes (JSON):* direct sing-box node and endpoint objects without third-party converter passes (analogous to the `fileName` parameter in the SKeen Sub-Store template engine).
- **Independent toggles and privacy masking:** each source can be toggled on/off independently (disabled sources are omitted from config generation), and private URLs, tokens, and keys are masked with blur and eye-icon toggles.
- **Network fault tolerance:** remote fetches have a 5-second timeout. Unavailable subscriptions due to CORS or network errors are skipped with status warnings without aborting generation from other sources.
- **Deterministic node ordering in groups:** selector groups follow the template specification: template items → country auto-groups → Sing-box custom nodes (`outbounds`, then `endpoints`) → subscription/manual nodes (`endpoints`, then `outbounds`) → singleton country nodes.
- **Backup export and import:** export all settings, templates, rules, and sources into a portable JSON backup file and restore with `sub-lite` signature validation.
- **Styling and accessibility:** Catppuccin Mocha dark theme and light theme with system auto-detection (`auto`, `light`, `dark`), language toggle (RU/EN), collapsible accordion sections, custom Dashboard-style select dropdowns, and mobile responsiveness.
- **Browser limitations:** subscription URLs are fetched directly by the browser. The Fetch API prohibits custom `User-Agent` headers. If a provider blocks requests without a specific User-Agent or disallows CORS, paste the content manually into the second source field. Sub-Lite does not provide an automated server sync endpoint for `skeen sync` — copy the generated JSON manually into your Sing-box configuration.
- **Local storage:** all settings, templates, rules, and sources are stored in browser `localStorage`. On a shared computer, use **“Clear saved data”** before leaving.

## Local Run

`sub-lite/proxy-utils.esm.mjs` is excluded from Git. Before running locally, download it from the latest Sub-Store release (requires `curl`, `jq`, and `sha256sum`):

```sh
make update-sub-lite-proxy-utils
```

Start any static HTTP server (browsers block ES modules over `file://`):

```sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory sub-lite
```

Open [http://127.0.0.1:8000/](http://127.0.0.1:8000/).

## Layout and Maintenance

| File / directory | Purpose |
| --- | --- |
| `index.html`, `style.css`, `favicon.svg` | Markup, styles, modal dialogs, and Sub-Lite icon. |
| `app.mjs` | UI logic, rule builder, source fetching, and `localStorage` persistence. |
| `config.mjs` | Template validation, `#headers` parsing, duplicate-tag protection, and JSON assembly. |
| `countries.mjs` | Browser subset of country detection and `urltest` grouping from `sub-store/template.js`. |
| `i18n.mjs` | Russian and English UI localization. |
| `templates/` | Mirror of the presets from `sub-store/templates/`. |
| `proxy-utils.esm.mjs` | Sub-Store node converter (ignored by Git). |
| `firebase.json`, `dist/` | Firebase Hosting config and staged publish directory (`dist/` is ignored by Git). |

Commands from the repository root:

| Command | Result |
| --- | --- |
| `make sync-sub-lite-templates` | Replace `sub-lite/templates/` with the current `sub-store/templates/`. |
| `make update-sub-lite-proxy-utils` | Download and SHA-256 verify the latest `proxy-utils.esm.mjs`. |
| `make build-sub-lite` | Sync templates, download the converter if missing, and build `sub-lite/dist/`. |
| `make deploy-sub-lite` | Build and deploy `sub-lite/dist/` to Firebase Hosting (`sub-lite`). |

For manual deployment from `main`, use the `.github/workflows/firebase-hosting-sub-lite.yml` GitHub Actions workflow.

## Related Documentation

- [Русская версия](./README.md)
- [SKeen Sub-Store template guide](../sub-store/README-EN.md)
- [Repository overview](../README-EN.md)

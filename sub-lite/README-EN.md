# Sub-Lite — Sing-box Configuration Generator

[🇷🇺 Русский](./README.md) | 🇬🇧 **English**

Online version: [https://sub-lite.web.app](https://sub-lite.web.app)

Sub-Lite is a static SKeen web tool for building Sing-box configurations in the browser from subscriptions and manually added nodes. It has far fewer features compared to Sub-Store, but it is for anyone who finds Sub-Store difficult to set up or wants to build a configuration without installing it.

## Features and Limitations

- **No backend or server-side Node.js:** subscription parsing, country detection, and configuration assembly run in the browser using `proxy-utils.esm.mjs` from [Sub-Store](https://github.com/sub-store-org/Sub-Store) and SKeen's template rules.
- **Optional templates:** pick a preset from `sub-store/templates/`, paste your own JSON template, or turn templates off to convert nodes only.
- **Visual group builder:** configure per-group node inclusion/exclusion rules, automatic country `urltest` groups (for two or more nodes from one country), excluded node types, and latency tolerance for `selector` and `urltest` groups.
- **Combined sources:** combine multiple subscription URLs (including `#headers={...}`, which can be generated in SKeen via `skeen headers`) and manually pasted single-line proxy protocols, JSON, JSON5, YAML, URIs, or full Base64/YAML subscriptions.
- **Browser limitations:** subscription links are fetched directly from providers. Due to browser security standards, custom `User-Agent` headers cannot be sent (it is a forbidden header name in the Fetch API). If a provider requires a specific `User-Agent` or blocks requests via CORS, fetch the subscription externally (e.g. using `curl -H "User-Agent: ..."`) and paste the content manually. Sub-Lite does not provide a URL for automatic sync with `skeen sync` — copy the generated JSON and replace your Sing-box configuration manually.
- **Local storage:** templates, rules, links (including secrets), and manual nodes are saved in `localStorage`. On a shared computer, click **“Clear saved data”** at the top before leaving; your language preference is preserved.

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

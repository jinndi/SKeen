<p align="center">
<img src="./assets/logo.png" alt="SKeen" width="100">
</p>

<h1 align="center">SKeen</h1>

> Transparent proxying on Keenetic and Netcraze routers, powered by `sing-box`.

[![Build](https://github.com/jinndi/SKeen/actions/workflows/release.yml/badge.svg)](https://github.com/jinndi/SKeen/actions/workflows/release.yml) [![SKeen](https://img.shields.io/github/v/release/jinndi/SKeen)](https://github.com/jinndi/SKeen/releases/latest) [![License](https://img.shields.io/github/license/jinndi/SKeen)](https://raw.githubusercontent.com/jinndi/SKeen/refs/heads/main/LICENSE) [![sing-box-latest](https://img.shields.io/github/v/release/SagerNet/sing-box?label=sing-box-latest&display_name=tag)](https://github.com/SagerNet/sing-box/releases/latest) ![Size](https://img.shields.io/github/languages/code-size/jinndi/SKeen) [![Ask DeepWiki](https://img.shields.io/badge/Ask-DeepWiki-5B5BD6)](https://deepwiki.com/jinndi/SKeen)

🇺🇸 **English** | [🇷🇺 На русском](./README.md) | [📖 Documentation](https://jinndi.github.io/SKeen/) | [🧩 FAQ](docs/FAQ.md)


## Features

- 🌐 **Network modes:** TProxy, TUN and DNS (IPv4 / IPv6), [basic examples](./examples/basic/).
- 🛡️ **Kill Switch for TProxy:** prevents direct WAN access from the selected LAN bridge when TProxy interception is unavailable. It protects IPv4 and IPv6 traffic and stays active by default when SKeen stops. [How it works](./docs/KILLSWITCH.md).
- ⚡ **Performance:** fast Firewall rule application, [benchmarks](./docs/PERFOMANCE.md).
- 🗂️ **DNS and routing:** DNS interception or redirection, proxying via FakeIP.
- 📦 **sing-box and configurations:** various [installation channels](./docs/SING-BOX-CHANNELS.md) and [configuration templates](./configs/).
- 🧩 **Dashboard and API:** a very lightweight Lua API server with a built-in [dashboard](./dashboard/README-EN.md).
- 🔗 **Synchronization:** integration with [Sub-Store](./sub-store/README-EN.md) (recommended) or using [Sub-Lite](https://sub-lite.web.app).
- 📊 **Memory usage.** The dashboard uses about 2–3 MB of the router's RAM.
- 💾 **Disk space.** `skeen-api` and `skeen` files take up ~300 KB and ~100 KB respectively, `opkg` dependencies take up ~2 MB.
- 🛠️ **Additional:** proxying the router's own traffic, independence from the RCI API, and optimized network.

## Requirements

- Up-to-date router firmware (version 4.3 or higher).
- Entware installed and configured.
- The "Kernel modules for Netfilter" component installed.
- `curl` installed (`opkg install curl`).

## Recommendations

- At least 256 MB of RAM and an ARM processor are recommended to get the most out of it.
- Set up a [reboot schedule](https://support.keenetic.com/peak/kn-2710/en/22354-rebooting-a-router-on-schedule.html) for the router at least once a day.
- Install Sub-Store by any convenient method for [config synchronization](./sub-store/) of sing-box.
- A love of sing-box and an understanding of how its configurations work.

## Installation

**Run the command in SSH from the Entware environment:**

```sh
curl -Ls https://raw.githubusercontent.com/jinndi/SKeen/static/install.sh | sh
```

The installer will ask you to choose a language. After that, you will be offered to install `sing-box`; all available installation options are described in the [sing-box channels table](./docs/SING-BOX-CHANNELS.md).

> [!TIP]
> Nothing gets installed **at all**?
>
> Try the [offline Entware installer with SKeen preinstalled](https://github.com/jinndi/SKeen/tree/static/entware).

<details>
<summary>Folder and file structure</summary>
<br>

```
/opt/
├── bin/
│   ├── skeen                  # Main SKeen management script
│   ├── skeen-api              # SKeen API script (starting from version 5.9.0)
│   └── skeen-box              # sing-box binary (if installation was chosen)
│
├── etc/
│   ├── init.d/
│   │   └── S99SKeen           # Autostart script on system startup
│   ├── ndm/netfilter.d/
│   │   └── skeen_firewall.sh  # Firewall rules (created on startup)
│   └── skeen/
│       ├── skeen.json         # SKeen configuration
│       ├── config.json        # sing-box configuration
│       └── ruleset/           # Folder with .srs files for initial startup
│
├── tmp/                       # Temporary download files
└── var/lib/skeen/             # Persistent SKeen data
    ├── backups/               # Configuration backups
    └── updates/               # Update status and shared lock

/tmp/  (RAM disk) - synced to memory:
├── .skeen/
│   ├── skeen.sh               # Copy of the script - after start/restart
│   ├── skeen.json             # Config cache - when the source changes
│   └── version                # sing-box version cache - when the binary changes
└── run/
    ├── skeen.pid              # PID file of the sing-box process
    └── skeen-api.pid          # PID file of the skeen-api process
```

> The directory with all main settings (`/opt/etc/skeen`) is preserved when SKeen is removed and is not overwritten on reinstall if it already exists. Delete it manually if needed.

</details>

<details>
<summary>Installed dependencies</summary>
<br>

During installation, the following dependencies will be added via the opkg package manager:

| Package | Size (KB) |
| --- | ---: |
| `lua` | 20 |
| `luasocket` | 248 |
| `iptables` | 636 |
| `ip-full` | 356 |
| `ipset` | 8 |
| `conntrack` | 88 |
| `tar` | 476 |
| `jsonfilter` | 28 |
| `logger` | 48 |
| `flock` | 36 |
| **Total** | **1944** |

These packages take up just under 2 MB, and most are standard utilities across different operating systems.

They will not be removed along with SKeen. If needed, simply remove them manually via `opkg remove <package_name>`.
</details>

## Configuration

**Configure the settings:**

1. SKeen - in the file [`/opt/etc/skeen/skeen.json`](./docs/CONFIGURATION.md).
2. sing-box - in the file [`/opt/etc/skeen/config.json`](./examples/configs/stable/config-commented.jsonc).

This can be done from the Dashboard.

## Dashboard

To manage SKeen and sing-box on the local network and remotely, starting from version 5.9.0, you can use the web panel at https://skeen-dash.web.app or the built-in one running on the router (get the link in the terminal after installation).

By default, the API uses port `3000` without mandatory authentication. In the `services.api` section of `skeen.json`, you can change the port and set `secret` to enable authentication. `cors_origin` controls which browser origins can read API responses and does not replace the secret. Set a secret before exposing the API beyond a trusted network.

**Install as an app (PWA).** Open the dashboard and choose “Install app” in your browser menu. On iPhone or iPad, use Share → Add to Home Screen in Safari. The built-in dashboard requires HTTPS with a trusted certificate for PWA installation; plain HTTP on the router’s IP address still works as a regular web page. Only the interface is available offline; managing SKeen requires a connection to the router. [Set up HTTPS for the built-in dashboard](./docs/SKEEN-API.md#installing-the-dashboard-as-a-pwa).

Dashboard source (with preview): [dashboard/README-EN.md](./dashboard/README-EN.md).

For more details, read the description and setup in [docs/SKEEN-API.md](./docs/SKEEN-API.md).

## CLI commands

Example of usage via SSH: starting the daemon with `skeen start`

When using the router's Web CLI, add `exec` before the command. For example: `exec skeen reload`

> The output in the Web CLI is limited to 8 lines and by execution time, but this does not affect the correct execution of commands.

Running the `skeen` command without parameters opens the management menu in SSH. Use `skeen help` for help.

For the full list of commands, see [docs/COMMANDS.md](./docs/COMMANDS.md).

## Useful links

**Synchronization**
- [Sub-Store Docker](https://github.com/jinndi/Sub-Store-Docker) - on a VPS or locally via Docker.
- [Sub-Store Desktop](https://github.com/jinndi/sub-store-gui) - desktop version based on Electron.
- [Sub-Store Android](https://github.com/sionnx/SubCase) - for mobile management.
- [Sub-Lite](https://sub-lite.web.app) - a browser-based parody of Sub-Store with no Node.js backend.
- [GUI.for.SingBox sync plugin](https://github.com/jinndi/sync-profile-to-skeen) - plugin (may still be working).

**Rulesets**
- SagerNet [geosite](https://github.com/SagerNet/sing-geosite/tree/rule-set) and [geoip](https://github.com/SagerNet/sing-geoip/tree/rule-set) rule-sets.
- [jinndi](https://github.com/jinndi/singbox_ruleset) - SKeen rule-sets.
- [karing](https://github.com/KaringX/karing-ruleset/tree/sing) - KaringX rule-sets.
- [senshinya](https://github.com/senshinya/singbox_ruleset/tree/main/rule) - another set.

**Other**
- [sing-box.sagernet.org](https://sing-box.sagernet.org) - official sing-box documentation.
- [core-tutorial.argsment.com](https://core-tutorial.argsment.com/singbox) - sing-box reference.
- [singbox-internals](https://singbox-internals.hidandelion.com/ru/) - sing-box from the inside.
- [Review of modern sing-box 1.14](https://www.qichiyu.com/1111.html) - in Chinese.
- [Full Sub-Store review](https://www.qichiyu.com/1119.html) - in Chinese.
- [edgetunnel.ru](https://github.com/jinndi/edgetunnel.ru) - serverless VLESS/Trojan/SS with no VPS or custom domain required.
- Claude Code and Codex: [Sign up using my referral link](https://teamorouter.com/?i=8c6d270ecd) to support the project.

# All Available Commands

Usage: `skeen <command> [options]`

| Command | Description | Web CLI | API |
| :--- | :--- | :---: | :---: |
| `start` | Start service | ✓ | ✓ |
| `stop` | Stop service | ✓ | ✓ |
| `restart` | Full restart | ✓ | ✓ |
| `reload` | Reload sing-box only | ✓ | ✓ |
| `kill` | Force stop | ✓ | ✓ |
| `status` | Show status | ✓ | ✓ |
| `version` | Show version | ✓ | ✓ |
| `help` | Help about any command | - | - |
| `iface` | Show network interface table | - | ✓ |
| `connstat` | Connection diagnostics | - | ✓ |
| `update` | Check and install updates | - | ✓ |
| `test` | Test firewall rules | ✓ | ✓ |
| `rules` | Show firewall chains and routing | ✓ | ✓ |
| `deps` | Check dependencies | ✓ | ✓ |
| `check` | Check configuration | ✓ | ✓ |
| `format` | Format sing-box configuration | ✓ | ✓ |
| `api` | sing-box API management commands | - | - |
| `dash` | Get API links for management panels | ✓ | ✓ |
| `reset` | Reset `/opt/etc/skeen` to default | - | - |
| `clean`¹ | Clear sing-box cache file | ✓ | ✓ |
| `sync`² | Synchronize sing-box configuration | ✓ | ✓ |
| `headers` | Generate fake client headers for subscriptions | - | ✓ |

1 - removes the file used by `experimental.cache_file`, for example, to clear cached rule sets and DNS state. If FakeIP ranges are detected and `conntrack` is available, SKeen also attempts to remove connection-tracking entries for those destination ranges. Restart SKeen to apply the change.

2 - accepts the sing-box JSON configuration URL as the second parameter (HTTP or HTTPS); optional if the address is set in `singbox.config.url`

Run `skeen rules` over SSH for the full report. It includes `ip rule` and routing tables `main`, `12` (TProxy), `13` (Kill Switch), and any additional tables referenced by SKeen's direct rules. It works even when sing-box is stopped and does not modify rules or reset counters.

**Backups**

| Command | Description |
| :--- | :--- |
| `skeen backup create` | Create an uncompressed `.tar` archive of `/opt/etc/skeen` |
| `skeen backup restore <name>` | Restore a backup without restarting services |
| `skeen backup delete <name>` | Delete a backup after confirmation |
| `skeen backup list` | List managed backups |

Pass the `.tar` filename without a path. In a terminal, `skeen backup restore` without a name lists the archives and prompts for one. For scripts, `backup list --json` includes backup metadata and the last API job, and `backup delete <name> --yes` confirms deletion without a terminal.

Backups are stored in `/opt/var/lib/skeen/backups/`. SKeen keeps up to five regular backups and one pre-restore backup. Existing `.tar` archives are left untouched and are not listed. The **Backups** panel uses the [dedicated backup API](SKEEN-API.md#12-get-apibackups), not the Web CLI or `/api/exec`.

**OpkgTun manager (KeeneticOS v5+, from SSH & API)**

| Command | Description |
| :--- | :--- |
| `skeen tun create <ipv4> <name>` | Create interface with IP address and name |
| `skeen tun delete <name>` | Delete interface by name |
| `skeen tun list` | List all OpkgTun interfaces |

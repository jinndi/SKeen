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
| `deps` | Check dependencies | ✓ | ✓ |
| `check` | Check configuration | ✓ | ✓ |
| `format` | Format sing-box configuration | ✓ | ✓ |
| `api` | sing-box API management commands | - | - |
| `dash` | Get API links for management panels | ✓ | ✓ |
| `backup` | Create archive of `/opt/etc/skeen` | ✓ | ✓ |
| `backups` | List created archives in `/opt` | ✓ | ✓ |
| `restore`¹ | Restore `/opt/etc/skeen` from archive in `/opt` | ✓ | ✓ |
| `reset` | Reset `/opt/etc/skeen` to default | - | - |
| `clean`² | Clear sing-box cache file | ✓ | ✓ |
| `sync`³ | Synchronize sing-box configuration | ✓ | ✓ |
| `headers` | Generate fake client headers for subscriptions | - | ✓ |

1 - archive name can be passed as the second parameter with a `.tar` extension to immediately start the backup restore process

2 - clears the cache file. This is required when using the `experimental.cache_file` feature in sing-box, for example, to reset the cache of loaded rule_set and DNS query history.

3 - accepts the sing-box JSON configuration URL as the second parameter (HTTP or HTTPS); optional if the address is set in `singbox.config.url`

**OpkgTun manager (KeeneticOS v5+, from SSH & API)**

| Command | Description |
| :--- | :--- |
| `skeen tun create <ipv4> <name>` | Create interface with IP address and name |
| `skeen tun delete <name>` | Delete interface by name |
| `skeen tun list` | List all OpkgTun interfaces |

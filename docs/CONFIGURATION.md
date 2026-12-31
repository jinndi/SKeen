# Configuration

### Settings

> [!NOTE]
> After making changes to the file, a restart via `skeen restart` or through the menu is required

The file `/opt/etc/skeen/skeen.json` has the following settings:

```jsonc
{
  "auto_start": {      //// Automatic startup configuration for SKeen including Sing-box.
    "enabled": 1       // SKeen autostart on router reboot (0 = disabled)
  },
  "policy": {          //// Access policy configuration for the specified network segment.
    "enabled": 0,      // Enable routing based on segment policy (1 - enable, 0 - disable)
    "segment": "br0"   // Name of the segment interface (Bridge) whose policy will be used;
                       // starts with "br" followed by a number starting from 0.
                       // The number can be found in the URL under the "Segments" section,
                       // e.g., http://192.168.1.1/segments/Bridge1 corresponds to "br1".
                       // Alternatively, use the command: skeen iface
  },
  "network": {         //// Network configuration
    "ipv6": 1,         // If 0, forcefully disables the entire IPv6 stack (disable_ipv6=1
                       // on all interfaces, with backup and restore on stop)
    "tuning": 0        // Enable sysctl network optimization (1 = on).
                       // At 0, the profile is not applied; reboot to clear its changes.
  },
  "singbox": {         //// Sing-box configuration
    "config": {        // + Configuration file path: /opt/etc/skeen/config.json
      "use_dir": 0,    // If 1, a configuration folder is used instead of a file.
                       // - Folder path: /opt/etc/skeen/config/
      "url": "",       // URL (http:// or https://) for syncing configuration
                       // via `skeen sync` by default (optional)
      "split": 1       // If 1, the synced config via link (skeen sync) will be split
                       // into files named after the top-level Sing-box configuration keys.
                       // Available only when use_dir = 1.
    },
    "api": {           // + sing-box API settings for commands via the intermediary layer (skeen api)
                       // sing-box version 1.14.beta.15 or higher is required
      "url": "",       // URL to the sing-box API service; default http://127.0.0.1:9999
      "secret": ""     // API secret key; specify this if it is set in the sing-box configuration.
    },
    "external": {      // + External Sing-box usage
      "enabled": 0,    // If set to 1, an external Sing-box binary is used;
                       // its installation, updates, and removal are managed manually.
      "path": "",      // Full path or file name (default: /opt/bin/sing-box),
                       // setting just the name is allowed if it is in PATH.
      "config": {      // Configuration file for external Sing-box (optional)
        "use_dir": 0,  // Similar to the singbox.config object above,
        "url": "",     // its values will be used if keys are not specified.
        "split": 1
      },
      "api": {         // Parameters for accessing the sing-box API (optional)
        "url": "",     // Similar to the singbox.config object above,
        "secret": ""   // its values will be used if keys are not specified.
      }
    }
  },
  "firewall": {        /// SKeen firewall configuration (iptables chains/rules)
    "intercept": {     // + Interception rules to the Sing-box core
      "dns": 1,        // Intercept DNS queries in TProxy mode (0 = disabled),
                       // ignored if redirect_dns is configured (see below)

      "fakeip": {      // Interception based on Sing-box FakeIP DNS
        "enabled": 0,  // If set to 1, includes the FakeIP pool in TProxy interception;
                       // all other traffic goes directly, bypassing sing-box:
                       // - Requires firewall.intercept.dns or firewall.redirect_dns to be enabled,
                       //   along with sing-box DNS configuration.
                       // - The exclude.port/cidr exceptions will function as normal.
        "use_clients": 1, // Restrict FakeIP interception to clients in the clients list (0 = disabled).
                       // If 0 (or the list is empty), interception applies to all clients
                       // and the clients list is ignored.
        "clients": []  // MAC addresses of clients that require FakeIP interception
                       // Example: [ "0e:2e:3e:22:00:13", "1e:1c:3a:21:01:20" ] or "0e:2e:3e:22:00:13"
                       // For stable operation, set a static (non-randomized) MAC address on these clients;
                       // this is configured on the client devices and is usually only needed for smartphones.
      }
    },
    "exclude": {       // + Exclude rules from Sing-box core interception
      "port": [
        "137:139",     // Ports excluded from TProxy
        445, 1900      // (80 and 443 won't be added, exclude only the necessary system ones.)
      ],
      "ipv4_cidr": [], // IPv4 subnets excluded from TProxy
                       // Example: [ "192.87.1.0/24", "192.12.1.1" ]

      "ipv6_cidr": []  // IPv6 subnets excluded from TProxy
                       // Example: [ "2001:db8::/32", "2001:db8::1" ]
    },
    "redirect_dns": {  // + DNS query redirection (as an alternative to interception)
      "enabled": 0,    // Set to 1 to enable DNS redirection before system rules
      "to_port": "",   // The port to which DNS requests will be redirected
      "use_policy": 1  // Use defined policy if configured (0 = disabled)
    },
    "proxy_router": 1, // If set to 1, proxy traffic from the router's own services.
                       // Available in TProxy mode;
                       // subnet exclusions, as well as port bypass and interception rules, are respected.
                       // the router's own DNS traffic to destination port 53 bypasses SKeen.
    "proxy_ipv6": 0,   // Control IPv6 proxying:
                       // 0 = disable proxy (IPv6 stack remains active), 1 = enable proxy.
    "killswitch": {
      "enabled": 1,   // Protect the entire bridge named in policy.segment (tproxy only).
      "disable_on_stop": 0  // Set to 1 to remove the Kill Switch on skeen stop or skeen kill.
    },
    "trace": 0,        // When set to 1, enables verbose output of executed commands
                       // and step timings for diagnostics and bottleneck analysis.
                       // Recommended to keep disabled during normal operation. (SKeen v5.23.0+)
  },
  "services": {        //// Additional services configuration
    "api": {           // + API Service (standalone script starting from version 5.9.0)
      "auto_start": 1, // If set to 1, the API service starts automatically on router reboot.
      "port": 3000,    // Port on which the server listens, default is 3000
      "secret": "",    // Secret authentication key (Header `X-API-Key`).
                       // If empty, authentication is disabled.
      "cors_origin": [ // List of allowed origins for browser-based API requests
        "*"            // * — allows access from any domain (default)
      ],               // ["http://192.168.1.1:3000", "https://skeen-dash.web.app"] —
                       //  restricts access strictly to specified origins.
      "dashboard": 1   // Enables serving the HTML Dashboard page at route `/`,
                       // if set to 0, returns 404 Not Found.
    },
    "proxy": {         // + Local proxy service for update and sync commands
      "enabled": 0,    // If set to 1, a local proxy (127.0.0.1) is used
      "port": "",      // Local proxy port (SOCKS5 or mixed)
      "user": "",      // Username for authentication (optional)
      "pass": ""       // Password for authentication (required if username is provided)
    }
  },
  "update": {          /// Update settings (skeen update)
    "singbox": {       // Sing-box updates (does not work with singbox.external.enabled=1)
      "enabled": 1,    // Enable Sing-box update check (0 = disabled)
      "beta": 0,       // If set to 1, enables checking for pre-release versions (alpha, beta, rc)
      "channel": ""    // Release channel: official, skb, skb-upx, pdk, pdk-full, lx, or lx-upx
    },
    "skeen": {
      "enabled": 1,    // Enable SKeen update check (0 = disabled)
      "api": 1         // Enable SKeen API update checks (0 = disabled)
    }
  }
}

```

**Additional configuration notes:**

**`policy.segment`** - if you change the policy in the specified segment while SKeen is running, restart it to apply the changes. With Kill Switch disabled, if the internet traffic rules are set to «Default policy» or «No internet access», SKeen will process traffic for the entire device.

**`firewall.killswitch.enabled`** - enabled by default in `tproxy` mode. Make sure `policy.segment` names the LAN bridge you want to protect. The default value of `policy.segment` is `br0`. The selected bridge must exist. All clients on that bridge are protected, regardless of `policy.enabled` or their NDM policy mark. Direct exceptions use the detected NDM policy table for the bridge, or `main` if the bridge has no separate policy. Other bridges and traffic originated by the router are outside the Kill Switch scope.

**`firewall.killswitch.disable_on_stop`** - `0` (default) keeps the active Kill Switch after `skeen stop` or `skeen kill`; `1` removes it, even if sing-box has already stopped. `skeen restart` keeps the rules between stopping and starting, regardless of this setting.

With `network.ipv6: 1`, Kill Switch also protects IPv6. If `firewall.proxy_ipv6: 0`, IPv6 on the protected bridge is not proxied: connected prefixes on that bridge remain reachable, while `unreachable default` rejects external IPv6 without direct exceptions. With `network.ipv6: 0`, SKeen does not install IPv6 Kill Switch rules.

See [Kill Switch](./KILLSWITCH.md) for rule order, stop and restart behavior, and verification commands.

**`network.ipv6`** - if ISP IPv6 connectivity is unavailable (no route found via `ip -6 route get`), you will be prompted to disable IPv6.

**`network.tuning`** - when enabled, the script applies Linux kernel settings (`sysctl`) for networking and sing-box. This option is disabled by default.

<details>
  <summary>More details</summary>

| Category | Change | Result |
| :--- | :--- | :--- |
| **Packet and connection queues** | `netdev_max_backlog=2000`, `somaxconn=256`, `tcp_max_syn_backlog=256` | Sets queue limits for bursts of packets and new TCP connections. |
| **Tunnel reliability** | TCP Keep Alive: first check after 120 seconds of inactivity, up to 6 probes at 30-second intervals | Helps detect a broken idle TCP connection if the application enables keepalive. |
| **Session retention** | Conntrack timeouts: 1800 seconds for established TCP, 60 seconds for UDP, and 180 seconds for UDP streams | Sets how long connection entries are kept without traffic. |
| **TCP responsiveness** | Enables TCP Fast Open (`3`), SACK, and timestamps; disables `slow_start_after_idle` | Fast Open can reduce connection setup latency, and this rule no longer resets the TCP congestion window after idle. |
| **Path MTU** | Enables MTU Probing (`tcp_mtu_probing=1`) | Helps when large TCP packets are dropped due to path MTU discovery issues. |
| **Connection close and ports** | `tcp_tw_reuse=1`, `tcp_max_tw_buckets=8192`, `tcp_fin_timeout=30`, port range `10000–60001` | Sets `TIME_WAIT` reuse and limits, the timeout for orphaned `FIN_WAIT_2` sockets, and the range for automatic port assignment. |
| **Kernel checks** | Enables SYN cookies; disables conntrack checksum verification (`nf_conntrack_checksum=0`) | SYN cookies help when the SYN queue overflows. Conntrack does not verify incoming packet checksums. |

</details>

The profile applies fixed values. Socket buffers and the conntrack limit (`nf_conntrack_max`) are unchanged. To reset the profile's settings, set `network.tuning` to `0` and reboot the router. Routing settings are independent of this option.

**`firewall.intercept.fakeip`** - this feature relies on the sing-box DNS module, meaning it must be engaged via `firewall.intercept.dns` or `firewall.redirect_dns` and configured correctly (see examples in the `examples` folder). Everything flagged as FakeIP will always be routed through sing-box via TProxy, while everything else will bypass it at the Linux kernel level. This can be highly beneficial if you primarily use domestic services and want to offload your aging mips(el) router, as FakeIP is meant to be used mainly for the foreign segment.

<details>
  <summary>Advantages over GeoIP IPset Country-Based Filtering</summary>

* **Minimal RAM Consumption:** The `geoipset` method requires loading tens of thousands of Russian subnets into the router's RAM just to exclude them. FakeIP does not store massive IP address databases at all. It operates dynamically and "on the fly" within a single small local subnet, freeing up precious memory for system needs.

* **Low CPU Load (Crucial for mips/mipsel):** Instead of a heavy IP address lookup across the complex hash tables of a massive GeoIP database for *every single* network packet, the Linux kernel under FakeIP performs a single, instantaneous bitwise check: does the IP belong to the fake subnet (e.g., `198.18.0.0/18`). All direct IP-based connections (messengers, games, P2P) that didn't initiate a DNS request will, by default, immediately route directly, completely bypassing any CPU-heavy checks. Only resources that received a FakeIP via domain resolution, or specific IP/CIDR ranges you explicitly added to the `include` list, will hit the proxy. This maximizes CPU cycles, preventing internet speed drops and ping spikes under load.

* **Autonomy and Independence from Updates:** GeoIP databases constantly become outdated, causing websites to mistakenly route through the proxy (or vice versa). FakeIP operates on domains right here and now; it doesn't require regular updates since sing-box handles everything for you natively.

* **Precise Traffic Filtering:** The FakeIP method routes **only the specific target resources** from your sing-box DNS routing list into the proxy, saving both traffic and server resources.

* **Built-in DNS Leak Protection:** FakeIP is inherently tied to the sing-box DNS module, meaning flagged websites physically cannot expose your real IP address through a provider's DNS query.

* **Clean Architecture Without Third-Party Software:** To make GeoIP work alongside domains, alternative solutions require installing AdGuard Home or similar tools, linking them to ipset, and managing a mess of configuration files. Keep in mind that AdGuard Home is a heavyweight application that can rival the proxy core itself in terms of RAM usage and CPU load. Running such a "zoo" of services on a weak router makes little sense. In SKeen, the entire FakeIP functionality works right out of the box within a single compact sing-box binary, completely free of extra software or kludgy workarounds.
</details>

The FakeIP destination filter applies to client traffic. Traffic already selected by `firewall.proxy_router` in `OUTPUT` is not subject to that filter.

This is an excellent solution, but use it with the understanding that you will need to manually configure the list of IP addresses for services that use direct IP connections (do not have a domain) but still need to be proxied. Such services include:

* **Messenger IP pools** - many connections go directly to data centers via IP;
* **Discord voice channels** - WebRTC traffic often bypasses DNS;
* **P2P networks and torrent clients** - metadata downloads and seeding via trackers or direct peers;
* **Game launchers and online games** - the traffic of the game sessions themselves often goes to direct addresses, though there are exceptions;
* **IP pools of certain mobile apps** - addresses that are hardcoded into the application's source code.

Addresses for such connections can be pre-analyzed in the web panel under the "Connections" tab (the "Host" column shows the target address) - it will display the IP address itself instead of a domain name (making P2P, etc., pointless to add). Next, find up-to-date lists of required IP/CIDR subnets online and add them to `/opt/etc/skeen/pure_cidr.list` (changes will take effect after restarting SKeen via the `skeen restart` command).

> [!NOTE]
> The `pure_cidr.list` file supports both IPv4 and IPv6, inline comments after `#`, empty lines, and leading/trailing whitespace. See the [example](../examples/basic/pure_cidr.list).

Is this solution right for you? Everyone decides for themselves based on current constraints and personal requirements for network performance and security.

**`firewall.proxy_router`** - Note that the router's plain DNS traffic to destination port 53 bypasses SKeen regardless of `firewall.redirect_dns`. This prevents a DNS loop when Keenetic uses plain DNS upstream and sing-box sends queries back to the router through a `local` DNS server. DoH and DoT still follow the normal proxy rules. DNS interception and redirection for LAN clients are unaffected.

Additionally, if you have not added the IP addresses or subnets (`ipv4_cidr` / `ipv6_cidr`) of your built-in router VPN servers to `firewall.exclude`, traffic to them will also route through sing-box, creating unnecessary overhead. The same applies to encrypted DNS endpoints configured in the router's Internet Filter if you want their traffic to bypass proxying. In general, to filter out unnecessary traffic, group it by source IP (src), check where the router services' requests go (dst), and exclude only the addresses that are reachable without proxying.

The **`update.singbox.channel`** setting selects the release source for the bundled `sing-box`. Available values and their projects are listed in the [channels and installation options table](SING-BOX-CHANNELS.md). Pre-release versions are controlled separately by `update.singbox.beta`.

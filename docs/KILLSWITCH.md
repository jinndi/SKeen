# Kill Switch

[Русская версия](./KILLSWITCH-RU.md) · [Firewall architecture](./ARCHITECTURE.md) · [Configuration](./CONFIGURATION.md)

Kill Switch keeps forwarded traffic from the selected TProxy bridge from falling through to normal WAN routing when it is neither intercepted nor explicitly allowed through a direct rule. It protects the entire bridge, not individual clients selected by an NDM mark. Other bridges, traffic originating on the router, and separate TUN segments are outside its scope.

## Configuration

These are the defaults in `skeen.json` (only relevant keys shown):

```json
{
  "policy": { "enabled": 0, "segment": "br0" },
  "network": { "ipv6": 1 },
  "firewall": {
    "proxy": { "ipv6": 0 },
    "killswitch": { "enabled": 1, "disable_on_stop": 0 }
  }
}
```

- `policy.segment` must name an existing bridge from `br0` to `br99`. The bridge scopes both TProxy interception and the blocking rule, even if `policy.enabled` is `0`. An NDM mark discovered for the bridge still determines the direct routing table.
- `firewall.killswitch.enabled: 0` disables the protection. In TProxy mode, interception then uses the detected NDM policy mark if available, or has no bridge or mark restriction if it is not.
- Settings take effect on startup or `skeen restart`. To remove an active block when stopping, set `disable_on_stop: 1` and run `skeen stop` or `skeen kill`.

## Packet Path

**Direct exceptions (`mangle/PREROUTING → skeen → skeen_direct`)**

- Reply-direction packets, DNS port 53 when DNS TProxy is inactive, and applicable port, address, and FakeIP bypasses enter **skeen_direct** via `-g` instead of being accepted directly in **skeen**.
- **skeen_direct:** `MARK --set-xmark 0x20000000/0x20000000` → `CONNMARK --save-mark --nfmask 0x20000000 --ctmask 0x20000000` → `ACCEPT`. Only the direct bit is changed or saved. The routing rule uses the packet mark (`fwmark`), not connmark.

**Policy routing (`ip rule`, lower priority number first)**

```text
pref 0  lookup local
pref 1  fwmark 0x12                         lookup 12
pref 2  fwmark 0x20000000/0x20000000 iif br1  lookup <NDM table or main>
pref 3                              iif br1  lookup 13
```

- `pref 1` uses the TProxy table (`local default dev lo`). The ordinary local table at `pref 0` is evaluated first, so local destinations and DNS already redirected to the router are not blocked by table `13`.
- `pref 2` lets marked exceptions use the policy table detected for the bridge, or `main` when no NDM mark was found. If a mark was found but its table cannot be resolved, setup fails instead of silently using `main`. If the direct lookup finds no route and policy routing continues, `pref 3` still applies.
- `pref 3` matches the input bridge, not a mark. In table `13`, only connected prefixes of that bridge are copied from `main` (`proto kernel`, no gateway or multipath). Those prefixes take precedence over the blocking default; other LAN bridges are not automatically added. The default prevents fallthrough to later WAN rules while the block is in place.

`br1` is an example. **Reserve table `13` for SKeen.** Setup does not check whether other services use the table, and Kill Switch cleanup flushes it for the corresponding IP family when it removes the blocking rule. The bridge rule is a routing safeguard, not a filter for traffic switched within the same LAN at layer 2.

## IPv6

| Settings | Protected bridge |
|---|---|
| `network.ipv6: 1`, IPv6 TProxy active | Table `12` and direct exceptions are available; table `13` uses `blackhole default`, as with IPv4. |
| `network.ipv6: 1`, IPv6 TProxy inactive | Connected routes and `pref 3` remain; no IPv6 direct rule is installed. `unreachable default` can return an error instead of silently dropping traffic. |
| `network.ipv6: 0` | SKeen does not install IPv6 Kill Switch rules and cleans up previously installed ones during preparation. |

IPv6 TProxy requires `firewall.proxy.ipv6: 1` and available `ip6tables`. Without IPv6 proxying, applications may still attempt IPv6 connections, but `unreachable` allows them to fail promptly rather than waiting for a silent drop. IPv4 continues to use `blackhole default`.

## Lifecycle

- **Start:** SKeen installs the blocking default before the bridge rule, refreshes the connected routes, and installs the direct rule for proxied families. When changing bridges, it adds the new `pref 3` before removing the old one by input interface and table.
- **NDM firewall rebuild:** `pref 3` and table `13` are IP routing state, separate from the iptables chains. If only the chains are lost, unmarked forwarded traffic still hits the bridge rule until interception is restored. The netfilter hook restores the managed firewall rules and TProxy routing; it does not recreate Kill Switch routing if that routing state itself is lost.
- **Sing-box crash:** existing TProxy rules do not switch to a direct path. Proxied connections may fail; configured direct exceptions can still work while the rules that mark them remain active.
- **`skeen stop` / `skeen kill`:** with `disable_on_stop: 0`, an active Kill Switch stays in place after stopping Sing-box. Removing the interception chains also stops SKeen from marking new direct exceptions. With `disable_on_stop: 1`, both commands remove the block, even if Sing-box has already stopped. Disabling Kill Switch also requests cleanup.
- **`skeen restart`:** blocking rules are kept between stop and start regardless of `disable_on_stop`. Preparation removes them if Kill Switch is disabled or the new mode is not TProxy. Uninstall also removes them. The rules live in the kernel, not on disk; after a router reboot they are installed again when SKeen starts.

## Verification

```sh
ip -4 rule show
ip -4 route show table 13
ip -6 rule show
ip -6 route show table 13
iptables -t mangle -nvL skeen_direct
```

Check `pref 3`, the bridge name, and the blocking default for each enabled family. To verify the behavior on Keenetic, test a proxied connection, an intentional direct exception, and LAN access from that bridge. Repeat with Sing-box stopped and after an NDM firewall rebuild; check the WAN interface for unexpected forwarded traffic rather than relying only on a client timeout.

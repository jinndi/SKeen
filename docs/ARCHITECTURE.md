# Architecture

> **Note:** The architecture is inspired by a [Chinese article](https://lhy.life/20231012-sing-box-tproxy/) on configuring a transparent proxy (TProxy).

## Redirect

Utilized in `redirect` (TCP) and `hybrid` (TCP) modes, as well as for router-level proxying.

The **skeen** `goto` chain is used in `PREROUTING` of the `nat` table. If the policy is enabled, entry into it is handled via `connmark match`.

Workflow Algorithm:

**Directional Filtering (REPLY optimization)**
  * `ctdir REPLY ACCEPT` - Instantly bypasses all incoming response traffic. This ensures maximum download speeds and minimal latency by focusing only on outgoing requests.

**Excluded Ports**
  * `match-set skeen_exclude_port dst ACCEPT`
  * **Essence:** If ports are specified in `skeen.json` that should not be proxied, traffic is either sent directly or continues for further checks.

**Address Bypass**
  * `match-set skeen_exclude_net4 dst ACCEPT`
  * **Essence:** Ignore the router’s local network, reserved subnets, and the user-defined IP whitelist. Packets to these resources bypass the proxy.

**Excluded FakeIP**
  * `! match-set skeen_fakeip_set4 dst ACCEPT`
  * If the Sing-box DNS module is configured and enabled, this allows building routing based on it within the `PREROUTING` chain.
  * **Essence:** We bypass the Sing-box core and allow traffic directly to FakeIP addresses (`198.18.0.0/15` and `fc00::/18`), as well as those specified in the file defined by the `firewall.intercept.fakeip.include` path, to speed up routing.

**Connection Marking**
  * Instead of analyzing every single packet, SKeen "remembers" the decision for the entire session:
  * **TCP:** The `0x12` mark is applied only to new connections (`NEW`). This saves CPU resources because the kernel does not have to re-evaluate rules for every packet within an established stream.

**TCP Redirect Hijack**
  * `connmark match 0x12 REDIRECT`
  * **Essence:** Final stretch. All remaining TCP traffic is forcibly redirected to the local Sing-Box port. Unlike TProxy, this uses classic NAT-based port redirection.

## TProxy

Utilized in `tproxy` (TCP & UDP) and `hybrid` (UDP) modes, as well as for router-level proxying.

The **skeen** `goto` chain is used in `PREROUTING` of the `mangle` table. If the policy is enabled, entry into it is handled via `connmark match`.

Workflow Algorithm:

**Directional Filtering (REPLY optimization)**
  * `ctdir REPLY ACCEPT` - Instantly bypasses all incoming response traffic. This ensures maximum download speeds and minimal latency by focusing only on outgoing requests.

**Socket Fast Path (TCP)**
  * `match socket --transparent` -> `MARK set 0x12 + ACCEPT`
  * **Essence:** Speed-up magic. If the system already has an open transparent socket for the packet, we simply apply a mark and pass it directly to the socket, bypassing heavy checks.

**DNS TProxy**
  * `tcp/udp dpt:53 TPROXY`
  * **Essence:** Intercept DNS requests on the fly and send them directly to the Sing-Box TProxy port. Works if `firewall.redirect_dns` is not enabled in the `skeen.json` config; otherwise just `ACCEPT` to let packets continue through the tables.

**Excluded Ports**
  * `tcp/udp match-set skeen_exclude_port dst ACCEPT`
  * **Essence:** If ports are specified in `skeen.json` that should not be proxied, traffic is either sent directly or continues for further checks.

**Address Bypass**
  * `match-set skeen_exclude_net4 dst ACCEPT`
  * **Essence:** Ignore the router’s local network, reserved subnets, and the user-defined IP whitelist. Packets to these resources bypass the proxy.

**Excluded FakeIP**
  * `! match-set skeen_fakeip_set4 dst ACCEPT`
  * If the Sing-box DNS module is configured and enabled, this allows building routing based on it within the `PREROUTING` chain.
  * **Essence:** We bypass the Sing-box core and allow traffic directly to FakeIP addresses (`198.18.0.0/15` and `fc00::/18`), as well as those specified in the file defined by the `firewall.intercept.fakeip.include` path, to speed up routing.

**Connection Marking**
  * Instead of analyzing every single packet, SKeen "remembers" the decision for the entire session:
  * **TCP:** The `0x12` mark is applied only to new connections (`NEW`). This saves CPU resources because the kernel does not have to re-evaluate rules for every packet within an established stream.

**Final TProxy Hijack**
  * `connmark match 0x12 TPROXY / TPROXY`
  * **Essence:** Final stage. All remaining TCP/UDP traffic that did not match any exclusions is forcibly redirected to the Sing-Box TProxy port.

### Performance and Rule Order

The order of rules in the `skeen` chain is designed to reduce the number of expensive checks:

1. `ctdir REPLY ACCEPT` immediately bypasses response traffic.
2. `socket --transparent` handles TCP packets quickly when a transparent socket has already been found.
3. DNS is intercepted separately when DNS TProxy is enabled.
4. Port and network exclusions are checked through `ipset`.
5. FakeIP exclusions are processed before the general interception rule.
6. Connmark `0x12` is set for new TCP connections.
7. Remaining TCP/UDP traffic is sent through `TPROXY`.

This order reduces router overhead: exclusion lists are stored in `ipset`, while the decision for a TCP connection is retained in conntrack. UDP is processed through TPROXY for every packet because connmark is not used by the general UDP interception rule.

Mark `0x12` uses a dedicated policy-routing rule:

```text
ip rule:   from all fwmark 0x12 lookup 12
table 12:  local default dev lo scope host
```

This sends the marked packet back through the local `lo` interface, where the Sing-box TPROXY inbound accepts it. The `net.ipv4.conf.all.rp_filter=0` setting is required so reverse-path filtering does not drop this traffic.

DNS interception is placed before the user exclusions intentionally: when DNS TProxy is enabled, DNS requests must be intercepted even if their port or destination network is included in the general exclusion list.

> **Note:** Local subnets (listed in the source code) are already excluded from proxying. However, if you need to exclude specific, you must specify them manually in `skeen.json` or within the `sing-box` configuration itself.

### Recovery After an NDM Reset

For Redirect, TProxy, and Hybrid modes, SKeen serializes policy routing setup and rule application per IP family. This prevents concurrent `nat` and `mangle` hook invocations from interleaving routing updates for the same family. NDM does not take this lock and can still reset the rules during or after application.

SKeen checks the number of rules in `skeen` and `skeen_mask` against their final `skeen_ready:<count>` marker and checks applicable helper chains. It reuses complete chains, restores missing jumps without duplicating existing ones, and rebuilds incomplete chains. If a chain disappears or the completeness check detects a partial installation, SKeen retries the affected table and IP family once.

If application still fails, SKeen reports the error instead of printing a success message. A regular service start treats it as a failure, but the generated netfilter hook exits with status `0` for NDM even if the SKeen command fails. That status does not confirm that the rules are installed.

During a SKeen restart, `clean_firewall` first removes the chains, jumps, IP rules, routing table entries, and ipsets. The rules are then created again from the current configuration.

## Hybrid

Utilizes combined rules for router proxying: `redirect` (TCP) and `tproxy` (UDP).

## Router Proxying

`OUTPUT` chains named **skeen_mask** are created in both `nat` and `mangle` tables, depending on the firewall mode and router proxying settings.

> Please note that the chain unconditionally affects all outgoing traffic generated by the router itself, except for `sing-box`. This means you should take this into account when using this feature alongside other proxy tools.

Instead of filtering by router policies, the `OUTPUT` jump matches traffic from processes outside the `skeen` group. Traffic from the group running `sing-box` bypasses the chain to prevent proxy loops. The rules are applied in the following order:

1. `redirect` mode, `nat` table in `OUTPUT` named `skeen_mask`: mirrors the logic of the Redirect **skeen** chain.
2. `tproxy` mode, `mangle` table in `OUTPUT` named `skeen_mask`. Logic flow:

**Directional Filtering (REPLY optimization)**
  * `ctdir REPLY ACCEPT` - Instantly bypasses all incoming response traffic. This ensures maximum download speeds and minimal latency by focusing only on outgoing requests.

**DNS Hijack (Port 53)**
  * `tcp/udp dpt:53 MARK set 0x12` + `ACCEPT`
  * **Core Logic:** If the router itself attempts a DNS resolution, we apply the `0x12` mark. This triggers a kernel "reroute check" to send the request to Sing-Box. Note: the mark is applied only if `firewall.redirect_dns` is not set in `skeen.json`; otherwise, it performs a simple `ACCEPT` without marking.

**Excluded Ports**
  * `tcp/udp match-set skeen_exclude_port dst ACCEPT`
  * **Essence:** If ports are specified in `skeen.json` that should not be proxied, traffic is either sent directly or continues for further checks.

**Address Bypass**
  * `match-set skeen_exclude_net4 dst ACCEPT`
  * **Essence:** Ignore the router’s local network, reserved subnets, and the user-defined IP whitelist. Packets to these resources bypass the proxy.

**Catch-all (MARK)**
  * `MARK set 0x12` marks remaining packets for the TCP or UDP protocols enabled in this chain. This is a packet mark, not a connection mark.
  * There is no unconditional `ACCEPT` after these rules. Packets that reach the final `skeen_ready:<count> -j RETURN` keep their mark. Because `OUTPUT` enters `skeen_mask` via `-g`, `RETURN` applies the built-in `OUTPUT` policy rather than resuming at the next rule.

> **How it works internally:**
> When a packet receives `MARK 0x12` in `OUTPUT`, the kernel performs a **Reroute Check**. It sees the `ip rule from all fwmark 0x12 lookup 12` rule and routes the packet to the loopback interface (`lo`). In `PREROUTING`, the **skeen** chain is already waiting for it with a `mark match 0x12` entry rule, which applies the final `TPROXY` to the Sing-Box port. `REDIRECT` occurs directly within the **skeen_mask** `OUTPUT` chain; there is no separate chain for it in `PREROUTING`.

3. `hybrid` mode utilizes combined rules for router proxying: `redirect` (TCP) and `tproxy` (UDP).
4. In other modes, the `service_proxy` option can be configured in `skeen.json`, specifically for Sing-Box updates, SKeen script, and configuration synchronization via `skeen sync`.

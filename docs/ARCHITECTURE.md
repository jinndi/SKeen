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
  * **Essence:** We bypass the Sing-box core and allow traffic directly to FakeIP addresses, as well as those specified in the file defined by the `firewall.intercept.fakeip.include` path, to speed up routing.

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
  * **Essence:** We bypass the Sing-box core and allow traffic directly to FakeIP addresses, as well as those specified in the file defined by the `firewall.intercept.fakeip.include` path, to speed up routing.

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

When FakeIP proxying is enabled without a MAC client list and router proxying is enabled, the FakeIP bypass in `mangle/PREROUTING` matches only traffic arriving on interfaces other than `lo` (`! -i lo`). Router traffic marked with `0x12` in `OUTPUT` and routed back through `lo` can still reach TPROXY even if its destination is not a FakeIP address.

> **Note:** Local subnets (listed in the source code) are already excluded from proxying. However, if you need to exclude specific, you must specify them manually in `skeen.json` or within the `sing-box` configuration itself.

### Recovery After an NDM Reset

For Redirect, TProxy, and Hybrid modes, SKeen serializes policy routing setup and rule application per IP family. This prevents concurrent `nat` and `mangle` hook invocations from interleaving routing updates for the same family. NDM does not take this lock and can still reset the rules during or after application.

SKeen checks the number of rules in `skeen` and `skeen_mask` against their final `skeen_ready:<count>` marker and checks applicable helper chains. It reuses complete chains, restores missing jumps without duplicating existing ones, and rebuilds incomplete chains. The netfilter dispatcher retries rule application for the affected table once if it fails, unless SKeen is waiting for a route. A regular service start does not retry the application.

If application still fails, SKeen reports the error instead of printing a success message. A regular service start treats it as a failure, but the generated netfilter hook exits with status `0` for NDM even if the SKeen command fails. That status does not confirm that the rules are installed.

During a SKeen restart, `clean_firewall` first removes the chains, jumps, IP rules, routing table entries, and ipsets. The rules are then created again from the current configuration.

## Hybrid

Utilizes combined rules for router proxying: `redirect` (TCP) and `tproxy` (UDP).

## Router Proxying

`OUTPUT` chains named **skeen_mask** are created in both `nat` and `mangle` tables, depending on the firewall mode and router proxying settings.

> Router-originated traffic is subject to the configured exclusions. Traffic from the `skeen` group running `sing-box` bypasses the chain, but this exemption does not automatically cover other proxy tools running on the router.

Instead of filtering by router policies, the `OUTPUT` jump matches traffic from processes outside the `skeen` group. Traffic from the group running `sing-box` bypasses the chain to prevent proxy loops. The rules are applied in the following order:

1. `redirect` mode, `nat` table in `OUTPUT` named `skeen_mask`: mirrors the logic of the Redirect **skeen** chain, except that TCP to port 53 is accepted before redirection.
2. `tproxy` mode, `mangle` table in `OUTPUT` named `skeen_mask`. Logic flow:

**Directional Filtering (REPLY optimization)**
  * `ctdir REPLY ACCEPT` - Instantly bypasses response traffic so only outgoing requests are proxied.

**DNS Bypass (Port 53)**
  * `tcp/udp dpt:53 ACCEPT`
  * **Core Logic:** Plain DNS traffic from the router is accepted without marking, regardless of `firewall.redirect_dns`. This prevents a loop that can occur when no encrypted DNS server (DoH/DoT) is configured on Keenetic and sing-box sends an intercepted query back to the Keenetic resolver via a `local` DNS server. DoH, DoT, and DNS handling for LAN clients are unchanged.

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

3. `hybrid` mode utilizes combined rules for router proxying: `redirect` (TCP) and `tproxy` (UDP). TCP to port 53 bypasses the proxy in `nat`, and UDP to port 53 in `mangle`.
4. In other modes, `services.proxy` can be configured in `skeen.json` for Sing-Box and SKeen script updates, and for configuration synchronization via `skeen sync`.

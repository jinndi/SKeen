# Architecture

> **Note:** The architecture is inspired by a [Chinese article](https://lhy.life/20231012-sing-box-tproxy/) on configuring a transparent proxy (TProxy).

## TProxy

TProxy handles TCP and UDP, including router-originated traffic when router proxying is enabled.

SKeen appends `! --ctstate INVALID -g skeen` to `mangle/PREROUTING`. With [Kill Switch](./KILLSWITCH.md) enabled, this entry matches `-i <bridge>`; otherwise it matches a detected NDM policy via `-m connmark --mark <policy-mark>`, or has no bridge or mark restriction if no policy mark was found. This check skips `INVALID` packets; it does not drop them.

Workflow Algorithm:

**Directional Filtering (REPLY optimization)**
  * `--ctdir REPLY → ACCEPT` (or `-g skeen_direct` with Kill Switch) skips reply-direction packets before the remaining proxy checks.

**Socket Fast Path (TCP)**
  * `tcp -m socket --transparent → -g skeen_divert → MARK 0x12 → ACCEPT`
  * **Essence:** Speed-up magic. If the system already has an open transparent socket for the packet, we simply apply a mark and pass it directly to the socket, bypassing heavy checks.

**DNS TProxy**
  * `tcp/udp dpt:53 TPROXY`
  * **Essence:** When DNS interception is active, send TCP/UDP port 53 to the Sing-box TProxy port before the general exclusions. Otherwise bypass it (`ACCEPT` or `-g skeen_direct`). If both DNS options are enabled, [DNS Redirect](#dns-redirect) takes precedence.

**Excluded Ports**
  * `tcp/udp match-set skeen_exclude_port dst ACCEPT`
  * **Essence:** If ports are specified in `skeen.json` that should not be proxied, traffic is either sent directly or continues for further checks.

**Address Bypass**
  * `--match-set skeen_exclude_net4 dst` / `--match-set skeen_exclude_net6 dst` → bypass.
  * **Essence:** These sets include detected WAN subnets, reserved ranges, and user exclusions. If a FakeIP range is known, `! -d <fakeip-range>` keeps that range out of this bypass rule.

**Excluded FakeIP**
  * `! --match-set skeen_fakeip_net4 dst` / `! --match-set skeen_fakeip_net6 dst` → bypass. The sets contain the FakeIP ranges and entries from `pure_cidr.list`.
  * With a valid client list, the bypass also requires `--match-set skeen_fakeip_mac src`. Destinations in the FakeIP sets continue to the TProxy rules rather than being sent directly.

**Final TProxy Hijack**
  * `tcp --ctstate NEW → TPROXY`; `udp → TPROXY` without a state condition. Both targets set packet mark `0x12` and use the Sing-box listen port on `127.0.0.1` or `::1`.
  * The final `skeen_ready:<count> -j RETURN` is a readiness marker, not another interception rule.

### Performance and Rule Order

The order of rules in the `skeen` chain is designed to reduce the number of expensive checks:

1. `ctdir REPLY ACCEPT` immediately bypasses response traffic.
2. `socket --transparent` handles TCP packets quickly when a transparent socket has already been found.
3. DNS is intercepted separately when DNS TProxy is enabled.
4. Port and network exclusions are checked through `ipset`.
5. FakeIP exclusions are processed before the general interception rule.
6. Remaining new TCP and UDP traffic is sent through `TPROXY`.

This order reduces router overhead: exclusion lists use `ipset`, and TCP packets matching an existing transparent socket skip the remaining checks. The `0x12` mark is a packet mark, not a saved conntrack decision. With Kill Switch enabled, the bypass rules in **skeen** use `-g skeen_direct` instead of `ACCEPT`.

Mark `0x12` uses a dedicated policy-routing rule:

```text
ip rule:   pref 1 from all fwmark 0x12 lookup 12
table 12:  local default dev lo
```

This selects local delivery for marked packets. Strict IPv4 reverse-path filtering can interfere with this setup; SKeen's optional network tuning sets `rp_filter=0`.

DNS interception is placed before the user exclusions intentionally: when DNS TProxy is enabled, DNS requests must be intercepted even if their port or destination network is included in the general exclusion list.

The FakeIP destination check is in **skeen**, not in the router's loopback chain **skeen_out**. Add any extra IP exclusions in `skeen.json` or handle them in the Sing-box configuration.

### Recovery After an NDM Reset

SKeen serializes firewall rule application per IP family. Only the TProxy `mangle` hook updates policy routing; the `nat` hook handles DNS redirection. NDM does not take this lock and can still reset the rules during or after application.

SKeen checks each managed chain against its final `skeen_ready:<count>` marker and checks the applicable helpers of **skeen** by rule count: two rules in **skeen_divert**, three in **skeen_direct** when enabled. A ready chain is reused, but missing parent jumps are restored. SKeen submits the buffered changes in one `iptables-restore --noflush` transaction per table and family. Both a regular service start and the netfilter hook verify chains and parent jumps against one `iptables -S` snapshot per table and family, even when no rules needed changing and tracing is disabled. On failure, the hook immediately retries once from the current state, unless the attempt failed only because a route was not ready. The hook logs the first rule application failure as a warning and a failed retry as an error, including the stage (`prepare`, `restore`, or `verify`) and any verification details. A successful retry is logged with `attempt=2`. A regular service start reports failures immediately and does not retry the application.

If application still fails, SKeen reports the error instead of printing a success message. A regular service start treats it as a failure, but the generated netfilter hook exits with status `0` for NDM even if the SKeen command fails. That status does not confirm that the rules are installed.

During a SKeen restart, `clean_firewall` removes the managed chains, jumps, TProxy routing rules and routes, and ipsets. Kill Switch routing is separate and remains in place between stop and start.

## Router Proxying

In TProxy mode, router proxying attaches **skeen_mask** to `mangle/OUTPUT`.

> Router-originated traffic is subject to the configured exclusions. Traffic from the `skeen` group running `sing-box` bypasses the chain, but this exemption does not automatically cover other proxy tools running on the router.

The entry is `! --gid-owner skeen ! --ctstate INVALID -g skeen_mask`, without an NDM policy selector. The rules are applied in the following order:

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
> When a packet receives `MARK 0x12` in `OUTPUT`, the kernel reroutes it via table `12` to `lo`. `mangle/PREROUTING` then matches `-i lo -m mark --mark 0x12 -g skeen_out`. This chain uses the TCP socket fast path via **skeen_divert**, then the TCP `NEW` and UDP TProxy rules, without repeating the **skeen_mask** exclusions. For IPv4, `mangle/INPUT` also inserts `--mark 0x12 -j skeen_keendns`; **skeen_keendns** accepts the marked packet.

In other modes, `services.proxy` can be configured in `skeen.json` for Sing-box and SKeen script updates, and for configuration synchronization via `skeen sync`.

## DNS Redirect

- `nat/PREROUTING → -j skeen_dns`, inserted at the start of the parent chain. If `firewall.redirect_dns.use_policy` is enabled and a policy mark is available, the jump matches the **packet** mark (`-m mark --mark <policy-mark>`), not connmark. With Kill Switch enabled, `<policy-mark>/0xdfffffff` ignores only the direct bit (`0x20000000`) set in `mangle/PREROUTING`. In this case, sing-box DNS via redirect will be accessible from other segments if they use the policy assigned to the Kill Switch protected segment. However, FakeIP usage must be disabled for these segments' subnets using sing-box DNS routing rules, for example, with `source_ip_cidr`.
- **skeen_dns:** `-i br+ --pkt-type unicast -p tcp/udp --dport 53 → REDIRECT --to-ports <to_port>`. This applies to incoming DNS from bridges, not router-originated DNS. `nat` is used only for this feature; it can run by itself (mode `dns`) or alongside TProxy or TUN.

## TUN

- `filter/INPUT -i opkgtun+` and `filter/OUTPUT -o opkgtun+` → `-j skeen_tun`. **skeen_tun** accepts matching traffic. SKeen installs these helper rules with `iptables` only, not `ip6tables`.
- TUN is handled independently of **skeen** and can coexist with TProxy. The `filter` and `nat` hooks do not configure the TProxy routing table.

# Performance

- [Introduction](#introduction)
- [Performance Testing](#performance-testing)
- [Proxy Mode Selection and Recommendations](#proxy-mode-selection-and-recommendations)

### Introduction

SKeen provides fast application and restoration of Firewall rules. On ARM routers, the average time required to process one table for one IP family is approximately **50 ms**.

The SKeen startup architecture is designed so that configuration preparation and `sing-box` startup do not depend on WAN interface readiness.

After the router reboots, SKeen loads and prepares the runtime configuration in memory even before WAN interfaces are initialized. `sing-box` is then started. The result of its startup does not block further preparation or Firewall event processing.

Rules are applied in response to NDM events: through the Netfilter hook, SKeen receives the name of the modified table (`nat`, `mangle`, or `filter`) and passes it to the Firewall manager. The manager handles events using a queue and a lock, preventing simultaneous rule application for multiple tables. If new events arrive while processing is in progress, they are queued and processed after the current operation completes.

Since the runtime configuration has already been prepared in memory, SKeen can immediately generate a rule buffer for the required table and apply it in a single transaction using `iptables-restore` or `ip6tables-restore`.

After applying the rules, SKeen verifies that the chains have been restored correctly: it compares the actual number of rules with the expected number and checks the `skeen_ready` service marker, which is added when the chain is generated. This check is performed when processing Netfilter events and makes it possible to determine whether the chain has actually been restored to the expected state without fully re-analyzing every rule.

This combination of advance runtime configuration preparation, rule buffering, batch application via `iptables-restore` / `ip6tables-restore`, and fast chain state verification ensures high Firewall restoration speed.

### Performance Testing

Testing was conducted directly on a router with an ARM processor and DDR4 RAM. All measurements were taken via SSH from the console using SKeen version **5.8.1**.

These are historical measurements, not benchmarks of the current [Kill Switch](./KILLSWITCH.md). To measure it on Keenetic, set `firewall.trace` to `1`, keep the bridge and IPv6 settings fixed, and compare successful `skeen restart` runs. `setup_killswitch` measures the additional routing setup inside `prepare_firewall`. In the current trace, `apply_table` is the total per table and IP family and includes `prepare_chains`, `commit_chains` (only when rules change), and `verify_chains` (reading and checking the snapshot). Do not add those timings to the total. Report the full restart time separately. With `network.ipv6: 1`, Kill Switch sets up IPv6 routing even if `firewall.proxy.ipv6: 0`, so that setting is not an IPv4-only Kill Switch benchmark.

It should be noted that the testing conditions slightly increase the measured execution time: the `trace=1` option was enabled to measure function execution times, while step-by-step output to the console introduced additional load and delays.

Therefore, the actual execution time under normal operating conditions may be somewhat lower than the measured values. Despite the additional overhead, the performance results are still quite impressive.

---

**1. IPv4: TProxy mode with DNS interception**

- Rule application — **40 ms**
- Full restart — **590 ms**

<details>
<summary>Restart log with trace=1</summary>

```sh
~ # time skeen restart
[INFO] Проверка конфигурации SKeen...
[OK] SKeen JSON корректен
[INFO] Проверка конфигурации Sing-box...
[OK] Конфигурация Sing-box без изменений
[TRACE] check_config: 40 ms (rc=0)
------------------------------------------------
[INFO] Остановка Sing-box...
[OK] Sing-box остановлен
[TRACE] stop_singbox: 70 ms (rc=0)
------------------------------------------------
[INFO] Очистка правил фаервола...
[TRACE] clean_tables: 70 ms (rc=0)
[TRACE] clean_routing: 10 ms (rc=0)
[TRACE] clean_ipsets: 60 ms (rc=0)
[OK] Очистка фаервола завершена
[TRACE] clean_firewall: 140 ms (rc=0)
------------------------------------------------
[TRACE] stop: 210 ms (rc=0)
[TRACE] get_singbox_config: 10 ms (rc=0)
[INFO] Подготовка фаервола:
[TRACE] get_singbox_config: 10 ms (rc=0)
 - Обнаружен режим фаервола: tproxy
[TRACE] detect_firewall_mode: 40 ms (rc=0)
[TRACE] wait_hotspot_chain: 0 ms (rc=0)
[TRACE] get_firewall_config: 10 ms (rc=0)
[TRACE] no_isp_ipv6: 0 ms (rc=0)
 - Обнаружена конфигурация DNS: intercept
[TRACE] detect_dns_mode: 30 ms (rc=0)
[TRACE] get_iptables_list: 0 ms (rc=0)
 - Проверка и загрузка модулей...
[TRACE] loading_modules: 0 ms (rc=0)
[TRACE] get_mark_policy: 10 ms (rc=0)
 - Маршрутизация политики сегмента: br1
[TRACE] prepare_port_set: 20 ms (rc=0)
[TRACE] prepare_net_ipset: 30 ms (rc=0)
 - Перехват FakeIP включен, клиентов: 1
[TRACE] prepare_fakeip_ipset: 30 ms (rc=0)
[TRACE] write_firewall_hook: 20 ms (rc=0)
[OK] Подготовка фаервола завершена
[TRACE] prepare_firewall: 210 ms (rc=0)
[TRACE] apply_sysctl_network_tuning: 0 ms (rc=0)
------------------------------------------------
[INFO] Применение правил фаервола...
[TRACE] check_and_set_route_rules: 0 ms (rc=0)
[TRACE] apply_skeen_table: 30 ms (rc=0)
[OK] Правила фаервола применены
[TRACE] apply_firewall: 40 ms (rc=0)
------------------------------------------------
[INFO] Запуск Sing-box...
[OK] Sing-box запущен
[TRACE] start_singbox: 20 ms (rc=0)
[TRACE] start: 280 ms (rc=0)
real	0m 0.59s
user	0m 0.11s
sys	0m 0.05s
~ #
```
</details>

---

**2. IPv4: TProxy mode with DNS interception and router traffic proxying**

- Rule application — **60 ms**
- Full restart — **660 ms**

<details>
<summary>Restart log with trace=1</summary>

```sh
~ # time skeen restart
[INFO] Проверка конфигурации SKeen...
[OK] SKeen JSON корректен
[INFO] Проверка конфигурации Sing-box...
[OK] Конфигурация Sing-box без изменений
[TRACE] check_config: 40 ms (rc=0)
------------------------------------------------
[INFO] Остановка Sing-box...
[OK] Sing-box остановлен
[TRACE] stop_singbox: 120 ms (rc=0)
------------------------------------------------
[INFO] Очистка правил фаервола...
[TRACE] clean_tables: 70 ms (rc=0)
[TRACE] clean_routing: 0 ms (rc=0)
[TRACE] clean_ipsets: 50 ms (rc=0)
[OK] Очистка фаервола завершена
[TRACE] clean_firewall: 140 ms (rc=0)
------------------------------------------------
[TRACE] stop: 260 ms (rc=0)
[TRACE] get_singbox_config: 0 ms (rc=0)
[INFO] Подготовка фаервола:
[TRACE] get_singbox_config: 0 ms (rc=0)
 - Обнаружен режим фаервола: tproxy
[TRACE] detect_firewall_mode: 40 ms (rc=0)
[TRACE] wait_hotspot_chain: 10 ms (rc=0)
[TRACE] get_firewall_config: 0 ms (rc=0)
[TRACE] no_isp_ipv6: 0 ms (rc=0)
 - Обнаружена конфигурация DNS: intercept
[TRACE] detect_dns_mode: 40 ms (rc=0)
[TRACE] get_iptables_list: 0 ms (rc=0)
 - Проверка и загрузка модулей...
[TRACE] loading_modules: 0 ms (rc=0)
[TRACE] get_mark_policy: 10 ms (rc=0)
 - Маршрутизация политики сегмента: br1
[TRACE] prepare_port_set: 20 ms (rc=0)
[TRACE] prepare_net_ipset: 30 ms (rc=0)
 - Перехват FakeIP включен, клиентов: 1
[TRACE] prepare_fakeip_ipset: 30 ms (rc=0)
[TRACE] write_firewall_hook: 30 ms (rc=0)
[OK] Подготовка фаервола завершена
[TRACE] prepare_firewall: 230 ms (rc=0)
[TRACE] apply_sysctl_network_tuning: 0 ms (rc=0)
------------------------------------------------
[INFO] Применение правил фаервола...
[TRACE] check_and_set_route_rules: 10 ms (rc=0)
[TRACE] apply_skeen_table: 50 ms (rc=0)
[OK] Правила фаервола применены
[TRACE] apply_firewall: 60 ms (rc=0)
------------------------------------------------
[INFO] Запуск Sing-box...
[OK] Sing-box запущен
[TRACE] start_singbox: 20 ms (rc=0)
[TRACE] start: 320 ms (rc=0)
real	0m 0.66s
user	0m 0.10s
sys	0m 0.07s
~ #
```
</details>

**3. IPv4+IPv6: TProxy mode with DNS interception and router traffic proxying**

- Rule application — **100 ms**
- Full restart — **660 ms**

<details>
<summary>Restart log with trace=1</summary>


```sh
~ # time skeen restart
[INFO] Проверка конфигурации SKeen...
[OK] SKeen JSON корректен
[INFO] Проверка конфигурации Sing-box...
[OK] Конфигурация Sing-box без изменений
[TRACE] check_config: 30 ms (rc=0)
------------------------------------------------
[INFO] Остановка Sing-box...
[OK] Sing-box остановлен
[TRACE] stop_singbox: 70 ms (rc=0)
------------------------------------------------
[INFO] Очистка правил фаервола...
[TRACE] clean_tables: 80 ms (rc=0)
[TRACE] clean_routing: 10 ms (rc=0)
[TRACE] clean_ipsets: 50 ms (rc=0)
[OK] Очистка фаервола завершена
[TRACE] clean_firewall: 140 ms (rc=0)
------------------------------------------------
[TRACE] stop: 210 ms (rc=0)
[TRACE] get_singbox_config: 10 ms (rc=0)
[INFO] Подготовка фаервола:
[TRACE] get_singbox_config: 10 ms (rc=0)
 - Обнаружен режим фаервола: tproxy
[TRACE] detect_firewall_mode: 40 ms (rc=0)
[TRACE] wait_hotspot_chain: 10 ms (rc=0)
[TRACE] get_firewall_config: 0 ms (rc=0)
 - Обнаружена конфигурация DNS: intercept
[TRACE] detect_dns_mode: 40 ms (rc=0)
[TRACE] get_iptables_list: 0 ms (rc=0)
 - Проверка и загрузка модулей...
[TRACE] loading_modules: 10 ms (rc=0)
[TRACE] get_mark_policy: 10 ms (rc=0)
 - Маршрутизация политики сегмента: br1
[TRACE] prepare_port_set: 20 ms (rc=0)
[TRACE] prepare_net_ipset: 50 ms (rc=0)
 - Перехват FakeIP включен, клиентов: 1
[TRACE] prepare_fakeip_ipset: 30 ms (rc=0)
[TRACE] write_firewall_hook: 20 ms (rc=0)
[OK] Подготовка фаервола завершена
[TRACE] prepare_firewall: 240 ms (rc=0)
[TRACE] apply_sysctl_network_tuning: 10 ms (rc=0)
------------------------------------------------
[INFO] Применение правил фаервола...
[TRACE] check_and_set_route_rules: 10 ms (rc=0)
[TRACE] apply_skeen_table: 40 ms (rc=0)
[TRACE] check_and_set_route_rules: 10 ms (rc=0)
[TRACE] apply_skeen_table: 30 ms (rc=0)
[OK] Правила фаервола применены
[TRACE] apply_firewall: 100 ms (rc=0)
------------------------------------------------
[INFO] Запуск Sing-box...
[OK] Sing-box запущен
[TRACE] start_singbox: 20 ms (rc=0)
[TRACE] start: 380 ms (rc=0)
real	0m 0.66s
user	0m 0.12s
sys	0m 0.07s
~ #
```
</details>

---

**4. IPv4+IPv6: TProxy + TUN mode with DNS redirection and router traffic proxying**

- Rule application — **160 ms**
- Full restart — **770 ms**

<details>
<summary>Restart log with trace=1</summary>

```sh
~ # time skeen restart
[INFO] Проверка конфигурации SKeen...
[OK] SKeen JSON корректен
[INFO] Проверка конфигурации Sing-box...
[OK] Конфигурация Sing-box без изменений
[TRACE] check_config: 30 ms (rc=0)
------------------------------------------------
[INFO] Остановка Sing-box...
[OK] Sing-box остановлен
[TRACE] stop_singbox: 120 ms (rc=0)
------------------------------------------------
[INFO] Очистка правил фаервола...
[TRACE] clean_tables: 90 ms (rc=0)
[TRACE] clean_routing: 0 ms (rc=0)
[TRACE] clean_ipsets: 30 ms (rc=0)
[OK] Очистка фаервола завершена
[TRACE] clean_firewall: 140 ms (rc=0)
------------------------------------------------
[TRACE] stop: 260 ms (rc=0)
[TRACE] get_singbox_config: 0 ms (rc=0)
[INFO] Подготовка фаервола:
[TRACE] get_singbox_config: 0 ms (rc=0)
 - Обнаружен режим фаервола: tproxy + tun
[TRACE] detect_firewall_mode: 50 ms (rc=0)
[TRACE] wait_hotspot_chain: 0 ms (rc=0)
[TRACE] get_firewall_config: 10 ms (rc=0)
 - Обнаружена конфигурация DNS: redirect
[TRACE] detect_dns_mode: 50 ms (rc=0)
[TRACE] get_iptables_list: 0 ms (rc=0)
 - Проверка и загрузка модулей...
[TRACE] loading_modules: 0 ms (rc=0)
[TRACE] get_mark_policy: 10 ms (rc=0)
 - Маршрутизация политики сегмента: br1
[TRACE] prepare_port_set: 10 ms (rc=0)
[TRACE] prepare_net_ipset: 60 ms (rc=0)
 - Перехват FakeIP включен, клиентов: 1
[TRACE] prepare_fakeip_ipset: 30 ms (rc=0)
[TRACE] write_firewall_hook: 20 ms (rc=0)
[OK] Подготовка фаервола завершена
[TRACE] prepare_firewall: 250 ms (rc=0)
[TRACE] apply_sysctl_network_tuning: 10 ms (rc=0)
------------------------------------------------
[INFO] Применение правил фаервола...
[TRACE] check_and_set_route_rules: 10 ms (rc=0)
[TRACE] apply_skeen_table: 40 ms (rc=0)
[TRACE] apply_skeen_table: 10 ms (rc=0)
[TRACE] apply_skeen_table: 20 ms (rc=0)
[TRACE] check_and_set_route_rules: 10 ms (rc=0)
[TRACE] apply_skeen_table: 30 ms (rc=0)
[TRACE] apply_skeen_table: 20 ms (rc=0)
[OK] Правила фаервола применены
[TRACE] apply_firewall: 160 ms (rc=0)
------------------------------------------------
[INFO] Запуск Sing-box...
[OK] Sing-box запущен
[TRACE] start_singbox: 20 ms (rc=0)
[TRACE] start: 450 ms (rc=0)
real	0m 0.77s
user	0m 0.12s
sys	0m 0.10s
~ #
```
</details>

Other combinations were not tested.

### Proxy Mode Selection and Recommendations

The choice of mode depends on your needs, network characteristics, and router capabilities.

1. **If you are unsure which mode to choose, start with TProxy with DNS interception.** If you encounter connection issues with certain services or applications while using it, and the number of connections keeps increasing, try enabling proxying of the router itself. Both options are enabled by default during the initial SKeen installation, so no additional actions are required: simply add nodes and, if necessary, configure routing in the `sing-box` configuration.

2. **If WAN DHCP renew causes NDM to recreate firewall chains**, check for temporary proxying issues, particularly with UDP traffic. If interruptions are unacceptable for a policy, consider TUN mode for that policy.

   - In recent versions of `sing-box`, TUN performance has improved significantly and, in some scenarios, has become comparable to TProxy. However, keep in mind that TUN may consume more RAM, so the router's capabilities remain an important factor when choosing a mode.

   [Kill Switch](./KILLSWITCH.md) prevents unintended WAN fallback on the protected TProxy bridge while the firewall chains are missing. It does not eliminate the interruption or speed up NDM's chain rebuild. The restart timings above do not measure the duration of that interruption.

3. **Do not try to exclude large port ranges or IP address ranges from proxying.** These settings are not intended for such scenarios and are not recommended for this purpose: such exclusions can lead to unpredictable behavior, various connection issues, and even create security risks.

    - Instead, use a more predictable mechanism — proxying based on the FakeIP pool. For more details, see the [Configuration](./CONFIGURATION.md) section.

4. **Do not disable the entire IPv6 stack without a good reason** (the `network.ipv6=0` setting). The appropriate settings depend on whether your ISP provides IPv6 connectivity over WAN and whether you intend to use it for proxying through SKeen.

- **If your ISP provides IPv6**, but you do not want to proxy it on the protected bridge, leave `network.ipv6=1` and set `firewall.proxy.ipv6=0`. With Kill Switch enabled, external IPv6 is rejected on that bridge. Set `network.ipv6=0` only if you intend to turn off the router's IPv6 stack while SKeen runs.
- **If your ISP provides IPv6** and you want to proxy IPv6 traffic, leave both settings enabled and additionally configure `sing-box` to support IPv6.
- **If your ISP does not provide IPv6**, it is better to leave the system stack enabled and disable only the creation of IPv6 proxying chains in SKeen (`firewall.proxy.ipv6=0`). Disable IPv6 directly in the router settings only on interfaces where you do not need it. Also, configure `sing-box` to use IPv4 only (`IPv4-only`), as shown in the configuration examples.

Recommended configuration:

| Scenario | `network.ipv6` | `firewall.proxy.ipv6` | Router settings | `sing-box` configuration |
|---|---:|---:|---|---|
| ISP provides IPv6, block external IPv6 on the TProxy bridge | `1` | `0` | Kill Switch enabled for the bridge | No IPv6 proxying |
| ISP provides IPv6, proxying is required | `1` | `1` | IPv6 configured | IPv6 enabled and configured |
| ISP does not provide IPv6 | `1` | `0` | IPv6 disabled on interfaces where it is not needed | IPv4-only |

**Recommendation:** Do not disable the system IPv6 stack solely because your ISP does not provide IPv6. In this case, it is sufficient to disable the creation of IPv6 chains in SKeen and manage IPv6 usage through the router's built-in settings and the corresponding `sing-box` configuration.

## Производительность

- [Вступление](#вступление)
- [Тестирование производительности](#тестирование-производительности)
- [Выбор режима проксирования и рекомендации](#выбор-режима-проксирования-и-рекомендации)

### Вступление

SKeen обеспечивает быстрое применение и восстановление правил Firewall. На ARM-роутерах время обработки одной таблицы одного семейства IP в среднем составляет около **50 мс**.

Архитектура запуска SKeen построена таким образом, чтобы подготовка конфигурации и запуск `sing-box` не зависели от готовности WAN-интерфейсов.

После перезагрузки роутера SKeen загружает и подготавливает runtime-конфигурацию в памяти ещё до инициализации WAN-интерфейсов. Затем запускается `sing-box`. Результат его запуска не блокирует дальнейшую подготовку и обработку событий Firewall.

Применение правил выполняется по событиям NDM: через Netfilter-хук SKeen получает имя изменённой таблицы (`nat`, `mangle` или `filter`) и передаёт его менеджеру Firewall. Менеджер организует обработку событий с использованием очереди и блокировки, исключая одновременное применение правил для нескольких таблиц. Если во время обработки поступают новые события, они ставятся в очередь и обрабатываются после завершения текущей операции.

Поскольку runtime-конфигурация уже подготовлена в памяти, SKeen может сразу сформировать буфер правил для нужной таблицы и применить его одной транзакцией с помощью `iptables-restore` или `ip6tables-restore`.

После применения правил SKeen проверяет корректность восстановления цепочек: сверяет фактическое количество правил с ожидаемым и проверяет служебный маркер `skeen_ready`, который добавляется при генерации цепочки. Эта проверка выполняется при обработке событий Netfilter и позволяет определить, действительно ли цепочка восстановлена в ожидаемом состоянии, без полного повторного анализа каждого правила.

Такое сочетание предварительной подготовки runtime-конфигурации, буферизации правил, пакетного применения через `iptables-restore` / `ip6tables-restore` и быстрой проверки состояния цепочек обеспечивает высокую скорость восстановления Firewall.

### Тестирование производительности

Тестирование проводилось непосредственно на роутере с ARM-процессором и оперативной памятью DDR4. Все замеры выполнялись через SSH из консоли с использованием SKeen версии **5.8.1**.

Следует учитывать, что условия тестирования несколько увеличивают измеренное время выполнения: для замеров продолжительности работы функций была включена опция `trace=1`, а пошаговый вывод информации в консоль создавал дополнительную нагрузку и вносил задержки.

Таким образом, фактическое время выполнения операций в штатном режиме может быть несколько меньше полученных значений. Несмотря на дополнительные накладные расходы, результаты производительности остаются весьма достойными.

---

**1. IPv4: режим TProxy с перехватом DNS**

- Применение правил — **40 мс**
- Полный перезапуск — **590 мс**

<details>
<summary>Лог restart c trace=1</summary>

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

**2. IPv4: режим Hybrid с перехватом DNS**

- Применение правил — **50 мс**
- Полный перезапуск — **570 мс**

<details>
<summary>Лог restart c trace=1</summary>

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
[TRACE] clean_tables: 60 ms (rc=0)
[TRACE] clean_routing: 10 ms (rc=0)
[TRACE] clean_ipsets: 50 ms (rc=0)
[OK] Очистка фаервола завершена
[TRACE] clean_firewall: 120 ms (rc=0)
------------------------------------------------
[TRACE] stop: 190 ms (rc=0)
[TRACE] get_singbox_config: 10 ms (rc=0)
[INFO] Подготовка фаервола:
[TRACE] get_singbox_config: 10 ms (rc=0)
 - Обнаружен режим фаервола: hybrid
[TRACE] detect_firewall_mode: 60 ms (rc=0)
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
[TRACE] prepare_firewall: 230 ms (rc=0)
[TRACE] apply_sysctl_network_tuning: 0 ms (rc=0)
------------------------------------------------
[INFO] Применение правил фаервола...
[TRACE] check_and_set_route_rules: 10 ms (rc=0)
[TRACE] apply_skeen_table: 10 ms (rc=0)
[TRACE] apply_skeen_table: 30 ms (rc=0)
[OK] Правила фаервола применены
[TRACE] apply_firewall: 50 ms (rc=0)
------------------------------------------------
[INFO] Запуск Sing-box...
[OK] Sing-box запущен
[TRACE] start_singbox: 20 ms (rc=0)
[TRACE] start: 320 ms (rc=0)
real	0m 0.57s
user	0m 0.12s
sys	0m 0.05s
~ #
```
</details>

---

**3. IPv4: режим Tproxy с перехватом DNS и проксированием самого роутера**

- Применение правил — **60 мс**
- Полный перезапуск — **660 мс**

<details>
<summary>Лог restart c trace=1</summary>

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

**4. IPv4+IPv6: режим Tproxy с перехватом DNS и проксированием самого роутера**

- Применение правил — **100 мс**
- Полный перезапуск — **660 мс**

<details>
<summary>Лог restart c trace=1</summary>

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

**5. IPv4+IPv6: режим Tproxy + TUN + редирект DNS и проксированием самого роутера**

- Применение правил — **160 мс**
- Полный перезапуск — **770 мс**

<details>
<summary>Лог restart c trace=1</summary>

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

**6. IPv4+IPv6: режим Hybrid + TUN + редирект DNS и проксированием самого роутера**

- Применение правил Firewall — **180 мс**
- Полный перезапуск SKeen — **880 мс**

<details>
<summary>Лог restart c trace=1</summary>

```sh
~ # time skeen restart
[INFO] Проверка конфигурации SKeen...
[OK] SKeen JSON корректен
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
[TRACE] clean_tables: 90 ms (rc=0)
[TRACE] clean_routing: 10 ms (rc=0)
[TRACE] clean_ipsets: 50 ms (rc=0)
[OK] Очистка фаервола завершена
[TRACE] clean_firewall: 160 ms (rc=0)
------------------------------------------------
[TRACE] stop: 230 ms (rc=0)
[TRACE] get_singbox_config: 0 ms (rc=0)
[INFO] Подготовка фаервола:
[TRACE] get_singbox_config: 0 ms (rc=0)
 - Обнаружен режим фаервола: hybrid + tun
[TRACE] detect_firewall_mode: 80 ms (rc=0)
[TRACE] wait_hotspot_chain: 0 ms (rc=0)
[TRACE] get_firewall_config: 10 ms (rc=0)
 - Обнаружена конфигурация DNS: redirect
[TRACE] detect_dns_mode: 50 ms (rc=0)
[TRACE] get_iptables_list: 0 ms (rc=0)
 - Проверка и загрузка модулей...
[TRACE] loading_modules: 10 ms (rc=0)
[TRACE] get_mark_policy: 10 ms (rc=0)
 - Маршрутизация политики сегмента: br1
[TRACE] prepare_port_set: 20 ms (rc=0)
[TRACE] prepare_net_ipset: 60 ms (rc=0)
 - Перехват FakeIP включен, клиентов: 1
[TRACE] prepare_fakeip_ipset: 20 ms (rc=0)
[TRACE] write_firewall_hook: 30 ms (rc=0)
[OK] Подготовка фаервола завершена
[TRACE] prepare_firewall: 290 ms (rc=0)
[TRACE] apply_sysctl_network_tuning: 0 ms (rc=0)
------------------------------------------------
[INFO] Применение правил фаервола...
[TRACE] check_and_set_route_rules: 0 ms (rc=0)
[TRACE] apply_skeen_table: 40 ms (rc=0)
[TRACE] apply_skeen_table: 40 ms (rc=0)
[TRACE] apply_skeen_table: 20 ms (rc=0)
[TRACE] check_and_set_route_rules: 0 ms (rc=0)
[TRACE] apply_skeen_table: 40 ms (rc=0)
[TRACE] apply_skeen_table: 40 ms (rc=0)
[OK] Правила фаервола применены
[TRACE] apply_firewall: 180 ms (rc=0)
------------------------------------------------
[INFO] Запуск Sing-box...
[OK] Sing-box запущен
[TRACE] start_singbox: 40 ms (rc=0)
[TRACE] start: 550 ms (rc=0)
real	0m 0.84s
user	0m 0.18s
sys	0m 0.08s
~ #
```
</details>

Другие комбинации не тестировались.


### Выбор режима проксирования и рекомендации

Выбор режима зависит от ваших потребностей, особенностей сети и возможностей роутера.

1. **Если не знаете, какой режим выбрать, начните с TProxy с перехватом DNS.** Если при его использовании возникают проблемы с подключением отдельных сервисов или приложений, а количество соединений постоянно растёт, попробуйте включить проксирование самого роутера. Оба параметра по умолчанию настроены при первой установке SKeen, поэтому дополнительных действий не требуется: достаточно добавить узлы и, при необходимости, настроить маршрутизацию в конфигурации `sing-box`.

2. **Если WAN-интерфейс периодически проходит процедуру DHCP Renew** (характерно для некоторых провайдеров), из-за чего NDM пересоздаёт цепочки Firewall, а SKeen вынужден повторно применять свои правила, проверьте, не сопровождается ли это кратковременными проблемами с проксированием, в частности UDP-трафика. SKeen не предпринимает дополнительных действий для предотвращения подобных ситуаций, поскольку универсального и надёжного способа избежать этого поведения нет. В таком сценарии можно рассмотреть использование режима TUN для критичных политик.

  * В последних версиях `sing-box` производительность TUN существенно улучшилась и в ряде сценариев приблизилась к TProxy. При этом следует учитывать, что TUN может потреблять больше оперативной памяти, поэтому возможности роутера остаются важным фактором при выборе режима.

UPD. Элегантное решение найдено, в процессе реализации. «Килл-свитчу» быть, но он лишь не даст трафику уйти в WAN в эти окна (~30–180 ms в зависимости от режима проксирования) — кратковременные прерывания это не отменит.

3. **Не пытайтесь исключать из проксирования большие диапазоны портов или IP-адресов.** Эти настройки не предназначены для подобных сценариев и не рекомендуются для такой цели: подобные исключения могут приводить к непредсказуемому поведению, различным проблемам с подключением и даже создавать риски для безопасности.

   * Вместо этого используйте более предсказуемый механизм — проксирование по пулу FakeIP. Подробнее об этом читайте в разделе [Конфигурация](./CONFIGURATION-RU.md).

4. **Не отключайте весь стек IPv6 без необходимости** (параметр `network.ipv6=0`). Выбор настроек зависит от того, предоставляет ли ваш провайдер IPv6-доступ через WAN и планируете ли вы использовать его для проксирования через SKeen.

- **Если провайдер предоставляет IPv6**, но вы не хотите использовать его для проксирования, отключите и системный стек IPv6 (`network.ipv6=0`), и создание IPv6-цепочек в SKeen (`firewall.proxy_ipv6=0`, будет отключено принудительно) .
- **Если провайдер предоставляет IPv6** и вы хотите проксировать IPv6-трафик, оставьте обе настройки включёнными и дополнительно настройте конфигурацию `sing-box` для работы с IPv6.
- **Если провайдер не предоставляет IPv6**, системный стек лучше оставить включённым, отключив только создание IPv6-цепочек проксирования в SKeen (`firewall.proxy_ipv6=0`). Отключайте IPv6 непосредственно в настройках роутера только на тех интерфейсах, где он вам не нужен. Кроме того, настройте конфигурацию `sing-box` для использования только IPv4 (`IPv4-only`), как это сделано в примерах конфигураций.

Рекомендуемая схема:

| Сценарий | `network.ipv6` | `firewall.proxy_ipv6` | Настройки роутера | Конфигурация `sing-box` |
|---|---:|---:|---|---|
| Провайдер предоставляет IPv6, проксирование не требуется | `0` | `0` | IPv6 отключён | Без IPv6 |
| Провайдер предоставляет IPv6, требуется проксирование | `1` | `1` | IPv6 настроен | IPv6 включён и настроен |
| Провайдер не предоставляет IPv6 | `1` | `0` | IPv6 отключён на ненужных интерфейсах | IPv4-only |

**Рекомендация:** не отключайте системный стек IPv6 только на основании того, что провайдер не предоставляет IPv6. В таком случае достаточно отключить создание IPv6-цепочек в SKeen и управлять использованием IPv6 через штатные настройки роутера и соответствующую конфигурацию `sing-box`.

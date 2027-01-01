<p align="center">
<img src="./assets/logo.png" alt="SKeen" width="100">
</p>

<h1 align="center">SKeen</h1>

> Прозрачное проксирование на роутерах Keenetic и Netcraze на базе `sing-box`.

[![Build](https://github.com/jinndi/SKeen/actions/workflows/release.yml/badge.svg)](https://github.com/jinndi/SKeen/actions/workflows/release.yml) [![SKeen](https://img.shields.io/github/v/release/jinndi/SKeen)](https://github.com/jinndi/SKeen/releases/latest) [![License](https://img.shields.io/github/license/jinndi/SKeen)](https://raw.githubusercontent.com/jinndi/SKeen/refs/heads/main/LICENSE) [![sing-box-latest](https://img.shields.io/github/v/release/SagerNet/sing-box?label=sing-box-latest&display_name=tag)](https://github.com/SagerNet/sing-box/releases/latest) ![Size](https://img.shields.io/github/languages/code-size/jinndi/SKeen) [![Ask DeepWiki](https://img.shields.io/badge/Ask-DeepWiki-5B5BD6)](https://deepwiki.com/jinndi/SKeen)

🇷🇺 **Русский** | [🇺🇸 English](./README-EN.md) | [📖 Документация](https://jinndi.github.io/SKeen/ru/) | [🧩 FAQ](docs/FAQ-RU.md)

## Особенности

- 🌐 **Сетевые режимы:** TProxy, TUN и DNS (IPv4 / IPv6), [базовые примеры](./examples/basic/).
- ⚡ **Производительность:** быстрое применение правил Firewall, [тесты](./docs/PERFORMANCE-RU.md).
- 🛡️ **Kill Switch для TProxy:** блокирует прямой выход в WAN с выбранного LAN-моста, если перехват временно недоступен. Защита охватывает IPv4 и IPv6 и по умолчанию сохраняется при остановке SKeen. [Как это работает](./docs/KILLSWITCH-RU.md).
- 🗂️ **DNS и маршрутизация:** перехват или редирект DNS, проксирование по FakeIP.
- 📦 **sing-box и конфигурации:** различные [каналы установки](./docs/SING-BOX-CHANNELS-RU.md) и [шаблоны конфигураций](./configs/).
- 🧩 **Управление и API:** очень лёгкий API-сервер на Lua со встроенной [панелью управления](./dashboard/README.md).
- 🔗 **Синхронизация:** интеграция с [Sub-Store](./sub-store/README.md) (рекомендуется) или использование [Sub-Lite](https://sub-lite.web.app).
- 📊 **Потребление памяти.** Панель управления использует около 2–3 МБ ОЗУ роутера.
- 💾 **Место на диске.** `skeen-api` занимает ~300 КБ, `skeen` ~100 КБ, а зависимости из `opkg` ~2 МБ.
- 🛠️ **Дополнительно:** проксирование роутера, независимость от RCI API, оптимизация сети.

## Требования

- Актуальная прошивка роутера (версия 4.3 и выше).
- Установленный и настроенный Entware.
- Установленный компонент «Модули ядра подсистемы Netfilter».
- Установленный `curl` (`opkg install curl`).

## Рекомендации

- Рекомендуется не менее 256 МБ ОЗУ и процессор ARM для раскрытия большего потенциала.
- Настроить [расписание перезагрузки](https://support.netcraze.ru/4g/nc-1213/ru/22354-rebooting-a-router-on-schedule.html) роутера минимум один раз в день.
- Установить Sub-Store любым удобным способом для [синхронизации конфигурации](./sub-store/) sing-box.
- Любовь к sing-box и понимание того, как устроены его конфигурации.

## Установка

**Выполните команду в SSH из среды Entware:**

```sh
curl -Ls https://raw.githubusercontent.com/jinndi/SKeen/static/install.sh | sh
```

Установщик предложит выбрать язык. После этого вам будет предложено установить `sing-box`, все доступные варианты установки описаны в [таблице каналов sing-box](./docs/SING-BOX-CHANNELS-RU.md).

> [!TIP]
> Ничего **совсем** не устанавливается?
>
> Попробуйте [оффлайн-установщик Entware с предустановленным SKeen](https://github.com/jinndi/SKeen/tree/static/entware).

<details>
<summary>Структура папок и файлов</summary>
<br>

```
/opt/
├── bin/
│   ├── skeen                   # Основной скрипт управления SKeen
│   ├── skeen-api               # SKeen API-скрипт (начиная с версии 5.9.0)
│   └── skeen-box               # Бинарник sing-box (если выбрали установку)
│
├── etc/
│   ├── init.d/
│   │   └── S99SKeen            # Скрипт автозапуска при старте системы
│   ├── ndm/netfilter.d/
│   │   └── skeen_firewall.sh   # Правила файрвола (создается при запуске)
│   └── skeen/
│       ├── skeen.json          # Конфигурация SKeen
│       ├── config.json         # Конфигурация sing-box
│       └── ruleset/            # Папка с .srs файлами для начального старта
│
├── tmp/                        # Временные файлы загрузки
└── var/lib/skeen/              # Постоянные данные SKeen
    ├── backups/                # Резервные копии конфигурации
    └── updates/                # Статус обновлений и общая блокировка

/tmp/  (RAM-диск) - синхронизируется в память:
├── .skeen/
│   ├── skeen.sh                # Копия скрипта - после старта/перезапуска
│   ├── skeen.json              # Кэш конфига - при изменениях в источнике
│   └── version                 # Кэш версии sing-box - при смене бинарного файла
└── run/
    ├── skeen.pid               # PID-файл sing-box процесса
    └── skeen-api.pid           # PID-файл skeen-api процесса
```

> Директория всех основных настроек (`/opt/etc/skeen`) сохраняется при удалении SKeen и не перезаписывается при повторной установке, если уже существует. При необходимости удалите ее вручную.

</details>

<details>
<summary>Устанавливаемые зависимости</summary>
<br>

В процессе установки SKeen будут добавлены через opkg менеджер следующие зависимости:

| Пакет | Размер (КБ) |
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
| **Итого** | **1944** |

Эти пакеты занимают чуть менее 2 МБ, а большинство из них — стандартные утилиты для разных ОС.

Они не будут удалены вместе со SKeen, при необходимости просто удалите их вручную через `opkg remove <имя_пакета>`.
</details>

## Настройка

**Настройте конфигурацию:**

1. SKeen - в файле [`/opt/etc/skeen/skeen.json`](./docs/CONFIGURATION-RU.md).
2. sing-box - в файле [`/opt/etc/skeen/config.json`](./examples/configs/stable/config-commented.jsonc).

Сделать это можно из панели управления.

## Панель управления

Для управления SKeen и sing-box в локальной сети и удаленно начиная с версии 5.9.0 можно использовать веб-панель https://skeen-dash.web.app либо встроенную, запущенную на роутере (ссылку получите в терминале после установки).

По умолчанию API использует порт `3000` без обязательной аутентификации. В `services.api` файла `skeen.json` можно изменить порт и включить аутентификацию параметром `secret`. Параметр `cors_origin` управляет доступом браузерных страниц к ответам API и не заменяет секретный ключ. Задайте ключ перед публикацией API за пределами доверенной сети.

**Установка как приложение (PWA).** Откройте панель и выберите «Установить приложение» в меню браузера. На iPhone и iPad в Safari нажмите «Поделиться» → «На экран „Домой“». Для встроенной панели нужен HTTPS с доверенным сертификатом: по обычному HTTP на IP-адресе роутера она работает как веб-страница. Без сети открывается только интерфейс; для управления SKeen нужен доступ к роутеру. [Настройка HTTPS для встроенной панели](./docs/SKEEN-API-RU.md#установка-панели-как-pwa).

Исходники панели (с предпросмотром): [dashboard/README.md](./dashboard/README.md).

Подробнее читайте описание и настройку в [docs/SKEEN-API-RU.md](./docs/SKEEN-API-RU.md).

## CLI команды

Пример использования через SSH: запуск демона `skeen start`

При использовании Web CLI роутера добавляйте `exec` перед командой. Например: `exec skeen reload`

> Вывод ответа в Web CLI ограничен 8 строками и временем выполнения, но это не влияет на корректное выполнение команд.

Команда `skeen` без параметров запускает меню управления в SSH. Используйте `skeen help` для справки.

Полный список команд смотрите в [docs/COMMANDS-RU.md](./docs/COMMANDS-RU.md).

## Полезное

**Синхронизация**
- [Sub-Store Docker](https://github.com/jinndi/Sub-Store-Docker) - на VPS или локально через Docker.
- [Sub-Store Desktop](https://github.com/jinndi/sub-store-gui) - десктопная версия на Electron.
- [Sub-Store Android](https://github.com/sionnx/SubCase) - для мобильного управления.
- [Sub-Lite](https://sub-lite.web.app) - пародия на Sub-Store в браузере и без nodejs бекенда.
- [GUI.for.SingBox sync plugin](https://github.com/jinndi/sync-profile-to-skeen) - плагин (возможно, ещё работает).

**Наборы правил**
- SagerNet [geosite](https://github.com/SagerNet/sing-geosite/tree/rule-set) и [geoip](https://github.com/SagerNet/sing-geoip/tree/rule-set) наборы.
- [jinndi](https://github.com/jinndi/singbox_ruleset) - наборы правил SKeen.
- [karing](https://github.com/KaringX/karing-ruleset/tree/sing) - наборы правил KaringX.
- [senshinya](https://github.com/senshinya/singbox_ruleset/tree/main/rule) - еще один набор.

**Прочее**
- [sing-box.sagernet.org](https://sing-box.sagernet.org) - официальная документация sing-box.
- [core-tutorial.argsment.com](https://core-tutorial.argsment.com/singbox) - справочник sing-box.
- [singbox-internals](https://singbox-internals.hidandelion.com/ru/) - sing-box изнутри.
- [Разбор современного sing-box 1.14](https://www.qichiyu.com/1111.html) - китайский язык.
- [Полный разбор Sub-Store](https://www.qichiyu.com/1119.html) - китайский язык.
- [edgetunnel.ru](https://github.com/jinndi/edgetunnel.ru) - VLESS/Trojan/SS без VPS в т.ч. и без домена.
- Claude Code и Codex: [регистрация по моей ссылке](https://teamorouter.com/?i=8c6d270ecd) в поддержку проекта.

## Демо использования Sub-Store для работы с подписками.

Т.к. в РУ-комьюнити пока только начинают осваивать то, с чем Китай столкнулся еще в 2009–2010 годах, единственное, что можно было бы порекомендовать, - это начать с изучения их примеров и инструментов, которые теперь могут облегчить жизнь и нам.

Поэтому делаю здесь выборочный перевод [демо-примера](https://github.com/sub-store-org/Sub-Store/blob/master/scripts/demo.js) от [автора](https://github.com/xream) Sub-Store .

Больше полезных примеров смотрите в файле [3_Examples.md](./3_Examples.md)

### 1. Скрипт-модификатор (JS)

Для поддержки быстрых операций не обязательно писать функцию.

Перед внесением вы можете щелкнуть по узлу в интерфейсе предварительного просмотра, чтобы просмотреть структуру JSON или общую подписку на `target=JSON`.

Примеры общих операций:

1. Добавить свои префиксы к именам(тегам) узлов

```js
$server.name = 'prefix_узла-' + $server.name
```

2. Snell включает повторное использование соединений

```js
$server.reuse = true
```

3. Устанавливаем пропускную способность загрузки Hysteria 2

```js
$server.down = 200
```

4. Сменить отпеток у VLESS узлов

```
if  ( $server.type === 'vless' ) {
  $server['client-fingerprint'] = 'chrome'
}
```

и т.д., но это не всегда подходит, давайте рассмотрим пример функции operator

```js
function operator(proxies = [], targetPlatform, context) {
 ...ваши операции над proxies
}
```

**`proxies`** - это переданный массив внутренних узлов

Вы можете щелкнуть по узлу в интерфейсе предварительного просмотра, чтобы просмотреть структуру JSON или общую подписку на `target=JSON`.

Что нужно знать о полях прокси:

1. Структура приблизительно основана на Clash.Meta (mihomo). Подробности см. в документации mihomo; например, `xudp` и `smux` можно настроить. Однако есть и некоторые личные дополнения автора, которыми я поделюсь ниже. Кстати, что касается протоколов, не поддерживаемых mihomo, вы также можете использовать форматы JSON/JSON5/YAML для ввода. Обратитесь к выводу mihomo при использовании параметра `includeUnsupportedProxy` или включении протоколов, не поддерживаемых официальной версией, например, синтаксиса ввода NaiveProxy (https://t.me/zhetengsha/4308).

2. `_no-resolve` означает, что доменное имя не должно быть разрешено.

3. После разрешения доменного имени появится дополнительное поле `_resolved`, указывающее, было ли разрешение успешным.

4. После разрешения доменного имени будут поля `_IPv4`, `_IPv6`, `_IP` (если этапов несколько, будут взяты только первые успешно полученные данные v4 или v6), `_IP4P` (если тип разрешения - IPv6 и соответствует типу IP4P, он будет автоматически преобразован), поле `_domain` и поле `_resolved_ips`, содержащее все разрешенные IP-адреса.

5. `_subName` - это имя отдельной подписки, а `_subDisplayName` - это имя отображения отдельной подписки.

6. `_collectionName` - это имя(ID) коллекции(объединенных подписок), а `_collectionDisplayName` - её отображаемое имя.

7. `tls-fingerprint` — это отпечаток TLS.

8. Для `trojan`, `tuic`, `hysteria`, `hysteria2` параметр `tls` будет установлен в значение true во время анализа (используя общую логику протоколов, подобных TLS), и будет удален при выводе.

9. В некоторых протоколах `sni` будет автоматически приведен к значению в `servername`.

10. Считываются из полей `ca-str` и `_ca` (путь к файлу бэкэнда) из узла и автоматически вычисляется отпечаток (см. https://t.me/zhetengsha/1512).

11. `test-url` - это URL-адрес для проверки задержки, а `test-timeout` - значение таймаута для проверки задержки.

12. Параметр `ports` задает параметр переключения портов, а параметр `hop-interval` - временной интервал для изменения номеров портов.

13. Параметр `ip-version` задает версию IP-адреса, используемую узлом, обеспечивая совместимость с различными провайдерами. Выполняется внутреннее преобразование. Для узлов sing-box: если совпадение не найдено, используется исходное значение. Для узлов sing-box: требуется совпадение, и поле `_dns_server` устанавливается на узле; `domain_resolver.server` будет установлено автоматически. Кроме того, узлы sing-box поддерживают установку `domain_resolver`: строка будет использоваться в качестве `server`, а объект будет объединен с `domain_resolver`.

14. Поддерживает использование `_network` для установки типа сети, например, `tcp` или `udp`. Применяется только к протоколам, имеющим поле `network` в исходном коде sing-box: `ss`, `ssr`, `socks5`, `vmess`, `vless`, `trojan`, `hysteria`, `hysteria2`, `tuic`, `snell`. Примечание: `udp: true` в стиле mihomo указывает, что узел поддерживает UDP и не будет преобразован в `network: "udp"` от sing-box; по умолчанию sing-box использует TCP+UDP. `udp: false` будет преобразован в `network: "tcp"`. `_network` является явным переопределением и имеет более высокий приоритет, чем `udp`.

15. Поддерживает `_fragment`, `_fragment_fallback_delay`, `_record_fragment`, что в `tls` устанавливает соответсвенно: `fragment`, `fragment_fallback_delay`, `record_fragment`.

16. Поддерживает `_certificate`, `_certificate_path`, `_certificate_public_key_sha256`, `_client_certificate`, `_client_certificate_path`, `_client_key`, `_client_key_path`. Устанавливает в `tls` соответсвенно: `certificate`, `certificate_path`, `certificate_public_key_sha256`, `client_certificate`, `client_certificate_path`, `client_key`, `client_key_path`

17. Поддерживает параметры `_certificate`, `_certificate_path`, `_certificate_sha256`, `_certificate_public_key_sha256`, `_client_certificate`, `_client_certificate_path`, `_client_key`, `_client_key_path` для настройки соответствующих параметров TLS: `certificate`, `certificate_path`, `certificate_sha256`, `certificate_public_key_sha256`, `client_certificate`, `client_certificate_path`, `client_key`, `client_key_path`.

>
> Начиная с sing-box 1.15.0 поддерживается `certificate_sha256`: значение `tls-fingerprint` автоматически декодируется из hex в массив > > Base64. При ручной настройке `_certificate_sha256` указанное значение используется без изменений и имеет приоритет. Например:
> $server._certificate_sha256 = ['47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=']
>
> Для обычного TLS и ShadowTLS используется одинаковая логика настройки сертификатов сервера. Если уже задан непустой `certificate`, `certificate_path` или `certificate_public_key_sha256`, автоматическое преобразование не выполняется. Пустые массивы `certificate` и `certificate_public_key_sha256` не препятствуют преобразованию. При этом вручную заданный `_certificate_sha256: []` по-прежнему имеет приоритет. Если при автоматическом преобразовании обнаруживается некорректное hex-значение SHA-256, возникает ошибка, и узел исключается из обработки.
>
> Reality не использует проверку сертификата или хеша открытого ключа, поэтому автоматическое преобразование не выполняется. Если вручную задать непустой `_certificate_sha256` или `_certificate_public_key_sha256`, этот параметр будет проигнорирован, а в журнал будет выведено предупреждение (`warn`).
>
> Непустые `certificate` или `certificate_path` нельзя одновременно использовать с непустыми `certificate_sha256` или `certificate_public_key_sha256`. При конфликте возникает ошибка, и узел исключается из обработки. Параметры `certificate_sha256` и `certificate_public_key_sha256` можно использовать одновременно: достаточно совпадения по любому из них.
>

18. Поддерживает установку `curve_preferences` для `tls` с использованием полной структуры `_curve_preferences`.

19.  Snell протокол по умолчанию допускает версии 4/5/6, при этом версия 5 будет выводиться как версия 4 в соответствии с поведением Sing-box. Параметр `quic_proxy_mode` можно установить через поле `quic-proxy-mode` на узле, `_userkey` на узле будет выводиться как `userkey` Sing-box.

20. AnyTLS поддерживает установку параметра `client_metadata` через строковое поле `client-metadata` в узле.

21. Hysteria 2 поддерживает установку параметра `disable_chrome_parrot` через строковое поле `disable-chrome-parrot` в узлах.

22. WireGuard/Tailscale поддерживает `_on_demand` для настройки `on_demand`. Принимает логическое значение `true`/`false`, позволяя endpoint отключаться по мере необходимости; поддерживается в sing-box начиная с версии 1.15.0. Пример: $server._on_demand = true

23. WireGuard/Tailscale поддерживает `_listen_port` для настройки локального порта прослушивания UDP `listen_port`. Принимает целое число от 0 до 65535 или строку с числом, где `0` означает автоматический выбор; для Tailscale требуется sing-box 1.14.0+. Ненулевой `listen_port` для WireGuard нельзя использовать одновременно с `detour`/`dialer-proxy`. Пример: $server._listen_port = 51820

24. WireGuard поддерживает `_name` для настройки имени системного интерфейса `name`, используется совместно с `system: true`; значение `name` узла по-прежнему используется для вывода `tag`. Пример: $server._name = 'wg0'

25. WireGuard поддерживает `_udp_mapping` для настройки `udp_mapping`. Доступные варианты: `endpoint_independent` (по умолчанию), `address_dependent`, `address_and_port_dependent`; управляет повторным использованием сопоставления UDP NAT, поддерживается в sing-box начиная с версии 1.14.0. Пример: $server._udp_mapping = 'endpoint_independent'

26. WireGuard поддерживает `_udp_filtering` для настройки `udp_filtering`. Доступные варианты: `endpoint_independent` (по умолчанию), `address_dependent`, `address_and_port_dependent`; управляет тем, какие входящие пакеты от удаленного узла принимает UDP NAT, поддерживается в sing-box начиная с версии 1.14.0. Пример: $server._udp_filtering = 'address_and_port_dependent'

27. WireGuard поддерживает `_udp_nat_max` для настройки `udp_nat_max`. Принимает целое число от 0 до 4294967295 или строку с числом, ограничивая количество сессий UDP NAT; `0` использует значение по умолчанию для платформы sing-box, поддерживается в sing-box начиная с версии 1.14.0. Пример: $server._udp_nat_max = 8192

28. sing-box Tailscale поддерживает `_taildrop_directory` для настройки директории получения файлов Taildrop `taildrop_directory`, значение — строка; относительный путь отсчитывается от рабочей директории sing-box, по умолчанию `Taildrop`, поддерживается в sing-box начиная с версии 1.14.0. Пример: $server._taildrop_directory = './taildrop'

**Описание некоторых возможностей**

```js
function operator(proxies = [], targetPlatform, context) {
  // `require` - это функция `require` в Node.js, которая используется для импорта модулей в среде выполнения Node.js.
  // Например, в среде Node.js её можно использовать для записи содержимого файла в файл `/tmp/1.txt`.
  // `const fs = eval(`require("fs")`)
  // // const path = eval(`require("path")`)
  // fs.writeFileSync('/tmp/1.txt', $content, "utf8")

  // $arguments - это аргументы скрипта, переданные в качестве аргументов.

  // $options - это параметры, передаваемые по ссылке.
  // Например: { arg1: 'a', arg2: 'b' }
  // Вы можете отправить это следующим образом:
  // Сначала обработайте это следующим образом: encodeURIComponent(JSON.stringify({ arg1: 'a', arg2: 'b' }))
  // /api/file/foo?$options=%7B%22arg1%22%3A%22a%22%2C%22arg2%22%3A%22b%22%7D
  // Или передавать следующим образом:
  // Сначала обработайте его следующим образом: encodeURIComponent('arg1=a&arg2=b')
  // /api/file/foo?$options=arg1%3Da%26arg2%3Db

  // Обратите внимание, что опция предварительного просмотра в левом нижнем углу страницы редактирования
  // только извлекает данные и не является фактическим запросом, поэтому переменная $options в данный момент
  // не может быть использована.
  // По умолчанию поле _req будет включено со структурой
  // {
  //     method,
  //     url,
  //     path,
  //     query,
  //     params,
  //     headers,
  //     body,
  //     scoket: {
  //         remoteAddress
  //     }
  // }
  // console.log($options)

  // Если задан параметр $options._res.headers
  // Это позволит установить заголовки ответа во время вывода, например:
  // if ($options) {
  //   $options._res = {
  //     headers: {
  //       'X-Custom': '1'
  //     }
  //   }
  // }

  // Если задан параметр $options._res.status
  // Это установит код состояния ответа в выводе, например:
  // if ($options) {
  //   $options._res = {
  //     status: 404
  //   }
  // }

  // Пример: Когда запрос поступает из общего ресурса, и пользовательский агент (UA) не совпадает,
  // возвращается пользовательский код состояния и содержимое ответа.

  // const { headers, url, path } = $options?._req || {}
  // const ua = headers?.['user-agent'] || headers?.['User-Agent']

  // if ($options && /^\/sing-box\//.test(url) && !/sing-box/i.test(ua)) {
  //   $options._res = {
  //     status: 418
  //   }
  //   $content = `Я чайник`
  // }

  // targetPlatform — это целевая платформа для вывода.

  // $substore - это OpenAPI
  // Исходный код: https://raw.githubusercontent.com/sub-store-org/Sub-Store/refs/heads/master/backend/src/vendor/open-api.js
  // Пример отправки запроса:
  // const $ = $substore
  // const { body, statusCode } = await $.http.post({
  //   url: 'https://httpbingo.org/anything',
  //   headers: {
  //     'user-agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/148.0.0.0 Safari/537.36 Edg/148.0.0.0',
  //     'content-type': 'application/json; charset=utf-8',
  //   },
  //   timeout: 5000,
  //   body: JSON.stringify({
  //     a: 1
  //   }),
  // })
  // $.info(statusCode)
  // $.info(body)
  // const obj = JSON.parse(body)

  // Кэширование scriptResourceCache
  // См. https://t.me/zhetengsha/1003
  // const cache = scriptResourceCache
  // Запись
  // Третий параметр - это пользовательское время истечения срока действия (в миллисекундах)
  // cache.set('a:1', 1, 1000)
  // cache.set('a:2', 2)
  // Получение
  // ​​cache.get('a:1')
  // Получаем время истечения срока действия
  // cache.gettime('a:1')
  // Поддерживается второй параметр: пользовательское время истечения срока действия (единица измерения: миллисекунды)
  // Поддерживается третий параметр: удалять ли просроченные элементы.
  // В приведенном ниже примере изначально проверялось, истек ли срок действия 'a:2',
  // но после добавления пользовательского времени истечения срока действия проверяется,
  // истечет ли он через +1000 мс, и если да, то удаляется.
  // cache.get('a:2', 1000, true)

  // Очистка всего просроченного кэша.
  // cache._cleanup()
  // Поддерживается первый параметр: элементы, соответствующие префиксу.
  // Поддерживается второй параметр: пользовательское время истечения срока действия (в миллисекундах).
  // Удаляем только просроченные записи, начинающиеся с 'a:'
  // cache._cleanup('a:')
  // Если вы хотите удалить все просроченные элементы, начинающиеся с 'a:', давайте сначала зададим большой срок действия...
  // cache._cleanup(undefined, 48 * 3600 * 1000)
  // В приведенном ниже примере изначально проверялось, истек ли срок действия элемента.
  // После добавления пользовательского времени истечения срока действия теперь проверяется,
  // истечет ли срок его действия через 1000 мс. Если срок действия истек, элемент удаляется.
  // cache._cleanup(undefined, 1000)

  // При получении подписок из Sub-Store удаленные подписки будут загружаться автоматически.

  // При загрузке ресурсов подписки по ссылке уникальным ключом для кэширования является URL-адрес плюс пользовательский агент.
  // Кэш можно обновить с помощью кнопки обновления на внешнем интерфейсе,
  // или же можно использовать параметр `noCache` для отключения кэширования.
  // Например: используйте `http://a.com#noCache` при внутренней настройке ссылки на подписку
  // и `https://sub.store/download/1?noCache=true` при использовании внешней ссылки на подмагазин.

  // Фронтенд (>= 2.16.0) Бэкенд (>= 2.21.0) Поддерживает пользовательские настройки TTL для различных кэшей

  // Постоянные кэшированные данные находятся в формате JSON

  // При использовании совместно со скриптом, операцию скрипта можно добавить перед самим скриптом
  // для достижения сохранения кэша в течение 1 часа. Это обеспечивает большую гибкость.

  // async function operator() {
  //     scriptResourceCache._cleanup(undefined, 1 * 3600 * 1000);
  // }

  // ProxyUtils - это инструмент для обработки узлов.
  // См. https://t.me/zhetengsha/1066
  // const ProxyUtils = {
  //   parse,         // Парсер подписок
  //   process,       // Операции с узлами / операции с файлами
  //   produce,       // Преобразователь типа подписки
  //   getRandomPort, // Получите случайный порт (см. формат переключения портов в разделе порты: 443, 8443, 5000-6000).
  //   ipAddress,     // https://github.com/beaugunderson/ip-address
  //   isIPv4,
  //   isIPv6,
  //   isIP,
  //   yaml,         // Парсинг и генерация YAML
  //   getFlag,      // Получить флаг эмодзи
  //   removeFlag,   // Удалить флажки эмодзи
  //   getISO,       // Получите код ISO 3166-1 alpha-2
  //   Gist,         // Класс Gist
  //   download,     // Внутреннем метод загрузки
  //   downloadFile, // Загрузчик файлов/скриптов
  //   age: {
  //     encrypt,  // Параметр `age` зашифрован и возвращает зашифрованный текст.
  //     decrypt,  // Функция `age` расшифровывает текст.
  //   },
  //   MMDB,         // Подробности см. на https://t.me/zhetengsha/1269
  //   isValidUUID,  // Дополнительное определение того, является ли это действительным UUID.
  //   doh,          // Разрешение DNS-запросов по протоколу HTTPS
  //   Buffer,  // https://github.com/feross/buffer
  //   Base64,  // https://github.com/dankogai/js-base64
  //   JSON5,   // https://github.com/json5/json5
  //   hex_md5, // backend/src/vendor/md5.js
  // }

  // Если вам требуется только быстрое редактирование или фильтрация,
  // вы можете обратиться к скрипту быстрого доступа к узлам поддержки операций со скриптами: https://t.me/zhetengsha/970
  // и скрипту быстрого доступа к узлам поддержки фильтрации: https://t.me/zhetengsha/1009
  // ⚠️ Примечание: Вы можете выбрать только один из следующих вариантов:
  // функциональные операции (т. е. `function operator() {}`, как показано в этом файле)
  // и операции-сокращения (используя `$server` ниже).
  // Пример: Добавьте префикс к имени узла
  // `$server.name = `[${ProxyUtils.getISO($server.name)}] ${$server.name}`
  // Пример: Добавить флаг к имени узла
  // $server.name = `[${ProxyUtils.getFlag($server.name).replace(/🇹🇼/g, '🇼🇸')}] ${ProxyUtils.removeFlag($server.name)}`

  // Пример: Чтение содержимого из файла sni и выполнение операций Node.js
  // const sni = await produceArtifact({
  //     type: 'file',
  //     name: 'sni'  // имя файла
  // });
  // $server.sni = sni

  // Пример: Чтение элементов конфигурации из файла конфигурации и выполнение операций с узлом.
  // config - локальный файл с содержимым:
  // {
  //   "reuse": false
  // }
  // Операция скрипта:
  // const config = (ProxyUtils.JSON5 || JSON).parse(await produceArtifact({
  //     type: 'file',
  //     name: 'config' // имя файла
  // }))
  // $server.reuse = config.reuse

  // Пример: Шифрование текста с помощью ProxyUtils.age.encrypt
  // const armored = await ProxyUtils.age.encrypt(
  //     'hello age',
  //     'age1...'
  // )
  // console.log(armored)

  // Пример: Расшифровка текста с помощью ProxyUtils.age.decrypt
  // const plaintext = await ProxyUtils.age.decrypt(
  //     armored,
  //     'AGE-SECRET-KEY-1...'
  // )
  // console.log(plaintext)

  // Получение данных sing-box конфига

  // let singboxProxies = await produceArtifact({
  //     type: 'subscription', // тип: 'subscription' или 'collection'
  //     name: 'sub',          // имя подписки
  //     platform: 'sing-box', // целевая платформа
  //     produceType: 'internal' // Функция `'internal'` возвращает массив,
  //                             // в противном случае - строку (`JSON.parse('JSON String')`).
  // })

  // // Отдача обратно в JSON
  // $content = JSON.stringify({}, null, 2)

  // Более сложное решение: синхронизировать содержимое с другим фрагментом кода во время выполнения скрипта.
  // См. https://t.me/zhetengsha/1428
  // const content = ProxyUtils.produce([...proxies], platform)

  // Пример кодирования Base64:
  // $content = ProxyUtils.Base64.encode($content ?? $files[0])

  // { $content, $files, $options } будут переданы следующему оператору
  // $content - это итоговое содержимое файла

  // flowUtils - инструмент для обработки информации о трафике в подписках от провайдеров.
  // См. также:
  // 1. https://telegram.me/zhetengsha/948

  // context - передаваемый контекст, который можно совместно использовать в нескольких скриптах.
  // Включает env - информацию об окружении, в том числе версию и другие сведения о бэкенде.
  // С помощью context.process можно динамически управлять выполнением последующих action в текущем процессе обработки.
  // Сопоставление выполняется только по customName и влияет только на action, следующие за текущим скриптом.
  // При type: 'disable' пропускаются последующие action, указанные в customNames.
  // При type: 'enable' выполняются только последующие action, указанные в customNames.
  // Пример: имеются три скрипта A/B/C. Скрипт A определяет по UA запроса, какой из скриптов - B или C - выполнять далее.
  // if ($options?._req) {
  //   const { headers, url, path } = $options?._req || {};
  //   // Получаем User-Agent
  //   const ua = headers?.["user-agent"] || headers?.["User-Agent"];
  //   console.log(`User-Agent: ${ua}`);
  //   context.process = /Surge/i.test(ua)
  //     ? { type: 'enable', customNames: ['branch-b'] }
  //     : { type: 'enable', customNames: ['branch-c'] };
  // }
  // Управление выполнением через context.process для скриптовых операций и модификации ответа (Response Transformer)
  // работает независимо: настройки одного механизма не влияют на другой.
  // В скриптовых операциях context.process управляет только последующими операциями, не связанными с модификацией ответа.
  // В модификации ответа context.process управляет только последующими операциями по модификации ответа.

  // context.raw - исходное содержимое подписки, которое можно использовать в скрипте для чтения данных до обработки.
  // 1. Скрипт отдельной подписки: context.raw всегда является массивом, например ['исходное содержимое подписки'].
  //    Если в отдельной подписке настроено несколько удалённых URL или объединено локальное содержимое,
  //    данные помещаются в один массив в порядке их фактического получения.
  // 2. Скрипт отдельной подписки внутри комбинированной подписки:
  //    context.raw по-прежнему является массивом исходных данных текущей отдельной подписки.
  // 3. Скрипт самой комбинированной подписки:
  //    context.raw является объектом, где ключ — name отдельной подписки, а значение — массив её исходных данных.
  //    Например: { 'sub-a': ['исходные данные sub-a'], 'sub-b': ['исходные данные sub-b 1', 'исходные данные sub-b 2'] }
  //    Если обработка дочерней подписки завершилась ошибкой и включён режим игнорирования ошибки или уведомления об ошибке,
  //    соответствующий ключ сохраняется, а его значение становится undefined.
  //    Если включён режим резервного результата при ошибке или уведомления о резервном результате,
  //    соответствующий ключ сохраняется, а его значение становится [].

  // С помощью includeRaw: true в produceArtifact можно одновременно получить результат обработки
  // и исходные данные, соответствующие context.raw.
  // includeRaw влияет только на возвращаемое значение и не изменяет исходные данные, передаваемые обработчику.
  // Поддерживаемые значения type: 'subscription' / 'sub' / 'collection' / 'col'.
  // Если includeRaw не указан, возвращается только результат обработки.
  // const { result, raw } = await produceArtifact({
  //   type: 'subscription', // При использовании collection raw будет объектом с данными, сгруппированными по name отдельных подписок.
  //   name: 'sub',
  //   platform: 'ClashMeta',
  //   produceType: 'internal', // result будет массивом узлов; если produceType не указан, результатом будет строка вывода.
  //   includeRaw: true,
  // })

  // source - данные подписки или комбинированной подписки. Возможны три ситуации, которые следует различать по необходимости.
  // Если нужно только получить название подписки или комбинированной подписки,
  // достаточно использовать `_subName`, `_subDisplayName`, `_collectionName`, `_collectionDisplayName`.

  // Если существует source._collection и ключ из source._collection.subscriptions также присутствует в source,
  // значит, результатом является комбинированная подписка, но скрипт настроен на отдельную подписку.

  // Если существует source._collection, но ключи из source._collection.subscriptions отсутствуют в source,
  // значит, результатом является комбинированная подписка, а скрипт настроен непосредственно на неё.

  // Если source._collection отсутствует,
  // значит, результатом является отдельная подписка, на которой и настроен скрипт.

  // Такая сложность обусловлена особенностями, оставшимися от предыдущих версий.
  // Ниже приведён пример получения названия комбинированной или отдельной подписки,
  // в которой находится текущий скрипт.

  // let name = ''
  // for (const [key, value] of Object.entries(context.source)) {
  //   if (!key.startsWith('_')) {
  //     name = value.displayName || value.name
  //     break
  //   }
  // }
  // if (!name) {
  //   const collection = context.source._collection
  //   name = collection.displayName || collection.name
  // }

  // 1. При выводе отдельной подписки sub-1 контекст скрипта этой подписки выглядит так:
  // {
  //   "source": {
  //     "sub-1": {
  //       "name": "sub-1",
  //       "displayName": "",
  //       "mergeSources": "",
  //       "ignoreFailedRemoteSub": true,
  //       "process": [],
  //       "icon": "",
  //       "source": "local",
  //       "url": "",
  //       "content": "",
  //       "ua": "",
  //       "display-name": "",
  //       "useCacheForFailedRemoteSub": false
  //     }
  //   },
  //   "backend": "Node",
  //   "version": "2.14.198"
  // }

  // 2. При выводе комбинированной подписки collection-1 контекст скрипта этой комбинированной подписки выглядит так:
  // {
  //   "source": {
  //     "_collection": {
  //       "name": "collection-1",
  //       "displayName": "",
  //       "mergeSources": "",
  //       "ignoreFailedRemoteSub": false,
  //       "icon": "",
  //       "process": [],
  //       "subscriptions": [
  //         "sub-1"
  //       ],
  //       "display-name": ""
  //     }
  //   },
  //   "backend": "Node",
  //   "version": "2.14.198"
  // }

  // 3. При выводе комбинированной подписки collection-1 контекст отдельного скрипта,
  // настроенного на вложенную подписку sub-1, выглядит так:
  // {
  //   "source": {
  //     "sub-1": {
  //       "name": "sub-1",
  //       "displayName": "",
  //       "mergeSources": "",
  //       "ignoreFailedRemoteSub": true,
  //       "icon": "",
  //       "process": [],
  //       "source": "local",
  //       "url": "",
  //       "content": "",
  //       "ua": "",
  //       "display-name": "",
  //       "useCacheForFailedRemoteSub": false
  //     },
  //     "_collection": {
  //       "name": "collection-1",
  //       "displayName": "",
  //       "mergeSources": "",
  //       "ignoreFailedRemoteSub": false,
  //       "icon": "",
  //       "process": [],
  //       "subscriptions": [
  //         "sub-1"
  //       ],
  //       "display-name": ""
  //     }
  //   },
  //   "backend": "Node",
  //   "version": "2.14.198"
  // }

  // Для логирования в скриптах можно использовать следующий формат.
  // Такие сообщения будут распознаваться и различаться в журнале на фронтенде.
  // console.log(`[SCOPE] LOG: информация`)
  // console.log(`[SCOPE] INFO: информация`)
  // console.log(`[SCOPE] WARN: предупреждение`)
  // console.log(`[SCOPE] ERROR: ошибка`)

  // Описание параметров:
  // См. https://github.com/sub-store-org/Sub-Store/wiki/%E9%93%BE%E6%8E%A5%E5%8F%82%E6%95%B0%E8%AF%B4%E6%98%8E

  console.log(JSON.stringify(context, null, 2))

  return proxies
}
```

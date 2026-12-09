let language = 'ru';

export function setLanguage(value) {
  language = value === 'en' ? 'en' : 'ru';
}

export const t = (ru, en) => language === 'en' ? en : ru;

// Translate the static HTML without replacing controls or their values.
const english = {
  'Sub-Lite | Генератор Sing-box': 'Sub-Lite | Sing-box Config Generator',
  'SKeen / инструменты': 'SKeen / tools',
  'Соберите конфигурацию Sing-box из шаблона и своих узлов.': 'Build a Sing-box configuration from your nodes and an optional template.',
  'Очистить сохранённые данные': 'Clear saved data',
  'Что это?': 'What is this?',
  'Что такое Sub-Lite?': 'What is Sub-Lite?',
  'Sub-Lite — инструмент проекта SKeen для сборки конфигураций Sing-box из подписок и узлов, добавленных вручную. По сравнению с Sub-Store у него гораздо меньше возможностей, но он подойдёт тем, кому сложно разобраться в настройках Sub-Store или кто хочет собрать конфигурацию без его установки.': 'Sub-Lite is a SKeen tool that builds Sing-box configurations from subscriptions and manually added nodes. It has far fewer features compared to Sub-Store, but it is for anyone who finds Sub-Store difficult to set up or wants to build a configuration without installing it.',
  'Для разбора и преобразования узлов используется модуль': 'Nodes are parsed and converted using the',
  'проекта': 'module from',
  '. Распознавание стран основано на правилах шаблонизатора SKeen.': '. Country detection is based on the SKeen template engine’s rules.',
  'Без шаблона результат содержит только узлы. Если включить шаблон, можно настроить отбор узлов и страновые автогруппы для найденных селекторов. Результат можно просмотреть и скопировать как JSON.': 'Without a template, the result contains only nodes. With a template, you can configure node filters and automatic country groups for the detected selectors. Preview the result and copy it as JSON.',
  'Sub-Lite не выдаёт ссылку для автоматической синхронизации через': 'Sub-Lite does not provide a URL for automatic sync with',
  '. Готовый JSON нужно скопировать и вручную заменить конфигурацию Sing-box.': '. Copy the generated JSON and replace your Sing-box configuration manually.',
  'Обработка идёт в браузере. Ссылки на подписки запрашиваются напрямую у провайдеров. Браузер не позволяет задать произвольный': 'Processing happens in your browser. Subscription links are fetched directly from providers. Browsers do not allow setting a custom',
  '; если провайдер требует его или блокирует запрос через CORS, можно вставить содержимое вручную.': '; if a provider requires it or blocks the request via CORS, paste the content manually.',
  'Кнопка «Очистить сохранённые данные» удаляет из этого браузера сохранённые шаблон, правила, ссылки на подписки и вручную добавленные узлы. Используйте её, например, перед уходом с общедоступного компьютера. Язык интерфейса сохраняется.': '“Clear saved data” removes the saved template, rules, subscription links and manually added nodes from this browser. Use it before leaving a public computer. Your language preference is kept.',
  'Закрыть': 'Close',
  'Справка по шаблону': 'Template help',
  'Шаблон Sing-box': 'Sing-box template',
  'Если включить шаблон, можно выбрать готовую основу конфигурации (SKeen, SKeen Lite, Android, Linux, Windows) или вставить свой JSON-шаблон. Шаблонизатор автоматически распределит найденные узлы и страновые автогруппы по группам селекторов.': 'With a template enabled, you can choose a ready-made configuration base (SKeen, SKeen Lite, Android, Linux, Windows) or paste your own JSON template. The template engine will automatically distribute found nodes and country auto-groups into selector groups.',
  'Шаблон': 'Template',
  'Использовать шаблон': 'Use a template',
  'Без шаблона результат содержит только узлы, без групп, DNS и маршрутизации.': 'Without a template, the result contains only nodes, without groups, DNS or routing.',
  'Основа конфигурации': 'Configuration template',
  'Свой шаблон': 'Custom template',
  'Шаблон Sing-box (JSON)': 'Sing-box template (JSON)',
  'Прочитать группы': 'Read groups',
  'Правила групп': 'Group rules',
  'Справка по правилам групп': 'Group rules help',
  'Исходные элементы групп сохраняются. Фильтры применяются к именам узлов без учёта регистра. Для пустых групп используется прямое подключение; они будут перечислены в результате.': 'Existing group members are kept. Node name filters are case-insensitive. Empty groups use a direct connection and are listed in the result.',
  'Источники': 'Sources',
  'Источники и безопасность': 'Sources and security',
  'Справка по источникам': 'Sources help',
  'Ссылки на подписки, по одной на строку': 'Subscription links, one per line',
  'Заголовки для подписки можно получить в SKeen командой': 'To get subscription headers, run',
  'Ввод узлов или содержимого подписки': 'Entering nodes or subscription content',
  'В поле «Узлы или содержимое подписки» поддерживаются два способа ввода (на основе синтаксиса': 'In the “Nodes or subscription content” field, two input methods are supported (based on the syntax of',
  '):': '):',
  'Построчный ввод узлов': 'Line-by-line nodes',
  '— можно комбинировать разные форматы построчно:': '— you can combine different formats line-by-line:',
  'URI ссылки:': 'URI links:',
  'WireGuard (': 'WireGuard (',
  'примеры и синтаксис': 'examples and syntax',
  '):': '):',
  'NaiveProxy (': 'NaiveProxy (',
  'пример': 'example',
  'Tailscale (': 'Tailscale (',
  'Clash / mihomo YAML & JSON (': 'Clash / mihomo YAML & JSON (',
  'описание полей JSON': 'JSON fields documentation',
  'поддерживается стандартный URI': 'supported via standard URI',
  'или': 'or',
  ', однострочный формат Loon (': ', single-line Loon format (',
  ') или однострочный Clash/mihomo JSON/YAML. (Обратите внимание: Shadowrocket экспортирует нестандартный URI, его использовать не рекомендуется).': ') or single-line Clash/mihomo JSON/YAML. (Note: Shadowrocket exports non-standard URIs, which are not recommended).',
  'NaiveProxy:': 'NaiveProxy:',
  'не имеет стандартного URI; задаётся однострочным JSON вида': 'has no standard URI; specified via single-line JSON like',
  '.': '.',
  'Tailscale:': 'Tailscale:',
  'задаётся однострочным JSON вида': 'specified via single-line JSON like',
  '(экспортируется в sing-box как endpoint).': '(exported to sing-box as an endpoint).',
  '(включая WireGuard, NaiveProxy, Tailscale и др.).': '(including WireGuard, NaiveProxy, Tailscale, etc.).',
  'Конфигурации Surge / Loon / QX:': 'Surge / Loon / QX configs:',
  'однострочные описания узлов в их родном синтаксисе.': 'single-line node definitions in their native syntax.',
  'Clash / mihomo YAML & JSON:': 'Clash / mihomo YAML & JSON:',
  'одиночные строки вида': 'single lines like',
  'или компактный JSON/JSON5.': 'or compact JSON/JSON5.',
  'Полная подписка': 'Full subscription',
  '— вставка всего текста подписки целиком:': '— paste the entire subscription text:',
  'Base64 подписка:': 'Base64 subscription:',
  'закодированный блок ссылок (стандартный формат большинства провайдеров).': 'encoded block of links (standard format of most providers).',
  'Clash / mihomo YAML:': 'Clash / mihomo YAML:',
  'полный многострочный блок': 'full multiline block',
  'Аналог параметра': 'Similar to the',
  'parameter in': 'parameter in the',
  'Sub-Store шаблонизаторе SKeen': 'SKeen Sub-Store template engine',
  '. Позволяет вставить готовые объекты узлов Sing-box напрямую в формате JSON без конвертации сторонними парсерами:': '. Allows pasting ready-made Sing-box node objects directly in JSON format without third-party parser conversions:',
  'Узлы из этого поля попадают в соответствующие секции конфигурации, получают защиту от коллизий тегов и первыми (после страновых автогрупп) добавляются в группы селекторов.': 'Nodes from this field are placed into their respective configuration sections, protected against tag collisions, and added first (after country auto-groups) to selector groups.',
  'Укажите ссылки на подписки провайдеров (по одной на строку). Запросы идут напрямую из браузера: провайдер должен разрешить CORS и указанные заголовки.': 'Provide provider subscription links (one per line). Requests are sent directly from the browser: the provider must allow CORS and the specified headers.',
  'Браузер не позволяет задать произвольный': 'Browsers do not allow setting a custom',
  '; если провайдер требует его или блокирует запрос, вставьте содержимое подписки вручную во второе поле.': '; if the provider requires it or blocks the request, paste the subscription content manually into the second field.',
  'Заголовки для подписки можно передать в URL через хеш (например,': 'Subscription headers can be passed in the URL via hash (for example,',
  '). В SKeen их можно получить командой': '). In SKeen they can be obtained using the command',
  'Показать содержимое': 'Show content',
  'Скрыть содержимое': 'Hide content',
  'таймаут 5 с': 'timeout 5s',
  'недоступна': 'unavailable',
  'ошибка парсинга': 'parse error',
  'Загрузка': 'Network',
  'Обработка': 'Processing',
  'Ссылки на подписки': 'Subscription links',
  'Узлы или содержимое подписки': 'Nodes or subscription content',
  'Свои узлы Sing-box (JSON)': 'Sing-box custom nodes (JSON)',
  'Не добавлен ни один источник (включите хотя бы один переключатель).': 'No source added (enable at least one toggle).',
  'Укажите ссылку или вставьте узлы во включённых источниках.': 'Enter a subscription link or paste nodes in enabled sources.',
  'Свои узлы Sing-box (JSON, необязательно)': 'Sing-box custom nodes (JSON, optional)',
  'В объекте Sing-box отсутствуют узлы в outbounds или endpoints.': 'The Sing-box object has no nodes in outbounds or endpoints.',
  'Некорректный JSON в поле узлов Sing-box.': 'Invalid JSON in the Sing-box nodes field.',
  'Узлы или содержимое подписки (необязательно)': 'Nodes or subscription content (optional)',
  '1. Несколько однострочных записей: прокси-протоколы, JSON, JSON5, YAML или URI\n2. Полная подписка в формате Base64 или YAML': '1. Multiple single-line entries: proxy protocols, JSON, JSON5, YAML or URI\n2. Complete Base64 or YAML subscription',
  'Источники можно сочетать. Запросы идут напрямую из браузера: провайдер должен разрешить CORS и указанные заголовки. Браузер не позволяет задать User-Agent; если провайдер требует его или блокирует запрос, вставьте содержимое вручную.': 'You can combine sources. Requests go directly from your browser: the provider must allow CORS and the requested headers. Browsers cannot set a custom User-Agent; if the provider requires one or blocks the request, paste the content manually.',
  'Шаблон, правила и источники, включая секреты в ссылках, сохраняются в этом браузере. Не используйте общедоступный компьютер. Если всё же используете его, перед уходом нажмите «Очистить сохранённые данные» вверху страницы.': 'Templates, rules and sources, including secrets in links, are saved in this browser. Avoid using a public computer. If you do use one, click “Clear saved data” at the top of the page before leaving.',
  'Экспорт': 'Export',
  'Импорт': 'Import',
  'Экспорт настроек в файл': 'Export settings to file',
  'Импорт настроек из файла': 'Import settings from file',
  'Экспорт настроек в JSON-файл': 'Export settings to JSON file',
  'Импорт настроек из JSON-файла': 'Import settings from JSON file',
  'Настройки успешно экспортированы.': 'Settings exported successfully.',
  'Ошибка экспорта настроек.': 'Export failed.',
  'Некорректный JSON в файле.': 'Invalid JSON in file.',
  'В файле не найдены настройки Sub-Lite.': 'Sub-Lite settings not found in file.',
  'Файл не является резервной копией Sub-Lite.': 'File is not a Sub-Lite backup.',
  'Настройки успешно импортированы.': 'Settings imported successfully.',
  'Ошибка импорта: ': 'Import error: ',
  'Результат': 'Result',
  'Сформировать': 'Generate',
  'Скопировать': 'Copy',
  'Скопировано! ✓': 'Copied! ✓',
  'Конфигурация скопирована в буфер обмена.': 'Configuration copied to clipboard.',
  'Скопировать JSON': 'Copy JSON',
  'Готовая конфигурация Sing-box': 'Generated Sing-box configuration',
  'Сбросить настройки группы?': 'Reset this group’s settings?',
  'Отмена': 'Cancel', 'Сбросить': 'Reset', 'Сохранить': 'Save',
  '🔖 Узлы': '🔖 Nodes',
  '🌐 Автогруппы': '🌐 Auto-groups',
  'Узлы': 'Nodes',
  'Автогруппы': 'Auto-groups',
  'Отдельные узлы': 'Individual nodes',
  'Как добавлять': 'Which nodes to add',
  'Не добавлять': 'Do not add', 'Все узлы': 'All nodes', 'Только по фильтрам': 'Matching filters only',
  'Дополнительно: фильтры по имени': 'Advanced: name filters',
  'Включить (regex)': 'Include (regex)', 'Исключить (regex)': 'Exclude (regex)',
  'Без условий включения подходят все узлы. Исключения имеют приоритет.': 'Without inclusion filters, all nodes match. Exclusions take priority.',
  'Страновые автогруппы': 'Country auto-groups',
  'Два и более узла одной страны образуют urltest. Один однозначно распознанный узел добавляется напрямую. Этот отбор работает независимо от фильтров отдельных узлов.': 'Two or more nodes from one country form a urltest group. A single node with a clear country match is added directly. This selection is independent of the individual node filters.',
  'Какие страны добавлять': 'Which countries to add', 'Все страны': 'All countries',
  'Только выбранные': 'Selected only', 'Все, кроме выбранных': 'All except selected',
  'Дополнительно: типы узлов и задержка': 'Advanced: node types and latency',
  'Исключить типы из автогрупп (regex)': 'Exclude node types from auto-groups (regex)',
  'Допуск задержки (мс)': 'Latency tolerance (ms)',
};

export function bindStaticTranslations(root) {
  const translations = [];
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  while (walker.nextNode()) {
    const node = walker.currentNode;
    const original = node.data;
    const ru = original.trim();
    if (Object.hasOwn(english, ru)) translations.push(() => {
      node.data = t(original, original.replace(ru, english[ru]));
    });
  }
  const manual = document.getElementById('manual');
  const placeholder = manual.placeholder;
  const helpButtons = ['source-help', 'group-help']
    .map(id => document.getElementById(id))
    .filter(Boolean)
    .map(btn => ({ btn, title: btn.title }));
  // The inline boot script may have swapped the title to English already.
  const title = document.documentElement.dataset.titleRu || document.title;
  return () => {
    for (const translate of translations) translate();
    manual.placeholder = t(placeholder, english[placeholder]);
    for (const { btn, title } of helpButtons) {
      const translated = t(title, english[title]);
      btn.title = translated;
      btn.setAttribute('aria-label', translated);
    }
    document.title = t(title, english[title]);
  };
}

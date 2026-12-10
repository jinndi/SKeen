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
  'поддерживаются форматы:': 'supported formats:',
  'Стандартный URI': 'Standard URI',
  'или': 'or',
  '(все параметры должны быть URL-экранированы; экспортированные из Shadowrocket URI не являются стандартными и не рекомендуются):': '(all parameter values must be URL-encoded; URIs exported by Shadowrocket are non-standard and not recommended):',
  'Однострочный формат Loon (для IPv6 предпочтения используйте': 'Single-line Loon format (for IPv6 preference use',
  'Однострочный JSON/JSON5 Clash.Meta (mihomo):': 'Single-line JSON/JSON5 Clash.Meta (mihomo):',
  'Однострочный YAML Clash.Meta (mihomo):': 'Single-line YAML Clash.Meta (mihomo):',
  'не имеет стандартного URI; задаётся однострочным JSON вида:': 'has no standard URI; specified via single-line JSON:',
  'не поддерживает ввод через URI; задаётся однострочным JSON со всеми параметрами (экспортируется в sing-box как endpoint):': 'does not support URI input; specified via single-line JSON with all parameters (exported to sing-box as an endpoint):',
  'Скопировать пример': 'Copy example',
  'Пример скопирован в буфер обмена.': 'Example copied to clipboard.',
  'Не удалось скопировать пример.': 'Failed to copy example.',
  '.': '.',
  '(включая WireGuard, NaiveProxy, Tailscale и др.).': '(including WireGuard, NaiveProxy, Tailscale, etc.).',
  'Конфигурации Surge / Loon / QX:': 'Surge / Loon / QX configs:',
  'однострочные описания узлов в их родном синтаксисе.': 'single-line node definitions in their native syntax.',
  'Полная подписка': 'Full subscription',
  '— вставка всего текста подписки целиком:': '— paste the entire subscription text:',
  'Base64 подписка:': 'Base64 subscription:',
  'закодированный блок ссылок (стандартный формат большинства провайдеров).': 'encoded block of links (standard format of most providers).',
  'Clash / mihomo YAML:': 'Clash / mihomo YAML:',
  'полный многострочный блок': 'full multiline block',
  'Аналог параметра': 'Similar to the',
  'Sub-Store шаблонизаторе SKeen': 'SKeen Sub-Store template engine',
  '. Позволяет вставить готовые объекты узлов Sing-box напрямую в формате JSON без конвертации сторонними парсерами (типы': '. Allows pasting ready-made Sing-box node objects directly in JSON format without third-party parser conversions (types',
  'игнорируются):': 'are ignored):',
  'Ссылки на удалённые конфигурации Sing-box в формате JSON (по одной на строку). Из них загружаются и извлекаются узлы из массивов': 'URLs to remote Sing-box configurations in JSON format (one per line). Nodes are loaded and extracted from arrays',
  ', исключая служебные типы (': ', excluding service types (',
  ').': ').',
  'Узлы из этого поля попадают в соответствующие секции конфигурации, получают защиту от коллизий тегов и первыми (после страновых автогрупп) добавляются в группы селекторов.': 'Nodes from this field are placed into their respective configuration sections, protected against tag collisions, and added first (after country auto-groups) to selector groups.',
  'Укажите ссылки на подписки провайдеров (по одной на строку). Запросы идут напрямую из браузера: провайдер должен разрешить CORS и указанные заголовки.': 'Provide provider subscription links (one per line). Requests are sent directly from the browser: the provider must allow CORS and the specified headers.',
  'Браузер не позволяет задать произвольный': 'Browsers do not allow setting a custom',
  '; если провайдер требует его или блокирует запрос, вставьте содержимое подписки вручную во второе поле.': '; if the provider requires it or blocks the request, paste the subscription content manually into the second field.',
  'Заголовки для подписки можно передать в URL через хеш (например,': 'Subscription headers can be passed in the URL via hash (for example,',
  '). В SKeen их можно получить командой': '). In SKeen they can be obtained using the command',
  'Показать содержимое': 'Show content',
  'Скрыть содержимое': 'Hide content',
  'таймаут 5 с': 'timeout 5s',
  'ошибка CORS / сети': 'CORS / network error',
  'недоступна': 'unavailable',
  'ошибка парсинга': 'parse error',
  'Загрузка': 'Network',
  'Обработка': 'Processing',
  'Ссылки на подписки': 'Subscription links',
  'Узлы или содержимое подписки': 'Nodes or subscription content',
  'Подписки Sing-box (JSON)': 'Sing-box subscriptions (JSON)',
  'Локальные узлы Sing-box (JSON)': 'Sing-box local nodes (JSON)',
  'Не добавлен ни один источник (включите хотя бы один переключатель).': 'No source added (enable at least one toggle).',
  'Укажите ссылку или вставьте узлы во включённых источниках.': 'Enter a subscription link or paste nodes in enabled sources.',
  'В объекте Sing-box отсутствуют подходящие узлы в outbounds или endpoints.': 'The Sing-box object has no matching nodes in outbounds or endpoints.',
  'Некорректный JSON в поле узлов Sing-box.': 'Invalid JSON in the Sing-box nodes field.',
  'нет подходящих узлов': 'no matching nodes',
  'Шаблон, правила и источники, включая секреты в ссылках, сохраняются в этом браузере. Не используйте общедоступный компьютер. Если всё же используете его, перед уходом нажмите «Очистить сохранённые данные» вверху страницы.': 'Templates, rules and sources, including secrets in links, are saved in this browser. Avoid using a public computer. If you do use one, click “Clear saved data” at the top of the page before leaving.',
  'Экспорт': 'Export',
  'Импорт': 'Import',
  'Экспорт настроек в файл': 'Export settings to file',
  'Импорт настроек из файла': 'Import settings from file',
  'Настройки успешно экспортированы.': 'Settings exported successfully.',
  'Ошибка экспорта настроек.': 'Export failed.',
  'Некорректный JSON в файле.': 'Invalid JSON in file.',
  'Файл не является резервной копией Sub-Lite.': 'File is not a Sub-Lite backup.',
  'Настройки успешно импортированы.': 'Settings imported successfully.',
  'Ошибка импорта: ': 'Import error: ',
  'Результат': 'Result',
  'Сформировать': 'Generate',
  'Скопировать': 'Copy',
  'Скопировано! ✓': 'Copied! ✓',
  'Конфигурация скопирована в буфер обмена.': 'Configuration copied to clipboard.',
  'Готовая конфигурация Sing-box': 'Generated Sing-box configuration',
  'Сбросить настройки группы?': 'Reset this group’s settings?',
  'Отмена': 'Cancel', 'Сбросить': 'Reset', 'Сохранить': 'Save',
  '🔖 Узлы': '🔖 Nodes',
  '🌐 Автогруппы': '🌐 Auto-groups',
  'Узлы': 'Nodes',
  'Автогруппы': 'Auto-groups',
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

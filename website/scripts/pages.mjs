export const base = '/SKeen';
export const repository = 'https://github.com/jinndi/SKeen';

export const pages = [
  ['installation', 'README-EN.md', 'README.md', 'Installation', 'Установка'],
  ['configuration', 'docs/CONFIGURATION.md', 'docs/CONFIGURATION-RU.md', 'Configuration', 'Конфигурация'],
  ['commands', 'docs/COMMANDS.md', 'docs/COMMANDS-RU.md', 'Commands', 'Команды'],
  ['killswitch', 'docs/KILLSWITCH.md', 'docs/KILLSWITCH-RU.md', 'Kill Switch', 'Kill Switch'],
  ['architecture', 'docs/ARCHITECTURE.md', 'docs/ARCHITECTURE-RU.md', 'Architecture', 'Архитектура'],
  ['performance', 'docs/PERFOMANCE.md', 'docs/PERFORMANCE-RU.md', 'Performance', 'Производительность'],
  ['api', 'docs/SKEEN-API.md', 'docs/SKEEN-API-RU.md', 'SKeen API', 'SKeen API'],
  ['panels', 'docs/PANELS-ACCESS.md', 'docs/PANELS-ACCESS-RU.md', 'Panel access', 'Доступ к панелям'],
  ['sing-box-channels', 'docs/SING-BOX-CHANNELS.md', 'docs/SING-BOX-CHANNELS-RU.md', 'Sing-box channels', 'Каналы sing-box'],
  ['faq', 'docs/FAQ.md', 'docs/FAQ-RU.md', 'FAQ', 'FAQ'],
].flatMap(([slug, en, ru, english, russian]) => [
  { route: slug, source: en, title: english, lang: 'en' },
  { route: `ru/${slug}`, source: ru, title: russian, lang: 'ru' },
]);

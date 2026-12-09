import { countryCodeFromFlag, createCountryGroup, createNodeMatcher, detectCountries } from './countries.mjs';
import { t } from './i18n.mjs';

const nodeOrder = new Intl.Collator('en', { numeric: true, sensitivity: 'base' });
const sortName = tag => tag.replace(/^(?:\p{Regional_Indicator}{2}\s*)+/u, '');
const compareNodeTags = (a, b) => nodeOrder.compare(sortName(a), sortName(b)) || nodeOrder.compare(a, b);

export function readTemplate(text) {
  let config;
  try { config = JSON.parse(text); }
  catch { throw new Error(t('Некорректный JSON.', 'Invalid JSON.')); }
  if (!config || typeof config !== 'object' || Array.isArray(config)) {
    throw new Error(t('Шаблон должен быть JSON-объектом.', 'The template must be a JSON object.'));
  }
  const tags = new Set();
  for (const key of ['outbounds', 'endpoints']) {
    if (!(key in config)) continue;
    if (!Array.isArray(config[key])) throw new Error(t(`${key}: ожидается массив.`, `${key}: expected an array.`));
    for (const node of config[key]) {
      if (!node || typeof node.type !== 'string') throw new Error(t(`${key}: у каждого элемента должен быть тип.`, `${key}: each entry must have a type.`));
      if (node.tag != null) {
        if (typeof node.tag !== 'string' || !node.tag.trim()) throw new Error(t(`${key}: неверный тег.`, `${key}: invalid tag.`));
        if (tags.has(node.tag)) throw new Error(t(`Повторяющийся тег: ${node.tag}`, `Duplicate tag: ${node.tag}`));
        tags.add(node.tag);
      }
    }
  }
  for (const group of listGroups(config)) {
    if (!group.tag) throw new Error(t('Каждой группе нужен тег.', 'Each group needs a tag.'));
    if ('outbounds' in group && (!Array.isArray(group.outbounds) || group.outbounds.some(tag => typeof tag !== 'string'))) {
      throw new Error(t(`Группа «${group.tag}»: outbounds должен быть массивом строк.`, `Group “${group.tag}”: outbounds must be an array of strings.`));
    }
  }
  return config;
}

export function listGroups(config) {
  return (config.outbounds ?? []).filter(node => node.type === 'selector' || node.type === 'urltest');
}

export function subscriptionRequest(input) {
  let url;
  try { url = new URL(input); } catch { throw new Error(t('Некорректная ссылка.', 'Invalid link.')); }
  if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password) {
    throw new Error(t('Нужна ссылка HTTP(S) без имени пользователя и пароля в адресе.', 'Use an HTTP(S) link without a username or password in the URL.'));
  }
  const fragment = url.hash.slice(1);
  const raw = new URLSearchParams(fragment).get('headers');
  url.hash = '';
  const headers = new Headers();
  if (raw !== null) {
    let values;
    try { values = JSON.parse(raw); } catch { throw new Error(t('Некорректный JSON в #headers.', 'Invalid JSON in #headers.')); }
    if (!values || typeof values !== 'object' || Array.isArray(values) ||
        Object.values(values).some(value => typeof value !== 'string')) {
      throw new Error(t('В #headers нужен JSON-объект со строковыми значениями.', '#headers must be a JSON object with string values.'));
    }
    try {
      for (const [name, value] of Object.entries(values)) headers.set(name, value);
    } catch { throw new Error(t('В #headers есть недопустимое имя или значение.', '#headers contains an invalid name or value.')); }
  }
  return { url, headers };
}

export function makeConfig(template, sources, rules) {
  const config = structuredClone(template ?? {});
  config.outbounds ??= [];
  config.endpoints ??= [];
  const groups = listGroups(config);
  const occupied = new Set([...config.outbounds, ...config.endpoints].map(node => node.tag));
  const originalTags = new Set(occupied);
  const firstTags = new Map();
  const nodes = [];
  const unique = base => {
    let tag = base;
    for (let i = 1; occupied.has(tag); i++) tag = `${base}-${i}`;
    occupied.add(tag);
    return tag;
  };

  // Resolve references against the source first, as in the Sub-Store template.
  const imported = sources.map(source => {
    const localTags = new Map();
    const added = [];
    const keys = source.isCustomSingbox ? ['outbounds', 'endpoints'] : ['endpoints', 'outbounds'];
    for (const key of keys) {
      for (const original of source[key] ?? []) {
        const node = structuredClone(original);
        const name = node.tag || 'proxy';
        node.tag = unique(name);
        if (!localTags.has(name)) localTags.set(name, node.tag);
        if (!firstTags.has(name)) firstTags.set(name, node.tag);
        config[key].push(node);
        added.push(node);
        nodes.push({ tag: node.tag, name, type: node.type });
      }
    }
    return { localTags, added };
  });
  for (const { localTags, added } of imported) {
    const resolve = tag => localTags.get(tag) ?? (originalTags.has(tag) ? tag : firstTags.get(tag) ?? tag);
    for (const node of added) {
      if (typeof node.detour === 'string') node.detour = resolve(node.detour);
      if (Array.isArray(node.outbounds)) node.outbounds = node.outbounds.map(resolve);
      if (node.type === 'selector' && typeof node.default === 'string') node.default = resolve(node.default);
    }
  }
  if (!nodes.length) throw new Error(t('Нет узлов для добавления.', 'No nodes to add.'));

  const byName = new Map();
  for (const node of nodes) {
    if (!byName.has(node.name)) byName.set(node.name, []);
    byName.get(node.name).push(node);
  }
  let detected;
  const countries = () => detected ??= detectCountries([...byName.keys()].map(tag => ({ tag })))
    .sort((a, b) => a.name.localeCompare(b.name, 'en'));
  const generated = new Map();
  const empty = [];
  let direct;
  for (const group of groups) {
    const rule = Object.hasOwn(rules, group.tag) ? rules[group.tag] : {};
    const matcher = (value, label) => {
      try { return value ? new RegExp(value, 'i') : null; }
      catch { throw new Error(t(`Группа «${group.tag}»: неверный шаблон «${label}».`, `Group “${group.tag}”: invalid “${label}” pattern.`)); }
    };
    const namesFor = codes => new Set(countries().filter(country => codes.includes(countryCodeFromFlag(country.flag)))
      .flatMap(country => country.tags));
    const include = rule.mode === 'pattern' ? createNodeMatcher(rule.include) : null;
    const exclude = rule.mode === 'pattern' ? createNodeMatcher(rule.exclude) : null;
    const included = rule.includeCountries?.length ? namesFor(rule.includeCountries) : null;
    const excluded = rule.excludeCountries?.length ? namesFor(rule.excludeCountries) : null;
    const selected = rule.mode === 'all' ? nodes : rule.mode === 'pattern'
      ? nodes.filter(({ name }) => ((!include && !included) || include?.(name) || included?.has(name)) &&
        !exclude?.(name) && !excluded?.has(name)) : [];
    const regions = [];
    const singletons = [];
    if (group.type === 'selector' && ['all', 'only', 'except'].includes(rule.countryMode)) {
      const skipType = matcher(rule.countryExcludeType, t('Исключить типы', 'Exclude node types'));
      const candidates = countries().map(country => ({ ...country,
        tags: country.tags.flatMap(name => byName.get(name)).filter(node => !skipType?.test(node.type)).map(node => node.tag),
      }));
      const matches = new Map();
      for (const country of candidates) {
        for (const tag of country.tags) matches.set(tag, (matches.get(tag) ?? 0) + 1);
      }
      for (const country of candidates) {
        const picked = rule.countryList?.includes(countryCodeFromFlag(country.flag));
        if (rule.countryMode === 'only' && !picked || rule.countryMode === 'except' && picked) continue;
        if (country.tags.length === 1 && matches.get(country.tags[0]) === 1) singletons.push(country.tags[0]);
        if (country.tags.length < 2) continue;
        const tolerance = Number(rule.tolerance) || 75;
        country.tags.sort(compareNodeTags);
        const key = JSON.stringify([country.flag, tolerance, country.tags]);
        if (!generated.has(key)) {
          const tag = unique(country.tag);
          generated.set(key, tag);
          config.outbounds.push(createCountryGroup(tag, country.tags, tolerance));
        }
        regions.push(generated.get(key));
      }
    }
    if (selected.length || regions.length || singletons.length) {
      const selectedTags = selected.map(node => node.tag);
      const remainingSingletons = singletons.filter(tag => !selectedTags.includes(tag));
      group.outbounds = [...new Set([...(group.outbounds ?? []), ...regions, ...selectedTags, ...remainingSingletons])];
    }
    if (!group.outbounds?.length) {
      if (!direct) {
        direct = template?.outbounds?.find(node => node.type === 'direct' && node.tag)?.tag;
        if (!direct) {
          direct = unique('sub-lite-direct');
          config.outbounds.push({ type: 'direct', tag: direct });
        }
      }
      group.outbounds = [direct];
      empty.push(group.tag);
    }
  }
  return { config, count: nodes.length, empty, countryGroups: generated.size };
}

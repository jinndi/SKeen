import { listGroups, makeConfig, readTemplate, subscriptionRequest } from './config.mjs';
import { COUNTRY_CATALOG, countryCodeFromFlag, createNodeMatcher } from './countries.mjs';
import { bindStaticTranslations, setLanguage, t } from './i18n.mjs';

const $ = id => document.getElementById(id);
const storageKey = 'sub-lite:v1';
const languageKey = 'sub-lite:language';
const themeKey = 'sub-lite:theme';
const translatePage = bindStaticTranslations(document.body);
const presets = new Set(Array.from($('preset').options, option => option.value));
let state = {};
try { state = JSON.parse(localStorage.getItem(storageKey)) ?? {}; } catch { /* Use defaults. */ }
const rules = state.rules && typeof state.rules === 'object' ? state.rules : {};
let config;
let buildRunning = false;
let templateRevision = 0;

$('preset').value = presets.has(state.preset) ? state.preset : 'skeen';
$('use-template').checked = state.useTemplate ?? Boolean(state.preset);
for (const id of ['template', 'urls', 'manual']) $(id).value = state[id] ?? '';

function save() {
  try {
    localStorage.setItem(storageKey, JSON.stringify({
      preset: $('preset').value, template: $('template').value,
      urls: $('urls').value, manual: $('manual').value, rules,
      useTemplate: $('use-template').checked,
    }));
    $('storage-status').textContent = '';
  } catch {
    $('storage-status').textContent = t('Не удалось сохранить настройки в браузере.', 'Could not save settings in this browser.');
  }
}

const groupDefaults = group => ({
  mode: 'all', include: '', exclude: '',
  countryMode: group.type === 'selector' ? 'all' : 'off', countryExcludeType: '', tolerance: 75,
});
const profile = () => $('preset').value;
const groupRule = (group, key = profile()) => ({ ...groupDefaults(group), ...Object.getOwnPropertyDescriptor(rules[key] ?? {}, group.tag)?.value });

const russianNames = typeof Intl.DisplayNames === 'function' ? new Intl.DisplayNames(['ru'], { type: 'region' }) : null;
let countryOptions;
let labelsByCode;
let countryDataLang;
function ensureCountryData() {
  const lang = document.documentElement.lang === 'en' ? 'en' : 'ru';
  if (countryOptions && countryDataLang === lang) return;
  countryDataLang = lang;
  countryOptions = COUNTRY_CATALOG.map(country => {
    const code = countryCodeFromFlag(country.flag);
    return { code, name: t(russianNames?.of(code.toUpperCase()) ?? country.name, country.name), country };
  }).sort((a, b) => a.name.localeCompare(b.name, lang));
  labelsByCode = new Map(countryOptions.map(({ code, name, country }) => [code, `${country.flag} ${name}`]));
}
function applyLanguage(value) {
  const lang = value === 'en' ? 'en' : 'ru';
  document.documentElement.lang = lang;
  setLanguage(lang);
  translatePage();
  updateHeaderControls();
  // The country catalog is large; build it on first use instead of blocking startup.
  countryOptions = labelsByCode = undefined;
}

function getSystemTheme() {
  return window.matchMedia?.('(prefers-color-scheme: light)')?.matches ? 'light' : 'dark';
}

function applyTheme(value) {
  const themeSetting = ['auto', 'light', 'dark'].includes(value) ? value : 'auto';
  const isLight = themeSetting === 'light' || (themeSetting === 'auto' && getSystemTheme() === 'light');
  if (isLight) {
    document.documentElement.setAttribute('data-theme', 'light');
  } else {
    document.documentElement.removeAttribute('data-theme');
  }
  updateThemeButton(themeSetting);
}

function updateThemeButton(themeSetting) {
  const btn = $('theme-toggle');
  if (!btn) return;
  const currentSetting = themeSetting || (tryGetTheme() || 'auto');
  const iconUse = btn.querySelector('use');
  if (iconUse) {
    const iconName = currentSetting === 'auto'
      ? '#icon-theme-auto'
      : (currentSetting === 'light' ? '#icon-theme-light' : '#icon-theme-dark');
    iconUse.setAttribute('href', iconName);
  }
  const title = currentSetting === 'auto'
    ? t('Тема: Авто (как в системе)', 'Theme: Auto (system)')
    : (currentSetting === 'light'
      ? t('Тема: Светлая', 'Theme: Light')
      : t('Тема: Тёмная', 'Theme: Dark'));
  btn.title = title;
  btn.setAttribute('aria-label', title);
}

function tryGetTheme() {
  try { return localStorage.getItem(themeKey); } catch { return null; }
}

function toggleTheme() {
  const current = tryGetTheme() || 'auto';
  // Цикл переключения: auto -> light -> dark -> auto
  const nextTheme = current === 'auto' ? 'light' : (current === 'light' ? 'dark' : 'auto');
  try {
    if (nextTheme === 'auto') {
      localStorage.removeItem(themeKey);
    } else {
      localStorage.setItem(themeKey, nextTheme);
    }
  } catch {
    $('storage-status').textContent = t('Не удалось сохранить тему.', 'Could not save the theme.');
  }
  applyTheme(nextTheme);
}

function updateHeaderControls() {
  const langBtn = $('language-toggle');
  if (langBtn) {
    const isEn = document.documentElement.lang === 'en';
    const langCode = langBtn.querySelector('.lang-code');
    if (langCode) langCode.textContent = isEn ? 'EN' : 'RU';
    const title = isEn ? 'Переключить на русский' : 'Switch to English';
    langBtn.title = title;
    langBtn.setAttribute('aria-label', title);
  }
  updateThemeButton();
}

let savedLanguage;
try { savedLanguage = localStorage.getItem(languageKey); } catch { /* Use Russian by default. */ }
applyLanguage(savedLanguage);

let savedTheme = 'auto';
try { savedTheme = localStorage.getItem(themeKey) || 'auto'; } catch { /* Use auto by default. */ }
applyTheme(savedTheme);

window.matchMedia?.('(prefers-color-scheme: light)')?.addEventListener('change', () => {
  let currentTheme = 'auto';
  try { currentTheme = localStorage.getItem(themeKey) || 'auto'; } catch {}
  if (currentTheme === 'auto') applyTheme('auto');
});

const templateEdited = () => t('Шаблон изменён. Нажмите «Прочитать группы».', 'Template changed. Click “Read groups”.');
let needsRead = false;

$('theme-toggle')?.addEventListener('click', toggleTheme);

$('language-toggle')?.addEventListener('click', () => {
  const nextLang = document.documentElement.lang === 'en' ? 'ru' : 'en';
  applyLanguage(nextLang);
  $('status').textContent = '';
  if (needsRead) {
    renderGroups();
    $('template-status').textContent = templateEdited();
  } else {
    loadTemplate();
  }
  try { localStorage.setItem(languageKey, nextLang); }
  catch { $('storage-status').textContent = t('Не удалось сохранить язык.', 'Could not save the language.'); }
});
const countriesLabel = codes => {
  ensureCountryData();
  return (codes ?? []).map(code => labelsByCode.get(code) ?? code).join(', ');
};
const form = $('rule-form');
const dialog = $('rule-dialog');
const resetDialog = $('reset-rule-dialog');
const pickerFields = [...form.querySelectorAll('[data-countries]')];
let editing;
let pendingReset;

resetDialog.addEventListener('close', () => {
  if (!pendingReset) return;
  const { group, row, stored, trigger } = pendingReset;
  pendingReset = null;
  if (resetDialog.returnValue !== 'reset' || !row.isConnected) return;
  delete stored[group.tag];
  updateRuleSummary(row, group, groupDefaults(group));
  save();
  trigger.focus();
});

function renderCountryPicker(container, codes) {
  ensureCountryData();
  const details = document.createElement('details');
  details.innerHTML = '<summary></summary><label><span></span><input type="search" autocomplete="off"></label><div class="country-list"></div>';
  details.querySelector('label span').textContent = t('Поиск (необязательно)', 'Search (optional)');
  const summary = details.querySelector('summary');
  const [search] = details.querySelectorAll('input');
  const list = details.querySelector('.country-list');
  const selected = new Set(codes);
  const caption = {
    includeCountries: t('Включить страны', 'Include countries'),
    excludeCountries: t('Исключить страны', 'Exclude countries'),
    countryList: t('Выбрать страны', 'Select countries'),
  }[container.dataset.countries];
  const update = () => { summary.textContent = `${caption}: ${selected.size}`; };
  const render = () => {
    const query = search.value.trim().toLowerCase();
    list.replaceChildren();
    for (const { code, name, country } of countryOptions) {
      if (![code, name, country.name, country.flag, ...country.codes].some(value => value.toLowerCase().includes(query))) continue;
      const label = document.createElement('label');
      label.className = 'check';
      const box = document.createElement('input');
      box.type = 'checkbox';
      box.checked = selected.has(code);
      box.addEventListener('change', () => {
        if (box.checked) selected.add(code); else selected.delete(code);
        update();
      });
      label.append(box, labelsByCode.get(code));
      list.append(label);
    }
    if (!list.children.length) list.textContent = t('Страны не найдены.', 'No countries found.');
  };
  details.addEventListener('toggle', () => { if (details.open) render(); });
  search.addEventListener('input', render);
  update();
  container.replaceChildren(details);
  return selected;
}

function setRuleTab(tabName) {
  const isNodes = tabName === 'nodes';
  $('tab-nodes').classList.toggle('is-active', isNodes);
  $('tab-nodes').setAttribute('aria-selected', String(isNodes));
  $('node-settings').hidden = !isNodes;

  $('tab-countries').classList.toggle('is-active', !isNodes);
  $('tab-countries').setAttribute('aria-selected', String(!isNodes));
  $('country-settings').hidden = isNodes;
}

$('tab-nodes').addEventListener('click', () => setRuleTab('nodes'));
$('tab-countries').addEventListener('click', () => setRuleTab('countries'));

function updateRuleFields() {
  $('node-filters').hidden = form.elements.mode.value !== 'pattern';
  const mode = form.elements.countryMode.value;
  pickerFields[2].hidden = mode !== 'only' && mode !== 'except';
  $('country-advanced').hidden = mode === 'off';
  form.elements.tolerance.disabled = mode === 'off';
}

function editRule(group, trigger) {
  const key = profile();
  const rule = groupRule(group, key);
  for (const name of ['mode', 'include', 'exclude', 'countryMode', 'countryExcludeType', 'tolerance']) {
    form.elements[name].value = rule[name];
  }
  $('rule-title').textContent = t(`Правила группы «${group.tag}»`, `Rules for “${group.tag}”`);
  $('rule-error').textContent = '';
  const isSelector = group.type === 'selector';
  $('tab-countries').hidden = !isSelector;
  setRuleTab('nodes');
  editing = { group, key, trigger, selections: pickerFields.map(field => renderCountryPicker(field, rule[field.dataset.countries])) };
  updateRuleFields();
  dialog.showModal();
}

form.addEventListener('change', updateRuleFields);
$('cancel-rule').addEventListener('click', () => dialog.close());
dialog.addEventListener('close', () => {
  const trigger = editing?.trigger;
  editing = null;
  if (trigger?.isConnected) trigger.focus();
});
form.addEventListener('submit', event => {
  event.preventDefault();
  if (!editing) return;
  const { group, key, selections, trigger } = editing;
  const mode = form.elements.mode.value;
  const countryMode = group.type === 'selector' ? form.elements.countryMode.value : 'off';
  const rule = { mode, countryMode };
  for (const name of ['include', 'exclude', 'countryExcludeType']) {
    if (name === 'countryExcludeType' ? countryMode === 'off' : mode !== 'pattern') continue;
    const value = form.elements[name].value.trim();
    try { if (name === 'countryExcludeType') new RegExp(value, 'i'); else createNodeMatcher(value); }
    catch {
      $('rule-error').textContent = t(`Неверное регулярное выражение: ${value}`, `Invalid regular expression: ${value}`);
      if (name === 'countryExcludeType') {
        setRuleTab('countries');
      } else {
        setRuleTab('nodes');
      }
      form.elements[name].closest('details').open = true;
      form.elements[name].focus();
      return;
    }
    rule[name] = value;
  }
  if (countryMode === 'only' && !selections[2].size) {
    setRuleTab('countries');
    $('rule-error').textContent = t('Выберите хотя бы одну страну или измените режим.', 'Select at least one country or change the mode.');
    return;
  }
  const tolerance = Number(form.elements.tolerance.value || 75);
  if (countryMode !== 'off' && (!Number.isInteger(tolerance) || tolerance < 10 || tolerance > 500)) {
    setRuleTab('countries');
    $('rule-error').textContent = t('Допуск задержки должен быть целым числом от 10 до 500 мс.', 'Latency tolerance must be a whole number from 10 to 500 ms.');
    $('country-advanced').open = true;
    form.elements.tolerance.focus();
    return;
  }
  pickerFields.forEach((field, index) => { rule[field.dataset.countries] = [...selections[index]]; });
  rule.tolerance = countryMode === 'off' ? 75 : tolerance;
  rules[key] ??= Object.create(null);
  Object.defineProperty(rules[key], group.tag, { value: rule, enumerable: true, configurable: true, writable: true });
  const row = trigger.closest('.group');
  updateRuleSummary(row, group, rule);
  const details = row?.querySelector('details.selection-summary');
  if (details) details.open = true;
  save();
  dialog.close();
});

function updateRuleSummary(row, group, rule) {
  const summary = row.querySelector('.selection-summary');
  const isSelector = group.type === 'selector';
  const countryActive = isSelector && rule.countryMode !== 'off';
  const all = t('все', 'all');
  const none = t('нет', 'none');
  const or = t(' или ', ' or ');
  const doNotAdd = t('не добавлять', 'do not add');

  const nodeFields = rule.mode === 'pattern' ? [
    [t('🔖 Отбор узлов', '🔖 Include nodes'), [countriesLabel(rule.includeCountries), rule.include].filter(Boolean).join(or) || all, false],
    [t('🚫 Исключения', '🚫 Exclusions'), [countriesLabel(rule.excludeCountries), rule.exclude].filter(Boolean).join(or) || none, false],
  ] : [[t('🔖 Узлы', '🔖 Nodes'), rule.mode === 'all' ? all : doNotAdd, rule.mode === 'keep']];

  const groupSections = [{
    title: t('Узлы', 'Nodes'),
    fields: nodeFields,
  }];

  if (isSelector) {
    if (countryActive) {
      const picked = countriesLabel(rule.countryList);
      const mode = rule.countryMode === 'only' ? picked : rule.countryMode === 'except' && picked
        ? t(`все, кроме: ${picked}`, `all except: ${picked}`) : t('все страны', 'all countries');
      const countryFields = [
        [t('🌐 Автогруппы', '🌐 Auto-groups'), mode, false],
        [t('⏱️ Допуск', '⏱️ Tolerance'), `${rule.tolerance} ${t('мс', 'ms')}`, false],
      ];
      if (rule.countryExcludeType) {
        countryFields.push([t('🚫 Исключение типов', '🚫 Type exclusions'), rule.countryExcludeType, false]);
      }
      groupSections.push({ title: t('Страновые автогруппы', 'Country auto-groups'), fields: countryFields });
    } else {
      groupSections.push({
        title: t('Страновые автогруппы', 'Country auto-groups'),
        fields: [[t('🌐 Автогруппы', '🌐 Auto-groups'), doNotAdd, true]],
      });
    }
  }

  summary.classList.toggle('is-active', rule.mode !== 'keep' || countryActive);
  row.querySelector('[data-reset-rule]').disabled = !Object.hasOwn(rules[profile()] ?? {}, group.tag);

  const totalRules = groupSections.reduce((acc, s) => acc + s.fields.length, 0);
  const summaryToggle = summary.querySelector('summary');
  if (summaryToggle) {
    summaryToggle.textContent = `${t('Правила', 'Rules')}: ${totalRules}`;
  }

  const content = summary.querySelector('.summary-content') ?? summary;
  content.replaceChildren(...groupSections.map(({ title, fields }) => {
    const groupEl = document.createElement('div');
    groupEl.className = 'summary-group';
    const titleEl = document.createElement('span');
    titleEl.className = 'summary-group-title';
    titleEl.textContent = title;
    const rowEl = document.createElement('div');
    rowEl.className = 'summary-row';
    rowEl.append(...fields.map(([label, value, inactive]) => {
      const badge = document.createElement('span');
      badge.className = 'rule-badge';
      if (inactive) {
        badge.classList.add('is-inactive');
      }
      const labelEl = document.createElement('strong');
      labelEl.textContent = label;
      badge.append(labelEl, `: ${value}`);
      return badge;
    }));
    groupEl.append(titleEl, rowEl);
    return groupEl;
  }));
}

function renderGroups() {
  const list = $('groups');
  list.replaceChildren();
  const groups = config ? listGroups(config) : [];
  $('group-settings').hidden = !groups.length;
  $('source-settings').hidden = $('result-settings').hidden = $('use-template').checked && !groups.length;
  document.querySelectorAll('main > section:not([hidden]) > h2 span').forEach((step, index) => {
    step.textContent = String(index + 1).padStart(2, '0');
  });
  for (const group of groups) {
    const row = document.createElement('div');
    row.className = 'group';
    row.innerHTML = `<strong></strong><div class="actions group-actions">
      <button type="button" class="icon-button" data-reset-rule><svg aria-hidden="true"><use href="#icon-reset"/></svg></button>
      <button type="button" class="icon-button" data-edit-rule><svg aria-hidden="true"><use href="#icon-settings"/></svg></button>
    </div><p class="hint"></p><details class="selection-summary"><summary></summary><div class="summary-content"></div></details>`;
    row.querySelector('strong').textContent = group.tag;
    const hint = row.querySelector('.hint');
    const typeEl = document.createElement('strong');
    typeEl.textContent = group.type;
    hint.replaceChildren(typeEl, ` · ${t('элементов в шаблоне', 'template members')}: ${group.outbounds?.length ?? 0}`);
    const trigger = row.querySelector('[data-edit-rule]');
    const reset = row.querySelector('[data-reset-rule]');
    for (const [button, label] of [[trigger, t('Настроить', 'Configure')], [reset, t('Сбросить', 'Reset')]]) {
      button.title = label;
      button.setAttribute('aria-label', label);
    }
    trigger.addEventListener('click', () => editRule(group, trigger));
    reset.addEventListener('click', () => {
      const stored = rules[profile()];
      if (!stored || !Object.hasOwn(stored, group.tag)) return;
      pendingReset = { group, row, stored, trigger };
      $('reset-rule-description').textContent = t(`Для группы «${group.tag}» будут восстановлены настройки по умолчанию.`, `Restore the default settings for “${group.tag}”.`);
      resetDialog.returnValue = '';
      resetDialog.showModal();
    });
    updateRuleSummary(row, group, groupRule(group));
    list.append(row);
  }
}

async function loadTemplate() {
  needsRead = false;
  const revision = ++templateRevision;
  const preset = $('preset').value;
  const enabled = $('use-template').checked;
  $('template-settings').hidden = !enabled;
  $('custom-template').hidden = preset !== 'custom';
  if (!enabled) {
    config = undefined;
    renderGroups();
    $('generate').disabled = buildRunning;
    return;
  }
  config = null;
  renderGroups();
  $('generate').disabled = true;
  $('template-status').textContent = t('Чтение шаблона…', 'Reading template…');
  try {
    let text = $('template').value;
    if (preset !== 'custom') {
      const response = await fetch(`./templates/${preset}.json`);
      if (!response.ok) throw new Error(t(`Шаблон недоступен: HTTP ${response.status}.`, `Template unavailable: HTTP ${response.status}.`));
      text = await response.text();
    }
    if (revision !== templateRevision) return;
    config = readTemplate(text);
    renderGroups();
    const count = listGroups(config).length;
    $('template-status').textContent = count ? t(`Найдено групп: ${count}.`, `Groups found: ${count}.`)
      : t('В шаблоне нет групп selector или urltest.', 'The template has no selector or urltest groups.');
  } catch (error) {
    if (revision === templateRevision) $('template-status').textContent = t(`Не удалось прочитать шаблон: ${error.message}`, `Could not read the template: ${error.message}`);
  } finally {
    if (revision === templateRevision) $('generate').disabled = $('result-settings').hidden || buildRunning;
  }
}

for (const id of ['template', 'urls', 'manual']) $(id).addEventListener('input', save);
$('template').addEventListener('input', () => {
  needsRead = true;
  config = null;
  renderGroups();
  $('generate').disabled = true;
  $('template-status').textContent = templateEdited();
});
$('preset').addEventListener('change', () => { save(); loadTemplate(); });
$('read-groups').addEventListener('click', loadTemplate);
$('use-template').addEventListener('change', () => { save(); loadTemplate(); });
$('about').addEventListener('click', () => $('about-dialog').showModal());
$('group-help').addEventListener('click', () => $('group-help-dialog').showModal());
$('source-help').addEventListener('click', () => $('source-help-dialog').showModal());
$('clear').addEventListener('click', () => {
  if (!confirm(t('Удалить сохранённые шаблон, правила, ссылки и узлы Sub-Lite?', 'Clear the saved template, rules, links and nodes for Sub-Lite?'))) return;
  try {
    localStorage.removeItem(storageKey);
    location.reload();
  } catch {
    $('storage-status').textContent = t('Не удалось очистить данные в браузере.', 'Could not clear data in this browser.');
  }
});

$('generate').addEventListener('click', async () => {
  const template = config;
  if ($('result-settings').hidden || buildRunning) return;
  const groups = template ? listGroups(template) : [];
  const groupRules = Object.fromEntries(groups.map(group => [group.tag, groupRule(group)]));
  const urls = $('urls').value.split(/\r?\n/).map(value => value.trim()).filter(Boolean);
  const manual = $('manual').value.trim();
  $('result').value = '';
  $('copy').disabled = true;
  $('generate').disabled = buildRunning = true;
  if ($('language-toggle')) $('language-toggle').disabled = true;
  try {
    if (!urls.length && !manual) throw new Error(t('Укажите ссылку или вставьте узлы.', 'Enter a subscription link or paste nodes.'));
    $('status').textContent = t('Загрузка конвертера…', 'Loading converter…');
    const { parse, produce } = await import('./proxy-utils.esm.mjs').catch(() => {
      throw new Error(t('Не удалось загрузить proxy-utils.esm.mjs. Откройте сайт через HTTP или HTTPS.', 'Could not load proxy-utils.esm.mjs. Open the site over HTTP or HTTPS.'));
    });
    const convert = (text, label) => {
      try {
        const nodes = parse(text);
        if (!Array.isArray(nodes) || !nodes.length) throw new Error();
        const converted = JSON.parse(produce(nodes, 'singbox'));
        if (!converted.outbounds?.length && !converted.endpoints?.length) throw new Error();
        return converted;
      } catch { throw new Error(t(`${label}: не найдены узлы, поддерживаемые Sing-box.`, `${label}: no nodes supported by Sing-box were found.`)); }
    };
    const sources = manual ? [convert(manual, t('Вставленный текст', 'Pasted text'))] : [];
    for (const [index, link] of urls.entries()) {
      const label = t(`Подписка №${index + 1}`, `Subscription ${index + 1}`);
      let request;
      try { request = subscriptionRequest(link); }
      catch (error) { throw new Error(`${label}: ${error.message}`); }
      $('status').textContent = t(`${label}: загрузка…`, `${label}: loading…`);
      let text;
      try {
        const response = await fetch(request.url, {
          headers: request.headers, credentials: 'omit', referrerPolicy: 'no-referrer',
          redirect: [...request.headers].length ? 'error' : 'follow', signal: AbortSignal.timeout(20000),
        });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        text = await response.text();
      } catch (error) {
        const cause = /^HTTP \d+$/.test(error.message) ? error.message : t('проверьте CORS и доступность ссылки; для заголовков используйте конечный URL без перенаправления',
          'check CORS and link availability; use the final URL without redirects when sending headers');
        throw new Error(t(`${label}: ${cause}. Содержимое можно вставить вручную.`, `${label}: ${cause}. You can paste the content manually.`));
      }
      sources.push(convert(text, label));
    }
    const output = makeConfig(template, sources, groupRules);
    $('result').value = JSON.stringify(output.config, null, 2);
    $('copy').disabled = false;
    $('status').textContent = t(`Добавлено узлов: ${output.count}. Страновых автогрупп: ${output.countryGroups}.`,
      `Nodes added: ${output.count}. Country auto-groups: ${output.countryGroups}.`) +
      (output.empty.length ? t(` Без подходящих узлов, с прямым подключением: ${output.empty.join(', ')}.`,
        ` No matching nodes; using a direct connection: ${output.empty.join(', ')}.`) : '');
  } catch (error) {
    $('status').textContent = error.message;
  } finally {
    buildRunning = false;
    if ($('language-toggle')) $('language-toggle').disabled = false;
    $('generate').disabled = $('result-settings').hidden;
  }
});

$('copy').addEventListener('click', async () => {
  const target = $('result');
  try {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(target.value);
      $('status').textContent = t('Конфигурация скопирована.', 'Configuration copied.');
      return;
    }
  } catch {
    // navigator.clipboard can fail inside iframes without allow="clipboard-write".
  }

  try {
    target.focus();
    target.select();
    target.setSelectionRange(0, target.value.length);
    if (document.execCommand('copy')) {
      $('status').textContent = t('Конфигурация скопирована.', 'Configuration copied.');
      return;
    }
  } catch {
    // Fallback failed.
  }

  $('status').textContent = t('Не удалось скопировать автоматически. Текст выделен.', 'Could not copy automatically. The text is selected.');
});

const reveal = () => document.documentElement.removeAttribute('data-booting');

// Wait for the template so the first painted frame already has the final sections.
// The inline boot timeout reveals the page if the module or template fetch hangs.
loadTemplate().finally(reveal);

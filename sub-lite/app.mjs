import { listGroups, makeConfig, readTemplate, subscriptionRequest } from './config.mjs';
import { COUNTRY_CATALOG, countryCodeFromFlag, createNodeMatcher } from './countries.mjs';
import { bindStaticTranslations, setLanguage, t } from './i18n.mjs';

// ==========================================
// Custom Select implementation (as in dashboard)
// ==========================================
const customSelectInstances = new Map();
let activeCustomSelect = null;
let customSelectId = 0;
let customSelectLayer = null;

function getSKSelectLayer() {
  if (!customSelectLayer?.isConnected) {
    customSelectLayer = document.createElement('div');
    customSelectLayer.id = 'skSelectLayer';
    document.body.appendChild(customSelectLayer);
  }
  return customSelectLayer;
}

function setupCustomSelects(root = document) {
  root.querySelectorAll('select').forEach(initCustomSelect);
}

function initCustomSelect(select) {
  if (select.tagName !== 'SELECT' || customSelectInstances.has(select)) return;

  const wrapper = document.createElement('div');
  wrapper.className = 'sk-select';

  const trigger = document.createElement('button');
  trigger.type = 'button';
  trigger.className = 'sk-select-trigger';
  trigger.setAttribute('role', 'combobox');
  trigger.setAttribute('aria-haspopup', 'listbox');
  trigger.setAttribute('aria-expanded', 'false');

  const label = document.createElement('span');
  label.className = 'sk-select-label';

  const arrow = document.createElement('span');
  arrow.className = 'sk-select-arrow';
  arrow.innerHTML = '<svg aria-hidden="true"><use href="#icon-chevron-down"/></svg>';

  trigger.append(label, arrow);
  wrapper.appendChild(trigger);

  const menu = document.createElement('div');
  menu.className = 'sk-select-menu';
  menu.setAttribute('role', 'listbox');
  menu.hidden = true;
  menu.id = `sk-select-menu-${++customSelectId}`;
  trigger.setAttribute('aria-controls', menu.id);

  const dialog = select.closest('dialog');
  const host = dialog || document.body;
  let layer = host.querySelector(':scope > #skSelectLayer');
  if (!layer) {
    layer = document.createElement('div');
    layer.id = 'skSelectLayer';
    host.appendChild(layer);
  }
  layer.appendChild(menu);

  const instance = { select, wrapper, trigger, label, menu, activeIndex: -1 };
  customSelectInstances.set(select, instance);

  select.classList.add('sk-select-source');
  select.setAttribute('aria-hidden', 'true');
  select.tabIndex = -1;

  select.insertAdjacentElement('afterend', wrapper);

  select.addEventListener('change', () => {
    refreshCustomSelect(select);
  });

  trigger.addEventListener('click', event => {
    event.stopPropagation();
    if (select.disabled) return;
    if (activeCustomSelect === instance) {
      closeCustomSelect(instance);
    } else {
      openCustomSelect(instance);
    }
  });

  trigger.addEventListener('keydown', event => {
    if (select.disabled) return;
    const isOpen = activeCustomSelect === instance;
    if (event.key === 'Escape') {
      if (isOpen) { event.preventDefault(); closeCustomSelect(instance); }
      return;
    }
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      if (!isOpen) {
        openCustomSelect(instance);
      } else {
        const count = select.options.length;
        if (!count) return;
        const dir = event.key === 'ArrowDown' ? 1 : -1;
        const next = (instance.activeIndex + dir + count) % count;
        setCustomSelectActive(instance, next);
      }
      return;
    }
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      if (!isOpen) {
        openCustomSelect(instance);
      } else if (instance.activeIndex >= 0) {
        selectCustomOption(instance, instance.activeIndex);
      }
    }
  });

  refreshCustomSelect(select);
}

function refreshCustomSelect(select) {
  const instance = customSelectInstances.get(select);
  if (!instance) return;
  const { label, trigger, menu } = instance;
  const selectedOption = select.options[select.selectedIndex];
  label.textContent = selectedOption ? selectedOption.textContent.trim() : '';
  trigger.disabled = select.disabled;

  menu.replaceChildren();
  Array.from(select.options).forEach((option, index) => {
    if (option.hidden) return;
    const item = document.createElement('div');
    item.className = 'sk-select-option';
    item.setAttribute('role', 'option');
    item.setAttribute('aria-selected', String(option.selected));
    if (option.selected) item.classList.add('selected');
    if (option.disabled) item.classList.add('disabled');

    const optLabel = document.createElement('span');
    optLabel.className = 'sk-select-option-label';
    optLabel.textContent = option.textContent.trim();
    item.appendChild(optLabel);

    item.addEventListener('click', event => {
      event.stopPropagation();
      if (option.disabled) return;
      selectCustomOption(instance, index);
    });
    menu.appendChild(item);
  });
  instance.activeIndex = select.selectedIndex;
  if (activeCustomSelect === instance) {
    positionCustomSelect(instance);
  }
}

function setCustomSelectActive(instance, index) {
  const items = instance.menu.querySelectorAll('.sk-select-option');
  items.forEach((item, i) => item.classList.toggle('active', i === index));
  instance.activeIndex = index;
  if (items[index]) items[index].scrollIntoView?.({ block: 'nearest' });
}

function selectCustomOption(instance, index) {
  const { select } = instance;
  if (select.selectedIndex !== index) {
    select.selectedIndex = index;
    select.dispatchEvent(new Event('change', { bubbles: true }));
  }
  closeCustomSelect(instance);
  refreshCustomSelect(select);
}

function positionCustomSelect(instance) {
  const rect = instance.trigger.getBoundingClientRect();
  const menu = instance.menu;
  const viewportWidth = document.documentElement.clientWidth;
  const viewportHeight = window.innerHeight;
  const gap = 4;
  const margin = 8;

  const spaceBelow = viewportHeight - rect.bottom - gap - margin;
  const spaceAbove = rect.top - gap - margin;
  const maxMenuWidth = Math.max(0, viewportWidth - margin * 2);

  menu.style.width = 'max-content';
  menu.style.minWidth = `${Math.min(rect.width, maxMenuWidth)}px`;
  menu.style.maxWidth = `${maxMenuWidth}px`;

  const naturalHeight = Math.min(menu.scrollHeight, 240);
  const openAbove = spaceBelow < naturalHeight && spaceAbove > spaceBelow;
  const availableSpace = Math.max(80, Math.min(240, openAbove ? spaceAbove : spaceBelow));

  menu.style.maxHeight = `${availableSpace}px`;
  const menuRect = menu.getBoundingClientRect();
  const menuHeight = menuRect.height;
  const menuWidth = menuRect.width;

  const left = Math.max(margin, Math.min(rect.left, viewportWidth - menuWidth - margin));
  const top = openAbove ? rect.top - menuHeight - gap : rect.bottom + gap;

  menu.style.left = `${left}px`;
  menu.style.top = `${Math.max(margin, Math.min(top, viewportHeight - menuHeight - margin))}px`;
}

function openCustomSelect(instance) {
  if (activeCustomSelect) closeCustomSelect(activeCustomSelect);
  activeCustomSelect = instance;
  instance.menu.hidden = false;
  instance.trigger.setAttribute('aria-expanded', 'true');
  setCustomSelectActive(instance, instance.select.selectedIndex);
  positionCustomSelect(instance);
}

function closeCustomSelect(instance) {
  if (!instance) return;
  instance.menu.hidden = true;
  instance.trigger.setAttribute('aria-expanded', 'false');
  if (activeCustomSelect === instance) activeCustomSelect = null;
}

document.addEventListener('pointerdown', event => {
  if (!activeCustomSelect) return;
  if (!activeCustomSelect.wrapper.contains(event.target) && !activeCustomSelect.menu.contains(event.target)) {
    closeCustomSelect(activeCustomSelect);
  }
}, true);

document.addEventListener('scroll', event => {
  if (activeCustomSelect && !activeCustomSelect.menu.contains(event.target)) {
    closeCustomSelect(activeCustomSelect);
  }
}, true);

window.addEventListener('resize', () => {
  if (activeCustomSelect) positionCustomSelect(activeCustomSelect);
});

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
$('template').value = state.template ?? '';
$('urls').value = state.urls ?? '';
$('manual').value = state.manual ?? '';
$('singbox-urls').value = state.singboxUrls ?? state['singbox-urls'] ?? '';
const defaultSingboxNodes = '{\n  "endpoints": [],\n  "outbounds": []\n}';
$('singbox-nodes').value = state.singboxNodes ?? state['singbox-nodes'] ?? defaultSingboxNodes;

const excludedSingboxTypes = new Set(['selector', 'urltest', 'direct', 'block']);

function filterSingboxNodes(nodes) {
  if (!Array.isArray(nodes)) return [];
  return nodes.filter(node => node && typeof node === 'object' && !excludedSingboxTypes.has(node.type));
}

function parseSingboxPayload(raw) {
  if (!raw || !raw.trim()) return null;
  const parsed = JSON.parse(raw);
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) throw new Error();
  const outbounds = filterSingboxNodes(parsed.outbounds);
  const endpoints = filterSingboxNodes(parsed.endpoints);
  return { outbounds, endpoints };
}

function hasSingboxNodes(raw) {
  if (!raw || !raw.trim()) return false;
  try {
    const res = parseSingboxPayload(raw);
    return Boolean(res && (res.outbounds.length > 0 || res.endpoints.length > 0));
  } catch {
    return false;
  }
}

$('use-urls').checked = state.useUrls ?? Boolean($('urls').value.trim());
$('use-manual').checked = state.useManual ?? Boolean($('manual').value.trim());
$('use-singbox-urls').checked = state.useSingboxUrls ?? Boolean($('singbox-urls').value.trim());
$('use-singbox-nodes').checked = state.useSingboxNodes ?? hasSingboxNodes($('singbox-nodes').value);

function applySourceMask(id) {
  const wrap = $(`${id}-wrap`);
  const btn = document.querySelector(`.secret-toggle-btn[data-target="${id}"]`);
  if (!wrap || !btn) return;

  const hasContent = id === 'singbox-nodes'
    ? hasSingboxNodes($('singbox-nodes').value)
    : Boolean($(`${id}`).value.trim());

  // If has content, mask it by default; if empty, keep unmasked
  if (hasContent) {
    wrap.classList.add('is-masked');
    const iconUse = btn.querySelector('use');
    if (iconUse) iconUse.setAttribute('href', '#icon-eye');
    const title = t('Показать содержимое', 'Show content');
    btn.title = title;
    btn.setAttribute('aria-label', title);
  } else {
    wrap.classList.remove('is-masked');
    const iconUse = btn.querySelector('use');
    if (iconUse) iconUse.setAttribute('href', '#icon-eye-off');
    const title = t('Скрыть содержимое', 'Hide content');
    btn.title = title;
    btn.setAttribute('aria-label', title);
  }
}

function updateSourceVisibility() {
  const sources = [
    { key: 'use-urls', id: 'urls' },
    { key: 'use-manual', id: 'manual' },
    { key: 'use-singbox-urls', id: 'singbox-urls' },
    { key: 'use-singbox-nodes', id: 'singbox-nodes' },
  ];

  sources.forEach(({ key, id }) => {
    const isEnabled = $(key).checked;
    $(`${id}-wrap`).hidden = !isEnabled;
    const btn = document.querySelector(`.secret-toggle-btn[data-target="${id}"]`);
    if (btn) btn.hidden = !isEnabled;
    if (isEnabled) {
      applySourceMask(id);
    }
  });
}
updateSourceVisibility();

for (const id of ['use-urls', 'use-manual', 'use-singbox-urls', 'use-singbox-nodes']) {
  $(id).addEventListener('change', () => {
    updateSourceVisibility();
    save();
  });
}

const collapsedSections = new Set(Array.isArray(state.collapsedSections) ? state.collapsedSections : []);

document.querySelectorAll('.collapsible-section').forEach(section => {
  const id = section.id;
  const header = section.querySelector('.section-header');
  if (id && collapsedSections.has(id)) {
    section.classList.remove('is-open');
    if (header) header.setAttribute('aria-expanded', 'false');
  } else {
    section.classList.add('is-open');
    if (header) header.setAttribute('aria-expanded', 'true');
  }
});

document.querySelectorAll('.collapsible-section .section-header').forEach(header => {
  const toggle = (event) => {
    // Ignore if clicking on the help icon button inside the header
    if (event.target.closest('.icon-help-button')) return;
    const section = header.closest('.collapsible-section');
    if (!section) return;
    const isOpen = section.classList.toggle('is-open');
    header.setAttribute('aria-expanded', String(isOpen));
    const sectionId = section.id;
    if (sectionId) {
      if (isOpen) collapsedSections.delete(sectionId);
      else collapsedSections.add(sectionId);
      save();
    }
  };
  header.addEventListener('click', toggle);
  header.addEventListener('keydown', event => {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      toggle(event);
    }
  });
});

document.querySelectorAll('.secret-toggle-btn').forEach(btn => {
  btn.addEventListener('click', () => {
    const targetId = btn.dataset.target;
    const wrap = $(`${targetId}-wrap`);
    if (!wrap) return;
    const isMasked = wrap.classList.toggle('is-masked');
    const iconUse = btn.querySelector('use');
    if (iconUse) {
      iconUse.setAttribute('href', isMasked ? '#icon-eye' : '#icon-eye-off');
    }
    const title = isMasked ? t('Показать содержимое', 'Show content') : t('Скрыть содержимое', 'Hide content');
    btn.title = title;
    btn.setAttribute('aria-label', title);
    if (!isMasked) {
      $(`${targetId}`).focus();
    }
  });
});

document.querySelectorAll('.copy-code-btn').forEach(btn => {
  btn.addEventListener('click', async (event) => {
    event.stopPropagation();
    const box = btn.closest('.code-box');
    const code = box?.querySelector('code');
    if (!code) return;
    const text = code.textContent.trim();
    try {
      if (navigator.clipboard?.writeText) {
        await navigator.clipboard.writeText(text);
      } else {
        const textarea = document.createElement('textarea');
        textarea.value = text;
        textarea.style.position = 'fixed';
        textarea.style.opacity = '0';
        document.body.appendChild(textarea);
        textarea.select();
        document.execCommand('copy');
        document.body.removeChild(textarea);
      }
      btn.classList.add('is-copied');
      showToast(t('Пример скопирован в буфер обмена.', 'Example copied to clipboard.'), 'success', 2000);
      setTimeout(() => btn.classList.remove('is-copied'), 2000);
    } catch {
      showToast(t('Не удалось скопировать пример.', 'Failed to copy example.'), 'error');
    }
  });
});

function save() {
  try {
    localStorage.setItem(storageKey, JSON.stringify({
      preset: $('preset').value, template: $('template').value,
      urls: $('urls').value, manual: $('manual').value,
      singboxUrls: $('singbox-urls').value,
      singboxNodes: $('singbox-nodes').value, rules,
      useTemplate: $('use-template').checked,
      useUrls: $('use-urls').checked,
      useManual: $('use-manual').checked,
      useSingboxUrls: $('use-singbox-urls').checked,
      useSingboxNodes: $('use-singbox-nodes').checked,
      collapsedSections: Array.from(collapsedSections),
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
  document.querySelectorAll('select').forEach(refreshCustomSelect);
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
  details.innerHTML = '<summary></summary><div class="country-search-wrap"><input type="search" autocomplete="off" class="country-search-input"></div><div class="country-list"></div>';
  const summary = details.querySelector('summary');
  const [search] = details.querySelectorAll('input');
  search.placeholder = t('Поиск по странам…', 'Search countries…');
  search.setAttribute('aria-label', t('Поиск по странам', 'Search countries'));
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
  refreshCustomSelect(form.elements.mode);
  refreshCustomSelect(form.elements.countryMode);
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

for (const id of ['template', 'urls', 'manual', 'singbox-urls', 'singbox-nodes']) $(id).addEventListener('input', save);
function showToast(message, type = 'info', duration = 3000) {
  const container = $('toast-container');
  if (!container) return;
  const toast = document.createElement('div');
  toast.className = `toast is-${type}`;
  const icon = type === 'success' ? '✓' : (type === 'error' ? '✕' : 'ℹ');
  toast.innerHTML = `<span class="toast-icon">${icon}</span><span class="toast-message">${message}</span>`;
  container.appendChild(toast);
  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateY(-6px)';
    setTimeout(() => toast.remove(), 200);
  }, duration);
}

$('export-settings')?.addEventListener('click', () => {
  try {
    const data = {
      app: 'sub-lite',
      format: 'sub-lite-backup',
      version: 1,
      exportedAt: new Date().toISOString(),
      settings: {
        preset: $('preset').value,
        template: $('template').value,
        urls: $('urls').value,
        manual: $('manual').value,
        singboxUrls: $('singbox-urls').value,
        singboxNodes: $('singbox-nodes').value,
        rules,
        useTemplate: $('use-template').checked,
        useUrls: $('use-urls').checked,
        useManual: $('use-manual').checked,
        useSingboxUrls: $('use-singbox-urls').checked,
        useSingboxNodes: $('use-singbox-nodes').checked,
        collapsedSections: Array.from(collapsedSections),
      }
    };
    const jsonStr = JSON.stringify(data, null, 2);
    const blob = new Blob([jsonStr], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    const dateStr = new Date().toISOString().slice(0, 10);
    a.href = url;
    a.download = `sub-lite-backup-${dateStr}.json`;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
    showToast(t('Настройки успешно экспортированы.', 'Settings exported successfully.'), 'success');
  } catch (error) {
    showToast(t('Ошибка экспорта настроек.', 'Export failed.') + ` ${error.message}`, 'error');
  }
});

function sanitizeRules(importedRules) {
  if (!importedRules || typeof importedRules !== 'object' || Array.isArray(importedRules)) return {};
  const clean = {};
  const allowedModes = ['all', 'keep', 'pattern'];
  const allowedCountryModes = ['off', 'all', 'only', 'except'];

  for (const [profileKey, profileRules] of Object.entries(importedRules)) {
    if (!profileRules || typeof profileRules !== 'object' || Array.isArray(profileRules)) continue;
    clean[profileKey] = {};
    for (const [tag, rule] of Object.entries(profileRules)) {
      if (!rule || typeof rule !== 'object' || Array.isArray(rule)) continue;
      clean[profileKey][tag] = {
        mode: allowedModes.includes(rule.mode) ? rule.mode : 'all',
        include: typeof rule.include === 'string' ? rule.include : '',
        exclude: typeof rule.exclude === 'string' ? rule.exclude : '',
        countryMode: allowedCountryModes.includes(rule.countryMode) ? rule.countryMode : 'off',
        countryExcludeType: typeof rule.countryExcludeType === 'string' ? rule.countryExcludeType : '',
        tolerance: Number.isInteger(rule.tolerance) && rule.tolerance >= 10 && rule.tolerance <= 500 ? rule.tolerance : 75,
        includeCountries: Array.isArray(rule.includeCountries) ? rule.includeCountries.filter(c => typeof c === 'string') : [],
        excludeCountries: Array.isArray(rule.excludeCountries) ? rule.excludeCountries.filter(c => typeof c === 'string') : [],
        countryList: Array.isArray(rule.countryList) ? rule.countryList.filter(c => typeof c === 'string') : [],
      };
    }
  }
  return clean;
}

$('import-file')?.addEventListener('change', async (event) => {
  const file = event.target.files?.[0];
  if (!file) return;
  event.target.value = '';
  try {
    const text = await file.text();
    let imported;
    try {
      imported = JSON.parse(text);
    } catch {
      throw new Error(t('Некорректный JSON в файле.', 'Invalid JSON in file.'));
    }

    if (!imported || typeof imported !== 'object' || Array.isArray(imported)) {
      throw new Error(t('Файл не является резервной копией Sub-Lite.', 'File is not a Sub-Lite backup.'));
    }

    // Require strict unique Sub-Lite signature
    const isValidSignature = (imported.app === 'sub-lite' || imported.format === 'sub-lite-backup' || imported.source === 'sub-lite') && imported.settings && typeof imported.settings === 'object';
    if (!isValidSignature) {
      throw new Error(t('Файл не является резервной копией Sub-Lite.', 'File is not a Sub-Lite backup.'));
    }

    const payload = imported.settings;

    // Strictly validate each supported field
    if (typeof payload.preset === 'string' && presets.has(payload.preset)) {
      $('preset').value = payload.preset;
      refreshCustomSelect($('preset'));
    }
    if (typeof payload.useTemplate === 'boolean') {
      $('use-template').checked = payload.useTemplate;
    }
    if (typeof payload.template === 'string') {
      $('template').value = payload.template;
    }
    if (typeof payload.urls === 'string') {
      $('urls').value = payload.urls;
    }
    if (typeof payload.manual === 'string') {
      $('manual').value = payload.manual;
    }
    const singboxUrlsRaw = payload.singboxUrls ?? payload['singbox-urls'];
    if (typeof singboxUrlsRaw === 'string') {
      $('singbox-urls').value = singboxUrlsRaw;
    }
    const singboxRaw = payload.singboxNodes ?? payload['singbox-nodes'];
    if (typeof singboxRaw === 'string') {
      $('singbox-nodes').value = singboxRaw;
    }

    if (typeof payload.useUrls === 'boolean') $('use-urls').checked = payload.useUrls;
    if (typeof payload.useManual === 'boolean') $('use-manual').checked = payload.useManual;
    if (typeof payload.useSingboxUrls === 'boolean') $('use-singbox-urls').checked = payload.useSingboxUrls;
    if (typeof payload.useSingboxNodes === 'boolean') $('use-singbox-nodes').checked = payload.useSingboxNodes;

    if (payload.rules && typeof payload.rules === 'object') {
      const sanitized = sanitizeRules(payload.rules);
      for (const key of Object.keys(rules)) delete rules[key];
      Object.assign(rules, sanitized);
    }

    const validSectionIds = new Set(['template-section', 'group-settings', 'source-settings', 'result-settings']);
    if (Array.isArray(payload.collapsedSections)) {
      collapsedSections.clear();
      payload.collapsedSections
        .filter(id => typeof id === 'string' && validSectionIds.has(id))
        .forEach(id => collapsedSections.add(id));

      document.querySelectorAll('.collapsible-section').forEach(section => {
        const id = section.id;
        const header = section.querySelector('.section-header');
        if (id && collapsedSections.has(id)) {
          section.classList.remove('is-open');
          if (header) header.setAttribute('aria-expanded', 'false');
        } else {
          section.classList.add('is-open');
          if (header) header.setAttribute('aria-expanded', 'true');
        }
      });
    }

    updateSourceVisibility();
    save();
    await loadTemplate();
    showToast(t('Настройки успешно импортированы.', 'Settings imported successfully.'), 'success');
  } catch (error) {
    showToast(t('Ошибка импорта: ', 'Import error: ') + error.message, 'error');
  }
});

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
$('template-help')?.addEventListener('click', () => $('template-help-dialog').showModal());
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

function setStatusCard(message, type = '', timings = null) {
  const card = $('status-card');
  const msgEl = $('status-message');
  const timingsEl = $('status-timings');
  if (!card) return;
  if (!message) {
    card.hidden = true;
    return;
  }
  card.className = `status-card ${type ? `is-${type}` : ''}`;
  card.hidden = false;
  msgEl.textContent = message;
  if (timings && (timings.network > 0 || timings.processing > 0)) {
    timingsEl.replaceChildren();
    let hasBadges = false;
    if (timings.network > 0) {
      const netBadge = document.createElement('span');
      netBadge.className = 'timing-badge';
      netBadge.innerHTML = `📡 ${t('Загрузка', 'Network')}: <strong>${Math.round(timings.network)} ms</strong>`;
      timingsEl.appendChild(netBadge);
      hasBadges = true;
    }
    if (timings.processing > 0) {
      const procBadge = document.createElement('span');
      procBadge.className = 'timing-badge';
      procBadge.innerHTML = `⚡ ${t('Обработка', 'Processing')}: <strong>${Math.round(timings.processing)} ms</strong>`;
      timingsEl.appendChild(procBadge);
      hasBadges = true;
    }
    timingsEl.hidden = !hasBadges;
  } else {
    timingsEl.replaceChildren();
    timingsEl.hidden = true;
  }
}

$('generate').addEventListener('click', async () => {
  const template = config;
  if ($('result-settings').hidden || buildRunning) return;
  const groups = template ? listGroups(template) : [];
  const groupRules = Object.fromEntries(groups.map(group => [group.tag, groupRule(group)]));
  const useUrls = $('use-urls').checked;
  const useManual = $('use-manual').checked;
  const useSingboxUrls = $('use-singbox-urls').checked;
  const useSingbox = $('use-singbox-nodes').checked;

  if (!useUrls && !useManual && !useSingboxUrls && !useSingbox) {
    setStatusCard(t('Не добавлен ни один источник (включите хотя бы один переключатель).', 'No source added (enable at least one toggle).'), 'error');
    return;
  }

  const urls = useUrls ? $('urls').value.split(/\r?\n/).map(value => value.trim()).filter(Boolean) : [];
  const manual = useManual ? $('manual').value.trim() : '';
  const singboxUrls = useSingboxUrls ? $('singbox-urls').value.split(/\r?\n/).map(value => value.trim()).filter(Boolean) : [];
  const singboxRaw = useSingbox ? $('singbox-nodes').value.trim() : '';
  $('result').value = '';
  $('result-output-wrap').hidden = true;
  $('copy').hidden = true;
  $('copy').disabled = true;
  $('generate').disabled = buildRunning = true;
  if ($('language-toggle')) $('language-toggle').disabled = true;

  const startTime = performance.now();
  let networkTime = 0;

  try {
    if (!urls.length && !manual && !singboxUrls.length && !singboxRaw) throw new Error(t('Укажите ссылку или вставьте узлы во включённых источниках.', 'Enter a subscription link or paste nodes in enabled sources.'));
    let singboxSource = null;
    if (singboxRaw) {
      try {
        const parsed = parseSingboxPayload(singboxRaw);
        if (!parsed) throw new Error();
        const { outbounds, endpoints } = parsed;
        if (!outbounds.length && !endpoints.length) {
          if (!urls.length && !manual && !singboxUrls.length) throw new Error(t('В объекте Sing-box отсутствуют подходящие узлы в outbounds или endpoints.', 'The Sing-box object has no matching nodes in outbounds or endpoints.'));
        } else {
          singboxSource = { outbounds, endpoints };
        }
      } catch (e) {
        throw new Error(e.message || t('Некорректный JSON в поле узлов Sing-box.', 'Invalid JSON in the Sing-box nodes field.'));
      }
    }

    const failedUrls = [];
    const singboxUrlSources = [];
    for (const [index, link] of singboxUrls.entries()) {
      const label = t(`Подписка Sing-box №${index + 1}`, `Sing-box subscription ${index + 1}`);
      let request;
      try { request = subscriptionRequest(link); }
      catch (error) {
        failedUrls.push(`${label} (${error.message})`);
        continue;
      }
      setStatusCard(t(`${label}: загрузка…`, `${label}: loading…`));
      let text;
      const netStart = performance.now();
      try {
        const response = await fetch(request.url, {
          headers: request.headers, credentials: 'omit', referrerPolicy: 'no-referrer',
          redirect: [...request.headers].length ? 'error' : 'follow', signal: AbortSignal.timeout(5000),
        });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        text = await response.text();
      } catch (error) {
        const isTimeout = error.name === 'TimeoutError' || error.name === 'AbortError';
        const isCorsOrNet = error instanceof TypeError || error.name === 'TypeError';
        const reason = isTimeout ? t('таймаут 5 с', 'timeout 5s') : (isCorsOrNet ? t('ошибка CORS / сети', 'CORS / network error') : (error.message || t('недоступна', 'unavailable')));
        failedUrls.push(`${label} (${reason})`);
        continue;
      } finally {
        networkTime += performance.now() - netStart;
      }
      try {
        const parsed = parseSingboxPayload(text);
        if (!parsed || (!parsed.outbounds.length && !parsed.endpoints.length)) {
          throw new Error(t('нет подходящих узлов', 'no matching nodes'));
        }
        singboxUrlSources.push({ ...parsed, isCustomSingbox: true });
      } catch (error) {
        failedUrls.push(`${label} (${error.message || t('ошибка парсинга', 'parse error')})`);
      }
    }

    setStatusCard(t('Загрузка конвертера…', 'Loading converter…'));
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
    const sources = [];
    // Priority order like custom singbox sources: custom nodes first, then sing-box urls
    if (singboxSource) sources.push({ ...singboxSource, isCustomSingbox: true });
    sources.push(...singboxUrlSources);
    if (manual) sources.push(convert(manual, t('Вставленный текст', 'Pasted text')));
    for (const [index, link] of urls.entries()) {
      const label = t(`Подписка №${index + 1}`, `Subscription ${index + 1}`);
      let request;
      try { request = subscriptionRequest(link); }
      catch (error) {
        failedUrls.push(`${label} (${error.message})`);
        continue;
      }
      setStatusCard(t(`${label}: загрузка…`, `${label}: loading…`));
      let text;
      const netStart = performance.now();
      try {
        const response = await fetch(request.url, {
          headers: request.headers, credentials: 'omit', referrerPolicy: 'no-referrer',
          redirect: [...request.headers].length ? 'error' : 'follow', signal: AbortSignal.timeout(5000),
        });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        text = await response.text();
      } catch (error) {
        const isTimeout = error.name === 'TimeoutError' || error.name === 'AbortError';
        const isCorsOrNet = error instanceof TypeError || error.name === 'TypeError';
        const reason = isTimeout ? t('таймаут 5 с', 'timeout 5s') : (isCorsOrNet ? t('ошибка CORS / сети', 'CORS / network error') : (error.message || t('недоступна', 'unavailable')));
        failedUrls.push(`${label} (${reason})`);
        continue;
      } finally {
        networkTime += performance.now() - netStart;
      }
      try {
        sources.push(convert(text, label));
      } catch (error) {
        failedUrls.push(`${label} (${t('ошибка парсинга', 'parse error')})`);
      }
    }

    if (!sources.length) {
      if (failedUrls.length) {
        throw new Error(t(`Не удалось загрузить подписки: ${failedUrls.join(', ')}. Проверьте CORS или вставьте данные вручную.`,
          `Failed to load subscriptions: ${failedUrls.join(', ')}. Check CORS or paste data manually.`));
      }
      throw new Error(t('Нет узлов для добавления.', 'No nodes to add.'));
    }

    const output = makeConfig(template, sources, groupRules);
    $('result').value = JSON.stringify(output.config, null, 2);
    $('result-output-wrap').hidden = false;
    $('copy').hidden = false;
    $('copy').disabled = false;
    const totalTime = performance.now() - startTime;
    const processingTime = Math.max(1, totalTime - networkTime);

    let message = t(`✅ Добавлено узлов: ${output.count}. 🌐 Страновых автогрупп: ${output.countryGroups}.`,
      `✅ Nodes added: ${output.count}. 🌐 Country auto-groups: ${output.countryGroups}.`) +
      (output.empty.length ? t(` 🔌 Без подходящих узлов, с прямым подключением: ${output.empty.join(', ')}.`,
        ` 🔌 No matching nodes; using a direct connection: ${output.empty.join(', ')}.`) : '');

    if (failedUrls.length) {
      message += t(` ⚠️ Пропущены недоступные подписки: ${failedUrls.join(', ')}.`,
        ` ⚠️ Skipped unavailable subscriptions: ${failedUrls.join(', ')}.`);
    }

    setStatusCard(message, 'success', {
      network: (urls.length || singboxUrls.length) ? networkTime : 0,
      processing: processingTime
    });
  } catch (error) {
    setStatusCard(error.message, 'error');
  } finally {
    buildRunning = false;
    if ($('language-toggle')) $('language-toggle').disabled = false;
    $('generate').disabled = $('result-settings').hidden;
  }
});

let copyFeedbackTimeout = null;

function showCopySuccess() {
  const btn = $('copy');
  if (btn) {
    const originalText = t('Скопировать', 'Copy');
    btn.textContent = t('Скопировано! ✓', 'Copied! ✓');
    btn.classList.add('is-copied');
    if (copyFeedbackTimeout) clearTimeout(copyFeedbackTimeout);
    copyFeedbackTimeout = setTimeout(() => {
      btn.textContent = originalText;
      btn.classList.remove('is-copied');
    }, 2000);
  }
  showToast(t('Конфигурация скопирована в буфер обмена.', 'Configuration copied to clipboard.'), 'success');
}

$('copy').addEventListener('click', async () => {
  const target = $('result');
  try {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(target.value);
      showCopySuccess();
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
      showCopySuccess();
      return;
    }
  } catch {
    // Fallback failed.
  }

  showToast(t('Не удалось скопировать автоматически. Текст выделен.', 'Could not copy automatically. The text is selected.'), 'error');
});

const reveal = () => document.documentElement.removeAttribute('data-booting');

setupCustomSelects();

// Wait for the template so the first painted frame already has the final sections.
// The inline boot timeout reveals the page if the module or template fetch hangs.
loadTemplate().finally(reveal);

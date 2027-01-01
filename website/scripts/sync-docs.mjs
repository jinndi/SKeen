import { mkdir, readFile, readdir, unlink, writeFile } from 'node:fs/promises';
import { base, pages } from './pages.mjs';

const target = new URL('../src/content/docs/', import.meta.url);
const root = new URL('../../', import.meta.url);
const outputs = new Map();

for (const { route, source, title } of pages) {
  let content = await readFile(new URL(source, root), 'utf8');
  if (source.startsWith('README')) {
    const section = content.match(/^## (?:Installation|Установка)[ \t]*\r?\n([\s\S]*?)(?=^## |(?![\s\S]))/m);
    if (!section) throw new Error(`Missing installation section in ${source}`);
    content = section[1];
  } else {
    content = content.replace(/^\uFEFF?#\s+[^\r\n]+\r?\n/, '');
  }
  outputs.set(`${route}.md`, `---\ntitle: ${JSON.stringify(title)}\n---\n\n${content.trim()}\n`);
}

for (const [prefix, tagline, start, config] of [
  ['', 'Transparent proxying on Keenetic and Netcraze routers, powered by sing-box.', 'Installation', 'Configuration'],
  ['ru/', 'Прозрачное проксирование на роутерах Keenetic и Netcraze на базе sing-box.', 'Установка', 'Конфигурация'],
]) {
  outputs.set(`${prefix}index.md`, `---
title: SKeen
description: ${JSON.stringify(tagline)}
template: splash
hero:
  tagline: ${JSON.stringify(tagline)}
  actions:
    - text: ${JSON.stringify(start)}
      link: ${base}/${prefix}installation/
      icon: right-arrow
    - text: ${JSON.stringify(config)}
      link: ${base}/${prefix}configuration/
      variant: secondary
---
`);
}

// Only this generated directory is managed here, never the source Markdown.
for (const dir of ['', 'ru/']) {
  const url = new URL(dir || './', target);
  await mkdir(url, { recursive: true });
  for (const name of await readdir(url)) {
    if (name.endsWith('.md') && !outputs.has(`${dir}${name}`)) await unlink(new URL(name, url));
  }
}
for (const [name, content] of outputs) {
  const url = new URL(name, target);
  if (await readFile(url, 'utf8').catch((err) => {
    if (err.code !== 'ENOENT') throw err;
  }) !== content) await writeFile(url, content);
}

import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { unified } from '@astrojs/markdown-remark';
import { base, pages, repository } from './scripts/pages.mjs';
import docLinks from './scripts/remark-doc-links.mjs';

export default defineConfig({
  site: 'https://jinndi.github.io',
  base,
  trailingSlash: 'always',
  markdown: { processor: unified({ remarkPlugins: [docLinks] }) },
  integrations: [starlight({
    title: 'SKeen',
    disable404Route: true,
    logo: { src: '../assets/logo.png' },
    defaultLocale: 'root',
    locales: {
      root: { label: 'English', lang: 'en' },
      ru: { label: 'Русский', lang: 'ru' },
    },
    social: [{ icon: 'github', label: 'GitHub', href: repository }],
    sidebar: pages.filter(({ lang }) => lang === 'en').map(({ route, title }) => ({
      label: title,
      translations: { ru: pages.find((page) => page.route === `ru/${route}`).title },
      slug: route,
    })),
    customCss: ['./src/site.css'],
  })],
});

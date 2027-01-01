import { posix } from 'node:path';
import { visit } from 'unist-util-visit';
import { base, pages, repository } from './pages.mjs';

const sources = new Map(pages.map((page) => [page.source, page.route]));
const callouts = { NOTE: 'note', TIP: 'tip', IMPORTANT: 'caution', WARNING: 'caution', CAUTION: 'danger' };

export default function docLinks() {
  return (tree, file) => {
    const route = file.path?.replaceAll('\\', '/').split('/src/content/docs/')[1]?.replace(/\.md$/, '');
    const source = pages.find((page) => page.route === route)?.source;
    if (!source) return;

    // Convert GitHub alerts to Starlight asides without changing the source files.
    visit(tree, 'blockquote', (node, index, parent) => {
      const paragraph = node.children[0];
      const text = paragraph?.children?.[0];
      if (paragraph?.type !== 'paragraph' || text?.type !== 'text') return;
      const marker = /^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\](?:\r?\n|$)/.exec(text.value);
      if (!marker) return;

      text.value = text.value.slice(marker[0].length);
      if (!text.value) paragraph.children.shift();
      if (!paragraph.children.length) node.children.shift();
      parent.children[index] = { type: 'containerDirective', name: callouts[marker[1]], children: node.children };
      return index;
    });

    visit(tree, ['link', 'definition', 'image'], (node) => {
      if (!node.url || /^(?:[a-z][a-z\d+.-]*:|\/|#|\?)/i.test(node.url)) return;
      const [, path, suffix] = node.url.match(/^([^?#]+)(.*)$/) ?? [];
      if (!path) return;
      const resolved = posix.normalize(posix.join(posix.dirname(source), path));
      const page = sources.get(resolved);
      if (page) node.url = `${base}/${page}/${suffix}`;
      else if (node.type === 'image') {
        node.url = `https://raw.githubusercontent.com/jinndi/SKeen/main/${resolved}${suffix}`;
      } else {
        const view = resolved.endsWith('/') || !posix.extname(resolved) ? 'tree' : 'blob';
        node.url = `${repository}/${view}/main/${resolved}${suffix}`;
      }
    });
  };
}

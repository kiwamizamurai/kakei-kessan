import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  site: 'https://kiwamizamurai.github.io',
  base: '/kakei-kessan',
  integrations: [
    starlight({
      title: 'kakei-kessan',
      disable404Route: true,
      logo: { light: './src/assets/brand/mark.svg', dark: './src/assets/brand/mark-dark.svg' },
      customCss: ['./src/styles/notion.css'],
      description: '家計を上場企業の開示書類の様式で書く Typst テンプレート集',
      defaultLocale: 'root',
      locales: {
        root: { label: '日本語', lang: 'ja' },
      },
      head: [
        { tag: 'meta', attrs: { property: 'og:image', content: 'https://kiwamizamurai.github.io/kakei-kessan/og.png' } },
        { tag: 'meta', attrs: { property: 'og:image:width', content: '1200' } },
        { tag: 'meta', attrs: { property: 'og:image:height', content: '630' } },
        { tag: 'meta', attrs: { property: 'og:image:alt', content: '家計を、決算する。kakei-kessan' } },
        { tag: 'meta', attrs: { name: 'twitter:image', content: 'https://kiwamizamurai.github.io/kakei-kessan/og.png' } },
      ],
      social: [
        { icon: 'github', label: 'GitHub', href: 'https://github.com/kiwamizamurai/kakei-kessan' },
      ],
      sidebar: [
        { label: 'はじめに', items: [{ slug: 'index' }, { slug: 'getting-started' }] },
        { label: '使い方', items: [{ autogenerate: { directory: 'guide' } }] },
        { label: '書類', items: [{ autogenerate: { directory: 'documents' } }] },
        { label: '見本の世帯', items: [{ slug: 'reference/samples' }, { autogenerate: { directory: 'samples' } }] },
        { label: 'リファレンス', items: [{ slug: 'reference/data-keys' }, { slug: 'reference/mapping' }, { slug: 'reference/sources' }] },
      ],
    }),
  ],
});

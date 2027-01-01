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

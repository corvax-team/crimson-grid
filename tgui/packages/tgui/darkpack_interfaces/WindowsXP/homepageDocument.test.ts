import { describe, expect, it } from 'bun:test';
import createDOMPurify from 'dompurify';
import { JSDOM } from 'jsdom';
import { homepageDocument as renderDocument } from './homepageDocument';

// DOMPurify requires a browser-compatible DOM; the shared happy-dom runner is not one.
const window = new JSDOM('').window;
const purifier = createDOMPurify(
  window as unknown as Parameters<typeof createDOMPurify>[0],
);
const homepageDocument = (html: unknown, bg: unknown, hosts: string[] = []) =>
  renderDocument(html, bg, hosts, purifier);
const parse = (html: string) =>
  new window.DOMParser().parseFromString(html, 'text/html');

describe('homepage document boundary', () => {
  it('preserves Cyrillic text, formatting and existing character entities', () => {
    const doc = parse(
      homepageDocument('<h1>Привет &amp; мир</h1><b>Текст</b>', '#112233'),
    );
    expect(doc.querySelector('h1')?.textContent).toBe('Привет & мир');
    expect(doc.querySelector('b')?.textContent).toBe('Текст');
  });

  it('removes active controls and link navigation from imported pages', () => {
    const doc = parse(
      homepageDocument(
        '<form><input></form><a href="https://example.invalid">Подпись</a><iframe></iframe>',
        '#000080',
      ),
    );
    expect(doc.querySelector('form,input,a,iframe') === null).toBe(true);
    expect(doc.body.textContent).toContain('Подпись');
  });

  it('keeps benign CSS and media without adding an autoplay restriction', () => {
    const doc = parse(
      homepageDocument(
        '<style>p{color:green}</style><p>Цвет</p><audio controls></audio><video muted controls></video>',
        '#112233',
        ['files.catbox.moe'],
      ),
    );
    expect(doc.querySelector('p')?.textContent).toBe('Цвет');
    expect(doc.querySelector('audio[controls]') !== null).toBe(true);
    expect(doc.querySelector('video[muted][controls]') !== null).toBe(true);
    const policy = doc
      .querySelector('meta[http-equiv]')
      ?.getAttribute('content');
    expect(policy).toContain("script-src 'none'");
    expect(policy).toContain('media-src data: https://files.catbox.moe');
    expect(policy).not.toContain('example.invalid');
  });

  it('does not accept malformed server host entries or background text as policy', () => {
    const doc = parse(
      homepageDocument('Страница', 'not-a-color', [
        'files.catbox.moe',
        'bad host',
      ]),
    );
    expect(
      doc.querySelector('meta[http-equiv]')?.getAttribute('content'),
    ).not.toContain('bad host');
    expect(doc.querySelector('style')?.textContent).toContain('#000080');
  });

  it('handles empty input', () => {
    const doc = parse(homepageDocument(null, null));
    expect(doc.body.textContent).toBe('');
  });
});

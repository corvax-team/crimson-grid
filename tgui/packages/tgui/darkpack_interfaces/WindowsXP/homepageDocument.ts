import DOMPurify from 'dompurify';

// SECURITY_FIXES: page styles belong inside an opaque-origin sandbox, not the TGUI document.
export function homepageDocument(
  html: unknown,
  bg: unknown,
  allowedHosts: string[] = [],
  purifier: Pick<typeof DOMPurify, 'sanitize'> = DOMPurify,
) {
  const hosts = allowedHosts
    .filter((host) => /^[a-z0-9]+(?:[.-][a-z0-9]+)*$/i.test(host))
    .map((host) => `https://${host}`)
    .join(' ');
  const clean = purifier.sanitize(String(html ?? ''), {
    FORCE_BODY: true,
    FORBID_TAGS: [
      'script',
      'noscript',
      'xmp',
      'iframe',
      'frame',
      'frameset',
      'object',
      'embed',
      'applet',
      'link',
      'meta',
      'base',
      'form',
      'input',
      'button',
      'textarea',
      'select',
      'a',
      'area',
      'map',
      'svg',
      'math',
    ],
    FORBID_ATTR: ['href', 'action', 'formaction', 'srcdoc'],
  });
  const background =
    typeof bg === 'string' && /^#[0-9a-f]{6}$/i.test(bg) ? bg : '#000080';
  // CSS and media remain supported. CSP limits remote resources to the project's approved hosts.
  // No allow-scripts/allow-same-origin/allow-popups on the embedding iframe.
  const policy = `default-src 'none'; script-src 'none'; style-src 'unsafe-inline'; img-src data: ${hosts}; media-src data: ${hosts}; font-src ${hosts}; connect-src 'none'; frame-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'`;
  return `<!doctype html><html><head><meta charset="utf-8"><meta http-equiv="Content-Security-Policy" content="${policy}"><style>body{background:${background};color:white;margin:8px;font-family:"Times New Roman",serif}</style></head><body>${clean}</body></html>`;
}

'use strict';
/** Turns media/index.html into webview HTML (CSP + nonce + webview URIs). Free of the VS Code API for tests. */
function html(source, { cspSource, nonce, uri }) {
  const csp = `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src ${cspSource}; script-src 'nonce-${nonce}';">`;
  return source
    .replace('<meta charset="utf-8">', `<meta charset="utf-8">\n${csp}`)
    .replace('href="style.css"', `href="${uri('style.css')}"`)
    .replace('<script src="core.js">', `<script nonce="${nonce}" src="${uri('core.js')}">`)
    .replace('<script src="app.js">', `<script nonce="${nonce}" src="${uri('app.js')}">`);
}
module.exports = { html };

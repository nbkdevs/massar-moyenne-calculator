const test = require('node:test');
const assert = require('node:assert');
const r = require('../lib/report');
const p = require('../lib/panel');
const fs = require('fs');

test('markdown reports', () => {
  const items = r.parseItems('14:7, 12,5:5; 9:3 16:2');
  assert.deepStrictEqual(items, [['14', '7'], ['12.5', '5'], ['9', '3'], ['16', '2']]);
  assert.match(r.averageMarkdown(items), /\*\*12\.91\*\*/);
  assert.match(r.bacMarkdown(11, 13.5, 15), /\*\*12\.63\*\*/);
  assert.throws(() => r.parseItems(''));
});
test('webview html has csp and nonces', () => {
  const h = p.html(fs.readFileSync(__dirname + '/../media/index.html', 'utf8'), { cspSource: 'vscode-resource:', nonce: 'abc', uri: (f) => 'vscode-resource:/' + f });
  assert.match(h, /Content-Security-Policy/);
  assert.match(h, /<script nonce="abc" src="vscode-resource:\/core.js">/);
  assert.match(h, /<script nonce="abc" src="vscode-resource:\/app.js">/);
  assert.doesNotMatch(h, /https?:\/\//);
});

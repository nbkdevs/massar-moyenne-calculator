'use strict';
const test = require('node:test');
const assert = require('node:assert');
const { createServer } = require('../server.js');

async function withServer(fn) {
  const s = createServer().listen(0);
  await new Promise((r) => s.once('listening', r));
  try { await fn(`http://127.0.0.1:${s.address().port}`); } finally { s.close(); }
}
const get = async (u) => (await fetch(u)).json();

test('api', () => withServer(async (b) => {
  assert.strictEqual((await get(`${b}/api/average?grades=14:7,12.5:5,9:3,16:2`)).average, 12.91);
  assert.strictEqual((await get(`${b}/api/subject?marks=12,15.5,9`)).average, 12.17);
  const bac = await get(`${b}/api/bac?national=11&regional=13.5&continuous=15`);
  assert.deepStrictEqual([bac.average, bac.mention.key], [12.63, 'assez_bien']);
  assert.deepStrictEqual(await get(`${b}/api/need?regional=8.5&continuous=12`), { target: 10, value: 9.75, status: 'reachable' });
  assert.strictEqual((await get(`${b}/api/code?value=g123456789`)).normalized, 'G123456789');
  assert.strictEqual((await get(`${b}/api/next-break?date=2026-12-07`)).result.key, 'break-2');
  assert.strictEqual((await get(`${b}/api/calendar`)).entries.length, 12);
}));
test('errors and static', () => withServer(async (b) => {
  assert.strictEqual((await fetch(`${b}/api/bac?national=25&regional=1&continuous=1`)).status, 400);
  assert.strictEqual((await fetch(`${b}/api/average`)).status, 400);
  assert.strictEqual((await fetch(`${b}/api/nope`)).status, 404);
  assert.strictEqual((await fetch(`${b}/../server.js`)).status, 404);
  const page = await (await fetch(`${b}/`)).text();
  assert.match(page, /حاسبة المعدل/);
  assert.match(page, /href="https:\/\/waliyemassar\.com\/">massar</);
  assert.match(await (await fetch(`${b}/core.js`)).text(), /MassarMoyenne/);
}));

const test = require('node:test');
const assert = require('node:assert');
const { spawn } = require('node:child_process');
const { handle } = require('../server.js');

test('tools', () => {
  assert.strictEqual(handle({ id: 1, method: 'tools/list' }).result.tools.length, 5);
  const call = (name, args) => JSON.parse(handle({ id: 2, method: 'tools/call', params: { name, arguments: args } }).result.content[0].text);
  assert.strictEqual(call('weighted_average', { subjects: [{ grade: 14, coef: 7 }, { grade: 12.5, coef: 5 }, { grade: 9, coef: 3 }, { grade: 16, coef: 2 }] }).average, 12.91);
  assert.strictEqual(call('bac_average', { national: 11, regional: 13.5, continuous: 15 }).average, 12.63);
  assert.deepStrictEqual(call('required_national', { regional: 8.5, continuous: 12 }), { value: 9.75, status: 'reachable' });
  assert.strictEqual(call('check_student_code', { code: 'g123456789' }).valid, true);
  assert.strictEqual(call('school_calendar', { date: '2026-12-07' }).result.key, 'break-2');
  assert.strictEqual(handle({ id: 3, method: 'tools/call', params: { name: 'bac_average', arguments: { national: 30, regional: 1, continuous: 1 } } }).result.isError, true);
});
test('stdio round trip', async () => {
  const p = spawn(process.execPath, [__dirname + '/../server.js']);
  let out = '';
  p.stdout.on('data', (d) => { out += d; });
  p.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'initialize', params: { protocolVersion: '2025-06-18' } }) + '\n');
  p.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
  p.stdin.end(JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'tools/list' }) + '\n');
  await new Promise((r) => p.on('close', r));
  const lines = out.trim().split('\n').map((l) => JSON.parse(l));
  assert.strictEqual(lines.length, 2);
  assert.strictEqual(lines[0].result.serverInfo.name, 'massar-moyenne');
  assert.strictEqual(lines[1].result.tools.length, 5);
});

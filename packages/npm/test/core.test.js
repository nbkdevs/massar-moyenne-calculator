const test = require('node:test');
const assert = require('node:assert');
const m = require('../lib/index.js');

test('averages', () => {
  assert.strictEqual(m.subjectAverage([12, 15.5, 9]), 12.17);
  assert.strictEqual(m.weightedAverage([[14, 7], [12.5, 5], [9, 3], [16, 2]]), 12.91);
  assert.strictEqual(m.weightedAverage([{ grade: '14,5', coef: 2 }]), 14.5);
  assert.strictEqual(m.yearAverage(11.25, 13.5), 12.38);
  assert.strictEqual(m.bacAverage(11, 13.5, 15), 12.63);
});
test('required national', () => {
  assert.deepStrictEqual(m.requiredNational(10, 8.5, 12), { value: 9.75, status: 'reachable' });
  assert.deepStrictEqual(m.requiredNational(12, 16, 17), { value: 7.5, status: 'reachable' });
  assert.deepStrictEqual(m.requiredNational(10, 19, 20), { value: 0.5, status: 'reachable' });
  assert.deepStrictEqual(m.requiredNational(8, 20, 20), { value: 0, status: 'secured' });
  assert.deepStrictEqual(m.requiredNational(18, 10, 10), { value: 26, status: 'impossible' });
  assert.strictEqual(m.requiredNational(undefined, 8.5, 12).value, 9.75);
});
test('mentions', () => {
  assert.strictEqual(m.mention(9.99).key, 'ajourne');
  assert.strictEqual(m.mention(12).key, 'assez_bien');
  assert.strictEqual(m.mention(16).ar, 'حسن جدا');
});
test('massar code', () => {
  const r = m.checkMassarCode(' g123456789@taalim.ma ');
  assert.deepStrictEqual(r, { normalized: 'G123456789', valid: true, problems: ['has_spaces', 'has_domain', 'lowercase'] });
  assert.deepStrictEqual(m.checkMassarCode('G12345').problems, ['wrong_length']);
  assert.strictEqual(m.checkMassarCode('1234567890').valid, false);
  assert.deepStrictEqual(m.checkMassarCode('').problems, ['empty']);
});
test('calendar', () => {
  assert.strictEqual(m.nextBreak('2026-12-07').key, 'break-2');
  assert.strictEqual(m.nextBreak('2026-12-07').status, 'current');
  assert.strictEqual(m.nextBreak('2026-12-14').key, 'new-year');
  assert.strictEqual(m.nextBreak('2027-06-01'), null);
});
test('errors', () => {
  assert.throws(() => m.subjectAverage([]));
  assert.throws(() => m.subjectAverage([21]));
  assert.throws(() => m.weightedAverage([[10, 0]]));
  assert.throws(() => m.bacAverage(NaN, 1, 1));
});
test('cli', () => {
  const { main } = require('../bin/cli.js');
  assert.match(main(['bac', '11', '13.5', '15']), /12\.63\/20/);
  assert.match(main(['need', '8.5', '12']), /9\.75\/20/);
  assert.match(main(['code', 'g123456789']), /Format OK: G123456789/);
  assert.match(main(['weighted', '14:7', '12.5:5', '9:3', '16:2']), /12\.91/);
});

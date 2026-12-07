#!/usr/bin/env node
'use strict';
const m = require('../lib/index.js');

const HELP = `massar-moyenne: unofficial Moroccan grade (moyenne) calculator. Offline.

Usage:
  massar-moyenne subject 12 15.5 9            mean of one subject's tests
  massar-moyenne weighted 14:7 12.5:5 9:3     weighted average, grade:coefficient
  massar-moyenne year 11.25 13.5              annual average from two semesters
  massar-moyenne bac 11 13.5 15               bac average: national regional continuous
  massar-moyenne need 8.5 12 [--target 12]    national-exam average you still need
  massar-moyenne mention 14.2                 mention for an average
  massar-moyenne code G123456789              check a Code Massar format (never sent anywhere)
  massar-moyenne holidays [YYYY-MM-DD]        current or next school break 2026-2027

Not affiliated with the Ministry of National Education. Never type a password here.`;

function fmt(n) { return n.toFixed(2) + '/20'; }
function mentionLine(avg) { const x = m.mention(avg); return `${x.fr} | ${x.ar} | ${x.en}`; }

function main(argv) {
  const [cmd, ...rest] = argv;
  let target = 10;
  const ti = rest.indexOf('--target');
  if (ti >= 0) { target = Number(rest[ti + 1]); rest.splice(ti, 2); }
  switch (cmd) {
    case 'subject': { const a = m.subjectAverage(rest); return `Subject average: ${fmt(a)}`; }
    case 'weighted': {
      const items = rest.map((s) => { const [g, c] = s.split(':'); return [g, c === undefined ? 1 : c]; });
      const a = m.weightedAverage(items);
      return `Weighted average: ${fmt(a)}\nMention: ${mentionLine(a)}`;
    }
    case 'year': { const a = m.yearAverage(rest[0], rest[1]); return `Annual average: ${fmt(a)}\nMention: ${mentionLine(a)}`; }
    case 'bac': {
      const a = m.bacAverage(rest[0], rest[1], rest[2]);
      return `Bac average (50% national + 25% regional + 25% continuous): ${fmt(a)}\nMention: ${mentionLine(a)}`;
    }
    case 'need': {
      const r = m.requiredNational(target, rest[0], rest[1]);
      if (r.status === 'secured') return `Target ${target}/20 is already secured by the regional and continuous marks.`;
      if (r.status === 'impossible') return `Target ${target}/20 needs ${fmt(r.value)} on the national exam: not reachable.`;
      return `To reach ${target}/20 you need at least ${fmt(r.value)} on the national exam.`;
    }
    case 'mention': return mentionLine(rest[0]);
    case 'code': {
      const r = m.checkMassarCode(rest.join(' '));
      return `${r.valid ? 'Format OK' : 'Format not valid'}: ${r.normalized || '(empty)'}` +
        (r.problems.length ? `\nNotes: ${r.problems.join(', ')}` : '') +
        '\nFormat check only; it cannot tell whether a code exists.';
    }
    case 'holidays': {
      const b = m.nextBreak(rest[0]);
      if (!b) return 'No more breaks in the 2026-2027 calendar.';
      return `${b.status === 'current' ? 'Now' : 'Next'}: ${b.fr} | ${b.ar} (${b.start} to ${b.end})`;
    }
    default: return HELP;
  }
}

if (require.main === module) {
  try { console.log(main(process.argv.slice(2))); }
  catch (e) { console.error('Error: ' + e.message); process.exit(1); }
}
module.exports = { main };

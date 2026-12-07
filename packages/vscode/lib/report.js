'use strict';
/** Markdown reports built on the shared core. */
const m = require('../media/core.js');

function parseItems(text) {
  const parts = String(text).split(/[;\n]|,\s+|\s+/).map((s) => s.trim()).filter(Boolean);
  if (!parts.length) throw new RangeError('enter at least one grade, e.g. 14:7, 12.5:5');
  return parts.map((p) => {
    const [g, c] = p.split(':').map((s) => s.trim());
    return [g.replace(',', '.'), c === undefined ? 1 : c.replace(',', '.')];
  });
}

function averageMarkdown(items, names) {
  const avg = m.weightedAverage(items);
  const men = m.mention(avg);
  const rows = items.map((it, i) => `| ${(names && names[i]) || `Subject ${i + 1}`} | ${Number(it[0]).toFixed(2)} | ${it[1]} |`);
  return ['| Subject | Grade /20 | Coef. |', '|---|---:|---:|', ...rows, `| **Average** | **${avg.toFixed(2)}** | |`, '',
    `Mention: ${men.fr} (${men.ar})`, ''].join('\n');
}

function bacMarkdown(n, r, c) {
  const avg = m.bacAverage(n, r, c);
  const men = m.mention(avg);
  return ['| Part | Weight | Grade /20 |', '|---|---:|---:|', `| National exam | 50% | ${Number(n).toFixed(2)} |`,
    `| Regional exam | 25% | ${Number(r).toFixed(2)} |`, `| Continuous assessment | 25% | ${Number(c).toFixed(2)} |`,
    `| **Bac average** | | **${avg.toFixed(2)}** |`, '', `Mention: ${men.fr} (${men.ar})`, ''].join('\n');
}

module.exports = { parseItems, averageMarkdown, bacMarkdown };

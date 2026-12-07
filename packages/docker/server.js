'use strict';
// Unofficial Moroccan grade calculator API + page. No dependencies, no outbound requests, nothing stored.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
let m;
try { m = require('massar-moyenne'); } catch { m = require('../npm/lib'); } // repo checkout fallback

const PUBLIC = path.join(__dirname, 'public');
const TYPES = { '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8' };
const HELP = 'Try /api/average?grades=14:7,12.5:5,9:3, /api/subject?marks=12,15.5,9, /api/bac?national=11&regional=13.5&continuous=15, '
  + '/api/need?regional=8.5&continuous=12&target=10, /api/mention?average=14.2, /api/code?value=G123456789, /api/calendar, /api/next-break?date=2026-12-07';

function staticFile(p) {
  const rel = p === '/' ? 'index.html' : p.slice(1);
  const full = path.normalize(path.join(PUBLIC, rel));
  if (!full.startsWith(PUBLIC + path.sep) || !TYPES[path.extname(full)] || !fs.existsSync(full)) return null;
  return { type: TYPES[path.extname(full)], body: fs.readFileSync(full) };
}

function req(sp, key) {
  if (!sp.has(key)) throw new RangeError(`${key} is required. ${HELP}`);
  return sp.get(key);
}

const routes = {
  '/api/subject': (sp) => ({ average: m.subjectAverage(req(sp, 'marks').split(',')) }),
  '/api/average': (sp) => {
    const items = req(sp, 'grades').split(',').map((s) => { const [g, c] = s.split(':'); return [g, c === undefined ? 1 : c]; });
    const average = m.weightedAverage(items);
    return { average, mention: m.mention(average) };
  },
  '/api/year': (sp) => { const average = m.yearAverage(req(sp, 's1'), req(sp, 's2')); return { average, mention: m.mention(average) }; },
  '/api/bac': (sp) => {
    const average = m.bacAverage(req(sp, 'national'), req(sp, 'regional'), req(sp, 'continuous'));
    return { average, mention: m.mention(average), formula: '50% national + 25% regional + 25% continuous' };
  },
  '/api/need': (sp) => Object.assign({ target: Number(sp.get('target') || 10) },
    m.requiredNational(sp.get('target') || 10, req(sp, 'regional'), req(sp, 'continuous'))),
  '/api/mention': (sp) => m.mention(req(sp, 'average')),
  '/api/code': (sp) => Object.assign(m.checkMassarCode(req(sp, 'value')), { note: 'Format check only. Never send a password.' }),
  '/api/calendar': () => ({ year: '2026-2027', entries: m.CALENDAR }),
  '/api/next-break': (sp) => ({ result: m.nextBreak(sp.get('date') || undefined) }),
};

function handle(rq, res) {
  const url = new URL(rq.url, 'http://x');
  const send = (code, body) => {
    res.writeHead(code, { 'content-type': 'application/json; charset=utf-8', 'access-control-allow-origin': '*', 'cache-control': 'no-store' });
    return res.end(JSON.stringify(body, null, 2));
  };
  try {
    if (url.pathname === '/healthz') return send(200, { ok: true });
    if (!url.pathname.startsWith('/api/')) {
      const f = staticFile(url.pathname);
      if (!f) return send(404, { error: `Not found. ${HELP}` });
      res.writeHead(200, { 'content-type': f.type });
      return res.end(f.body);
    }
    const r = routes[url.pathname];
    if (!r) return send(404, { error: HELP });
    return send(200, r(url.searchParams));
  } catch (e) {
    return send(400, { error: e.message });
  }
}

function createServer() { return http.createServer(handle); }

if (require.main === module) {
  const port = Number(process.env.PORT) || 8080;
  createServer().listen(port, () => console.log(`massar-moyenne listening on :${port}`));
}

module.exports = { createServer };

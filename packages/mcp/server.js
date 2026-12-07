#!/usr/bin/env node
'use strict';
// Minimal MCP server (stdio, JSON-RPC 2.0, newline-delimited) exposing the Moroccan grade calculator.
// No dependencies, no network, nothing stored. Unofficial; never asks for passwords.
const readline = require('node:readline');
let m;
try { m = require('massar-moyenne'); } catch { m = require('../npm/lib/index.js'); }

const grade = { type: 'number', minimum: 0, maximum: 20 };
const TOOLS = [
  { name: 'weighted_average', description: 'Weighted average (moyenne) out of 20 from grades and coefficients, with the mention.',
    inputSchema: { type: 'object', required: ['subjects'], properties: { subjects: { type: 'array', minItems: 1,
      items: { type: 'object', required: ['grade'], properties: { name: { type: 'string' }, grade, coef: { type: 'number', exclusiveMinimum: 0, default: 1 } } } } } },
    run: (a) => { const v = m.weightedAverage(a.subjects.map((s) => [s.grade, s.coef == null ? 1 : s.coef])); return { average: v, mention: m.mention(v) }; } },
  { name: 'bac_average', description: 'Moroccan baccalaureate average: 50% national exam + 25% regional exam + 25% continuous assessment.',
    inputSchema: { type: 'object', required: ['national', 'regional', 'continuous'], properties: { national: grade, regional: grade, continuous: grade } },
    run: (a) => { const v = m.bacAverage(a.national, a.regional, a.continuous); return { average: v, mention: m.mention(v) }; } },
  { name: 'required_national', description: 'Smallest national-exam average needed to reach a target bac average (default 10).',
    inputSchema: { type: 'object', required: ['regional', 'continuous'], properties: { target: Object.assign({ default: 10 }, grade), regional: grade, continuous: grade } },
    run: (a) => m.requiredNational(a.target == null ? 10 : a.target, a.regional, a.continuous) },
  { name: 'check_student_code', description: 'Offline format check of a Code Massar (one letter + 9 digits). Format only; never send passwords.',
    inputSchema: { type: 'object', required: ['code'], properties: { code: { type: 'string' } } },
    run: (a) => m.checkMassarCode(a.code) },
  { name: 'school_calendar', description: 'Moroccan 2026-2027 school breaks and national holidays; optional date returns the current or next break.',
    inputSchema: { type: 'object', properties: { date: { type: 'string', pattern: '^\\d{4}-\\d{2}-\\d{2}$' } } },
    run: (a) => (a.date ? { result: m.nextBreak(a.date) } : { entries: m.CALENDAR }) },
];

function handle(msg) {
  const { id, method, params } = msg;
  const ok = (result) => ({ jsonrpc: '2.0', id, result });
  const err = (code, message) => ({ jsonrpc: '2.0', id, error: { code, message } });
  switch (method) {
    case 'initialize':
      return ok({ protocolVersion: (params && params.protocolVersion) || '2025-06-18', capabilities: { tools: {} },
        serverInfo: { name: 'massar-moyenne', version: '1.0.0' } });
    case 'tools/list':
      return ok({ tools: TOOLS.map(({ name, description, inputSchema }) => ({ name, description, inputSchema })) });
    case 'tools/call': {
      const t = TOOLS.find((x) => x.name === (params && params.name));
      if (!t) return err(-32602, 'unknown tool');
      try {
        return ok({ content: [{ type: 'text', text: JSON.stringify(t.run((params && params.arguments) || {}), null, 2) }] });
      } catch (e) {
        return ok({ isError: true, content: [{ type: 'text', text: e.message }] });
      }
    }
    case 'ping': return ok({});
    default:
      return id === undefined ? null : err(-32601, 'method not found');
  }
}

if (require.main === module) {
  const rl = readline.createInterface({ input: process.stdin });
  rl.on('line', (line) => {
    if (!line.trim()) return;
    let msg;
    try { msg = JSON.parse(line); } catch { return process.stdout.write(JSON.stringify({ jsonrpc: '2.0', id: null, error: { code: -32700, message: 'parse error' } }) + '\n'); }
    const r = handle(msg);
    if (r) process.stdout.write(JSON.stringify(r) + '\n');
  });
}
module.exports = { handle, TOOLS };

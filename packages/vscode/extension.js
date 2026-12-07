'use strict';
const vscode = require('vscode');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const report = require('./lib/report');
const panel = require('./lib/panel');

async function insert(md) {
  let editor = vscode.window.activeTextEditor;
  if (!editor) {
    const doc = await vscode.workspace.openTextDocument({ language: 'markdown', content: '' });
    editor = await vscode.window.showTextDocument(doc);
  }
  await editor.edit((e) => { for (const s of editor.selections) e.replace(s, md); });
}

const grade = (t) => { const v = Number(String(t).replace(',', '.')); return t !== '' && v >= 0 && v <= 20 ? null : 'Enter a grade between 0 and 20'; };

async function insertAverage() {
  const text = await vscode.window.showInputBox({
    title: 'Moyenne Calculator', prompt: 'Grades with coefficients, grade:coef separated by commas (e.g. 14:7, 12.5:5, 9:3)',
    value: '14:7, 12.5:5, 9:3, 16:2',
    validateInput: (t) => { try { report.averageMarkdown(report.parseItems(t)); return null; } catch (e) { return e.message; } },
  });
  if (text === undefined) return;
  await insert(report.averageMarkdown(report.parseItems(text)));
}

async function insertBac() {
  const ask = (prompt) => vscode.window.showInputBox({ title: 'Bac average', prompt, validateInput: grade });
  const n = await ask('National exam average /20 (50%)'); if (n === undefined) return;
  const r = await ask('Regional exam average /20 (25%)'); if (r === undefined) return;
  const c = await ask('Continuous assessment average /20 (25%)'); if (c === undefined) return;
  await insert(report.bacMarkdown(n.replace(',', '.'), r.replace(',', '.'), c.replace(',', '.')));
}

let current;
function open(context) {
  if (current) { current.reveal(); return; }
  const media = vscode.Uri.joinPath(context.extensionUri, 'media');
  const p = vscode.window.createWebviewPanel('moyenneCalculator', 'Moyenne Calculator', vscode.ViewColumn.Active,
    { enableScripts: true, localResourceRoots: [media] });
  current = p;
  p.iconPath = vscode.Uri.joinPath(context.extensionUri, 'icon.png');
  const src = fs.readFileSync(path.join(context.extensionPath, 'media', 'index.html'), 'utf8');
  p.webview.html = panel.html(src, {
    cspSource: p.webview.cspSource,
    nonce: crypto.randomBytes(16).toString('hex'),
    uri: (f) => p.webview.asWebviewUri(vscode.Uri.joinPath(media, f)).toString(),
  });
  p.onDidDispose(() => { current = undefined; }, undefined, context.subscriptions);
}

function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand('moyenneCalculator.open', () => open(context)),
    vscode.commands.registerCommand('moyenneCalculator.insertAverage', () => insertAverage().catch((e) => vscode.window.showErrorMessage(e.message))),
    vscode.commands.registerCommand('moyenneCalculator.insertBac', () => insertBac().catch((e) => vscode.window.showErrorMessage(e.message)))
  );
}
function deactivate() {}
module.exports = { activate, deactivate };

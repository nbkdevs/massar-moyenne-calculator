#!/usr/bin/env python3
"""Build every web copy of the calculator from web/ (one source).

Outputs
  packages/hf-space/        static Space (site link: dofollow main keyword)
  packages/docker/public/   page served by the Docker image (site link: main keyword)
  packages/vscode/media/    webview assets (no link inside the webview)
  listings/html/            single-file offline HTML (site link: main keyword)
  extensions/{chrome,edge,firefox}/  popup, zero permissions, no brand/site names, then zipped to extensions/dist/
Run: python3 tools/build_web.py
"""
from __future__ import annotations

import json
import re
import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WEB = ROOT / "web"
SITE = "https://waliyemassar.com/"
EXT_VERSION = "1.0.0"
EXT_SLUG = "moyenne-bac-calculator"
FORBIDDEN = ("massar", "مسار", "waliye", "moutamadris", "taalim.ma")


def core_js() -> str:
    return (ROOT / "packages/npm/lib/index.js").read_text()


def page(link_html: str) -> str:
    return (WEB / "index.html").read_text().replace("<!--SITE-LINK-->", link_html)


def copy_web(dest: Path, link_html: str) -> None:
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "index.html").write_text(page(link_html))
    shutil.copy(WEB / "style.css", dest / "style.css")
    shutil.copy(WEB / "app.js", dest / "app.js")
    (dest / "core.js").write_text(core_js())


def single_file(link_html: str) -> str:
    html = page(link_html)
    css = (WEB / "style.css").read_text()
    html = html.replace('<link rel="stylesheet" href="style.css">', f"<style>\n{css}</style>")
    html = html.replace('<script src="core.js"></script>', f"<script>\n{core_js()}</script>")
    html = html.replace('<script src="app.js"></script>', f"<script>\n{(WEB / 'app.js').read_text()}</script>")
    return html


def neutral(text: str) -> str:
    """Remove the platform/brand names from the extension copy (store rule: no brand names)."""
    text = re.sub(r"/\*! massar-moyenne[^*]*\*/\n", "", text)
    text = text.replace("MassarMoyenne", "MoyenneCore").replace("checkMassarCode", "checkStudentCode")
    text = text.replace("normalizeMassarCode", "normalizeStudentCode")
    text = text.replace("رمز مسار", "رمز التلميذ").replace("Code Massar", "Code élève")
    text = text.replace("حُذف @taalim.ma", "حُذف النطاق").replace("@taalim.ma retiré", "domaine retiré")
    text = text.replace("@taalim.ma removed", "domain removed")
    text = text.replace(r"/@taalim\.ma$/i", r"/@[a-z0-9.-]+\.ma$/i").replace(r"/@taalim\.ma\s*$/i", r"/@[a-z0-9.-]+\.ma\s*$/i")
    return text


def manifest(browser: str) -> dict:
    m = {
        "manifest_version": 3,
        "name": "Moyenne & Bac Calculator (Maroc)",
        "short_name": "Moyenne Calc",
        "version": EXT_VERSION,
        "description": "Moroccan grade average out of 20, bac average 50/25/25, national-exam mark needed, mentions and school breaks. Offline.",
        "action": {"default_popup": "popup.html", "default_title": "Moyenne & Bac Calculator",
                   "default_icon": {s: f"icons/icon{s}.png" for s in ("16", "32", "48", "128")}},
        "icons": {s: f"icons/icon{s}.png" for s in ("16", "32", "48", "128")},
        "permissions": [],
    }
    if browser == "firefox":
        m["browser_specific_settings"] = {"gecko": {
            "id": f"{EXT_SLUG}@nbkdevs", "strict_min_version": "142.0",
            "data_collection_permissions": {"required": ["none"]}}}
    return m


def build_extension(browser: str) -> Path:
    dest = ROOT / "extensions" / browser
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    html = neutral(page("")).replace("<title>Moyenne Calculator · حاسبة المعدل</title>", "<title>Moyenne & Bac Calculator</title>")
    html = html.replace("<body>", '<body class="popup">')
    (dest / "popup.html").write_text(html)
    (dest / "style.css").write_text((WEB / "style.css").read_text() + "body.popup main{width:420px;padding:12px}\n")
    (dest / "app.js").write_text(neutral((WEB / "app.js").read_text()))
    (dest / "core.js").write_text(neutral(core_js()))
    shutil.copytree(ROOT / "extensions/icons", dest / "icons")
    (dest / "manifest.json").write_text(json.dumps(manifest(browser), indent=2, ensure_ascii=False) + "\n")
    # checks
    m = json.loads((dest / "manifest.json").read_text())
    assert m["permissions"] == [] and "host_permissions" not in m and "content_scripts" not in m
    assert len(m["description"]) <= 132, len(m["description"])
    blob = json.dumps(m, ensure_ascii=False).lower()
    for f in dest.rglob("*"):
        if f.suffix in (".html", ".js", ".css"):
            t = f.read_text()
            assert "http://" not in t and "https://" not in t, f"{f}: no external links/loads"
            blob += t.lower()
    assert "<script>" not in html and "onclick=" not in html
    for w in FORBIDDEN:
        assert w not in blob, f"{browser}: forbidden word {w}"
    out = ROOT / "extensions/dist" / f"{EXT_SLUG}-{browser}-{EXT_VERSION}.zip"
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(dest.rglob("*")):
            if f.is_file():
                z.write(f, f.relative_to(dest).as_posix())
    return out


def main() -> None:
    copy_web(ROOT / "packages/hf-space",
             f'<p>دليل منصة مسار وتسجيل الدخول الرسمي: <a href="{SITE}">Massar Service</a></p>')
    copy_web(ROOT / "packages/docker/public",
             f'<p>Guides for parents and students: <a href="{SITE}">massar</a></p>')
    copy_web(ROOT / "packages/vscode/media", "")
    (ROOT / "listings/html").mkdir(parents=True, exist_ok=True)
    (ROOT / "listings/html/moyenne-calculator.html").write_text(
        single_file(f'<p>Massar guides (login, results, calendar): <a href="{SITE}">Massar Service</a></p>'))
    for b in ("chrome", "edge", "firefox"):
        p = build_extension(b)
        print(f"{b}: {p.relative_to(ROOT)} ({p.stat().st_size} bytes)")
    print("web copies written")


if __name__ == "__main__":
    main()

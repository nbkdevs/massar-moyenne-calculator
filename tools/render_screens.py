"""Headless Chrome shots of the extension popup (5 tabs) and the web calculator, then store frames:
extension screenshots 1280x800 + 640x400, promo tile 440x280, Edge logo 300x300 (from make_icons),
app feature graphic 1024x500, web calculator 1280x800, phone screenshots copied from raw/.
Run: python3 tools/render_screens.py  (after tools/build_web.py and the Flutter screenshot test)"""
import os
import shutil
import subprocess
import tempfile

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
G = os.path.join(ROOT, "store-graphics")
CHROME = "/opt/google/chrome/chrome"
FONT = "/usr/share/fonts/truetype/sand-box/google/Roboto/Roboto-VariableFont_wdth,wght.ttf"
FONT_AR = "/usr/share/fonts/truetype/sand-box/google/Noto Sans Arabic/NotoSansArabic-VariableFont_wdth,wght.ttf"
GREEN, GREEN_D, CREAM, INK = (15, 122, 92), (10, 80, 60), (248, 243, 230), (23, 50, 43)


def shot(url, out, w, h, scale=2):
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-sandbox", "--hide-scrollbars",
                    f"--force-device-scale-factor={scale}", f"--window-size={w},{h}",
                    f"--screenshot={out}", "--virtual-time-budget=2000", url],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def font(size, ar=False):
    return ImageFont.truetype(FONT_AR if ar else FONT, size)


def frame(popup, title, sub, out_big, out_small):
    W, H = 1280, 800
    img = Image.new("RGB", (W, H), CREAM)
    d = ImageDraw.Draw(img)
    for i in range(0, W + H, 64):
        d.line([(i, 0), (i - H, H)], fill=(238, 232, 214), width=18)
    d.text((70, 120), title, font=font(44), fill=INK)
    y = 200
    for line in sub:
        d.text((70, y), line, font=font(28), fill=(70, 95, 88))
        y += 44
    p = popup.copy()
    p.thumbnail((500, 700), Image.LANCZOS)
    x, yy = W - p.width - 80, (H - p.height) // 2
    sh = Image.new("RGBA", (p.width + 40, p.height + 40), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([20, 24, p.width + 20, p.height + 24], radius=18, fill=(0, 0, 0, 60))
    img.paste(sh, (x - 20, yy - 20), sh)
    img.paste(p, (x, yy))
    img.save(out_big)
    img.resize((640, 400), Image.LANCZOS).save(out_small)


def main():
    tmp = tempfile.mkdtemp()
    ext = os.path.join(ROOT, "extensions", "chrome")
    shutil.copytree(ext, tmp, dirs_exist_ok=True)
    shots = {}
    for tab, lang in (("pAvg", "ar"), ("pBac", "fr"), ("pNeed", "fr"), ("pCode", "en"), ("pCal", "ar")):
        # language is read from localStorage; seed it with a tiny wrapper page copy
        html = open(os.path.join(tmp, "popup.html")).read()
        page = os.path.join(tmp, f"shot-{tab}.html")
        open(page, "w").write(html.replace('<script src="core.js">', f'<script src="seed-{lang}.js"></script><script src="core.js">'))
        open(os.path.join(tmp, f"seed-{lang}.js"), "w").write(f"localStorage.setItem('mm.lang','{lang}');")
        out = os.path.join(tmp, f"{tab}.png")
        shot(f"file://{page}?demo=1&tab={tab}", out, 444, 620)
        im = Image.open(out).convert("RGB")
        bbox = Image.eval(im.convert("L"), lambda v: 255 if v < 244 else 0).getbbox()
        shots[tab] = im.crop((0, 0, im.width, min(im.height, (bbox[3] + 24) if bbox else im.height)))
    frame(shots["pAvg"], "Grade average out of 20", ["Subjects with coefficients,", "average and mention in one place.", "Arabic, French and English."],
          f"{G}/extension-screenshot-1-average-1280x800.png", f"{G}/extension-screenshot-1-average-640x400.png")
    frame(shots["pBac"], "Bac average 50 / 25 / 25", ["National exam 50%, regional 25%,", "continuous assessment 25%."],
          f"{G}/extension-screenshot-2-bac-1280x800.png", f"{G}/extension-screenshot-2-bac-640x400.png")
    frame(shots["pNeed"], "Mark needed on the national", ["Enter regional and continuous marks", "and a target average."],
          f"{G}/extension-screenshot-3-needed-1280x800.png", f"{G}/extension-screenshot-3-needed-640x400.png")
    frame(shots["pCode"], "Student code check", ["Catches spaces, lower case and", "a pasted domain. Offline only."],
          f"{G}/extension-screenshot-4-code-1280x800.png", f"{G}/extension-screenshot-4-code-640x400.png")
    frame(shots["pCal"], "School breaks 2026-2027", ["Current or next break highlighted,", "national holidays included."],
          f"{G}/extension-screenshot-5-breaks-1280x800.png", f"{G}/extension-screenshot-5-breaks-640x400.png")
    # promo tile 440x280
    t = Image.new("RGB", (440, 280), GREEN)
    d = ImageDraw.Draw(t)
    icon = Image.open(f"{G}/icon-1024.png").resize((120, 120), Image.LANCZOS)
    t.paste(icon, (24, 80), icon)
    d.text((164, 92), "Moyenne & Bac", font=font(34), fill=CREAM)
    d.text((164, 140), "Grade calculator", font=font(24), fill=(210, 240, 228))
    d.text((164, 176), "Offline · AR / FR / EN", font=font(18), fill=(210, 240, 228))
    t.save(f"{G}/extension-promo-440x280.png")
    # marquee 1400x560
    mq = Image.new("RGB", (1400, 560), GREEN)
    d = ImageDraw.Draw(mq)
    mq.paste(Image.open(f"{G}/icon-1024.png").resize((260, 260), Image.LANCZOS), (90, 150), Image.open(f"{G}/icon-1024.png").resize((260, 260), Image.LANCZOS))
    d.text((400, 170), "Moyenne & Bac Calculator", font=font(64), fill=CREAM)
    d.text((400, 260), "Grade average, bac 50/25/25 and the mark you need", font=font(32), fill=(210, 240, 228))
    d.text((400, 310), "Offline · Arabic, French, English", font=font(28), fill=(210, 240, 228))
    mq.save(f"{G}/extension-marquee-1400x560.png")
    # app feature graphic 1024x500
    fg = Image.new("RGB", (1024, 500), GREEN)
    d = ImageDraw.Draw(fg)
    ic = Image.open(f"{G}/icon-1024.png").resize((220, 220), Image.LANCZOS)
    fg.paste(ic, (60, 140), ic)
    d.text((310, 150), "Moyenne & Bac", font=font(60), fill=CREAM)
    d.text((310, 236), "Grade average · Bac · Breaks", font=font(32), fill=(210, 240, 228))
    d.text((310, 290), "Offline, unofficial, free", font=font(26), fill=(210, 240, 228))
    fg.save(f"{G}/feature-graphic-1024x500.png")
    # web calculator screenshot (HF Space / Docker page)
    web = os.path.join(tmp, "web.png")
    shot(f"file://{ROOT}/packages/hf-space/index.html?demo=1&tab=pAvg", web, 1280, 800, scale=1)
    Image.open(web).convert("RGB").save(f"{G}/web-calculator-1280x800.png")
    # phone screenshots
    raw = os.path.join(G, "raw")
    for size in ("1080x1920", "800x1280"):
        dst = os.path.join(G, f"phone-{size}")
        os.makedirs(dst, exist_ok=True)
        for n in sorted(os.listdir(raw)):
            if n.endswith(f"-{size}.png"):
                Image.open(os.path.join(raw, n)).convert("RGB").save(os.path.join(dst, n.replace(f"-{size}", "")))
    print("store graphics written")


if __name__ == "__main__":
    main()

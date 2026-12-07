"""Icon: a report card with a big grade over 20, on green. One master for every platform.
Run: python3 tools/make_icons.py"""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 1024
BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def draw(rounded=True):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if rounded:
        d.rounded_rectangle([0, 0, S - 1, S - 1], radius=220, fill=(15, 122, 92, 255))
    else:
        d.rectangle([0, 0, S - 1, S - 1], fill=(15, 122, 92, 255))
    # card
    d.rounded_rectangle([190, 150, 834, 874], radius=60, fill=(250, 252, 251, 255))
    # lines (marks list)
    for i, y in enumerate((250, 330, 410)):
        d.rounded_rectangle([260, y, 560 - i * 40, y + 34], radius=17, fill=(196, 222, 212, 255))
        d.rounded_rectangle([640, y, 764, y + 34], radius=17, fill=(196, 222, 212, 255))
    # grade
    d.line([(260, 500), (764, 500)], fill=(15, 122, 92, 255), width=10)
    f = ImageFont.truetype(BOLD, 250)
    f2 = ImageFont.truetype(BOLD, 110)
    d.text((250, 530), "16", font=f, fill=(15, 122, 92, 255))
    d.text((585, 650), "/20", font=f2, fill=(23, 50, 43, 255))
    # gold star
    cx, cy, r = 760, 200, 95
    import math
    pts = []
    for k in range(10):
        a = -math.pi / 2 + k * math.pi / 5
        rr = r if k % 2 == 0 else r * 0.45
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(pts, fill=(244, 190, 60, 255))
    return img


def main():
    m = draw()
    os.makedirs(f"{ROOT}/extensions/icons", exist_ok=True)
    os.makedirs(f"{ROOT}/store-graphics", exist_ok=True)
    for s in (16, 32, 48, 128):
        m.resize((s, s), Image.LANCZOS).save(f"{ROOT}/extensions/icons/icon{s}.png")
    for s, name in ((300, "edge-logo-300x300"), (128, "extension-icon-128")):
        m.resize((s, s), Image.LANCZOS).save(f"{ROOT}/store-graphics/{name}.png")
    os.makedirs(f"{ROOT}/app/assets/icon", exist_ok=True)
    draw(rounded=False).save(f"{ROOT}/app/assets/icon/app_icon.png")
    m.save(f"{ROOT}/store-graphics/icon-1024.png")
    flat = draw(rounded=False).convert("RGB")
    flat.resize((512, 512), Image.LANCZOS).save(f"{ROOT}/store-graphics/app-icon-512.png")
    flat.resize((114, 114), Image.LANCZOS).save(f"{ROOT}/store-graphics/app-icon-114.png")
    for name, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        m.resize((px, px), Image.LANCZOS).save(f"{ROOT}/app/android/app/src/main/res/mipmap-{name}/ic_launcher.png")
    m.resize((256, 256), Image.LANCZOS).save(f"{ROOT}/packages/vscode/icon.png")
    print("icons written")


if __name__ == "__main__":
    main()

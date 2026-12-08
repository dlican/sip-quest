"""Renders the YFT Gaming fencers logo to docs/brand/ (needs Pillow).

Run from the repo root:  python tool/make_brand.py
The pixel art is read from Sprites.fencers in lib/widgets/sprites.dart, so the
app and the image never drift apart.
"""
import os
import re
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), '..')
SRC = open(os.path.join(ROOT, 'lib', 'widgets', 'sprites.dart')).read()
ROWS = re.findall(r"'([^']*)'", re.search(r'static const fencers = Sprite\(\[(.*?)\]\);', SRC, re.S).group(1))

BG = (13, 2, 33)  # Neon Arcade
COLORS = {
    'W': (253, 246, 227),
    'T': (247, 243, 255),
    'K': (27, 20, 48),
    'P': (255, 42, 109),
    'S': (5, 217, 232),
    'A': (249, 200, 14),
}


def render(size, px, with_name):
    img = Image.new('RGB', (size, size), BG)
    d = ImageDraw.Draw(img)
    w, h = len(ROWS[0]) * px, len(ROWS) * px
    text_h = px * 6 if with_name else 0
    x0, y0 = (size - w) // 2, (size - h - text_h) // 2
    for y, row in enumerate(ROWS):
        for x, c in enumerate(row):
            if c in COLORS:
                d.rectangle([x0 + x * px, y0 + y * px, x0 + (x + 1) * px - 1, y0 + (y + 1) * px - 1], fill=COLORS[c])
    if with_name:
        font = ImageFont.truetype(os.path.join(ROOT, 'assets', 'fonts', 'PressStart2P-Regular.ttf'), px * 3)
        label = 'YFT GAMING'
        tw = d.textlength(label, font=font)
        tx, ty = (size - tw) / 2, y0 + h + px * 3
        d.text((tx + px * 0.25, ty + px * 0.25), label, font=font, fill=COLORS['S'])
        d.text((tx, ty), label, font=font, fill=COLORS['P'])
    return img


out = os.path.join(ROOT, 'docs', 'brand')
os.makedirs(out, exist_ok=True)
render(1024, 20, True).save(os.path.join(out, 'yft-gaming-logo.png'))
render(512, 10, False).save(os.path.join(out, 'yft-gaming-mark.png'))
print('wrote', sorted(os.listdir(out)))

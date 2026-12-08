"""Cuts Fusion Pixel (CJK pixel font, ~7 MB per language) down to the
characters the app shows, so each ships at a few hundred KB.

Run from the repo root after changing tool/l10n/{zh,ja,ko}.json (needs
fontTools), pointing at the unzipped 12px proportional TTF release from
https://github.com/TakWolf/fusion-pixel-font/releases :

  python tool/subset_fonts.py path/to/fusion-pixel-12px-proportional-ttf/

Anything a player types that isn't in a subset falls back to the phone's
own font.
"""
import json
import os
import sys

from fontTools import subset

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SRC = sys.argv[1]
FONTS = {'zh': 'zh_hans', 'ja': 'ja', 'ko': 'ko'}

for lang, variant in FONTS.items():
    strings = json.load(open(os.path.join(ROOT, 'tool', 'l10n', f'{lang}.json'), encoding='utf-8'))
    text = set(''.join(strings.values()))
    text |= {chr(c) for c in range(0x20, 0x7F)}
    text |= set('，。！？：；、“”‘’（）《》「」『』…—·ー～')
    opts = subset.Options()
    opts.layout_features = ['*']
    font = subset.load_font(os.path.join(SRC, f'fusion-pixel-12px-proportional-{variant}.ttf'), opts)
    sub = subset.Subsetter(opts)
    sub.populate(text=''.join(sorted(text)))
    sub.subset(font)
    out = os.path.join(ROOT, 'assets', 'fonts', f'FusionPixel-{lang}.ttf')
    font.save(out)
    print(f'assets/fonts/FusionPixel-{lang}.ttf: {len(text)} characters, {os.path.getsize(out) // 1024} KB')

#!/usr/bin/env python3
"""Erzeugt alle App- und Tray-Symbole aus einer Vorlage.

Motiv: Material-3-„Cookie“-Zifferblatt mit Zeigern auf 10:10.
Ausgabe:
  assets/icons/app_icon.svg, assets/icons/tray.png, assets/icons/tray.ico
  android/.../mipmap-anydpi/ic_launcher.xml + drawable/ic_launcher_foreground.xml
  linux/packaging: packaging/linux/de.qbta.Uhr.svg, .png (256)
  windows/runner/resources/app_icon.ico
Benötigt: pip install cairosvg pillow
"""
import io
import math
import os

import cairosvg
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..')
BLUE = '#3F6FD8'
LIGHT = '#DCE2FF'


def cookie(cx, cy, r, waves=12, depth=0.06, steps=240):
    pts = []
    for i in range(steps):
        t = i / steps * 2 * math.pi
        rr = r * (1 - depth + depth * math.cos(waves * t))
        pts.append((cx + rr * math.cos(t), cy + rr * math.sin(t)))
    return 'M' + ' L'.join(f'{x:.2f},{y:.2f}' for x, y in pts) + ' Z'


def hand(cx, cy, length, turns):
    a = turns * 2 * math.pi
    return cx + math.sin(a) * length, cy - math.cos(a) * length


def svg(size=108, face=BLUE, fg='#FFFFFF', bg=None, scale=1.0):
    c = size / 2
    r = size * 0.42 * scale
    hx, hy = hand(c, c, r * 0.5, (10 + 10 / 60) / 12)
    mx, my = hand(c, c, r * 0.72, 10 / 60)
    w = r * 0.13
    bg_rect = f'<rect width="{size}" height="{size}" fill="{bg}"/>' if bg else ''
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 {size} {size}">
{bg_rect}<path d="{cookie(c, c, r)}" fill="{face}"/>
<line x1="{c}" y1="{c}" x2="{hx:.2f}" y2="{hy:.2f}" stroke="{fg}" stroke-width="{w:.2f}" stroke-linecap="round"/>
<line x1="{c}" y1="{c}" x2="{mx:.2f}" y2="{my:.2f}" stroke="{LIGHT}" stroke-width="{w * 0.75:.2f}" stroke-linecap="round"/>
<circle cx="{c}" cy="{c}" r="{w * 0.7:.2f}" fill="{fg}"/>
</svg>'''


def png(svg_text, px):
    return Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg_text.encode(), output_width=px, output_height=px)))


def write(path, data, mode='w'):
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, mode) as f:
        f.write(data)


def android_vector():
    """Adaptives Symbol: Vordergrund (108 dp, sichere Zone 66 dp)."""
    size, c = 108, 54
    r = 30
    hx, hy = hand(c, c, r * 0.5, (10 + 10 / 60) / 12)
    mx, my = hand(c, c, r * 0.72, 10 / 60)
    w = r * 0.13
    def line(x2, y2, color, width):
        return (f'<path android:strokeColor="{color}" android:strokeWidth="{width:.2f}" android:strokeLineCap="round" '
                f'android:pathData="M{c},{c} L{x2:.2f},{y2:.2f}"/>')
    fg = f'''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="{BLUE}" android:pathData="{cookie(c, c, r)}"/>
    {line(hx, hy, '#FFFFFF', w)}
    {line(mx, my, LIGHT, w * 0.75)}
    <path android:fillColor="#FFFFFF" android:pathData="M{c - w * 0.7:.2f},{c} a{w * 0.7:.2f},{w * 0.7:.2f} 0 1,0 {w * 1.4:.2f},0 a{w * 0.7:.2f},{w * 0.7:.2f} 0 1,0 -{w * 1.4:.2f},0"/>
</vector>
'''
    mono = fg.replace(BLUE, '#FFFFFFFF').replace(LIGHT, '#FF000000').replace('"#FFFFFF"', '"#FF000000"')
    write('android/app/src/main/res/drawable/ic_launcher_foreground.xml', fg)
    write('android/app/src/main/res/drawable/ic_launcher_monochrome.xml', mono)
    write('android/app/src/main/res/values/ic_launcher_background.xml',
          '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#F3F4FF</color>\n</resources>\n')
    write('android/app/src/main/res/mipmap-anydpi/ic_launcher.xml', '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>
</adaptive-icon>
''')


if __name__ == '__main__':
    master = svg(256, scale=1.12)
    write('assets/icons/app_icon.svg', master)
    write('packaging/linux/de.qbta.Uhr.svg', master)
    png(master, 256).save(os.path.join(ROOT, 'packaging/linux/de.qbta.Uhr.png'))
    tray = svg(64, scale=1.15)
    png(tray, 64).save(os.path.join(ROOT, 'assets/icons/tray.png'))
    png(tray, 64).save(os.path.join(ROOT, 'assets/icons/tray.ico'), sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64)])
    png(master, 256).save(os.path.join(ROOT, 'windows/runner/resources/app_icon.ico'),
                          sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    android_vector()
    print('Symbole erzeugt')

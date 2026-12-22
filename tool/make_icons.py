"""Draws the app icon and writes it for every platform (Android, iOS, Mac, Windows, web).

Run from the project folder:  python3 tool/make_icons.py        (needs Pillow: pip install pillow)

The icon is 步 ("step") on practice paper. Its last stroke is gold: the next stroke to write. The
strokes come from assets/strokes/strokes.json, the same ones the app uses for writing practice.
"""
import json, os, re
from PIL import Image, ImageDraw, ImageFilter

RED, DARK_RED, WHITE, GOLD = (215, 38, 61), (168, 22, 44), (255, 255, 255), (255, 201, 71)
STROKES = json.load(open('assets/strokes/strokes.json', encoding='utf-8'))['步']['s']
SS = 4  # drawn this many times larger, then scaled down, for smooth edges


def flatten(path):
    """The corner points of a stroke's outline (an SVG path with M, L, Q, C and Z), y pointing down."""
    tokens = re.findall(r'[MLQCZ]|-?[\d.]+', path)
    pts, at, i = [], (0, 0), 0
    while i < len(tokens):
        cmd = tokens[i]; i += 1
        n = {'M': 1, 'L': 1, 'Q': 2, 'C': 3, 'Z': 0}[cmd]
        p = [(float(tokens[i + 2 * k]), float(tokens[i + 2 * k + 1])) for k in range(n)]
        i += 2 * n
        if n == 1:
            pts.append(p[0])
        elif n > 1:
            c = [at] + p
            for s in range(1, 17):
                t, q = s / 16, c
                while len(q) > 1:
                    q = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1]) for a, b in zip(q, q[1:])]
                pts.append(q[0])
        if p:
            at = p[-1]
    return [(x, 900 - y) for x, y in pts]


SHAPES = [flatten(s) for s in STROKES]
XS, YS = [x for s in SHAPES for x, _ in s], [y for s in SHAPES for _, y in s]
CX, CY, SPAN = (min(XS) + max(XS)) / 2, (min(YS) + max(YS)) / 2, max(max(XS) - min(XS), max(YS) - min(YS))


def draw_character(d, size, scale, last=GOLD, color=WHITE):
    """The character in the middle of a square of [size] pixels, filling [scale] of it."""
    f = size * scale / SPAN
    for i, s in enumerate(SHAPES):
        d.polygon([((x - CX) * f + size / 2, (y - CY) * f + size / 2) for x, y in s],
                  fill=last if i == len(SHAPES) - 1 else color)


def paper(size, inset=0.0):
    """The red background with the lines of practice paper."""
    s = size * SS
    img = Image.new('RGB', (s, s))
    d = ImageDraw.Draw(img)
    for y in range(s):
        t = y / s
        d.line([(0, y), (s, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(RED, DARK_RED)))
    line = tuple(round(a * 0.72 + 255 * 0.28) for a in RED)
    w, dash = max(1, round(s * 0.008)), s * 0.035
    at = s * inset
    while at < s * (1 - inset):
        end = min(at + dash, s * (1 - inset))
        d.line([(at, s / 2), (end, s / 2)], fill=line, width=w)
        d.line([(s / 2, at), (s / 2, end)], fill=line, width=w)
        at += dash * 1.8
    return img


def square(size, scale=0.66):
    """The full square icon, for iOS and the web (they round the corners themselves)."""
    img = paper(size)
    draw_character(ImageDraw.Draw(img), size * SS, scale)
    return img.resize((size, size), Image.LANCZOS)


def rounded(size, margin=0.0, radius=0.2237, shadow=False):
    """The icon with round corners, for Windows and the Mac. [margin]: empty space around it."""
    big = 1024
    inner = round(big * (1 - 2 * margin))
    mask = Image.new('L', (inner * 2, inner * 2), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, inner * 2 - 1, inner * 2 - 1], radius=inner * 2 * radius, fill=255)
    mask = mask.resize((inner, inner), Image.LANCZOS)
    out = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    at = (big - inner) // 2
    if shadow:
        sh = Image.new('L', (big, big), 0)
        sh.paste(mask.point(lambda v: v * 80 // 255), (at, at + 10))
        out.putalpha(sh.filter(ImageFilter.GaussianBlur(10)))
    out.paste(square(inner, 0.70).convert('RGBA'), (at, at), mask)
    return out.resize((size, size), Image.LANCZOS)


def on_clear(size, scale, last=GOLD, color=WHITE):
    img = Image.new('RGBA', (size * SS, size * SS), color + (0,))
    draw_character(ImageDraw.Draw(img), size * SS, scale, last + (255,), color + (255,))
    return img.resize((size, size), Image.LANCZOS)


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)


def vector(path, size, scale, last, note):
    """An Android vector drawable of the character: [size] dp wide, the character filling [scale] of it."""
    view = SPAN / scale
    hexa = lambda c: '#%02X%02X%02X' % c
    paths = '\n'.join(
        f'        <path android:fillColor="{hexa(last if i == len(STROKES) - 1 else WHITE)}"\n'
        f'            android:pathData="{re.sub(chr(32) + "+", " ", s).strip()}" />' for i, s in enumerate(STROKES))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'w', encoding='utf-8').write(f'''<?xml version="1.0" encoding="utf-8"?>
<!-- {note} Made by tool/make_icons.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size}dp"
    android:height="{size}dp"
    android:viewportWidth="{view:.0f}"
    android:viewportHeight="{view:.0f}">
    <group
        android:scaleY="-1"
        android:translateX="{view / 2 - CX:.1f}"
        android:translateY="{view / 2 - CY + 900:.1f}">
{paths}
    </group>
</vector>
''')


def android():
    res = 'android/app/src/main/res'
    # Android 8 and later cut the icon to the phone's own shape: only the middle 61% is always seen.
    vector(f'{res}/drawable/ic_launcher_foreground.xml', 108, 0.44, GOLD, 'The app icon without its background.')
    vector(f'{res}/drawable/ic_launcher_monochrome.xml', 108, 0.44, WHITE, 'The app icon in one colour, for themed icons.')
    vector(f'{res}/drawable/ic_notification.xml', 24, 0.92, WHITE, 'The small icon of a notification.')
    save(paper(432), f'{res}/drawable-nodpi/ic_launcher_background.png')
    for dpi, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        save(rounded(px, margin=0.04), f'{res}/mipmap-{dpi}/ic_launcher.png')


def ios():
    folder = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for image in json.load(open(f'{folder}/Contents.json'))['images']:
        points, times = float(image['size'].split('x')[0]), int(image['scale'][0])
        square(round(points * times)).save(f"{folder}/{image['filename']}")
    for n, name in ((1, ''), (2, '@2x'), (3, '@3x')):
        save(on_clear(160 * n, 0.8), f'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{name}.png')


def desktop_and_web():
    for px in (16, 32, 64, 128, 256, 512, 1024):
        save(rounded(px, margin=0.0977, shadow=px >= 64),
             f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{px}.png')
    sizes = [16, 24, 32, 48, 64, 128, 256]
    images = [rounded(px, margin=0.02) for px in sizes]
    images[-1].save('windows/runner/resources/app_icon.ico', sizes=[(s, s) for s in sizes], append_images=images[:-1])
    for px in (192, 512):
        save(rounded(px, margin=0.02), f'web/icons/Icon-{px}.png')
        save(square(px, 0.52), f'web/icons/Icon-maskable-{px}.png')
    save(rounded(32), 'web/favicon.png')


if __name__ == '__main__':
    android()
    ios()
    desktop_and_web()

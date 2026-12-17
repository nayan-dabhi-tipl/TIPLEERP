#!/usr/bin/env python3
"""make_icons.py - makes every icon of the desktop app from build/icon-master.png (Phase 8, D-179).

Only scales the artwork, never changes it. Writes build/icon.ico (Windows app, installer and uninstaller),
build/icons/<n>x<n>.png (Linux) and src/pages/icon.png (window icon and the built-in pages).
Usage: npm run icons        (needs python3 with Pillow)
"""
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICO_SIZES = (16, 24, 32, 48, 64, 128, 256)
PNG_SIZES = (16, 24, 32, 48, 64, 128, 256, 512, 1024)


def main():
    master = Image.open(ROOT / 'build/icon-master.png').convert('RGBA')

    def scaled(size):
        return master.resize((size, size), Image.Resampling.LANCZOS)

    images = [scaled(s) for s in ICO_SIZES]
    images[-1].save(ROOT / 'build/icon.ico', format='ICO', sizes=[(s, s) for s in ICO_SIZES],
                    append_images=images[:-1])
    folder = ROOT / 'build/icons'
    folder.mkdir(exist_ok=True)
    for size in PNG_SIZES:
        scaled(size).save(folder / ('%dx%d.png' % (size, size)), optimize=True)
    scaled(256).save(ROOT / 'src/pages/icon.png', optimize=True)
    print('icons written: icon.ico (%s), icons/ (%s), src/pages/icon.png' % (
        ', '.join(map(str, ICO_SIZES)), ', '.join(map(str, PNG_SIZES))))


if __name__ == '__main__':
    main()

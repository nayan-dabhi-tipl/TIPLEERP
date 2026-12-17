#!/usr/bin/env python3
"""compare_shots.py - pixel comparison of two folders of screenshots (module-v2 PART B: the proof that the seven classic
themes look exactly as before the design profiles).

Usage: python3 tools/test/compare_shots.py BEFORE_DIR AFTER_DIR [--tolerance N]

Every PNG of BEFORE_DIR is compared with the PNG of the same name in AFTER_DIR. Masked before the comparison:
the boxes listed in the <name>.json next to each shot ("greeting": the time-of-day greeting and its date line, which
change between two runs; "mask": any other list of [x, y, width, height] boxes) of either run, and the caret.
A pixel differs when one channel differs by more than --tolerance (default 2: font anti-aliasing noise).
Prints one line per pair: SAME, or DIFF with the count of differing pixels and their bounding box; exit 1 on a DIFF or a
missing file. Needs Pillow.
"""
import json
import pathlib
import sys

from PIL import Image, ImageChops


def boxes(png):
    meta = png.with_suffix('.json')
    if not meta.exists():
        return []
    data = json.loads(meta.read_text(encoding='utf-8'))
    out = []
    if data.get('greeting'):
        out.append(data['greeting'])
    out += data.get('mask', [])
    return out


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    before, after = pathlib.Path(argv[1]), pathlib.Path(argv[2])
    tol = int(argv[argv.index('--tolerance') + 1]) if '--tolerance' in argv else 2
    bad = 0
    for a in sorted(before.glob('*.png')):
        b = after / a.name
        if not b.exists():
            print('MISSING %s' % a.name)
            bad += 1
            continue
        ia, ib = Image.open(a).convert('RGB'), Image.open(b).convert('RGB')
        if ia.size != ib.size:
            print('DIFF    %s size %s -> %s' % (a.name, ia.size, ib.size))
            bad += 1
            continue
        for img in (ia, ib):
            for box in boxes(a) + boxes(b):
                x, y, w, h = [int(round(v)) for v in box]
                img.paste((0, 0, 0), (max(0, x - 2), max(0, y - 2), x + w + 2, y + h + 2))
        diff = ImageChops.difference(ia, ib).point(lambda v: 255 if v > tol else 0).convert('L')
        bbox = diff.getbbox()
        if bbox is None:
            print('SAME    %s' % a.name)
        else:
            count = sum(1 for v in diff.getdata() if v)
            print('DIFF    %s %d pixel(s) in %s' % (a.name, count, bbox))
            bad += 1
    print('%s: %d pair(s) differ or are missing' % ('FAIL' if bad else 'PASS', bad))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""render_apex.py - renders the APEXlang sources for another application id base (Phase 03b T27, hardcoding H-09).

The sources hold ids in one place only: the subscription references to the master application (`@/1100/<component>`).
The id of an application itself is given when it is imported (`tools/apex_import.sh <id> <folder>`). The id plan (D-078):
    master = base, portal = base + 1, admin console = base + 2, starter = base + 3, business applications from base + 10.
The sources are written for the default base 1100; this tool copies them and replaces every reference `@/<id>/` of the
default plan by the id of the plan for --base N. With --base 1100 the output is identical to the sources, byte for byte.

Usage: python3 core/tools/render_apex.py --base N --out build/apex [--samples] [--list]
   --out DIR     output root; one folder per application (ptl-master, ptl-portal, ...), emptied first (only under build/)
   --samples     also render the demo applications of samples/demo/apex (ids base + 10, base + 12)
   --list        print the id plan for the base and exit
"""
import argparse
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
DEFAULT_BASE = 1100
# folder name -> offset from the base (D-078); business and demo applications start at +10
PLAN = {'ptl-master': 0, 'ptl-portal': 1, 'ptl-admin': 2, 'ptl-starter': 3, 'demo-fin': 10, 'demo-inv': 12}
SOURCES = [('core/apex', ['ptl-master', 'ptl-portal', 'ptl-admin', 'ptl-starter']),
           ('samples/demo/apex', ['demo-fin', 'demo-inv'])]
REF = re.compile(r'@/(\d+)/')


def id_plan(base):
    return {name: base + off for name, off in PLAN.items()}


def render_text(text, base):
    """Replaces the references of the default plan by the ids of the plan for base."""
    default_ids = {DEFAULT_BASE + off: base + off for off in PLAN.values()}

    def sub(m):
        old = int(m.group(1))
        return '@/%d/' % default_ids[old] if old in default_ids else m.group(0)
    return REF.sub(sub, text)


def render_folder(src, dst, base):
    changed = 0
    for path in sorted(src.rglob('*')):
        rel = path.relative_to(src)
        target = dst / rel
        if path.is_dir():
            target.mkdir(parents=True, exist_ok=True)
            continue
        data = path.read_bytes()
        if base != DEFAULT_BASE and b'@/' in data and b'\0' not in data:
            try:
                text = data.decode('utf-8')
                new = render_text(text, base)
                if new != text:
                    data = new.encode('utf-8')
                    changed += 1
            except UnicodeDecodeError:
                pass
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
    return changed


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--base', type=int, default=DEFAULT_BASE)
    ap.add_argument('--out')
    ap.add_argument('--samples', action='store_true')
    ap.add_argument('--list', action='store_true')
    a = ap.parse_args()
    if not 1 <= a.base <= 99999:
        raise SystemExit('base must be a number between 1 and 99999')
    if a.list:
        for name, app_id in id_plan(a.base).items():
            print('%-12s %d' % (name, app_id))
        return 0
    if not a.out:
        raise SystemExit('--out is required')
    out = (ROOT / a.out).resolve() if not pathlib.Path(a.out).is_absolute() else pathlib.Path(a.out).resolve()
    if ROOT / 'build' not in out.parents and out != ROOT / 'build' and '/tmp/' not in str(out) and 'scratchpad' not in str(out):
        raise SystemExit('--out must be below build/ of the repository (or a temporary folder)')
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    total = 0
    for rel, names in SOURCES:
        if rel.startswith('samples') and not a.samples:
            continue
        for name in names:
            src = ROOT / rel / name
            if not src.is_dir():
                continue
            total += render_folder(src, out / name, a.base)
            print('rendered %-12s id %d' % (name, id_plan(a.base)[name]))
    print('base %d: %d file(s) changed against the sources' % (a.base, total))
    return 0


if __name__ == '__main__':
    sys.exit(main())

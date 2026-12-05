#!/usr/bin/env python3
"""test_sync_apps.py - tests of core/tools/sync_apps.py (Phase 03c T13). Works on copies made by new_app.py under build/apex
(ignored by git, removed at the end); nothing is imported and no row is written (--no-db, --no-validate).
Prints PASS/FAIL lines; exit 1 on a FAIL. Usage: python3 core/tools/test/test_sync_apps.py
"""
import contextlib
import hashlib
import io
import pathlib
import shutil
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import new_app  # noqa: E402
import starter_lib as L  # noqa: E402
import sync_apps  # noqa: E402
from render_apex import DEFAULT_BASE  # noqa: E402

TMP = L.ROOT / 'build' / 'apex'
fails = 0


def check(name, ok, detail=''):
    global fails
    fails += 0 if ok else 1
    print(('PASS ' if ok else 'FAIL ') + name + (' - ' + detail if detail else ''))


def run(fn, *args):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        rc = fn(list(args))
    return rc, buf.getvalue()


def h(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    app = TMP / 'zz-sa-1'
    shutil.rmtree(app, ignore_errors=True)
    starter_files = {p: h(p) for p in L.STARTER.rglob('*') if p.is_file()}
    man = L.load_manifest()
    try:
        rc, out = run(new_app.main, '--code', 'ZZSA', '--name', 'ZZ Sync Test', '--alias', 'ZZ-SA-ONE',
                      '--id', str(DEFAULT_BASE + 39), '--client', 'zz', '--out', str(app), '--no-validate', '--no-db')
        check('test application made by new_app.py', rc == 0, out.strip()[-120:])
        rc, out = run(sync_apps.main, '--check', '--app', str(app), '--no-db')
        check('--check of a fresh copy: no drift, exit 0', rc == 0 and 'OK    ZZ-SA-ONE' in out, out.strip())
        # planted core drift
        apx = app / 'application.apx'
        t = apx.read_text()
        apx.write_text(t.replace('ptl-login.' , 'ptl-login.OLD-', 1).replace('frame-ancestors \'self\'', 'frame-ancestors *', 1))
        p0 = app / 'pages/p00000-global-page.apx'
        p0.write_text(p0.read_text().replace('name: ', 'name: ZZ changed ', 1))
        sf = app / L.STATIC_DIR
        cur = next(sf.glob('ptl-login.*.min.css'))
        cur.rename(sf / 'ptl-login.0.9.0.min.css')
        # planted client changes that must stay
        home = app / 'pages/p00001-home.apx'
        home.write_text(home.read_text().replace('name: Home', 'name: ZZ Client Home', 1))
        added = app / 'pages/p00500-zz-client-page.apx'
        added.write_text(home.read_text().replace('page 1 (', 'page 500 (', 1).replace('alias: HOME', 'alias: ZZ-CLIENT', 1))
        lists = app / 'shared-components/lists.apx'
        lists.write_text(lists.read_text().replace('label: Home', 'label: ZZ Client Menu', 1))
        client_hashes = {p: h(p) for p in (home, added)}
        fp_before = L.client_fingerprint(app, man)
        rc, out = run(sync_apps.main, '--check', '--app', str(app), '--no-db')
        drifted = [l.split(' ', 2)[2] for l in out.splitlines() if l.startswith('DRIFT ZZ-SA-ONE')]
        check('--check reports the planted drift and exits 1', rc == 1 and 'application.apx' in drifted and
              'pages/p00000-global-page.apx' in drifted and any('ptl-login' in d for d in drifted), str(drifted))
        check('--check reports no client path as drift', not any(d in ('pages/p00001-home.apx', 'pages/p00500-zz-client-page.apx')
                                                                  for d in drifted), str(drifted))
        check('--check does not change the application', L.client_fingerprint(app, man) == fp_before and
              'ZZ changed' in p0.read_text(), '')
        rc, out = run(sync_apps.main, '--apply', '--app', str(app), '--no-db', '--no-validate')
        check('--apply rewrites the core parts, exit 0', rc == 0 and 'SYNC  ZZ-SA-ONE' in out, out.strip()[-200:])
        t2 = apx.read_text()
        check('old css version repaired', 'OLD-' not in t2 and '#APP_FILES#ptl-login.' + 'OLD' not in t2, '')
        check('changed security header repaired', "frame-ancestors 'self'" in t2 and 'frame-ancestors *' not in t2, '')
        check('changed Page 0 repaired', p0.read_bytes() == (L.STARTER / 'pages/p00000-global-page.apx').read_bytes(), '')
        names = sorted(p.name for p in sf.glob('ptl-login.*'))
        check('old static file removed, current one copied', names == sorted(p.name for p in (L.STARTER / L.STATIC_DIR).glob('ptl-login.*')), str(names))
        check('the edited client page is unchanged (hash)', h(home) == client_hashes[home], '')
        check('the client page added by hand is unchanged (hash)', added.exists() and h(added) == client_hashes[added], '')
        check('the client navigation-menu entry is kept', 'ZZ Client Menu' in lists.read_text(), '')
        check('client fingerprint unchanged by --apply', L.client_fingerprint(app, man) == fp_before, '')
        rc, out = run(sync_apps.main, '--check', '--app', str(app), '--no-db')
        check('--check after --apply: no drift, exit 0', rc == 0, out.strip())
        rc, out = run(sync_apps.main, '--c04-globs', '--app', str(app))
        globs = out.split()
        check('--c04-globs lists the core-owned paths of the application', 'zz-sa-one/application.apx' in globs and
              'zz-sa-one/pages/p09999-login.apx' in globs and 'zz-sa-one/pages/p00001-home.apx' not in globs, str(len(globs)))
        rc, out = run(sync_apps.main, '--check', '--app', str(L.STARTER), '--no-db')
        check('the starter itself is refused as a client application', rc == 2, out.strip())
    finally:
        shutil.rmtree(app, ignore_errors=True)
    check('the core starter source is unchanged', starter_files == {p: h(p) for p in L.STARTER.rglob('*') if p.is_file()}, '')
    check('temporary folder removed', not app.exists(), '')
    print('SUMMARY ' + ('all PASS' if not fails else '%d FAIL' % fails))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())

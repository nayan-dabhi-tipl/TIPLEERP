#!/usr/bin/env python3
"""test_new_app.py - tests of core/tools/new_app.py (Phase 03c T12). Copies go to temporary folders under build/apex (ignored
by git, removed at the end); nothing is imported and no row is written. The validation of a copy and the dictionary check
need the SQLcl connection (PTL_SQLCL, PTL_SQLCL_CONNECTION). Prints PASS/FAIL lines; exit 1 on a FAIL.
Usage: python3 core/tools/test/test_new_app.py
"""
import contextlib
import hashlib
import io
import json
import pathlib
import shutil
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import new_app  # noqa: E402
from render_apex import DEFAULT_BASE  # noqa: E402
import starter_lib as L  # noqa: E402

ROOT = L.ROOT
TMP = ROOT / 'build' / 'apex'
# ids of the default id plan (D-078), never written as literals in core (check C-09)
B = DEFAULT_BASE
# three business ids that are allowed and not used by an installed application (highest first; demo-ready T11: the fixed
# ids base + 37..39 are used on a system with a full client)
_used = set()
try:
    _used = {int(x) for x in new_app.sqlcl('select application_id from apex_applications;') if x.isdigit()}
except Exception:  # noqa: BLE001  (no database: the copies are made with --no-db; any allowed id will do)
    _used = set()
_free = sorted((i for i in new_app.allowed_ids() if i >= B + new_app.BUSINESS_OFFSET and i not in _used), reverse=True)
if len(_free) < 3:
    print('FAIL three free business ids are needed in tools/apex_allowed_ids.txt (free: %s)' % _free)
    print('SUMMARY 1 FAIL')
    sys.exit(1)
FREE1, FREE2, FREE3 = (str(i) for i in _free[:3])
STARTER_ID, FIN_ID, OUTSIDE = str(B + 3), str(B + 10), str(B + 400)
fails = 0


def check(name, ok, detail=''):
    global fails
    fails += 0 if ok else 1
    print(('PASS ' if ok else 'FAIL ') + name + (' - ' + detail if detail else ''))


def tree_hash(folder):
    h = hashlib.sha256()
    for p in sorted(folder.rglob('*')):
        if p.is_file():
            h.update(p.relative_to(folder).as_posix().encode() + b'\0' + p.read_bytes())
    return h.hexdigest()


def run(*args):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        rc = new_app.main(list(args))
    return rc, buf.getvalue()


def main():
    starter_before = tree_hash(L.STARTER)
    outs = [TMP / ('zz-na-%d' % i) for i in range(1, 5)]
    for o in outs:
        shutil.rmtree(o, ignore_errors=True)
    try:
        # 1. a copy is made and validates; id, alias, name, APP_CODE, salt, version set
        rc, out = run('--code', 'ZZNA', '--name', 'ZZ New App Test', '--alias', 'ZZ-NA-ONE', '--id', FREE1,
                      '--client', 'zz', '--out', str(outs[0]))
        check('copy made and validated', rc == 0 and 'validated' in out, out.strip().replace('\n', ' | ')[-200:])
        if rc == 0:
            apx = (outs[0] / 'application.apx').read_text()
            vals = L.application_client_values(apx)
            starter_vals = L.application_client_values((L.STARTER / 'application.apx').read_text())
            check('alias, name, APP_NAME and APP_CODE set', vals['alias'] == 'ZZ-NA-ONE' and vals['prop name'] ==
                  '    name: ZZ New App Test' and vals['APP_NAME'] == 'ZZ New App Test' and vals['APP_CODE'] == 'ZZNA', str(vals))
            check('new checksum salt (not the starter\'s)', vals['checksumSalt'] and vals['checksumSalt'] != starter_vals['checksumSalt']
                  and len(vals['checksumSalt']) == 64, '')
            meta = json.loads((outs[0] / 'ptl-app.json').read_text())
            man = L.load_manifest()
            check('ptl-app.json written (id, alias, code, client, starter version)', meta == {
                'id': int(FREE1), 'alias': 'ZZ-NA-ONE', 'code': 'ZZNA', 'client': 'zz', 'starter_version': man['starter_version']}, str(meta))
            check('PTL_STARTER_VERSION of the copy equals the manifest', 'staticValue: ' + man['starter_version'] in
                  dict(L.split_application(apx)[1])['appSetting PTL_STARTER_VERSION'], '')
            check('the copy has no starter manifest', not (outs[0] / 'starter-manifest.json').exists(), '')
            check('core files of the copy equal the starter', all((outs[0] / r).read_bytes() == (L.STARTER / r).read_bytes()
                                                                  for r in man['core_files']), '')
            fp = L.client_fingerprint(outs[0], man)
            check('a sync of the fresh copy changes nothing', L.rewrite_core(outs[0], L.STARTER, man) == [] and
                  fp == L.client_fingerprint(outs[0], man), '')
        # 2. two copies have different salts
        rc2, _ = run('--code', 'ZZNB', '--name', 'ZZ New App Two', '--alias', 'ZZ-NA-TWO', '--id', FREE2, '--client', 'zz',
                     '--out', str(outs[1]), '--no-validate')
        if rc == 0 and rc2 == 0:
            s1 = L.application_client_values((outs[0] / 'application.apx').read_text())['checksumSalt']
            s2 = L.application_client_values((outs[1] / 'application.apx').read_text())['checksumSalt']
            check('two copies have different checksum salts', s1 != s2, '')
        else:
            check('second copy made', False, 'rc %s' % rc2)
        # 3. refusals
        cases = [
            ('id outside the allowed list refused', ['--id', OUTSIDE, '--alias', 'ZZ-NA-X'], 'not in tools/apex_allowed_ids.txt'),
            ('core id refused', ['--id', STARTER_ID, '--alias', 'ZZ-NA-X'], 'core application id'),
            ('duplicate alias of a repository folder refused', ['--id', FREE3, '--alias', 'DEMO-INV'], 'already used by the application folder'),
            ('id used by another application in the dictionary refused', ['--id', FIN_ID, '--alias', 'ZZ-NA-X'], 'is already used by the application '),
            ('alias PTL-... refused', ['--id', FREE3, '--alias', 'PTL-X'], 'reserved for the core'),
            ('--register without --icon and --color refused', ['--id', FREE3, '--alias', 'ZZ-NA-X', '--register'], 'needs --icon and --color'),
            ('existing non-empty output folder refused', ['--id', FREE3, '--alias', 'ZZ-NA-THREE', '--out', str(outs[0])], 'is not empty'),
        ]
        for name, extra, want in cases:
            args = ['--code', 'ZZNX', '--name', 'ZZ refused', '--client', 'zz', '--no-validate']
            if '--out' not in extra:
                args += ['--out', str(outs[2])]
            rc3, out3 = run(*(args + extra))
            check(name, rc3 == 1 and 'REFUSED' in out3 and want in out3, out3.strip()[-160:])
            check(name + ': nothing written', not outs[2].exists() or not any(outs[2].iterdir()), '')
    finally:
        for o in outs:
            shutil.rmtree(o, ignore_errors=True)
    check('the core starter source is unchanged', tree_hash(L.STARTER) == starter_before, '')
    check('temporary folders removed', not any(o.exists() for o in outs), '')
    print('SUMMARY ' + ('all PASS' if not fails else '%d FAIL' % fails))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())

#!/usr/bin/env python3
"""starter_lib.py - what the core owns inside a business application made from PTL-STARTER, and how it is rewritten
(Phase 03c T10, decision D-128; used by new_app.py and sync_apps.py).

The ownership is written in core/apex/ptl-starter/starter-manifest.json:
  * core_files: whole files that belong to the core (Page 0, LOGIN, CHANGE_PASSWORD, the subscribed shared components);
    they are copied from the starter unchanged.
  * core_components: in files that the client shares with the core (lists, build options, static files ...), only the named
    top-level components (`<kind> <name> (` ... `)` at column 0) belong to the core; every other component in the file is
    the client's and is kept exactly as it is.
  * application: the blocks of application.apx (4-space indent inside `app <ALIAS> (`) that belong to the core; client values
    (alias, name, checksum salt, APP_NAME, the value of APP_CODE) are kept from the client's file.
  * core_static_files: binary or text files under shared-components/static-files that the core copies into every
    application (static files cannot be subscribed); stale versions of a versioned file (ptl-login.<v>.min.css) are removed.
Nothing here imports into APEX or touches the database. Standard library only.
"""
import fnmatch
import hashlib
import json
import pathlib
import re
import shutil

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
STARTER = ROOT / 'core' / 'apex' / 'ptl-starter'
MANIFEST = STARTER / 'starter-manifest.json'
STATIC_DIR = 'shared-components/static-files'
STATIC_APX = 'shared-components/static-files.apx'

COMPONENT_START = re.compile(r'^([A-Za-z]+)(?: (.+?))? \($')
APP_START = re.compile(r'^app (\S+) \($')
INNER_START = re.compile(r'^    ([A-Za-z]+)(?: (\S+))? ([({])$')
INNER_PROP = re.compile(r'^    ([A-Za-z]+): (.*)$')


class StarterError(Exception):
    """A file does not have the shape the rewrite expects."""


def load_manifest(path=MANIFEST):
    with open(path, encoding='utf-8') as fh:
        return json.load(fh)


def sha(data):
    if isinstance(data, str):
        data = data.encode('utf-8')
    return hashlib.sha256(data).hexdigest()


# ---------------------------------------------------------------------------------------------------------------- components
def split_components(text):
    """Splits a shared-component or page-group file into top-level components.

    Returns a list of (key, text) where key is "<kind> <name>" (or "<kind>#<n>" for an unnamed component) and text is the
    component from its first line to its closing ")" line, without surrounding blank lines."""
    lines = text.split('\n')
    out = []
    i = 0
    unnamed = {}
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        m = COMPONENT_START.match(line)
        if not m:
            raise StarterError('unexpected line %d outside a component: %r' % (i + 1, line[:80]))
        kind, name = m.group(1), m.group(2)
        if name is None:
            unnamed[kind] = unnamed.get(kind, 0) + 1
            key = '%s#%d' % (kind, unnamed[kind])
        else:
            key = '%s %s' % (kind, name)
        j = i + 1
        while j < len(lines) and lines[j] != ')':
            j += 1
        if j >= len(lines):
            raise StarterError('component %s has no closing line' % key)
        out.append((key, '\n'.join(lines[i:j + 1])))
        i = j + 1
    return out


def ending(text):
    """The line ending after the last component (APEXlang exports end with a blank line, hand-written files often not)."""
    return '\n' + '\n' * (len(text) - len(text.rstrip('\n')) - 1) if text.endswith('\n') else '\n'


def join_components(parts, end='\n'):
    return '\n\n'.join(text for _, text in parts) + end


def is_core_key(key, patterns):
    return any(fnmatch.fnmatchcase(key, p) for p in patterns)


def merge_components(client_text, starter_text, patterns):
    """The core components (keys matching patterns) come from the starter, in the starter's order; then every client
    component that is not core, in the client's order and unchanged."""
    starter = [(k, t) for k, t in split_components(starter_text) if is_core_key(k, patterns)]
    client = [(k, t) for k, t in split_components(client_text) if not is_core_key(k, patterns)]
    return join_components(starter + client, ending(client_text if client_text.strip() else starter_text))


def client_components(text, patterns):
    """The client-owned components of a shared file, as {key: sha256}."""
    return {k: sha(t) for k, t in split_components(text) if not is_core_key(k, patterns)}


# ----------------------------------------------------------------------------------------------------------- application.apx
def split_application(text):
    """Splits application.apx into (alias, items); items are (key, text) of the 4-space-indented properties and blocks
    inside `app <ALIAS> ( ... )`. Keys: "prop <name>" for a one-line property, "<kind>" for a { } block,
    "<kind> <NAME>" for a named ( ) block (appSetting APP_CODE, substitution APP_NAME)."""
    lines = text.rstrip('\n').split('\n')
    m = APP_START.match(lines[0]) if lines else None
    if not m or lines[-1] != ')':
        raise StarterError('application.apx does not start with "app <ALIAS> (" or end with ")"')
    alias = m.group(1)
    body = lines[1:-1]
    items = []
    i = 0
    while i < len(body):
        line = body[i]
        if not line.strip():
            i += 1
            continue
        mb = INNER_START.match(line)
        mp = INNER_PROP.match(line)
        if mb:
            kind, name, opener = mb.groups()
            closer = '    ' + (')' if opener == '(' else '}')
            j = i + 1
            while j < len(body) and body[j] != closer:
                j += 1
            if j >= len(body):
                raise StarterError('block %s %s has no closing line' % (kind, name or ''))
            items.append(((kind + ' ' + name) if name else kind, '\n'.join(body[i:j + 1])))
            i = j + 1
        elif mp:
            items.append(('prop ' + mp.group(1), line))
            i += 1
        else:
            raise StarterError('unexpected line in application.apx: %r' % line[:80])
    return alias, items


def join_application(alias, items):
    out = ['app %s (' % alias]
    prev_named = False
    for idx, (key, text) in enumerate(items):
        named = '(' in text.split('\n')[0] and not key.startswith('prop ')
        if named and idx > 0:
            out.append('')
        out.append(text)
        prev_named = named
    if prev_named:
        out.append('')
    out.append(')')
    return '\n'.join(out) + '\n'


def _static_value(block):
    m = re.search(r'^( +staticValue: )(.*)$', block, re.M)
    return m.group(2) if m else None


def _set_static_value(block, value):
    if _static_value(block) is None:
        raise StarterError('block has no staticValue line')
    return re.sub(r'^( +staticValue: ).*$', lambda m: m.group(1) + value, block, count=1, flags=re.M)


def merge_application(client_text, starter_text, manifest):
    """Core blocks from the starter (in the starter's order); client values kept; client-only blocks appended."""
    app = manifest['application']
    core = set(app['core_blocks'])
    keep_value = set(app['core_blocks_client_value'])
    c_alias, c_items = split_application(client_text)
    _, s_items = split_application(starter_text)
    c_map = dict(c_items)
    out = []
    used = set()
    for key, text in s_items:
        if key in core:
            if key in keep_value and key in c_map:
                text = _set_static_value(text, _static_value(c_map[key]))
            out.append((key, text))
        elif key in c_map:
            out.append((key, c_map[key]))
        else:
            # a client-owned block that the client's file does not have: take the starter's default
            out.append((key, text))
        used.add(key)
    for key, text in c_items:
        if key not in used and key not in core:
            out.append((key, text))
    return join_application(c_alias, out)


def application_client_values(text):
    """The client-owned values of application.apx (for the hash check of ST-S1 and for new_app.py)."""
    alias, items = split_application(text)
    d = dict(items)
    vals = {'alias': alias}
    for key in ('prop name',):
        vals[key] = d.get(key)
    salt = re.search(r'checksumSalt: (\S+)', d.get('sessionStateProtection', ''))
    vals['checksumSalt'] = salt.group(1) if salt else None
    vals['APP_NAME'] = _static_value(d.get('substitution APP_NAME', '')) if 'substitution APP_NAME' in d else None
    vals['APP_CODE'] = _static_value(d.get('appSetting APP_CODE', '')) if 'appSetting APP_CODE' in d else None
    return vals


# --------------------------------------------------------------------------------------------------------------- whole files
def core_static_names(folder, manifest):
    """Names of the core static files present in an application folder (patterns of the manifest)."""
    base = pathlib.Path(folder) / STATIC_DIR
    if not base.is_dir():
        return []
    names = [p.relative_to(base).as_posix() for p in base.rglob('*') if p.is_file()]
    return sorted(n for n in names if any(fnmatch.fnmatchcase(n, pat) for pat in manifest['core_static_files']))


def rewrite_core(client_dir, starter_dir=STARTER, manifest=None):
    """Rewrites only the core-owned parts of the application in client_dir from the starter. Returns a list of changed
    paths (relative). Client pages, client components and client static files are never touched."""
    manifest = manifest or load_manifest(pathlib.Path(starter_dir) / 'starter-manifest.json')
    client_dir = pathlib.Path(client_dir)
    starter_dir = pathlib.Path(starter_dir)
    changed = []

    def write(rel, text):
        p = client_dir / rel
        old = p.read_text(encoding='utf-8') if p.exists() else None
        if old != text:
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text, encoding='utf-8')
            changed.append(rel)

    rel = manifest['application']['file']
    write(rel, merge_application((client_dir / rel).read_text(encoding='utf-8'),
                                 (starter_dir / rel).read_text(encoding='utf-8'), manifest))
    for rel in manifest['core_files']:
        write(rel, (starter_dir / rel).read_text(encoding='utf-8'))
    for rel, patterns in manifest['core_components'].items():
        s_text = (starter_dir / rel).read_text(encoding='utf-8')
        cp = client_dir / rel
        c_text = cp.read_text(encoding='utf-8') if cp.exists() else ''
        write(rel, merge_components(c_text, s_text, patterns))
    # static files: copy the starter's core files, remove stale core files (an older version of a versioned file)
    want = core_static_names(starter_dir, manifest)
    for name in core_static_names(client_dir, manifest):
        if name not in want:
            (client_dir / STATIC_DIR / name).unlink()
            changed.append(STATIC_DIR + '/' + name)
    for name in want:
        src = starter_dir / STATIC_DIR / name
        dst = client_dir / STATIC_DIR / name
        if not dst.exists() or dst.read_bytes() != src.read_bytes():
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, dst)
            changed.append(STATIC_DIR + '/' + name)
    return changed


def client_fingerprint(app_dir, manifest):
    """sha256 of everything the client owns: client pages and files (all files that are not core), the client components of
    shared files and the client values of application.apx. Equal fingerprints before and after a rewrite prove that the
    rewrite did not touch the client's work (check C-04 for client applications)."""
    app_dir = pathlib.Path(app_dir)
    core_paths = set(manifest['core_files']) | set(manifest['core_components']) | {manifest['application']['file']}
    static_core = set(STATIC_DIR + '/' + n for n in core_static_names(app_dir, manifest))
    fp = {}
    for p in sorted(app_dir.rglob('*')):
        if not p.is_file():
            continue
        rel = p.relative_to(app_dir).as_posix()
        if rel in core_paths or rel in static_core or rel == STATIC_APX or rel.startswith('.apex/') \
                or rel == 'starter-manifest.json':
            continue
        fp['file ' + rel] = sha(p.read_bytes())
    for rel, patterns in manifest['core_components'].items():
        p = app_dir / rel
        if p.exists():
            for k, h in client_components(p.read_text(encoding='utf-8'), patterns).items():
                fp['component %s %s' % (rel, k)] = h
    for k, v in application_client_values((app_dir / manifest['application']['file']).read_text(encoding='utf-8')).items():
        fp['value ' + k] = sha(str(v))
    return fp

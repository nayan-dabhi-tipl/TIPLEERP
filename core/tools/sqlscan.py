#!/usr/bin/env python3
"""sqlscan.py - the small SQL script reader shared by the checks C-01 (static scan) and C-06 (upgrade lint), Phase 03b T37.

strip(text)        text with comments and string literals blanked out (same length, same line breaks)
statements(text)   list of Statement(line, kind, text, raw): line = first line of the statement (1-based), kind is
                   'sqlplus' (a SQL*Plus command: set, prompt, column, define, host, @, @@ ...), 'plsql' (create or replace
                   package / trigger / function / procedure / type, declare, begin: ends at a line with only "/") or 'sql'
                   (ends at ";"); text is the stripped lower-case text, raw the original text of the statement.
registry()         {table_name: (class, core_owned_columns, status)} read from core/database/ptl_table_owner.csv
"""
import csv
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
SQLPLUS = re.compile(r'^\s*(set|prompt|column|define|undefine|accept|whenever|host|exit|show|spool|variable|exec|execute|rem|'
                     r'remark|commit|rollback|@@?|clear|break|compute|ttitle|btitle|timing|alter\s+session)\b', re.I)
PLSQL_START = re.compile(r'^\s*(create\s+(or\s+replace\s+)?(editionable\s+|noneditionable\s+)?'
                         r'(package|trigger|function|procedure|type)\b|declare\b|begin\b)', re.I)
ALLOWED_PREFIXES = ('ptl_', 'user_', 'all_', 'apex_', 'dbms_', 'utl_', 'owa_', 'htp', 'sys', 'dual')
VARIABLE_PREFIXES = ('l_', 'p_', 'co_', 'g_', 't_', 'r_', 'c_', 'v_', 'e_')


class Statement:
    def __init__(self, line, kind, text, raw):
        self.line, self.kind, self.text, self.raw = line, kind, text, raw


def strip(text):
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        nxt = text[i:i + 2]
        if nxt == '--':
            j = text.find('\n', i)
            j = n if j < 0 else j
            out.append(' ' * (j - i))
            i = j
        elif nxt == '/*':
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r'[^\n]', ' ', text[i:j]))
            i = j
        elif c in 'qQ' and text[i + 1:i + 2] == "'" and i + 2 < n and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] == '_')):
            d = text[i + 2]
            close = {'[': ']', '{': '}', '(': ')', '<': '>'}.get(d, d)
            j = text.find(close + "'", i + 3)
            j = n if j < 0 else j + 2
            out.append(re.sub(r'[^\n]', ' ', text[i:j]))
            i = j
        elif c == "'":
            j = i + 1
            while j < n:
                if text[j] == "'":
                    if text[j + 1:j + 2] == "'":
                        j += 2
                        continue
                    break
                j += 1
            j = min(j + 1, n)
            out.append(re.sub(r'[^\n]', ' ', text[i:j]))
            i = j
        else:
            out.append(c)
            i += 1
    return ''.join(out)


def statements(text):
    clean = strip(text)
    clines = clean.split('\n')
    rlines = text.split('\n')
    result = []
    buf, raw, start, kind = [], [], None, None
    for idx, line in enumerate(clines):
        if kind is None:
            if not line.strip():
                continue
            if SQLPLUS.match(line):
                result.append(Statement(idx + 1, 'sqlplus', line.strip().lower(), rlines[idx]))
                continue
            start = idx + 1
            kind = 'plsql' if PLSQL_START.match(line) else 'sql'
            buf, raw = [], []
        if kind == 'plsql':
            if line.strip() == '/':
                result.append(Statement(start, 'plsql', '\n'.join(buf).lower(), '\n'.join(raw)))
                kind = None
                continue
            buf.append(line)
            raw.append(rlines[idx])
        else:
            pos = line.find(';')
            if pos < 0:
                buf.append(line)
                raw.append(rlines[idx])
            else:
                buf.append(line[:pos])
                raw.append(rlines[idx])
                result.append(Statement(start, 'sql', '\n'.join(buf).lower(), '\n'.join(raw)))
                kind = None
                rest = line[pos + 1:]
                if rest.strip():
                    result.extend(statements(rest))
    if kind is not None and buf:
        result.append(Statement(start, kind, '\n'.join(buf).lower(), '\n'.join(raw)))
    return result


def registry(path=None):
    path = pathlib.Path(path) if path else ROOT / 'core' / 'database' / 'ptl_table_owner.csv'
    out = {}
    with open(path, newline='', encoding='utf-8') as fh:
        for r in csv.DictReader([l for l in fh if l.strip() and not l.lstrip().startswith('#')]):
            cols = {c.strip().lower() for c in (r.get('core_owned_columns') or '').split(';') if c.strip()}
            out[r['table_name'].strip().lower()] = (r['class'].strip(), cols, r['status'].strip())
    return out


def allowed_name(name):
    n = name.lower().split('.')[-1]
    return (n.startswith(ALLOWED_PREFIXES) or n.startswith(VARIABLE_PREFIXES)
            or n in ('table', 'xmltable', 'json_table', 'lateral', 'set', 'localtimestamp', 'sysdate', 'systimestamp',
                     'current_date', 'current_timestamp'))


CTE = re.compile(r'(?:\bwith|,)\s*([a-z_]\w*)\s+as\s*\(')


def cte_names(text):
    """Names of the common table expressions (with x as (...)) of a statement: they are not schema objects."""
    return set(CTE.findall(text))

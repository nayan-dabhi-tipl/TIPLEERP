#!/usr/bin/env python3
"""apx_semantic_diff.py - compare two APEXlang source folders by meaning, not by text order.

Usage: python3 tools/dev/apx_semantic_diff.py <folder A> <folder B>
Each .apx file is parsed into a tree (blocks "name (" / "name {" and properties "key: value", fenced code kept
verbatim); the children of every block are sorted, so a different property or component order is not a difference.
Prints, per file, the property paths that exist only in A (<) or only in B (>). Exit 0 when equal, 1 otherwise.
Read-only. Written for module-v1 STEP 1 (capture the live DEV state).
"""
import json
import os
import re
import sys


def parse(lines):
    root = []
    stack = [root]
    i = 0
    while i < len(lines):
        raw = lines[i].rstrip('\n')
        line = raw.strip()
        i += 1
        if not line:
            continue
        if line in (')', '}'):
            if len(stack) > 1:
                stack.pop()
            continue
        if line.endswith('(') or line.endswith('{'):
            node = [normal(line[:-1].strip()), []]
            stack[-1].append(node)
            stack.append(node[1])
            continue
        m = re.match(r'^([^:]+):\s*(.*)$', line)
        if m and m.group(2) == '' and i < len(lines) and lines[i].strip().startswith('```'):
            fence = []
            i += 1
            while i < len(lines) and lines[i].strip() != '```':
                fence.append(lines[i].strip())
                i += 1
            i += 1
            value = fence[0] if len(fence) == 1 else '```' + '\n'.join(fence) + '```'
            stack[-1].append(m.group(1).strip() + ': ' + value)
            continue
        stack[-1].append(normal(line))
    return root


# export noise: the APEX export omits defaults that a hand-written source states, quotes some names, adds ids
NOISE = re.compile(r'executionMappingIdentifier:')
DEFAULTS = {'debugging: false', 'allowFeedback: false', 'language: plsql', 'sessionStateProtection: restricted',
            'point: beforeHeader', 'evaluationType: perPageView'}


def normal(line):
    return re.sub(r'"([^"\s]+)"', r'\1', line)


def flatten(tree, prefix=''):
    out = set()
    for child in tree:
        if isinstance(child, list):
            path = prefix + '/' + child[0]
            if not child[1]:
                out.add(path + ' {}')
            out |= flatten(child[1], path)
        elif not NOISE.search(child) and child not in DEFAULTS:
            out.add(prefix + ' :: ' + child)
    return out


def load(folder):
    data = {}
    for base, dirs, files in os.walk(folder):
        dirs[:] = [d for d in dirs if d != '.apex']
        for name in files:
            path = os.path.join(base, name)
            rel = os.path.relpath(path, folder)
            if name.endswith('.apx'):
                with open(path, encoding='utf-8') as fh:
                    data[rel] = flatten(parse(fh.readlines()))
            elif name.endswith('.json'):
                with open(path, encoding='utf-8') as fh:
                    try:
                        obj = json.load(fh)
                    except ValueError:
                        obj = {}
                data[rel] = set(json_paths(obj))
            else:
                with open(path, 'rb') as fh:
                    data[rel] = {'bytes:' + str(hash(fh.read()))}
    return data


def json_paths(obj, prefix=''):
    if isinstance(obj, dict):
        for k, v in obj.items():
            yield from json_paths(v, prefix + '/' + str(k))
    elif isinstance(obj, list):
        for v in obj:
            yield from json_paths(v, prefix + '[]')
    else:
        yield prefix + ' = ' + json.dumps(obj)


def main():
    a, b = load(sys.argv[1]), load(sys.argv[2])
    differ = False
    for rel in sorted(set(a) | set(b)):
        if rel not in a:
            print(f'> only in B: {rel}')
            differ = True
            continue
        if rel not in b:
            print(f'< only in A: {rel}')
            differ = True
            continue
        only_a, only_b = sorted(a[rel] - b[rel]), sorted(b[rel] - a[rel])
        if only_a or only_b:
            differ = True
            print(f'== {rel}')
            for p in only_a:
                print('  < ' + p.replace('\n', '\\n')[:300])
            for p in only_b:
                print('  > ' + p.replace('\n', '\\n')[:300])
    return 1 if differ else 0


if __name__ == '__main__':
    sys.exit(main())

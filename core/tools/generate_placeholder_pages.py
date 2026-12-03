#!/usr/bin/env python3
"""generate_placeholder_pages.py - dev tool of Phase 03 (D-053).

Writes one placeholder APEXlang page per menu of DEMO-FIN and DEMO-INV so that the menu links of the portal can be tested
before Phase 07 generates the real application shells. Every page belongs to the build option PTL_PLACEHOLDER; Phase 07
removes every component that uses it.
The status of the build option is Include: the default status Exclude would remove the pages from the running
application (HTTP 404) and the portal links would not work.

Input : a tab separated file with the header app_code, menu_code, menu_name, page_alias
        (default core/tools/placeholder_menus.tsv, made from ptl_menu with the SQL in the README of phase 03).
Output: samples/demo/apex/<app>/pages/p<number>-<alias>.apx (page numbers from 101) and the build option in
        samples/demo/apex/<app>/shared-components/build-options.apx.
Usage : python3 core/tools/generate_placeholder_pages.py [menus.tsv]
The generated pages call no package, hold no HTML and no inline code (rules of D-046).
"""
import csv
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
APEX_DIR = ROOT / 'samples' / 'demo' / 'apex'
APPS = {'FIN': 'demo-fin', 'INV': 'demo-inv'}
FIRST_PAGE = 101
BUILD_OPTION = ('\nbuildOption ptl-placeholder (\n    name: PTL Placeholder\n    status {\n        status: include\n    }\n)\n')

PAGE = """page {number} (
    name: {name}
    alias: {alias}
    title: {name}
    appearance {{
        pageTemplate: @/standard
        templateOptions: #DEFAULT#
    }}
    navigation {{
        cursorFocus: doNotFocusCursor
    }}
    security {{
        pageAccessProtection: argumentsMustHaveChecksum
        formAutoComplete: false
    }}
    config {{
        buildOption: @ptl-placeholder
    }}

    region placeholder (
        name: {name}
        type: staticContent
        layout {{
            sequence: 10
            slot: body
        }}
        appearance {{
            template: @/standard
            templateOptions: [
                #DEFAULT#
                js-headingLevel-1
            ]
        }}
        source {{
            htmlCode: This page is a placeholder. It is built in a later phase.
        }}
    )

)
"""


def main():
    tsv = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parent / 'placeholder_menus.tsv'
    with open(tsv, newline='', encoding='utf-8') as handle:
        rows = list(csv.DictReader(handle, delimiter='\t'))
    for code, folder in APPS.items():
        app_dir = APEX_DIR / folder
        pages = app_dir / 'pages'
        for old in pages.glob('p001??-*.apx'):
            old.unlink()
        number = FIRST_PAGE
        for row in [r for r in rows if r['app_code'] == code]:
            slug = re.sub(r'[^a-z0-9]+', '-', row['page_alias'].lower()).strip('-')
            text = PAGE.format(number=number, name=row['menu_name'], alias=row['page_alias'])
            (pages / 'p{:05d}-{}.apx'.format(number, slug)).write_text(text, encoding='utf-8')
            number += 1
        options = app_dir / 'shared-components' / 'build-options.apx'
        content = options.read_text(encoding='utf-8')
        if 'buildOption ptl-placeholder' not in content:
            options.write_text(content.rstrip('\n') + '\n' + BUILD_OPTION, encoding='utf-8')
        print(code, number - FIRST_PAGE, 'pages')


if __name__ == '__main__':
    main()

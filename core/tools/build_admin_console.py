#!/usr/bin/env python3
"""Generates core/apex/ptl-admin (PTL-ADMIN, module-v1 STEP 5) from the starter shell plus the console pages.
The generated APEXlang files are the committed source; rerun this tool (then core/tools/build-assets.sh) to
rebuild them from the starter. Every run writes a new checksum salt. Usage: python3 core/tools/build_admin_console.py"""
import json, pathlib, re, secrets, shutil, sys, textwrap

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / 'core/apex/ptl-starter'
DST = ROOT / 'core/apex/ptl-admin'
VERSION = (ROOT / 'core/assets/VERSION').read_text().strip()
# UI fix 1: own version of the console files (ptl-admin.css/js, ptl-access.js)
AVERSION = (ROOT / 'core/assets/ADMIN_VERSION').read_text().strip()


def ind(text, n):
    pad = ' ' * n
    return '\n'.join((pad + l) if l.strip() else l for l in text.split('\n'))


def block(name, body):
    return name + ' {\n' + ind(body.strip('\n'), 4) + '\n}'


def code(kind, text):
    """a fenced code property value"""
    return '\n' + ind('```' + kind + '\n' + textwrap.dedent(text).strip('\n') + '\n```', 4)


# ------------------------------------------------------------------ components
def region(rid, name, rtype, seq, slot='body', template='@/standard', extra='', parent=None, tmpl_opts='#DEFAULT#'):
    lay = f'sequence: {seq}\n' + (f'parentRegion: @{parent}\nslot: subRegions' if parent else f'slot: {slot}')
    out = [f'region {rid} (', f'    name: {name}', f'    type: {rtype}',
           ind(block('layout', lay), 4),
           ind(block('appearance', f'template: {template}\ntemplateOptions: {tmpl_opts}'), 4)]
    if extra:
        out.append(ind(extra.strip('\n'), 4))
    out.append(')')
    return '\n'.join(out)


def plsql_region(rid, name, seq, plsql, slot='body', template='@/standard', parent=None, cond=None):
    extra = block('source', 'plsqlCode:' + code('plsql', plsql))
    if cond:
        extra += '\n' + cond
    return region(rid, name, 'plSqlDynamicContent', seq, slot, template, extra, parent)


def static_region(rid, name, seq, html, slot='body', template='@/standard', parent=None, cond=None, opts='#DEFAULT#'):
    extra = block('source', 'htmlCode:' + code('html', html))
    if cond:
        extra += '\n' + cond
    return region(rid, name, 'staticContent', seq, slot, template, extra, parent, opts)


def buttons_region(rid='buttons', seq=90, slot='dialogFooter'):
    return region(rid, 'Buttons', 'staticContent', seq, slot, '@/buttons-container')


COLOR_SETTINGS = block('settings', 'useDefaults: false\ndisplayAs: nativeColorPicker')


def read_only_when_saved():
    # the business key can not change after the first save (the row version exists only for a saved row)
    return block('readOnly', f'type: itemIsNotNull\nitem: {P}ROW_VERSION')


# Phase 11 (D-183): the second field of a pair stands next to the first one from 768 px (stacked on a phone)
SAME_ROW = {'P10_SHORT_NAME', 'P10_LOGO_DARK', 'P20_DEFAULT_MODE', 'P20_COPY_NAME', 'P31_APP_NAME', 'P31_APEX_APP_ALIAS',
            'P31_HOME_PAGE_ALIAS', 'P31_COLOR_HEX', 'P31_IS_ACTIVE', 'P31_LOGO_DARK', 'P32_APP_CODE', 'P32_COLOR_HEX',
            'P32_LOGO_DARK', 'P41_MENU_NAME', 'P41_APEX_PAGE_ALIAS', 'P41_DISPLAY_SEQ', 'P51_CATEGORY_NAME',
            'P51_DISPLAY_SEQ', 'P61_ROLE_NAME', 'P71_FULL_NAME', 'P71_DESIGNATION', 'P71_IS_DEMO', 'P76_USER_NAME',
            'P77_LOGO_DARK', 'P77_MODE', 'P88_IS_ENABLED'}


def item(name, itype, label, reg, seq, *blocks, template='@/optional-above', width=None, maxlen=None,
         required=False, source=None, start_new_row=True, help_text=None):
    out = [f'pageItem {name} (', f'    type: {itype}']
    if label is not None:
        out.append(ind(block('label', f'label: {label}\nalignment: left'), 4))
    for b in blocks:
        if b:
            if itype in ('checkboxGroup', 'shuttle', 'combobox'):
                b = '\n'.join(x for x in b.split('\n') if not x.strip().startswith(('displayNullValue', 'nullDisplayValue')))
            out.append(ind(b.strip('\n'), 4))
    lay = f'sequence: {seq}\nregion: @{reg}\nslot: regionBody'
    if not start_new_row or name in SAME_ROW:
        lay += '\nstartNewRow: false'
    out.append(ind(block('layout', lay), 4))
    if itype != 'hidden':
        app = f'template: {"@/required-above" if required and template == "@/optional-above" else template}\n' \
              f'templateOptions: #DEFAULT#'
        if width:
            app += f'\nwidth: {width}'
        out.append(ind(block('appearance', app), 4))
    val = []
    if required:
        val.append('valueRequired: true')
    if maxlen:
        val.append(f'maxLength: {maxlen}')
    if val:
        out.append(ind(block('validation', '\n'.join(val)), 4))
    if source:
        out.append(ind(source.strip('\n'), 4))
    if help_text:
        out.append(ind(block('help', f'inlineHelpText: {help_text}'), 4))
    out.append(')')
    return '\n'.join(out)


def form_src(form, column, dtype='varchar2', pk=False):
    s = f'formRegion: @{form}\ncolumn: {column}\ndataType: {dtype}'
    if pk:
        s += '\nprimaryKey: true'
    return block('source', s)


def fn_src(plsql_expr):
    return block('source', f'type: expression\nplsqlExpression: {plsql_expr}')


def lov_sql(sql, null_display=None):
    s = 'type: sqlQuery\nsqlQuery:' + code('sql', sql)
    if null_display:
        s += f'\ndisplayNullValue: true\nnullDisplayValue: {null_display}'
    else:
        s += '\ndisplayNullValue: false'
    return block('lov', s)


def lov_static(pairs, null_display=None, keep_order=False):
    # fix round 1 (TP1-10): a label must not contain a comma (it separates the values); STATIC2 keeps the given order,
    # STATIC sorts the labels alphabetically
    assert not any(',' in d or ';' in d for d, _ in pairs), pairs
    vals = ','.join(f'{d};{r}' for d, r in pairs)
    s = f'type: staticValues\nstaticValues: {"STATIC2" if keep_order else "STATIC"}:{vals}'
    if null_display:
        s += f'\ndisplayNullValue: true\nnullDisplayValue: {null_display}'
    else:
        s += '\ndisplayNullValue: false'
    return block('lov', s)


def button(bid, label, reg, seq, slot='next', hot=False, action=None, cond=None, confirm=None, danger=False,
           static_id=None, validate=True, target_page=None, opts=None, target_items=None):
    # Phase 11 (D-183): in a card the buttons stand at the bottom, the primary one at the right
    if reg not in ('buttons', 'actions'):
        slot = {'next': 'create', 'previous': 'close'}.get(slot, slot)
    beh = ['type: standard']
    if action == 'redirect':
        beh.append('action: redirectThisApp')
        # fix round 1 (TP1-01): values go in the checksummed URL; form region items are kept per request only, so the
        # target page can not read them from session state
        its = ''.join(f'\n        {k}: {v}' for k, v in (target_items or {}).items())
        its = f'\n    items: {{{its}\n    }}' if its else ''
        beh.append(f'target: {{\n    page: {target_page}\n    clearCache: {target_page}{its}\n}}')
    elif action == 'da':
        beh.append('action: definedByDynamicAction')
    if not validate and action != 'redirect':
        beh.append('executeValidations: false')
    if action != 'da':
        beh.append('warnOnUnsavedChanges: doNotCheck')
    if confirm:
        beh.append('requiresConfirmation: true')
    out = [f'button {bid} (', f'    buttonName: {bid.upper().replace("-", "_")}', f'    label: {label}',
           ind(block('layout', f'sequence: {seq}\nregion: @{reg}\nslot: {slot}'), 4)]
    app = 'buttonTemplate: @/text\n'
    if hot:
        app += 'hot: true\n'
    extra_opts = (['t-Button--danger'] if danger else []) + list(opts or [])
    app += ('templateOptions: [\n' + '\n'.join('    ' + o for o in ['#DEFAULT#'] + extra_opts) + '\n]' if extra_opts
            else 'templateOptions: #DEFAULT#')
    out.append(ind(block('appearance', app), 4))
    out.append(ind(block('behavior', '\n'.join(beh)), 4))
    if confirm:
        out.append(ind(block('confirmation', f'message: {confirm}\nstyle: {"danger" if danger else "information"}'), 4))
    if static_id:
        out.append(ind(block('advanced', f'htmlDomId: {static_id}'), 4))
    if cond:
        out.append(ind(cond.strip('\n'), 4))
    out.append(')')
    return '\n'.join(out)


def cond_expr(expr):
    return block('serverSideCondition', f'type: expression\nplsqlExpression: {expr}')


def cond_item_null(itemname, null=True):
    return block('serverSideCondition', f'type: {"itemIsNull" if null else "itemIsNotNull"}\nitem: {itemname}')


def process(pid, name, plsql, seq, when_button=None, when_request=None, success=None, point=None, cond=None):
    out = [f'process {pid} (', f'    name: {name}', '    type: executeCode',
           ind(block('source', 'plsqlCode:' + code('plsql', plsql)), 4)]
    ex = f'sequence: {seq}' + (f'\npoint: {point}' if point else '')
    out.append(ind(block('execution', ex), 4))
    if success:
        out.append(ind(block('successMessage', f'successMessage: {success}'), 4))
    if when_button:
        out.append(ind(block('serverSideCondition', f'whenButtonPressed: @{when_button}'), 4))
    elif when_request:
        out.append(ind(block('serverSideCondition', f'type: requestIsContainedInValue\nvalue: {when_request}'), 4))
    elif cond:
        out.append(ind(cond.strip('\n'), 4))
    out.append(')')
    return '\n'.join(out)


def close_dialog(seq=90, requests='SAVE,CREATE,DELETE'):
    return '\n'.join(['process close-dialog (', '    name: Close Dialog', '    type: closeDialog',
                      ind(block('execution', f'sequence: {seq}'), 4),
                      ind(block('serverSideCondition', f'type: requestIsContainedInValue\nvalue: {requests}'), 4),
                      ')'])


def form_init(form, seq=10):
    return '\n'.join([f'process initialize-form (', f'    name: Initialize form', '    type: formInitialization',
                      f'    formRegion: @{form}', ind(block('execution', f'sequence: {seq}\npoint: beforeHeader'), 4),
                      ')'])


def cancel_da():
    return textwrap.dedent('''\
    dynamicAction cancel-dialog (
        name: Cancel Dialog
        execution {
            sequence: 10
        }
        when {
            event: click
            selectionType: button
            button: @cancel
        }

        action native-dialog-cancel (
            action: cancelDialog
            execution {
                sequence: 10
                fireOnInit: false
            }
        )

    )''')


def refresh_da(reg):
    return textwrap.dedent(f'''\
    dynamicAction {reg}-dialog-closed (
        name: Refresh after dialog
        execution {{
            sequence: 20
        }}
        when {{
            event: apexafterclosedialog
            selectionType: region
            region: @{reg}
        }}

        action native-refresh (
            action: refresh
            affectedElements {{
                selectionType: region
                region: @{reg}
            }}
            execution {{
                sequence: 10
                fireOnInit: false
            }}
        )

    )''')


def branch(seq, page, name='Branch back', when_button=None, items=None, cond_request=None):
    """items (fix 2b-2): page items the target gets, for example {'P31_APP_CODE': '&P31_APP_CODE.'}; needed for a
    page whose key item is not kept in session state between requests"""
    tgt = f'target: {{\n    page: {page}\n}}'
    if items:
        it = '\n'.join(f'        {k}: {v}' for k, v in items.items())
        tgt = f'target: {{\n    page: {page}\n    clearCache: {page}\n    items: {{\n{it}\n    }}\n}}'
    out = ['branch (', f'    name: {name}', ind(block('execution', f'sequence: {seq}'), 4),
           ind(block('behavior', tgt), 4)]
    if when_button:
        out.append(ind(block('serverSideCondition', f'whenButtonPressed: @{when_button}'), 4))
    elif cond_request:
        out.append(ind(block('serverSideCondition', f'type: requestIsContainedInValue\nvalue: {cond_request}'), 4))
    out.append(')')
    return '\n'.join(out)


def ir_default_report(display, break_column=None, sorts=()):
    """the primary report of an interactive report (fix 6-1): the shown columns in order, one control break (group
    header, optional since Phase 11) and the sort columns inside a group (COLUMN or (COLUMN, 'desc')). The columns that
    are not listed stay available under Actions > Columns."""
    out = ['savedReport primary-report (', '    visibility: primaryDefault', ind(block('view', 'rowsPerPage: 50'), 4)]
    for i, col in enumerate(display, 1):
        out.append(f'\n    displayColumn {col} (\n        sequence: {i}\n    )')
    for i, col in enumerate(sorts, 1):
        col, direction = col if isinstance(col, tuple) else (col, 'asc')
        out.append(f'\n    sort (\n        column: {col}\n' + ind(block('sort', f'direction: {direction}\nsequence: {i}'), 8) + '\n    )')
    if break_column:
        out.append(f'\n    controlBreak (\n        column: {break_column}\n' + ind(block('layout', 'sequence: 1'), 8) + '\n    )')
    out.append(')')
    return '\n'.join(out)


def ir(rid, name, seq, sql, cols, link=None, slot='body', link_icon=None, default_report=None):
    """cols: list of (COLUMN, heading, kind) kind: text | hidden | html | nowrap | break | ('badge', CODE) | ('link', ...)
    link_icon (Phase 7 step 2b): (ICON_COLUMN, LABEL_COLUMN) - the icon class and the accessible label of the row link
    come from the query (for example fa-edit / fa-eye), so a read-only row shows a view icon instead of the pencil"""
    extra = block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', sql))
    if link:
        page, items = link
        it = '\n'.join(f'{k}: \\#{v}#\\' for k, v in items.items())
        icon = ('<span role="img" aria-label="Edit" class="fa fa-edit" title="Edit"></span>' if not link_icon else
                f'<span role="img" aria-label="#{link_icon[1]}#" class="fa #{link_icon[0]}#" title="#{link_icon[1]}#"></span>')
        extra += '\n' + block('link', 'linkColumn: customTarget\ntarget: {\n    page: %s\n    clearCache: %s\n    items: {\n%s\n    }\n}\nlinkIcon: %s' % (page, page, ind(it, 8), icon))
    extra += '\n' + block('pagination', 'type: rowRangesXToY')
    extra += '\n' + block('messages', 'whenNoDataFound: Nothing to show here. Change the search or the filter to see more.')
    out = [region(rid, name, 'interactiveReport', seq, slot, '@/standard', extra)[:-1]]
    for i, (col, head, kind) in enumerate(cols, 1):
        if isinstance(kind, tuple) and kind[0] == 'link':
            # a link column: ('link', page, {item: column}, link text)
            _, lpage, litems, ltext = kind
            it = '\n'.join(f'{k}: \\#{v}#\\' for k, v in litems.items())
            c = [f'    column {col} (', '        type: link', ind(block('source', 'dataType: STRING'), 8),
                 ind(block('heading', f'heading: {head}'), 8), ind(block('layout', f'sequence: {i}'), 8),
                 ind(block('link', 'target: {\n    page: %s\n    clearCache: %s\n    items: {\n%s\n    }\n}\nlinkText: %s'
                           % (lpage, lpage, ind(it, 8), ltext)), 8), '    )']
            out.append('\n'.join(c))
            continue
        if isinstance(kind, tuple) and kind[0] == 'badge':
            # UI fix 1: a status badge; the code column gives the colour (class ptl-badge--<code>)
            c = [f'    column {col} (', '        type: plainText', ind(block('source', 'dataType: STRING'), 8),
                 ind(block('heading', f'heading: {head}'), 8), ind(block('layout', f'sequence: {i}'), 8),
                 ind(block('columnFormatting', f'htmlExpression: <span class="ptl-badge ptl-badge--#{kind[1]}#">#{col}#</span>'), 8),
                 '    )']
            out.append('\n'.join(c))
            continue
        if kind in ('nowrap', 'break'):
            # Phase 7 step 2b: a value on one line (dates) or a long value that may break anywhere (ptl-admin.css)
            c = [f'    column {col} (', '        type: plainText', ind(block('source', 'dataType: STRING'), 8),
                 ind(block('heading', f'heading: {head}'), 8), ind(block('layout', f'sequence: {i}'), 8),
                 ind(block('columnFormatting', f'htmlExpression: <span class="ptl-{kind}">#{col}#</span>'), 8),
                 '    )']
            out.append('\n'.join(c))
            continue
        ctype = 'hidden' if kind == 'hidden' else 'plainText'
        dtype = ('DATE' if col.endswith(('_AT', '_ON')) else
                 'NUMBER' if col.endswith(('_SEQ', '_COUNT', '_MS', '_KB')) else 'STRING')
        c = [f'    column {col} (', f'        type: {ctype}', ind(block('source', f'dataType: {dtype}'), 8),
             ind(block('heading', f'heading: {head}'), 8), ind(block('layout', f'sequence: {i}'), 8)]
        if kind == 'html':
            c.append(ind(block('security', 'escapeSpecialChars: true'), 8))
        if kind == 'markup':
            # Phase 6 (D-177): markup a package built and escaped itself (D-063 route R3), for example action links
            c.append(ind(block('security', 'escapeSpecialChars: false'), 8))
        c.append('    )')
        out.append('\n'.join(c))
    if default_report:
        out.append(ind(default_report, 4))
    out.append(')')
    return '\n\n'.join(out)


def classic(rid, name, seq, sql, cols, slot='body', parent=None, cond=None, items_submit=None):
    extra = block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', sql)
                  + (f'\npageItemsToSubmit: {items_submit}' if items_submit else ''))
    if cond:
        extra += '\n' + cond
    extra += '\n' + block('componentAppearance', 'templateType: theme\ntemplate: @/standard\ntemplateOptions: [\n    #DEFAULT#\n    t-Report--stretch\n]')
    out = [region(rid, name, 'classicReport', seq, slot, '@/standard', extra, parent)[:-1]]
    for i, (col, head, kind) in enumerate(cols, 1):
        c = [f'    column {col} (', f'        reportColumnQueryId: {i}', '        derivedColumn: N',
             ind(block('heading', f'heading: {head}'), 8), ind(block('layout', f'sequence: {i}'), 8)]
        if kind == 'hidden':
            c.insert(1, '        type: hidden')
        if kind.startswith('css:'):
            c.append(ind(block('columnFormatting', f'cssClasses: {kind[4:]}'), 8))
        # fix round 1 (TP1-09): APEX sorts a classic report by its first column ascending unless a column says otherwise;
        # sortN-desc = default sort sequence N, newest first
        if kind.startswith('sort'):
            seq_no = kind[4]
            c.append(ind(block('sorting', f'defaultSequence: {seq_no}\ndirection: desc'), 8))
        c.append('    )')
        out.append('\n'.join(c))
    out.append(')')
    return '\n\n'.join(out)


# pages that only preview or filter: leaving them never loses work (menu sync preview selections)
NO_UNSAVED_WARNING = {42, 73}


# page authorization (Phase C, D-166): the console opens for the Module Admin and every App Admin (application scheme
# ptl-admin-console); the portal-level pages are for the Module Admin only, the application pages for the App Admin of
# the selected application. Pages not listed here use ptl-module-admin.
PAGE_AUTH = {1: None, 75: 'ptl-app-admin', 76: 'ptl-app-admin', 77: 'ptl-app-admin', 90: None}
# UI fix 1: icon and subtitle of the page heading (Hero region) of every normal page (docs/ui-standard.md)
PAGE_ICON = {1: 'fa-dashboard', 10: 'fa-image', 11: 'fa-sign-in', 20: 'fa-paint-brush', 21: 'fa-magic',
             30: 'fa-cubes', 40: 'fa-bars', 42: 'fa-refresh', 50: 'fa-tags', 60: 'fa-key', 70: 'fa-user',
             78: 'fa-list-alt', 31: 'fa-cube', 32: 'fa-plus-circle', 73: 'fa-user-plus', 75: 'fa-users', 77: 'fa-gear', 80: 'fa-sliders', 82: 'fa-server', 84: 'fa-heartbeat', 89: 'fa-flag-o', 85: 'fa-toggle-on', 87: 'fa-plug', 90: 'fa-history'}
NARROW_PAGES = {10, 31, 32, 73, 75, 77, 89}
PAGE_SUBTITLE = {78: 'Every attempt to sign in, with its result, address and browser',
                 1: 'The state of the portal at a glance',
                 10: 'Company name, logo and a portal theme made from the logo',
                 11: 'The layout and the pictures of the sign-in page of every application',
                 20: 'The company default, the themes users may choose, and copies of your own',
                 21: 'Colours of one theme, with a live preview and a contrast check',
                 30: 'Every application of the portal, its status and its App Admins',
                 40: 'The menu entries of one application',
                 42: 'Compare the menus of an application with its APEX pages',
                 50: 'The groups in which the menus of every application are shown',
                 60: 'Access through roles, kept for existing users',
                 70: 'Who may sign in, with state and access',
                 80: 'Values that control the portal, grouped by subject',
                 82: 'What the module found out about this database and workspace',
                 85: 'Parts of the portal that can be switched on and off',
                 87: 'Client procedures that run at fixed points of the portal',
                 90: 'Who changed what, and when',
                 31: 'Status, details and logo of one application',
                 32: 'Add a new application to the portal and name its App Admin',
                 73: 'Give one user access to many applications',
                 75: 'Add the users of your application and set their level',
                 77: 'The logo and the default theme of your application, and whether users may choose their own',
                 84: 'Applications, APEX applications, schemas and App IDs that need attention; the check changes '
                     'nothing',
                 89: 'Accept one finding of the health check as known, with the reason'}


def page(pid, name, alias, title, comps, modal=False, comment=None, extra_props=''):
    head = [f'page {pid} (', f'    name: {name}', f'    alias: {alias}', f'    title: {title}']
    if modal:
        head.append(ind(block('appearance', 'pageMode: modalDialog\ndialogTemplate: @/modal-dialog\n'
                                            'templateOptions: #DEFAULT#'), 4))
        head.append(ind(block('dialog', 'chained: false\nresizable: false'), 4))
    else:
        # UI fix 1: the form pages of the access screens use the console content width (ptl-page-narrow)
        head.append(ind(block('appearance', 'pageTemplate: @/standard\ntemplateOptions: #DEFAULT#'
                              + ('\ncssClasses: ptl-page-narrow' if pid in NARROW_PAGES else '')), 4))
    nav = 'cursorFocus: doNotFocusCursor'
    if pid in NO_UNSAVED_WARNING:
        nav += '\nwarnOnUnsavedChanges: false'
    head.append(ind(block('navigation', nav), 4))
    auth = PAGE_AUTH.get(pid, 'ptl-module-admin')
    head.append(ind(block('security', (f'authorizationScheme: @{auth}\n' if auth else '')
                          + 'pageAccessProtection: argumentsMustHaveChecksum\nformAutoComplete: false'), 4))
    if comment:
        head.append(ind(block('comments', f'comments: {comment}'), 4))
    if extra_props:
        head.append(ind(extra_props, 4))
    if not modal:
        # page heading (h1): native Hero region, title = page title
        # UI fix 1: the hero always shows an icon (an empty icon block looked like a coloured square) and, when
        # given, a one-line subtitle
        hero = (static_region('page-title', title, 1, PAGE_SUBTITLE[pid], template='@/hero') if pid in PAGE_SUBTITLE
                else region('page-title', title, 'staticContent', 1, 'body', '@/hero'))
        hero = hero.replace('        template: @/hero\n', f'        template: @/hero\n        icon: {PAGE_ICON.get(pid, "fa-cog")}\n', 1)
        # Phase 11 (D-183): the card of a list page does not repeat the page title (kept for screen readers)
        comps = [hero] + [with_css(c, 'ptl-notitle') if re.match(r'region (?!findings|env |app-users)[a-z-]+ \(\n    name: [^\n]*\n'
                                                                 r'    type: interactiveReport', c) else c for c in comps]
    body = '\n\n'.join(ind(c, 4) for c in comps)
    return '\n'.join(head) + '\n\n' + body + '\n\n)\n'


YN = [('Yes', 'Y'), ('No', 'N')]


def multi_combobox(name, label, reg, seq, sql, src):
    """Small fix 1: a native Combobox with multiple values shown as chips, in place of a shuttle. The session value
    stays the colon separated list of codes (same as the shuttle), so the load and save processes are unchanged.
    Only list values: typed text goes to <item>_MANUAL and is refused (Fix C-2); the save APIs refuse unknown codes.
    Search while typing is the Combobox's own case-insensitive search over the loaded list."""
    combo = item(name, 'combobox', label, reg, seq,
                block('settings', 'multiSelection: true\ninfiniteScroll: false\nfetchOnSearch: false\n'
                                  f'manualEntriesItem: {name}_MANUAL'),
                block('multipleValues', 'type: delimitedList\nseparator: :'),
                block('lov', 'type: sqlQuery\nsqlQuery:' + code('sql', sql)),
                template='@/optional-above', source=src,
                help_text='Type to search, pick one or more. Remove one with its x.') \
        .replace('    appearance {\n        template: @/optional-above\n        templateOptions: #DEFAULT#\n    }',
                 '    appearance {\n        template: @/optional-above\n        templateOptions: #DEFAULT#\n'
                 '        cssClasses: ptl-multi\n    }')
    # Fix C-2: a list with a display column needs a "Manual Entries Item" (APEX refuses to render the page without
    # one; displayExtraValues is not a Combobox property in APEXlang). Typed text that is not in the list lands in
    # <item>_MANUAL and the validation refuses it, so nothing typed is dropped without a word.
    manual = item(f'{name}_MANUAL', 'hidden', None, reg, seq + 1)
    check = '\n'.join([f'validation {name.lower().replace("_", "-")}-listed (',
                       f'    name: Only listed values in {label}',
                       ind(block('execution', f'sequence: {seq}'), 4),
                       ind(block('validation', f'type: expression\nlanguage: plsql\nplsqlExpression: :{name}_MANUAL is null'), 4),
                       ind(block('error', f'errorMessage: {label}: pick values from the list. Typed text that is not '
                                          'in the list is not saved.'), 4),
                       ')'])
    return combo + '\n\n' + manual + '\n\n' + check


def switch(name, label, reg, seq, src=None, help_text=None):
    return item(name, 'switch', label, reg, seq, block('settings', 'useDefaults: false\nonValue: Y\nonLabel: Yes\noffValue: N\noffLabel: No'),
                template='@/optional-above', source=src, help_text=help_text)


def dom_id(comp, dom):
    """adds advanced { htmlDomId } to a region (before its closing parenthesis)"""
    return comp[:comp.rindex(')')] + ind(block('advanced', f'htmlDomId: {dom}'), 4) + '\n)'


def with_css(comp, css):
    """adds cssClasses to the first appearance block of a component (UI fix 1: ptl-card, t-Form--stretchInputs)"""
    a = comp.index('    appearance {')
    b = comp.index('\n    }', a)
    old = comp[a:b].find('\n        cssClasses: ')
    if old >= 0:
        return comp[:b] + ' ' + css + comp[b:] if '\n' not in comp[a + old + 1:b] else comp[:a + old] + comp[a + old:b].replace(
            'cssClasses: ', f'cssClasses: {css} ', 1) + comp[b:]
    return comp[:b] + f'\n        cssClasses: {css}' + comp[b:]


def with_cond(comp, cond):
    """adds a server-side condition block to a region (fix 2b-2)"""
    assert comp.endswith('\n)')
    return comp[:-2] + '\n' + ind(cond.strip('\n'), 4) + '\n)'


def card(rid, name, seq, css='', dom=None, parent=None, opts=None, template='@/standard'):
    """a Standard region used as a card: stretched form fields, centred to the console content width"""
    tmpl = ('[\n    #DEFAULT#\n' + ''.join(f'    {o}\n' for o in opts) + ']') if opts else '#DEFAULT#'
    comp = with_css(region(rid, name, 'staticContent', seq, template=template, parent=parent, tmpl_opts=tmpl),
                    ('ptl-card t-Form--stretchInputs ' + css).strip())
    return dom_id(comp, dom) if dom else comp


def section(rid, name, seq, parent, dom):
    """a section inside a card: Standard region without decoration, its buttons in the header (copy, edit slots)"""
    comp = with_css(region(rid, name, 'staticContent', seq, parent=parent,
                           tmpl_opts='[\n    #DEFAULT#\n    t-Region--noUI\n]'), 'ptl-section t-Form--stretchInputs')
    return dom_id(comp, dom)


def group_section(rid, name, seq, parent):
    """a named group of fields inside a card (Phase 11): a line and a title, no card in a card"""
    return with_css(region(rid, name, 'staticContent', seq, parent=parent,
                           tmpl_opts='[\n    #DEFAULT#\n    t-Region--noUI\n]'), 'ptl-section t-Form--stretchInputs')


# ---------------------------------------------------------------- theme suggestion from the logo (Phase 5, D-181)
LOGO_THEME_FILE = (f'#APP_FILES#ptl-material-color.{AVERSION}.min.js\n'
                   f'    #APP_FILES#ptl-logo-theme.{AVERSION}.min.js')
LOGO_FILE = (block('display', 'displayAs: blockDropzone\ndropzoneDesc: PNG, SVG, JPG or WebP up to 500 KB'),
             block('storage', 'type: appTempFiles\nmaxFileSize: 500'))


def logo_theme(p, reg, seq, note, logo_url='null', request=None, theme_item=None):
    """the components of the suggestion in the card reg: the note, the panel ptl-logo-theme.js fills, the hidden item of the
    choice, the buttons and the Ajax callback. request: Apply submits the page with it; None (registration): no Apply,
    the choice is applied with the registration"""
    out = [with_css(static_region('logo-theme-note', 'About the suggestion', seq, note, slot='regionBody',
                                  template='@/blank-with-attributes', parent=reg), 'ptl-note ptl-lt-note'),
           plsql_region('logo-theme-panel', 'Suggested themes', seq + 1,
                        "begin\n   ptl_logo_theme_pkg.render_panel(\n"
                        f"      p_file_item  => '{p}LOGO',\n      p_value_item => '{p}SUGGESTION',\n"
                        f"      p_logo_url   => {logo_url},\n"
                        f"      p_request    => {chr(39) + request + chr(39) if request else 'null'},\n"
                        f"      p_theme_item => {chr(39) + theme_item + chr(39) if theme_item else 'null'}\n   );\nend;",
                        template='@/blank-with-attributes', parent=reg),
           # set by the script, so not value protected; the server computes and checks the choice again
           item(p + 'SUGGESTION', 'hidden', None, reg, seq + 2, block('settings', 'valueProtected: false'),
                block('sessionState', 'storage: request')),
           with_css(button('lt_cancel', 'Cancel' if request else 'Use no suggestion', reg, 80, slot='close', action='da',
                           static_id='ptl-lt-cancel'), 'u-hidden'),
           button('lt_suggest', 'Suggest a theme from the logo', reg, 81, slot='create', action='da',
                  static_id='ptl-lt-suggest'),
           process('logo-themes', 'LOGO_THEMES',
                   "begin\n   ptl_logo_theme_pkg.serve_checked_themes;\nend;", 15,
                   point='ajaxCallback')]
    if request:
        out.insert(-1, with_css(button('lt_apply', 'Apply theme', reg, 82, slot='create', hot=True, action='da',
                                       static_id='ptl-lt-apply'), 'u-hidden'))
    return out


# ------------------------------------------------------------------ pages
pages = {}  # p09000 (Coming soon) is removed from the copy: the console has no menus of a business application
CMT = 'module-v1 STEP 5 (D-148). Admin Console page; every change goes through ptl_admin_pkg (validation, change log).'

# 1 Dashboard
MODULE_ADMIN_ONLY = block('security', 'authorizationScheme: @ptl-module-admin')
pages['p00001-home.apx'] = page(1, 'Dashboard', 'HOME', 'Dashboard', [
    # Phase 6 (D-177): the health tile, from the stored last run of the check (nothing is checked on a page view)
    plsql_region('health', 'Health', 3, "begin\n   ptl_health_pkg.render_overview_tile;\nend;",
                 template='@/blank-with-attributes', cond=MODULE_ADMIN_ONLY),
    with_css(classic('summary', 'Key figures', 10,
            'select s.summary_label, s.summary_value\n  from ptl_admin_summary_v s\n order by s.display_seq',
            [('SUMMARY_LABEL', 'Figure', 'text'), ('SUMMARY_VALUE', 'Value', 'text')], cond=MODULE_ADMIN_ONLY), 'ptl-kpis'),
    # Phase C (D-166): an App Admin who is not the Module Admin sees the applications they manage
    classic('my-apps', 'My applications', 5,
            'select v.app_name, v.app_code, v.user_count\n  from ptl_admin_app_v v\n where v.is_active = \'Y\'\n'
            '   and ptl_access_pkg.is_app_admin(p_user_name => ptl_session_pkg.get_user_name, p_app_code => v.app_code) = \'Y\'\n'
            ' order by upper(v.app_name)',
            [('APP_NAME', 'Application', 'text'), ('APP_CODE', 'Code', 'text'), ('USER_COUNT', 'Users', 'text')],
            cond=cond_expr("ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) = 'N'")),
    classic('latest-changes', 'Latest changes', 20,
            'select to_char(c.changed_at, \'YYYY-MM-DD HH24:MI\') as changed_at, c.changed_by, c.table_name,\n'
            '       c.business_key, c.action_code, c.column_name\n  from ptl_admin_change_v c\n'
            ' order by c.change_id desc\n fetch first 10 rows only',
            [('CHANGED_AT', 'When', 'sort1-desc'), ('CHANGED_BY', 'Who', 'text'), ('TABLE_NAME', 'Table', 'text'),
             ('BUSINESS_KEY', 'Record', 'text'), ('ACTION_CODE', 'Action', 'text'), ('COLUMN_NAME', 'Column', 'text')],
            cond=MODULE_ADMIN_ONLY),
    classic('latest-errors', 'Latest errors', 30,
            'select to_char(e.logged_at, \'YYYY-MM-DD HH24:MI\') as logged_at, e.module_name,\n'
            '       substr(e.error_message, 1, 200) as error_message\n  from ptl_error_log e\n'
            ' order by e.id desc\n fetch first 10 rows only',
            [('LOGGED_AT', 'When', 'sort1-desc'), ('MODULE_NAME', 'Where', 'text'), ('ERROR_MESSAGE', 'Message', 'text')],
            cond=MODULE_ADMIN_ONLY),
], comment=CMT)

# 10 Branding (5a)
P = 'P10_'
pages['p00010-branding.apx'] = page(10, 'Branding', 'BRANDING', 'Branding', [
    plsql_region('preview', 'Header preview (light and dark mode)', 10,
                 "begin\n   ptl_admin_pkg.render_brand_preview(p_logo_url => apex_page.get_url(\n"
                 "      p_request => 'APPLICATION_PROCESS=PTL_BRAND_LOGO', p_plain_url => true));\nend;"),
    card('company', 'Company', 20),
    card('logo', 'Logo', 30),
    item(P + 'COMPANY_NAME', 'textField', 'Company name', 'company', 10, required=True, maxlen=40, template='@/required-above',
         source=fn_src("ptl_config_pkg.get_text(p_param_code => 'COMPANY_NAME')")),
    item(P + 'SHORT_NAME', 'textField', 'Short name (shown when there is no logo)', 'company', 20, required=True,
         maxlen=5, template='@/required-above', source=fn_src("ptl_config_pkg.get_text(p_param_code => 'COMPANY_SHORT_NAME')"),
         help_text='1 to 5 letters or digits, for example ERP.'),
    switch(P + 'SHOW_ON_PLATE', 'Show the logo on a white plate (for dark headers)', 'company', 30,
           src=block("source", "type: sqlQuerySingleValue\nsqlQuery:" + code("sql", "select json_value(ptl_portal_pkg.get_branding_json, '$.showOnPlate') from dual"))),
    item(P + 'LOGO', 'fileUpload', 'Logo (light mode)', 'logo', 10,
         block('display', 'displayAs: blockDropzone\ndropzoneDesc: PNG, SVG, JPG or WebP up to 500 KB'),
         block('storage', 'type: appTempFiles\nmaxFileSize: 500'), template='@/optional-above',
         help_text='PNG, SVG, JPG or WebP, at most the size of the parameter LOGO_MAX_SIZE_KB. Shown in the header of every page and on the sign-in page. The real file type is checked; an SVG with scripts, event handlers or external references is refused.'),
    item(P + 'LOGO_DARK', 'fileUpload', 'Logo for dark mode (optional)', 'logo', 20,
         block('display', 'displayAs: blockDropzone\ndropzoneDesc: PNG, SVG, JPG or WebP up to 500 KB'),
         block('storage', 'type: appTempFiles\nmaxFileSize: 500'), template='@/optional-above',
         help_text='Shown instead of the light logo when the page is in dark mode. Without it, the light logo is shown on a white plate in dark mode. Needs a light logo.'),
    button('save', 'Save branding', 'company', 10, slot='create', hot=True),
    button('upload', 'Upload logo', 'logo', 10, slot='create', hot=True),
    button('remove_logo', 'Remove logo', 'logo', 20, slot='close', confirm='Remove the logo (and the dark mode logo)? The short name badge is shown instead.',
           danger=True, validate=False, cond=cond_expr('ptl_brand_pkg.get_asset_url(ptl_brand_pkg.co_asset_logo) is not null')),
    button('remove_dark_logo', 'Remove dark mode logo', 'logo', 30, slot='close', confirm='Remove the dark mode logo? The light logo is shown on a white plate in dark mode.',
           danger=True, validate=False, cond=cond_expr('ptl_brand_pkg.get_asset_url(ptl_brand_pkg.co_asset_logo_dark) is not null')),
    # Phase 5 (D-181): the portal default theme from the logo
    card('logo-theme', 'Theme from the logo', 40),
    *logo_theme(P, 'logo-theme', 10,
                'Reads the colours of the logo chosen above, or of the current logo, and suggests portal themes with a '
                'light and a dark version. Apply makes one the portal default theme; a newly chosen logo is saved with '
                'it. Users who chose their own theme keep it.',
                logo_url='ptl_brand_pkg.get_asset_url(ptl_brand_pkg.co_asset_logo)', request='APPLY_LOGO_THEME'),
    process('save-branding', 'Save branding', f"begin\n   ptl_admin_pkg.save_branding(\n      p_company_name  => :{P}COMPANY_NAME,\n"
            f"      p_short_name    => :{P}SHORT_NAME,\n      p_show_on_plate => :{P}SHOW_ON_PLATE\n   );\nend;",
            10, when_button='save', success='Branding saved.'),
    process('upload-logo', 'Upload logo',
            f"begin\n   if :{P}LOGO is not null then\n      ptl_admin_pkg.save_logo_upload(p_upload_name => :{P}LOGO);\n   end if;\n"
            f"   if :{P}LOGO_DARK is not null then\n      ptl_admin_pkg.save_brand_upload(\n"
            f"         p_asset_code  => ptl_brand_pkg.co_asset_logo_dark,\n         p_upload_name => :{P}LOGO_DARK\n      );\n   end if;\nend;",
            20, when_button='upload', success='Logo saved.'),
    process('apply-logo-theme', 'Apply the theme from the logo',
            f"begin\n   if :{P}LOGO is not null then\n      ptl_admin_pkg.save_logo_upload(p_upload_name => :{P}LOGO);\n   end if;\n"
            f"   if :{P}LOGO_DARK is not null then\n      ptl_admin_pkg.save_brand_upload(\n"
            f"         p_asset_code  => ptl_brand_pkg.co_asset_logo_dark,\n         p_upload_name => :{P}LOGO_DARK\n      );\n   end if;\n"
            f"   ptl_logo_theme_pkg.apply_to_portal(p_choice_json => :{P}SUGGESTION);\nend;",
            25, when_request='APPLY_LOGO_THEME',
            success='The theme is now the portal default. Users see it on their next page view.'),
    process('remove-logo', 'Remove logo',
            "begin\n   ptl_admin_pkg.remove_brand_asset(p_asset_code => ptl_brand_pkg.co_asset_logo_dark);\n"
            "   ptl_admin_pkg.remove_logo;\nend;", 30,
            when_button='remove_logo', success='Logo removed.'),
    process('remove-dark-logo', 'Remove dark mode logo',
            "begin\n   ptl_admin_pkg.remove_brand_asset(p_asset_code => ptl_brand_pkg.co_asset_logo_dark);\nend;", 40,
            when_button='remove_dark_logo', success='Dark mode logo removed.'),
    branch(10, 'BRANDING', name='Show the saved branding', cond_request='APPLY_LOGO_THEME'),
], comment=CMT + ' Phase 5 (D-181): theme from the logo.',
   extra_props=block('javaScript', f'fileUrls: [\n    {LOGO_THEME_FILE}\n]'))

# 11 Sign-in page (module-v2b; Phase A D-164): layout of the sign-in page of every application and one card per layout
# with the thumbnail of its own background picture; the picture is changed in the dialog page 12
P = 'P11_'
SIGNIN_CARDS = textwrap.dedent('''\
    region layouts (
        name: Background picture of each layout
        type: cards
        layout {
            sequence: 30
            slot: body
        }
        appearance {
            template: @/cards-container
            templateOptions: #DEFAULT#
        }
        source {
            location: localDatabase
            type: sqlQuery
            sqlQuery:
                ```sql
                select v.signin_layout_code, v.layout_name, v.description, v.picture_text, v.active_badge,
                       v.picture_url, v.is_current, v.action_label
                  from ptl_admin_signin_layout_v v
                 order by v.display_seq
                ```
        }
        componentAppearance {
            layout: grid
            gridColumns: 3
        }
        card {
            cssClasses: ptl-slc ptl-slc--&IS_CURRENT.
            primaryKeyColumn1: SIGNIN_LAYOUT_CODE
        }
        title {
            column: LAYOUT_NAME
        }
        subtitle {
            column: PICTURE_TEXT
        }
        body {
            column: DESCRIPTION
        }
        iconAndBadge {
            badgeColumn: ACTIVE_BADGE
        }
        media {
            advancedFormatting: true
            htmlExpression:
                ```html
                {if PICTURE_URL/}<img class="ptl-slc-img" src="&PICTURE_URL." alt="" loading="lazy" decoding="async">{else/}<span class="ptl-slc-none"><span class="fa fa-image" aria-hidden="true"></span>Theme gradient</span>{endif/}
                ```
            position: first
        }
        messages {
            whenNoDataFound: No sign-in layouts.
        }

        action picture (
            type: button
            label: &ACTION_LABEL.
            layout {
                sequence: 10
                position: primary
            }
            appearance {
                displayType: textWithIcon
                icon: fa-image
            }
            behavior {
                type: redirectThisApp
                target: {
                    page: SIGN-IN-PICTURE
                    clearCache: 12
                    items: {
                        P12_LAYOUT: &SIGNIN_LAYOUT_CODE.
                    }
                }
            }
        )
    )''')
pages['p00011-sign-in.apx'] = page(11, 'Sign-in page', 'SIGN-IN', 'Sign-in page', [
    card('layout', 'Layout in use', 10),
    item(P + 'LAYOUT', 'radioGroup', 'Layout of the sign-in page', 'layout', 10,
         block('settings', 'noOfCols: 1'),
         lov_sql('select sl.layout_name as d, sl.signin_layout_code as r\n  from ptl_signin_layout sl\n'
                 " where sl.is_active = 'Y'\n order by sl.display_seq"),
         template='@/optional-above', required=True, source=fn_src('ptl_brand_pkg.get_signin_layout'),
         help_text='The same sign-in page is used by every application. It follows the company default theme and mode. Each layout shows its own picture (see the cards below); on a phone the picture is a banner above the form.'),
    plsql_region('preview', 'Preview', 20, f"begin\n   ptl_admin_pkg.render_signin_preview(p_layout_code => :{P}LAYOUT);\nend;"),
    button('save', 'Save layout', 'layout', 10, slot='next', hot=True),
    SIGNIN_CARDS,
    process('save-layout', 'Save layout', f"begin\n   ptl_admin_pkg.set_signin_layout(p_layout_code => :{P}LAYOUT);\nend;",
            10, when_button='save', success='Sign-in layout saved.'),
], comment=CMT + ' module-v2b, Phase A (D-164).')

# 12 Sign-in picture (Phase A D-164): upload, replace or remove the own picture of one sign-in layout (dialog of page 11)
P = 'P12_'
HAS_PICTURE = (f'ptl_brand_pkg.get_asset_url(ptl_brand_pkg.get_signin_bg_asset_code(p_layout_code => :{P}LAYOUT))'
               ' is not null')
pages['p00012-sign-in-picture.apx'] = page(12, 'Sign-in picture', 'SIGN-IN-PICTURE', 'Sign-in picture', [
    region('picture', 'Picture of the layout', 'staticContent', 10, 'contentBody', '@/blank-with-attributes'),
    buttons_region(),
    item(P + 'LAYOUT', 'hidden', None, 'picture', 5),
    plsql_region('picture-preview', 'Current picture', 10,
                 f"begin\n   ptl_admin_pkg.render_signin_preview(p_layout_code => :{P}LAYOUT);\nend;",
                 template='@/blank-with-attributes', parent='picture'),
    item(P + 'PICTURE', 'fileUpload', 'New picture', 'picture', 20,
         block('display', 'displayAs: blockDropzone\ndropzoneDesc: JPG, PNG or WebP up to 2 MB, recommended 1920 x 1080'),
         block('storage', 'type: appTempFiles\nmaxFileSize: 2048'), template='@/optional-above',
         help_text='JPG, PNG or WebP (not SVG), at most 2 MB (parameter SIGNIN_BG_MAX_SIZE_KB); recommended 1920 x 1080 pixels. The file content is checked, not only its name. Text on the picture lies under a dark overlay; without a picture the layout uses a gradient of the theme colours.'),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('remove', 'Remove picture', 'buttons', 20, slot='previous',
           confirm='Remove the picture of this layout? The theme gradient is used instead.', danger=True,
           validate=False, cond=cond_expr(HAS_PICTURE)),
    button('upload', 'Upload picture', 'buttons', 30, hot=True, cond=cond_expr(f'not ({HAS_PICTURE})')),
    button('replace', 'Replace picture', 'buttons', 30, hot=True, cond=cond_expr(HAS_PICTURE)),
    process('save-picture', 'Save the picture of the layout',
            f"begin\n   ptl_admin_pkg.save_signin_background(\n      p_layout_code => :{P}LAYOUT,\n"
            f"      p_upload_name => :{P}PICTURE\n   );\nend;",
            10, when_request='UPLOAD,REPLACE', success='Picture saved.'),
    process('remove-picture', 'Remove the picture of the layout',
            f"begin\n   ptl_admin_pkg.remove_signin_background(p_layout_code => :{P}LAYOUT);\nend;",
            20, when_button='remove', success='Picture removed.'),
    # back to the Sign-in page: a branch from a dialog to a normal page closes the dialog and reloads page 11
    branch(10, 'SIGN-IN', name='Back to the Sign-in page'),
    cancel_da(),
], modal=True, comment=CMT + ' Phase A (D-164).')

# 20 Themes (5b)
P = 'P20_'
THEME_LOV = 'select v.theme_name || \' (\' || v.origin_text || \')\' as d, v.theme_code as r\n  from ptl_admin_theme_v v\n order by v.display_seq, v.theme_name'
pages['p00020-themes.apx'] = page(20, 'Themes', 'THEMES', 'Themes', [
    ir('themes', 'Themes', 10,
       'select v.theme_code, v.theme_name, v.origin_text,\n'
       '       case v.is_allowed when \'Y\' then \'Yes\' else \'No\' end as is_allowed,\n'
       '       case v.is_default when \'Y\' then \'Yes\' else \'No\' end as is_default,\n'
       '       v.user_count\n  from ptl_admin_theme_v v',
       [('THEME_CODE', 'Code', 'text'), ('THEME_NAME', 'Theme', 'text'), ('ORIGIN_TEXT', 'Origin', 'text'),
        ('IS_ALLOWED', 'Users may choose it', 'text'), ('IS_DEFAULT', 'Company default', 'text'),
        ('USER_COUNT', 'Users who chose it', 'text')],
       link=(21, {'P21_THEME': 'THEME_CODE'})),
    card('company-default', 'Company default and themes for users', 20),
    item(P + 'DEFAULT_THEME', 'selectList', 'Company default theme', 'company-default', 10,
         lov_sql('select v.theme_name as d, v.theme_code as r\n  from ptl_admin_theme_v v\n where v.is_allowed = \'Y\'\n order by v.display_seq'),
         required=True, source=fn_src("ptl_config_pkg.get_text(p_param_code => 'DEFAULT_THEME_CODE')")),
    item(P + 'DEFAULT_MODE', 'radioGroup', 'Company default mode', 'company-default', 20,
         block('settings', 'noOfCols: 3'), lov_static([('Light', 'LIGHT'), ('Dark', 'DARK'), ('System', 'SYSTEM')]),
         template='@/optional-above', required=True,
         source=fn_src("ptl_config_pkg.get_text(p_param_code => 'DEFAULT_THEME_MODE')")),
    item(P + 'ALLOWED', 'checkboxGroup', 'Themes users may choose', 'company-default', 30,
         block('settings', 'noOfCols: 2'),
         lov_sql('select v.theme_name || \' (\' || v.origin_text || \')\' as d, v.theme_code as r\n  from ptl_admin_theme_v v\n order by v.display_seq'),
         template='@/optional-above',
         source=block('source', "type: functionBody\nplsqlFunctionBody:" + code('plsql', "declare\n   l_list varchar2(4000 char);\nbegin\n   select listagg(v.theme_code, ':') within group (order by v.display_seq)\n     into l_list\n     from ptl_admin_theme_v v\n    where v.is_allowed = 'Y';\n   return l_list;\nend;")),
         help_text='The feature switch THEME_SWITCHER (Feature switches) decides whether users can choose at all.'),
    button('save', 'Save', 'company-default', 10, hot=True),
    region('copy', 'Copy a theme into a client theme', 'staticContent', 30),
    item(P + 'COPY_SOURCE', 'selectList', 'Theme to copy', 'copy', 10, lov_sql(THEME_LOV, '- Choose -')),
    item(P + 'COPY_CODE', 'textField', 'New theme code', 'copy', 20, maxlen=50,
         help_text='Capital letters, digits and _, for example ACME_BLUE.'),
    item(P + 'COPY_NAME', 'textField', 'New theme name', 'copy', 30, maxlen=200),
    button('copy', 'Copy theme', 'copy', 10),
    process('save-themes', 'Save theme settings',
            f"begin\n   ptl_admin_pkg.set_allowed_themes(p_theme_codes => :{P}ALLOWED);\n"
            f"   ptl_admin_pkg.set_company_theme(p_theme_code => :{P}DEFAULT_THEME, p_mode_code => :{P}DEFAULT_MODE);\nend;",
            10, when_button='save', success='Theme settings saved.'),
    process('copy-theme', 'Copy theme',
            f"begin\n   ptl_admin_pkg.copy_theme(\n      p_source_code => :{P}COPY_SOURCE,\n      p_theme_code  => :{P}COPY_CODE,\n"
            f"      p_theme_name  => :{P}COPY_NAME\n   );\n   :P21_THEME := upper(:{P}COPY_CODE);\nend;",
            20, when_button='copy', success='Theme copied. Change its colours below and save.'),
    branch(10, 21, 'To the customizer', when_button='copy'),
], comment=CMT)

# 21 Theme customizer (5b)
P = 'P21_'
TOKENS = [
    ('Header & logo', [('HEADER_BG', 'Header background'), ('HEADER_TEXT', 'Header text & icons'),
                       ('LOGO_BADGE_BG', 'Logo badge'), ('LOGO_BADGE_TEXT', 'Logo badge text')]),
    ('Buttons', [('BUTTON_PRIMARY_BG', 'Primary button'), ('BUTTON_PRIMARY_TEXT', 'Primary button text'),
                 ('BUTTON_SECONDARY_BG', 'Secondary button'), ('BUTTON_SECONDARY_TEXT', 'Secondary button text')]),
    ('Text & links', [('TEXT_MAIN', 'Main text'), ('TEXT_SECONDARY', 'Secondary text'),
                      ('LINK_ACTIVE', 'Links & active items'), ('SELECTED_BG', 'Selected item background')]),
    ('Backgrounds', [('PAGE_BG', 'Page background'), ('CARD_BG', 'Cards & panels'), ('SOFT_PANEL_BG', 'Soft panels & hover'),
                     ('BORDER', 'Borders & dividers'), ('TABLE_HEADER_BG', 'Table header')]),
    ('Menu & icons', [('MENU_BG', 'Menu bar / sidebar'), ('MENU_TEXT', 'Menu text'), ('ICON', 'Menu & app icons'),
                      ('CHART_BAR', 'Charts & progress bars')]),
    ('Continue card', [('CONTINUE_CARD_BG', 'Card background'), ('CONTINUE_CARD_TEXT', 'Card text')]),
    ('Status colours', [('STATUS_SUCCESS', 'Approved / success'), ('STATUS_WARNING', 'Pending / warning'),
                        ('STATUS_ERROR', 'Rejected / error')]),
]
assert sum(len(t) for _, t in TOKENS) == 26
IS_CLIENT = f"(select v.theme_code from ptl_admin_theme_v v where v.theme_code = :{P}THEME and v.theme_origin_code = 'CLIENT')"
client_cond = block('serverSideCondition', 'type: rowsReturned\nsqlQuery:' + code('sql', f"select 1\n  from ptl_admin_theme_v v\n where v.theme_code = :{P}THEME\n   and v.theme_origin_code = 'CLIENT'"))
core_cond = block('serverSideCondition', 'type: noRowsReturned\nsqlQuery:' + code('sql', f"select 1\n  from ptl_admin_theme_v v\n where v.theme_code = :{P}THEME\n   and v.theme_origin_code = 'CLIENT'"))
feat_on = "ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_theme_customizer) = 'Y'"
feat_off = "ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_theme_customizer) = 'N'"
comps = [
    card('choose', 'Theme and mode', 10),
    item(P + 'THEME', 'selectList', 'Theme', 'choose', 10,
         lov_sql('select v.theme_name || \' (\' || v.origin_text || \')\' as d, v.theme_code as r\n  from ptl_admin_theme_v v\n order by v.display_seq'),
         required=True),
    item(P + 'MODE', 'radioGroup', 'Mode', 'choose', 20, block('settings', 'noOfCols: 2'),
         lov_static([('Light', 'LIGHT'), ('Dark', 'DARK')]), template='@/optional-above', start_new_row=False),
    item(P + 'LOADED', 'hidden', None, 'choose', 30),
    item(P + 'PRESET', 'selectList', 'Start from a preset', 'choose', 40, lov_sql(THEME_LOV, '- Choose a theme -'),
         help_text='Loads the colours of another theme in the chosen mode. Nothing is saved until Save.'),
    button('load', 'Open', 'choose', 10, validate=False),
    button('apply_preset', 'Apply preset', 'choose', 20, validate=False),
    static_region('readonly-note', 'Read only', 15,
                  'This is a shipped theme: it is read only and an upgrade may change it. Copy it into a client theme '
                  '(Themes page) to change its colours.', cond=core_cond, template='@/alert',
                  opts='[\n    #DEFAULT#\n    t-Alert--horizontal\n    t-Alert--defaultIcons\n    t-Alert--info\n]'),
    static_region('off-note', 'Customizer off', 16,
                  'The theme customizer is switched off (Feature switches: THEME_CUSTOMIZER). Colours can be viewed but not saved.',
                  cond=cond_expr(feat_off), template='@/alert',
                  opts='[\n    #DEFAULT#\n    t-Alert--horizontal\n    t-Alert--defaultIcons\n    t-Alert--warning\n]'),
    plsql_region('preview', 'Live preview', 20, f"begin\n   ptl_admin_pkg.render_theme_preview(p_item_prefix => '{P}');\nend;"),
    card('colours', 'Colours', 30),
]
seq = 10
for gi, (group, toks) in enumerate(TOKENS, 1):
    rid = 'grp-' + re.sub(r'[^a-z]+', '-', group.lower()).strip('-')
    comps.append(group_section(rid, group, gi * 10, 'colours'))
    for ti, (tok, label) in enumerate(toks, 1):
        comps.append(item(P + tok, 'colorPicker', label, rid, ti * 10, COLOR_SETTINGS, required=True,
                          start_new_row=ti % 4 == 1))
# module-v2: one text item per design token (P21_D_<TOKEN>), grouped as in the registry (core/tools/premium_themes.json)
DESIGN = json.loads((ROOT / 'core/tools/premium_themes.json').read_text())['design_tokens']
DESIGN_GROUPS = []
for tok in DESIGN:
    if tok[2] not in DESIGN_GROUPS:
        DESIGN_GROUPS.append(tok[2])
for gi, group in enumerate(DESIGN_GROUPS, 1):
    rid = 'dgrp-' + re.sub(r'[^a-z]+', '-', group.lower()).strip('-')
    comps.append(group_section(rid, group, gi * 10, 'design'))
    for ti, tok in enumerate([t for t in DESIGN if t[2] == group], 1):
        comps.append(item(P + 'D_' + tok[0], 'textField', tok[1], rid, ti * 10, maxlen=1000,
                          help_text=tok[5] + ' Kind of value: ' + tok[4].lower() + ' (checked when saved).'))
comps += [
    switch(P + 'SINGLE_ICON', 'Use one icon colour for all applications', 'colours', 900,
           src=fn_src("ptl_config_pkg.get_text(p_param_code => 'APP_ICON_SINGLE_COLOUR')"),
           help_text='Off: every application keeps its own colour. On: all application icons use Menu & app icons.'),
    classic('contrast', 'Contrast check (WCAG AA)', 40,
            f"select c.pair_label, c.text_colour, c.back_colour, to_char(c.contrast_ratio, 'fm990.00') || ':1' as ratio,\n"
            f"       to_char(c.required_ratio, 'fm990.0') || ':1' as required, c.result_code\n"
            f"  from table(ptl_admin_pkg.contrast_report(ptl_admin_pkg.tokens_json_from_items('{P}'))) c",
            [('PAIR_LABEL', 'Pair', 'text'), ('TEXT_COLOUR', 'Colour', 'text'), ('BACK_COLOUR', 'On', 'text'),
             ('RATIO', 'Contrast', 'text'), ('REQUIRED', 'Needed', 'text'), ('RESULT_CODE', 'Result', 'text')]),
    # module-v2: the design tokens of a theme with a design profile (premium themes and their client copies)
    region('design', 'Design (premium themes)', 'staticContent', 35,
           extra=block('serverSideCondition', 'type: rowsReturned\nsqlQuery:' + code(
               'sql', f"select 1\n  from ptl_theme_design_token tdt\n where tdt.theme_code = :{P}THEME\n"
                      f"   and tdt.mode_code = :{P}MODE"))),
    card('css', 'Theme CSS', 50),
    item(P + 'CSS', 'textarea', 'CSS of these colours', 'css', 10, block('advanced', 'cssClasses: ptl-css-text'),
         template='@/optional-above', source=fn_src(f"ptl_admin_pkg.get_tokens_css(ptl_admin_pkg.tokens_json_from_items('{P}'))"),
         help_text='Read only. Copy CSS copies this text.'),
    buttons_region('actions', 5, 'body'),
    button('save', 'Save', 'actions', 40, hot=True, cond=block('serverSideCondition', 'type: rowsReturned\nsqlQuery:' + code('sql', f"select 1\n  from ptl_admin_theme_v v\n where v.theme_code = :{P}THEME\n   and v.theme_origin_code = 'CLIENT'\n   and ptl_feature_pkg.is_enabled(p_feature_code => 'THEME_CUSTOMIZER') = 'Y'"))),
    button('check', 'Check contrast', 'actions', 30),
    button('reset', 'Reset', 'actions', 20, slot='previous', validate=False),
    button('cancel_edit', 'Cancel', 'actions', 10, slot='previous', validate=False, action='redirect', target_page=20),
    button('copy_css', 'Copy CSS', 'actions', 25, action='da', static_id='ptl-copy-css'),
    process('default-theme', 'Default theme and mode',
            f"begin\n   if :{P}THEME is null then\n      :{P}THEME := ptl_config_pkg.get_text(p_param_code => 'DEFAULT_THEME_CODE');\n   end if;\n"
            f"   if :{P}MODE is null then\n      :{P}MODE := 'LIGHT';\n   end if;\nend;", 10, point='beforeHeader'),
    process('load-colours', 'Load the saved colours',
            f"begin\n   ptl_admin_pkg.load_theme_items(p_theme_code => :{P}THEME, p_mode_code => :{P}MODE, p_item_prefix => '{P}');\n"
            f"   :{P}LOADED := :{P}THEME || '/' || :{P}MODE;\nend;", 20, point='beforeHeader',
            cond=cond_expr(f":{P}LOADED is null or :{P}LOADED <> :{P}THEME || '/' || :{P}MODE")),
    process('save-colours', 'Save colours',
            f"begin\n   ptl_admin_pkg.save_theme_tokens(\n      p_theme_code  => :{P}THEME,\n      p_mode_code   => :{P}MODE,\n"
            f"      p_tokens_json => ptl_admin_pkg.tokens_json_from_items('{P}')\n   );\n"
            f"   ptl_admin_pkg.save_design_tokens(\n      p_theme_code  => :{P}THEME,\n      p_mode_code   => :{P}MODE,\n"
            f"      p_tokens_json => ptl_admin_pkg.design_json_from_items('{P}')\n   );\n"
            f"   ptl_admin_pkg.set_single_icon_colour(p_is_single => :{P}SINGLE_ICON);\nend;", 10, when_button='save',
            success='Theme saved for all users.'),
    process('reset-colours', 'Reset to the saved colours',
            f"begin\n   :{P}LOADED := null;\nend;", 20, when_request='RESET,LOAD'),
    process('apply-preset', 'Apply a preset',
            f"begin\n   if :{P}PRESET is not null then\n      ptl_admin_pkg.load_theme_items(p_theme_code => :{P}PRESET, p_mode_code => :{P}MODE, p_item_prefix => '{P}');\n"
            f"   end if;\nend;", 30, when_button='apply_preset', success='Preset loaded. Save to keep it.'),
]
pages['p00021-theme-customizer.apx'] = page(21, 'Theme customizer', 'THEME-CUSTOMIZER', 'Theme customizer', comps,
                                            comment=CMT + ' 26 colour items P21_<TOKEN_CODE>; shipped themes read only.')

# 30 Applications (5c). Phase 4 (D-170): status badge, App ID, schema, a status filter; new applications only through
# Register application (32); every row opens the application page (31) with its status actions.
P = 'P30_'
STATUS_PAIRS = [('Registered', 'REGISTERED'), ('Provisioning', 'PROVISIONING'), ('In setup', 'SETUP'), ('Live', 'LIVE'),
                ('Disabled', 'DISABLED'), ('Archived', 'ARCHIVED'), ('Failed', 'FAILED')]
pages['p00030-applications.apx'] = page(30, 'Applications', 'APPLICATIONS', 'Applications', [
    card('filter', 'Show', 5, css='ptl-filter ptl-notitle'),
    # fix 2b-1 (D-175): while a provisioning run is going on, a marker makes ptl-admin.js reload the list
    plsql_region('poll', 'Provisioning progress', 20, "begin\n   ptl_registry_pkg.render_poll_marker;\nend;",
                 template='@/blank-with-attributes', parent='filter'),
    item(P + 'STATUS', 'selectList', 'Status', 'filter', 10, lov_static(STATUS_PAIRS, 'All statuses'),
         block('settings', 'pageActionOnSelection: submitPage\nexecuteValidations: false'), template='@/optional-above'),
    with_css(ir('apps', 'Applications', 10,
       'select v.app_code, v.app_name, v.status_code, v.status_label, v.apex_app_id, v.schema_name, v.app_admin_names,\n'
       '       v.user_count, v.registered_on, v.status_message, v.app_group_name, v.apex_app_alias, v.link_status,\n'
       '       v.active_menu_count, v.display_seq\n  from ptl_admin_app_v v\n'
       ' where (:P30_STATUS is null or v.status_code = :P30_STATUS)',
       [('APP_NAME', 'Name', 'text'), ('APP_CODE', 'Code', 'text'), ('STATUS_CODE', 'Status code', 'hidden'),
        ('STATUS_LABEL', 'Status', ('badge', 'STATUS_CODE')), ('APEX_APP_ID', 'App ID', 'text'),
        ('SCHEMA_NAME', 'Schema', 'text'), ('APP_ADMIN_NAMES', 'App Admins', 'text'), ('USER_COUNT', 'Users', 'text'),
        ('REGISTERED_ON', 'Registered on', 'text'), ('STATUS_MESSAGE', 'Next step', 'text'),
        ('APP_GROUP_NAME', 'Group', 'text'), ('APEX_APP_ALIAS', 'APEX alias', 'text'),
        ('LINK_STATUS', 'APEX application', 'text'), ('ACTIVE_MENU_COUNT', 'Active menus', 'text'),
        ('DISPLAY_SEQ', 'Order', 'text')],
       link=(31, {'P31_APP_CODE': 'APP_CODE'}),
       default_report=ir_default_report(['APP_NAME', 'APP_CODE', 'STATUS_LABEL', 'APEX_APP_ID', 'APP_ADMIN_NAMES',
                                         'USER_COUNT', 'ACTIVE_MENU_COUNT'], sorts=['APP_NAME'])), 'ptl-card'),
    button('create', 'Register application', 'apps', 10, slot='rightOfInteractiveReportSearchBar', hot=True,
           action='redirect', target_page=32),
], comment=CMT + ' Phase 4 (D-170): status, App ID and schema; actions on the application page.')


def redirect_with_items(btn, page_no, items):
    """a redirect button whose target sets page items (Phase 4)"""
    it = '\n'.join(f'                {k}: {v}' for k, v in items.items())
    old = f'target: {{\n            page: {page_no}\n            clearCache: {page_no}\n        }}'
    assert old in btn
    return btn.replace(old, f'target: {{\n            page: {page_no}\n            clearCache: {page_no}\n'
                            f'            items: {{\n{it}\n            }}\n        }}')


def status_is(*codes):
    """server-side condition: the status of the application on page 31 is one of the codes (ptl_registry_pkg)"""
    lst = ', '.join(f'ptl_registry_pkg.co_status_{c}' for c in codes)
    return cond_expr(f':P31_STATUS_CODE in ({lst})')


# 31 Application (Phase 4: a normal page, the detail of one application): the status card with the status actions,
# the details form (edit only: new applications come from Register application, 4.5) and the logo.
P = 'P31_'
# fix 2b-3: no status action while an application is in PROVISIONING (only the progress); Remove application shows
# only for a run that stopped without a result (ptl_registry_pkg.can_remove)
STATUS_ACTIONS = [  # button id, label, action constant, slot, hot, danger, confirm, statuses, success
    ('go_live', 'Go live', 'go_live', 'create', True, False, None, ('setup',),
     'The application is live: every user with access sees it now.'),
    ('enable', 'Enable', 'enable', 'create', True, False, None, ('disabled',), 'Application enabled.'),
    ('retry', 'Retry setup', 'retry', 'create', True, False, None, ('failed', 'registered'),
     'Setup started in the background: this page shows each step.'),
    ('disable', 'Disable', 'disable', 'close', False, True,
     'Disable this application? It is hidden from every user until it is enabled again.',
     ('live', 'setup', 'registered', 'failed'), 'Application disabled.'),
    ('archive', 'Archive', 'archive', 'close', False, True,
     'Archive this application? It is hidden from every user. Its schema and data are kept.',
     ('live', 'setup', 'registered', 'failed', 'disabled'), 'Application archived.'),
]
APP_FOUND = cond_expr(f"ptl_registry_pkg.app_exists(p_app_code => :{P}APP_CODE) = 'Y'")
pages['p00031-application.apx'] = page(31, 'Application', 'APPLICATION', 'Application', [
    # fix 2b-2: a code that names no application shows a short message instead of an empty form
    plsql_region('not-found', 'Application not found', 1, "begin\n   ptl_registry_pkg.render_app_not_found;\nend;",
                 cond=cond_expr(f"ptl_registry_pkg.app_exists(p_app_code => :{P}APP_CODE) = 'N'")),
    with_cond(card('status', 'Status', 5), APP_FOUND),
    plsql_region('status-body', 'Status details', 10,
                 f"begin\n   ptl_registry_pkg.render_status_card(p_app_code => :{P}APP_CODE);\nend;",
                 template='@/blank-with-attributes', parent='status'),
    *[button(b, label, 'status', 10 + i * 10, slot=slot, hot=hot, danger=danger, confirm=conf, validate=False,
             cond=status_is(*sts))
      for i, (b, label, _, slot, hot, danger, conf, sts, _) in enumerate(STATUS_ACTIONS)],
    # Phase 7 step 2b (D-175): Remove application (dialog 34 with the typed name) for an application never live
    redirect_with_items(button('remove', 'Remove application', 'status', 55, slot='close', action='redirect',
                               target_page=34, danger=True,
                               cond=cond_expr(f"ptl_registry_pkg.can_remove(p_app_code => :{P}APP_CODE) = 'Y'")),
                        34, {'P34_APP_CODE': f'&{P}APP_CODE.'}),
    redirect_with_items(button('users', 'Users of this app', 'status', 60, slot='create', action='redirect',
                               target_page=75, cond=status_is('live', 'setup', 'registered', 'failed', 'provisioning')),
                        75, {'P75_APP_CODE': f'&{P}APP_CODE.'}),
    redirect_with_items(button('settings', 'App settings', 'status', 70, slot='create', action='redirect',
                               target_page=77, cond=status_is('live', 'setup', 'registered', 'failed', 'provisioning')),
                        77, {'P77_APP_CODE': f'&{P}APP_CODE.'}),
    # Phase 7 step 2b (D-175): the schema of the application, live from the robot when the robot made it
    with_cond(card('schema', 'Schema', 7), APP_FOUND),
    plsql_region('schema-body', 'Schema details', 10,
                 f"begin\n   ptl_registry_pkg.render_schema_card(p_app_code => :{P}APP_CODE);\nend;",
                 template='@/blank-with-attributes', parent='schema'),
    with_cond(with_css(region('app', 'Details', 'form', 10, 'body', '@/standard',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select v.app_code, v.app_name, v.description, v.app_group_name, v.apex_app_alias,\n       v.home_page_alias, v.icon_class, v.color_hex, v.display_seq, v.is_active, v.row_version,\n       v.link_status, v.status_code\n  from ptl_admin_app_v v')) + '\n' + block('edit', 'enabled: false')),
             'ptl-card t-Form--stretchInputs'), APP_FOUND),
    item(P + 'APP_CODE', 'textField', 'Code', 'app', 10, read_only_when_saved(), required=True, maxlen=30, source=form_src('app', 'APP_CODE', pk=True),
         template='@/required-above', help_text='Capital letters, digits and _. Cannot be changed later.'),
    item(P + 'APP_NAME', 'textField', 'Name', 'app', 20, required=True, maxlen=200, source=form_src('app', 'APP_NAME'),
         template='@/required-above'),
    item(P + 'DESCRIPTION', 'textarea', 'Description', 'app', 30, maxlen=1000, source=form_src('app', 'DESCRIPTION'),
         template='@/optional-above'),
    item(P + 'APP_GROUP_NAME', 'textField', 'Group (category)', 'app', 40, maxlen=100, source=form_src('app', 'APP_GROUP_NAME'),
         template='@/optional-above'),
    item(P + 'APEX_APP_ALIAS', 'combobox', 'APEX application', 'app', 50,
         None,
         lov_sql('select x.apex_app_alias as r\n  from ptl_admin_apex_app_v x\n order by x.apex_app_alias'),
         required=True, maxlen=255, source=form_src('app', 'APEX_APP_ALIAS'), template='@/required-above',
         help_text='The alias of the APEX application. While the application is not built yet, its tile and menus open the Coming soon page.'),
    item(P + 'LINK_STATUS', 'displayOnly', 'APEX application state', 'app', 55, source=form_src('app', 'LINK_STATUS'),
         template='@/optional-above'),
    item(P + 'HOME_PAGE_ALIAS', 'textField', 'Home page alias', 'app', 60, maxlen=255, source=form_src('app', 'HOME_PAGE_ALIAS'),
         template='@/optional-above'),
    item(P + 'ICON_CLASS', 'textField', 'Icon (Font APEX class)', 'app', 70, required=True, maxlen=100,
         source=form_src('app', 'ICON_CLASS'), template='@/required-above', help_text='For example fa-folder or fa-truck.'),
    item(P + 'COLOR_HEX', 'colorPicker', 'Colour', 'app', 80, COLOR_SETTINGS, required=True, source=form_src('app', 'COLOR_HEX'),
         template='@/required-above'),
    item(P + 'DISPLAY_SEQ', 'numberField', 'Order', 'app', 90, required=True, source=form_src('app', 'DISPLAY_SEQ', 'number'),
         template='@/required-above'),
    # Phase 4 (D-170): Active follows the status; it is offered only for a live or disabled application
    item(P + 'IS_ACTIVE', 'switch', 'Active', 'app', 100,
         block('settings', 'useDefaults: false\nonValue: Y\nonLabel: Yes\noffValue: N\noffLabel: No'),
         status_is('live', 'disabled'), template='@/optional-above', source=form_src('app', 'IS_ACTIVE')),
    item(P + 'ROW_VERSION', 'hidden', None, 'app', 110, source=form_src('app', 'ROW_VERSION', 'number')),
    item(P + 'STATUS_CODE', 'hidden', None, 'app', 120, source=form_src('app', 'STATUS_CODE')),
    button('cancel', 'Cancel', 'app', 10, slot='close', action='redirect', target_page=30),
    button('save', 'Save', 'app', 20, slot='create', hot=True, cond=cond_item_null(P + 'ROW_VERSION', null=False)),
    with_cond(card('logo', 'Logo', 20), APP_FOUND),
    plsql_region('logo-preview', 'Logo preview', 10, f"begin\n   ptl_admin_pkg.render_app_logo_preview(p_app_code => :{P}APP_CODE);\nend;",
                 template='@/blank-with-attributes', parent='logo'),
    item(P + 'LOGO', 'fileUpload', 'Logo (light mode)', 'logo', 20,
         block('display', 'displayAs: blockDropzone\ndropzoneDesc: PNG, SVG, JPG or WebP up to 500 KB'),
         block('storage', 'type: appTempFiles\nmaxFileSize: 500'), template='@/optional-above',
         help_text='Optional. PNG, SVG, JPG or WebP up to 500 KB, saved with Save. Shown on the portal tile, in the application header, on its home page, in the switcher and in search results; without a logo the icon is shown.'),
    item(P + 'LOGO_DARK', 'fileUpload', 'Logo for dark mode (optional)', 'logo', 30,
         block('display', 'displayAs: blockDropzone\ndropzoneDesc: PNG, SVG, JPG or WebP up to 500 KB'),
         block('storage', 'type: appTempFiles\nmaxFileSize: 500'), template='@/optional-above',
         help_text='Needs a light logo. Without it, the light logo is shown on a white plate in dark mode.'),
    button('remove_logo', 'Remove logo', 'logo', 10, slot='close', confirm='Remove the logo of this application (both modes)? The icon is shown instead.',
           danger=True, validate=False, cond=cond_expr(f'ptl_brand_pkg.get_app_logo_url(p_app_code => :{P}APP_CODE) is not null')),
    button('remove_dark_logo', 'Remove dark mode logo', 'logo', 20, slot='close', confirm='Remove the dark mode logo of this application?',
           danger=True, validate=False,
           cond=cond_expr(f'ptl_brand_pkg.get_app_logo_url(p_app_code => :{P}APP_CODE, p_variant_code => ptl_brand_pkg.co_variant_dark) is not null')),
    form_init('app'),
    process('save-app', 'Save application',
            "begin\n   ptl_admin_pkg.save_app(\n" + ",\n".join(
                f"      p_{c.lower():<15} => :{P}{c}" for c in
                ['APP_CODE', 'APP_NAME', 'DESCRIPTION', 'APP_GROUP_NAME', 'APEX_APP_ALIAS', 'HOME_PAGE_ALIAS', 'ICON_CLASS',
                 'COLOR_HEX', 'DISPLAY_SEQ', 'IS_ACTIVE', 'ROW_VERSION']) + "\n   );\nend;",
            20, when_button='save', success='Application saved.'),
    process('save-app-logo', 'Save application logo',
            f"begin\n   if :{P}LOGO is not null then\n      ptl_admin_pkg.save_app_logo_upload(\n         p_app_code     => :{P}APP_CODE,\n"
            f"         p_variant_code => ptl_brand_pkg.co_variant_light,\n         p_upload_name  => :{P}LOGO\n      );\n   end if;\n"
            f"   if :{P}LOGO_DARK is not null then\n      ptl_admin_pkg.save_app_logo_upload(\n         p_app_code     => :{P}APP_CODE,\n"
            f"         p_variant_code => ptl_brand_pkg.co_variant_dark,\n         p_upload_name  => :{P}LOGO_DARK\n      );\n   end if;\nend;",
            30, when_button='save'),
    process('remove-app-logo', 'Remove application logo',
            f"begin\n   ptl_admin_pkg.remove_app_logo(\n      p_app_code     => :{P}APP_CODE,\n"
            f"      p_variant_code => ptl_brand_pkg.co_variant_light\n   );\nend;",
            40, when_button='remove_logo', success='Logo removed.'),
    process('remove-app-dark-logo', 'Remove application dark mode logo',
            f"begin\n   ptl_admin_pkg.remove_app_logo(\n      p_app_code     => :{P}APP_CODE,\n"
            f"      p_variant_code => ptl_brand_pkg.co_variant_dark\n   );\nend;",
            50, when_button='remove_dark_logo', success='Dark mode logo removed.'),
    *[process(f'status-{b.replace("_", "-")}', f'Status action {label}',
              f"begin\n   ptl_registry_pkg.change_status(\n      p_app_code => :{P}APP_CODE,\n"
              f"      p_action   => ptl_registry_pkg.co_action_{act}\n   );\nend;",
              60 + i * 10, when_button=b, success=succ)
      for i, (b, label, act, _, _, _, _, _, succ) in enumerate(STATUS_ACTIONS)],
    branch(10, 'APPLICATIONS', name='Back to the list after Save', when_button='save'),
    branch(20, 'APPLICATION', name='Stay on the application', items={'P31_APP_CODE': f'&{P}APP_CODE.'}),
], comment=CMT + ' Phase 4 (D-170): the detail page of one application with its status actions (ptl_registry_pkg).')

# 40 Menus (5d)
P = 'P40_'
pages['p00040-menus.apx'] = page(40, 'Menus', 'MENUS', 'Menus', [
    card('filter', 'Application', 5, css='ptl-filter ptl-notitle'),
    item(P + 'APP', 'selectList', 'Application', 'filter', 10,
         lov_sql('select v.app_name || \' (\' || v.app_code || \')\' as d, v.app_code as r\n  from ptl_admin_app_v v\n order by v.display_seq'),
         block('advanced', 'warnOnUnsavedChanges: ignore') + '\n'
         + block('settings', 'pageActionOnSelection: submitPage\nexecuteValidations: false')),
    ir('menus', 'Menus', 10,
       'select v.app_code, v.menu_code, v.menu_name, v.category_name, v.apex_page_alias, v.page_status, v.icon_class,\n'
       '       v.display_seq, case v.is_active when \'Y\' then \'Active\' else \'Inactive\' end as status_text\n'
       '  from ptl_admin_menu_v v\n where v.app_code = :P40_APP',
       [('APP_CODE', 'Application', 'hidden'), ('MENU_CODE', 'Code', 'text'), ('MENU_NAME', 'Name', 'text'),
        ('CATEGORY_NAME', 'Category', 'text'), ('APEX_PAGE_ALIAS', 'Page alias', 'text'),
        ('PAGE_STATUS', 'Opens', 'text'), ('ICON_CLASS', 'Icon', 'text'), ('DISPLAY_SEQ', 'Order', 'text'),
        ('STATUS_TEXT', 'Status', ('badge', 'STATUS_TEXT'))],
       link=(41, {'P41_APP_CODE': 'APP_CODE', 'P41_MENU_CODE': 'MENU_CODE'}),
       default_report=ir_default_report(['MENU_NAME', 'CATEGORY_NAME', 'APEX_PAGE_ALIAS', 'PAGE_STATUS', 'DISPLAY_SEQ',
                                         'STATUS_TEXT'], sorts=['CATEGORY_NAME', 'DISPLAY_SEQ'])),
    button('create', 'Add menu', 'menus', 10, slot='rightOfInteractiveReportSearchBar', hot=True,
           cond=cond_item_null('P40_APP', null=False), action='redirect', target_page=41),
    button('sync', 'Sync from APEX', 'menus', 20, slot='rightOfInteractiveReportSearchBar',
           cond=cond_item_null('P40_APP', null=False), action='redirect', target_page=42),
    # Phase 11: the page opens with the menus of the first application in use instead of an empty list
    process('default-app', 'Default application',
            "begin\n   if :P40_APP is null then\n"
            "      select max(v.app_code) keep (dense_rank first order by case v.status_code when 'LIVE' then 0 else 1 end, v.display_seq)\n"
            "        into :P40_APP\n        from ptl_admin_app_v v;\n   end if;\nend;", 10, point='beforeHeader'),
    refresh_da('menus'),
], comment=CMT).replace('''    region menus (''', '''    region menus (''')

P = 'P41_'
pages['p00041-menu.apx'] = page(41, 'Menu', 'MENU', 'Menu', [
    region('menu', 'Menu', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select v.app_code, v.menu_code, v.menu_name, v.category_code, v.apex_page_alias, v.icon_class,\n       v.display_seq, v.is_active, v.row_version, v.page_status\n  from ptl_admin_menu_v v')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'APP_CODE', 'displayOnly', 'Application', 'menu', 5, source=form_src('app' if False else 'menu', 'APP_CODE', pk=True)),
    item(P + 'MENU_CODE', 'textField', 'Code', 'menu', 10, read_only_when_saved(), required=True, maxlen=60, source=form_src('menu', 'MENU_CODE', pk=True),
         help_text='Capital letters, digits and _. Cannot be changed later.'),
    item(P + 'MENU_NAME', 'textField', 'Name', 'menu', 20, required=True, maxlen=200, source=form_src('menu', 'MENU_NAME')),
    item(P + 'CATEGORY_CODE', 'selectList', 'Category', 'menu', 30,
         lov_sql('select c.category_name as d, c.category_code as r\n  from ptl_admin_category_v c\n order by c.display_seq', '- Choose -'),
         required=True, source=form_src('menu', 'CATEGORY_CODE')),
    item(P + 'APEX_PAGE_ALIAS', 'combobox', 'Page', 'menu', 40, None,
         lov_sql(f'select p.apex_page_alias as r\n  from ptl_admin_apex_page_v p\n where p.app_code = :{P}APP_CODE\n   and p.page_id between 2 and 8999\n order by p.page_id'),
         required=True, maxlen=255, source=form_src('menu', 'APEX_PAGE_ALIAS'),
         help_text='Choose a page of the application, or type the alias of a page that is not built yet: the menu then opens the Coming soon page.'),
    item(P + 'PAGE_STATUS', 'displayOnly', 'Opens', 'menu', 45, source=form_src('menu', 'PAGE_STATUS')),
    item(P + 'ICON_CLASS', 'textField', 'Icon (Font APEX class)', 'menu', 50, required=True, maxlen=100, source=form_src('menu', 'ICON_CLASS')),
    item(P + 'DISPLAY_SEQ', 'numberField', 'Order', 'menu', 60, required=True, source=form_src('menu', 'DISPLAY_SEQ', 'number')),
    switch(P + 'IS_ACTIVE', 'Active', 'menu', 70, src=form_src('menu', 'IS_ACTIVE')),
    item(P + 'ROW_VERSION', 'hidden', None, 'menu', 80, source=form_src('menu', 'ROW_VERSION', 'number')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('save', 'Save', 'buttons', 20, hot=True),
    form_init('menu'),
    process('default-app', 'Application of a new menu',
            f"begin\n   if :{P}APP_CODE is null then\n      :{P}APP_CODE := :P40_APP;\n      :{P}IS_ACTIVE := 'Y';\n   end if;\nend;",
            20, point='beforeHeader'),
    process('save-menu', 'Save menu',
            "begin\n   ptl_admin_pkg.save_menu(\n" + ",\n".join(
                f"      p_{c.lower():<15} => :{P}{c}" for c in
                ['APP_CODE', 'MENU_CODE', 'MENU_NAME', 'CATEGORY_CODE', 'APEX_PAGE_ALIAS', 'ICON_CLASS', 'DISPLAY_SEQ',
                 'IS_ACTIVE', 'ROW_VERSION']) + "\n   );\nend;",
            20, when_button='save', success='Menu saved.'),
    close_dialog(),
    cancel_da(),
], modal=True, comment=CMT)

P = 'P42_'
pages['p00042-menu-sync.apx'] = page(42, 'Menu sync', 'MENU-SYNC', 'Menu sync', [
    card('choose', 'Application', 10, css='ptl-filter ptl-notitle'),
    item(P + 'APP', 'selectList', 'Application', 'choose', 10,
         lov_sql('select v.app_name || \' (\' || v.app_code || \')\' as d, v.app_code as r\n  from ptl_admin_app_v v\n where v.apex_app_id is not null\n order by v.display_seq', '- Choose -'),
         source=block('source', 'type: item\nitem: P40_APP\nused: onlyWhenSessionStateIsNull')),
    button('preview', 'Preview', 'choose', 10),
    classic('preview-report', 'Preview', 20,
            f"select s.change_code, s.apex_page_alias, s.page_name, s.menu_code, s.menu_name, s.is_active\n"
            f"  from table(ptl_admin_pkg.sync_preview(:{P}APP)) s\n where s.change_code <> 'SAME'",
            [('CHANGE_CODE', 'Change', 'text'), ('APEX_PAGE_ALIAS', 'Page alias', 'text'), ('PAGE_NAME', 'Page name', 'text'),
             ('MENU_CODE', 'Menu code', 'text'), ('MENU_NAME', 'Menu name', 'text'), ('IS_ACTIVE', 'Menu active', 'text')],
            cond=cond_item_null(P + 'APP', null=False)),
    with_cond(card('apply', 'Apply', 30), cond_item_null(P + 'APP', null=False)),
    item(P + 'SELECTED', 'checkboxGroup', 'Rows to apply', 'apply', 10, block('settings', 'noOfCols: 1'),
         lov_sql(f"select s.change_code || ': ' || coalesce(s.page_name, s.menu_name) || ' (' || s.apex_page_alias || ')' as d,\n"
                 f"       s.apex_page_alias as r\n  from table(ptl_admin_pkg.sync_preview(:{P}APP)) s\n where s.change_code <> 'SAME'"),
         template='@/optional-above',
         help_text='NEW adds a menu, CHANGED takes the page name, REMOVED deactivates the menu (it is never deleted).'),
    item(P + 'CATEGORY', 'selectList', 'Category of new menus', 'apply', 20,
         lov_sql('select c.category_name as d, c.category_code as r\n  from ptl_admin_category_v c\n order by c.display_seq')),
    button('apply_sync', 'Apply selected rows', 'apply', 10, hot=True, confirm='Apply the selected rows to the menus?'),
    button('back', 'Back to menus', 'choose', 20, slot='previous', action='redirect', target_page=40, validate=False),
    process('apply-sync', 'Apply sync',
            f"declare\n   l_count pls_integer;\nbegin\n   l_count := ptl_admin_pkg.sync_apply(\n      p_app_code      => :{P}APP,\n"
            f"      p_page_aliases  => :{P}SELECTED,\n      p_category_code => :{P}CATEGORY\n   );\n   :{P}SELECTED := null;\n"
            f"   apex_application.g_print_success_message := l_count || ' menu(s) changed.';\nend;",
            10, when_button='apply_sync'),
], comment=CMT)

# 50 Categories (5e)
pages['p00050-categories.apx'] = page(50, 'Categories', 'CATEGORIES', 'Menu categories', [
    ir('categories', 'Menu categories', 10,
       'select c.category_code, c.category_name, c.icon_class, c.display_seq, c.menu_count\n  from ptl_admin_category_v c',
       [('CATEGORY_CODE', 'Code', 'text'), ('CATEGORY_NAME', 'Name', 'text'), ('ICON_CLASS', 'Icon', 'text'),
        ('DISPLAY_SEQ', 'Order', 'text'), ('MENU_COUNT', 'Menus', 'text')],
       link=(51, {'P51_CATEGORY_CODE': 'CATEGORY_CODE'})),
    button('create', 'Add category', 'categories', 10, slot='rightOfInteractiveReportSearchBar', hot=True,
           action='redirect', target_page=51),
    refresh_da('categories'),
], comment=CMT)
P = 'P51_'
pages['p00051-category.apx'] = page(51, 'Category', 'CATEGORY', 'Menu category', [
    region('category', 'Category', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select c.category_code, c.category_name, c.icon_class, c.display_seq, c.row_version, c.menu_count\n  from ptl_admin_category_v c')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'CATEGORY_CODE', 'textField', 'Code', 'category', 10, read_only_when_saved(), required=True, maxlen=30, source=form_src('category', 'CATEGORY_CODE', pk=True)),
    item(P + 'CATEGORY_NAME', 'textField', 'Name', 'category', 20, required=True, maxlen=100, source=form_src('category', 'CATEGORY_NAME')),
    item(P + 'ICON_CLASS', 'textField', 'Icon (Font APEX class)', 'category', 30, required=True, maxlen=100, source=form_src('category', 'ICON_CLASS')),
    item(P + 'DISPLAY_SEQ', 'numberField', 'Order', 'category', 40, required=True, source=form_src('category', 'DISPLAY_SEQ', 'number')),
    item(P + 'MENU_COUNT', 'displayOnly', 'Menus using it', 'category', 50, source=form_src('category', 'MENU_COUNT', 'number')),
    item(P + 'ROW_VERSION', 'hidden', None, 'category', 60, source=form_src('category', 'ROW_VERSION', 'number')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('delete', 'Delete', 'buttons', 15, slot='delete', danger=True, validate=False,
           confirm='Delete this category? Only a category that no menu uses can be deleted.',
           cond=cond_item_null(P + 'ROW_VERSION', null=False)),
    button('save', 'Save', 'buttons', 20, hot=True),
    form_init('category'),
    process('save-category', 'Save category',
            "begin\n   ptl_admin_pkg.save_category(\n" + ",\n".join(
                f"      p_{c.lower():<13} => :{P}{c}" for c in
                ['CATEGORY_CODE', 'CATEGORY_NAME', 'ICON_CLASS', 'DISPLAY_SEQ', 'ROW_VERSION']) + "\n   );\nend;",
            20, when_button='save', success='Category saved.'),
    process('delete-category', 'Delete category', f"begin\n   ptl_admin_pkg.delete_category(p_category_code => :{P}CATEGORY_CODE);\nend;",
            30, when_button='delete', success='Category deleted.'),
    close_dialog(),
    cancel_da(),
], modal=True, comment=CMT)

# 60 Roles (5e)
pages['p00060-roles.apx'] = page(60, 'Roles', 'ROLES', 'Roles (legacy)', [
    with_css(static_region('legacy-note', 'About roles', 5,
                           'New access is given with User app access. Roles keep the existing role-based access working.',
                           template='@/blank-with-attributes'), 'ptl-note'),
    ir('roles', 'Roles', 10,
       'select r.role_code, r.role_name, r.description, case r.is_active when \'Y\' then \'Active\' else \'Inactive\' end as status_text,\n'
       '       r.app_count, r.user_count\n  from ptl_admin_role_v r',
       [('ROLE_CODE', 'Code', 'text'), ('ROLE_NAME', 'Name', 'text'), ('DESCRIPTION', 'Description', 'text'),
        ('STATUS_TEXT', 'Status', ('badge', 'STATUS_TEXT')), ('APP_COUNT', 'Applications', 'text'), ('USER_COUNT', 'Users', 'text')],
       link=(61, {'P61_ROLE_CODE': 'ROLE_CODE'})),
    button('create', 'Add role', 'roles', 10, slot='rightOfInteractiveReportSearchBar', hot=True,
           action='redirect', target_page=61),
    refresh_da('roles'),
], comment=CMT)
P = 'P61_'
pages['p00061-role.apx'] = page(61, 'Role', 'ROLE', 'Role', [
    region('role', 'Role', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select r.role_code, r.role_name, r.description, r.is_active, r.row_version, r.app_codes\n  from ptl_admin_role_v r')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'ROLE_CODE', 'textField', 'Code', 'role', 10, read_only_when_saved(), required=True, maxlen=60, source=form_src('role', 'ROLE_CODE', pk=True)),
    item(P + 'ROLE_NAME', 'textField', 'Name', 'role', 20, required=True, maxlen=200, source=form_src('role', 'ROLE_NAME')),
    item(P + 'DESCRIPTION', 'textarea', 'Description', 'role', 30, maxlen=1000, source=form_src('role', 'DESCRIPTION')),
    switch(P + 'IS_ACTIVE', 'Active', 'role', 40, src=form_src('role', 'IS_ACTIVE')),
    multi_combobox(P + 'APP_CODES', 'Applications this role grants', 'role', 50,
                   'select v.app_name || \' (\' || v.app_code || \')\' as d, v.app_code as r\n  from ptl_admin_app_v v\n'
                   ' order by upper(v.app_name), v.app_code', form_src('role', 'APP_CODES')),
    item(P + 'ROW_VERSION', 'hidden', None, 'role', 60, source=form_src('role', 'ROW_VERSION', 'number')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('save', 'Save', 'buttons', 20, hot=True),
    form_init('role'),
    process('save-role', 'Save role',
            "begin\n   ptl_admin_pkg.save_role(\n" + ",\n".join(
                f"      p_{c.lower():<11} => :{P}{c}" for c in ['ROLE_CODE', 'ROLE_NAME', 'DESCRIPTION', 'IS_ACTIVE', 'ROW_VERSION'])
            + f"\n   );\n   ptl_admin_pkg.set_role_apps(p_role_code => :{P}ROLE_CODE, p_app_codes => :{P}APP_CODES);\nend;",
            20, when_button='save', success='Role saved.'),
    close_dialog(),
    cancel_da(),
], modal=True, comment=CMT)

def password_rules(p, reg, seq, template='@/optional-above'):
    """Phase 10A (D-182): the rules of ptl_auth_pkg (Security keys) under the field of a new password"""
    return item(p + 'PASSWORD_RULES', 'displayOnly', 'Password rules', reg, seq,
                block('settings', 'sendOnPageSubmit: false'), template=template,
                source=block('source', 'type: expression\nplsqlExpression: ptl_auth_pkg.get_password_rules_text\n'
                                       'used: always'))


# 70 Users (5e)
pages['p00070-users.apx'] = page(70, 'Users', 'USERS', 'Users', [
    # Phase 10A (D-182): locked users, passwords in the old format, demo users
    plsql_region('user-security', 'Sign-in state', 5, "begin\n   ptl_admin_pkg.render_user_security;\nend;",
                 template='@/blank-with-attributes'),
    ir('users', 'Users', 10,
       'select u.user_name, u.full_name, u.email, u.designation, u.unit_name, u.status_text, u.status_code,\n'
       '       u.failed_login_count, u.role_names, u.must_change_password, u.hash_format_label, u.demo_label,\n'
       '       u.app_count, u.user_name as app_access\n  from ptl_admin_user_v u',
       [('USER_NAME', 'User name', 'text'), ('FULL_NAME', 'Full name', 'text'), ('EMAIL', 'E-mail', 'text'),
        ('DESIGNATION', 'Designation', 'text'), ('UNIT_NAME', 'Unit', 'text'), ('STATUS_TEXT', 'Status', ('badge', 'STATUS_CODE')),
        ('STATUS_CODE', 'Status code', 'hidden'), ('FAILED_LOGIN_COUNT', 'Failed sign-ins', 'text'),
        ('ROLE_NAMES', 'Roles', 'text'), ('MUST_CHANGE_PASSWORD', 'Must change password', 'text'),
        ('HASH_FORMAT_LABEL', 'Password format', 'text'), ('DEMO_LABEL', 'Demo user', 'text'),
        ('APP_COUNT', 'Applications', 'text'),
        ('APP_ACCESS', 'App access', ('link', 73, {'P73_USER_NAME': 'USER_NAME'}, 'App access'))],
       link=(71, {'P71_USER_NAME': 'USER_NAME'}),
       default_report=ir_default_report(['FULL_NAME', 'USER_NAME', 'DESIGNATION', 'UNIT_NAME', 'STATUS_TEXT',
                                         'ROLE_NAMES', 'APP_COUNT', 'APP_ACCESS'], sorts=['FULL_NAME'])),
    button('create', 'Add user', 'users', 10, slot='rightOfInteractiveReportSearchBar', hot=True,
           action='redirect', target_page=71),
    refresh_da('users'),
], comment=CMT)
P = 'P71_'
pages['p00071-user.apx'] = page(71, 'User', 'USER', 'User', [
    # Phase 10A (D-182): status badge, failed sign-ins, end of the lock, password format
    plsql_region('user-status', 'Sign-in state', 5, f"begin\n   ptl_admin_pkg.render_user_status(p_user_name => :{P}USER_NAME);\nend;",
                 slot='contentBody', template='@/blank-with-attributes', cond=cond_item_null(P + 'USER_NAME', null=False)),
    region('user', 'User', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select u.user_name, u.full_name, u.email, u.designation, u.unit_name, u.is_active, u.row_version,\n       u.role_codes, u.is_locked, u.is_demo\n  from ptl_admin_user_v u')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'USER_NAME', 'textField', 'User name', 'user', 10, read_only_when_saved(), required=True, maxlen=255, source=form_src('user', 'USER_NAME', pk=True),
         help_text='The sign-in name, in capital letters. Cannot be changed later.'),
    item(P + 'FULL_NAME', 'textField', 'Full name', 'user', 20, required=True, maxlen=200, source=form_src('user', 'FULL_NAME')),
    item(P + 'EMAIL', 'textField', 'E-mail', 'user', 30, maxlen=320, source=form_src('user', 'EMAIL')),
    item(P + 'DESIGNATION', 'textField', 'Designation', 'user', 40, maxlen=200, source=form_src('user', 'DESIGNATION')),
    item(P + 'UNIT_NAME', 'textField', 'Unit', 'user', 50, maxlen=200, source=form_src('user', 'UNIT_NAME')),
    switch(P + 'IS_ACTIVE', 'Active', 'user', 60, src=form_src('user', 'IS_ACTIVE')),
    switch(P + 'IS_DEMO', 'Demo user', 'user', 65, src=form_src('user', 'IS_DEMO'),
           help_text='A demo user can not sign in when ENV_TYPE is PROD.'),
    multi_combobox(P + 'ROLE_CODES', 'Roles of this user', 'user', 70,
                   'select r.role_name || \' (\' || r.role_code || \')\' as d, r.role_code as r\n  from ptl_admin_role_v r\n'
                   ' order by upper(r.role_name), r.role_code', form_src('user', 'ROLE_CODES')),
    item(P + 'IS_LOCKED', 'hidden', None, 'user', 80, source=form_src('user', 'IS_LOCKED')),
    item(P + 'ROW_VERSION', 'hidden', None, 'user', 90, source=form_src('user', 'ROW_VERSION', 'number')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('lock', 'Lock', 'buttons', 12, slot='previous', validate=False, confirm='Lock this user? They cannot sign in until an administrator unlocks them.',
           cond=block('serverSideCondition', f'type: item=value\nitem: {P}IS_LOCKED\nvalue: N')),
    button('unlock', 'Unlock', 'buttons', 13, slot='previous', validate=False,
           cond=block('serverSideCondition', f'type: item=value\nitem: {P}IS_LOCKED\nvalue: Y')),
    button('password', 'Reset password', 'buttons', 14, slot='previous', validate=False, action='redirect', target_page=72,
           target_items={'P72_USER_NAME': f'&{P}USER_NAME.'}, cond=cond_item_null(P + 'ROW_VERSION', null=False)),
    button('save', 'Save', 'buttons', 20, hot=True),
    form_init('user'),
    process('default-user', 'New user defaults', f"begin\n   if :{P}ROW_VERSION is null and :{P}IS_ACTIVE is null then\n      :{P}IS_ACTIVE := 'Y';\n   end if;\n   :{P}IS_DEMO := coalesce(:{P}IS_DEMO, 'N');\nend;",
            20, point='beforeHeader'),
    process('save-user', 'Save user',
            "begin\n   ptl_admin_pkg.save_user(\n" + ",\n".join(
                f"      p_{c.lower():<11} => :{P}{c}" for c in
                ['USER_NAME', 'FULL_NAME', 'EMAIL', 'DESIGNATION', 'UNIT_NAME', 'IS_ACTIVE', 'ROW_VERSION', 'IS_DEMO'])
            + f"\n   );\n   ptl_admin_pkg.set_user_roles(p_user_name => :{P}USER_NAME, p_role_codes => :{P}ROLE_CODES);\nend;",
            20, when_button='save', success='User saved. A new user signs in after an administrator sets a password.'),
    process('lock-user', 'Lock user', f"begin\n   ptl_admin_pkg.lock_user(p_user_name => :{P}USER_NAME);\nend;", 30,
            when_button='lock', success='User locked.'),
    process('unlock-user', 'Unlock user', f"begin\n   ptl_admin_pkg.unlock_user(p_user_name => :{P}USER_NAME);\nend;", 40,
            when_button='unlock', success='User unlocked.'),
    close_dialog(requests='SAVE,LOCK,UNLOCK'),
    cancel_da(),
], modal=True, comment=CMT)
P = 'P72_'
pages['p00072-reset-password.apx'] = page(72, 'Reset password', 'RESET-PASSWORD', 'Reset password', [
    region('reset', 'Reset password', 'staticContent', 10, 'contentBody', '@/blank-with-attributes'),
    buttons_region(),
    # fix round 1 (TP1-01): the user comes in the checksummed URL of the Reset password button of page 71
    item(P + 'USER_NAME', 'displayOnly', 'User', 'reset', 10, block('settings', 'sendOnPageSubmit: false')),
    item(P + 'NEW_PASSWORD', 'password', 'New password', 'reset', 20, block('sessionState', 'storage: request'),
         required=True, maxlen=128, help_text='Typed by you; never shown, stored or logged. The user must change it at the next sign-in.'),
    item(P + 'CONFIRM', 'password', 'New password again', 'reset', 30, block('sessionState', 'storage: request'),
         required=True, maxlen=128),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    # fix round 1 (TP1-21): the rules above both password fields, as on the Change password page
    password_rules(P, 'reset', 15, template='@/optional-above'),
    button('save', 'Set password', 'buttons', 20, hot=True),
    process('reset-password', 'Reset password',
            f"begin\n   ptl_admin_pkg.reset_password(\n      p_user_name    => :{P}USER_NAME,\n      p_new_password => :{P}NEW_PASSWORD,\n"
            f"      p_confirmation => :{P}CONFIRM\n   );\nend;", 10, when_button='save', success='Password set. The user must change it at the next sign-in.'),
    close_dialog(requests='SAVE'),
    cancel_da(),
], modal=True, comment=CMT + ' Password items are not saved in session state (request only).')

# ------------------------------------------------------------------ Phase C (D-166): App Admin / App User access
CMT_C = 'Phase C (D-166). Admin Console page; every change goes through ptl_access_pkg (scope check, change log).'
ME = 'ptl_session_pkg.get_user_name'


def da_on(did, name, seq, when, actions):
    """a dynamic action: when = block body of the when group, actions = list of (id, body) action definitions"""
    out = [f'dynamicAction {did} (', f'    name: {name}', ind(block('execution', f'sequence: {seq}'), 4),
           ind(block('when', when), 4), '']
    for aid, body in actions:
        out.append(ind(f'action {aid} (\n' + ind(body.strip('\n'), 4) + '\n)', 4))
        out.append('')
    out.append(')')
    return '\n'.join(out)


ACT_EXEC = block('execution', 'sequence: 10\nfireOnInit: false')

# 73 User app access (Module Admin): the direct access of one user, two multi-select lists.
# Fix C-1: no form region (its items are kept per request only, so the submit of the Popup LOV lost the user); the
# access is loaded by the Ajax callback LOAD_USER_ACCESS from ptl-access.js, without a page reload.
# UI fix 1: cards with stretched fields, sections with a count and Select all / Clear in the section header, the role
# applications as a collapsible read-only list, one action bar at the bottom (docs/ui-standard.md).
ACCESS_JS = block('javaScript', f'fileUrls: #APP_FILES#ptl-access.{AVERSION}.min.js')




SMALL_LINK = ['t-Button--small', 't-Button--link']
P = 'P73_'
APPS_LOV = ('select v.app_name || \' (\' || v.app_code || \')\' as d, v.app_code as r\n  from ptl_admin_app_v v\n'
            ' where v.is_active = \'Y\'\n order by upper(v.app_name), v.app_code')
pages['p00073-user-app-access.apx'] = page(73, 'User app access', 'USER-APP-ACCESS', 'User app access', [
    card('pick', 'User', 10, dom='ptl-uaa-pick'),
    item(P + 'USER_NAME', 'popupLov', 'User', 'pick', 10,
         block('settings', 'displayAs: inlinePopup\ninitialFetch: auto\nmanualEntry: false\nfetchOnSearch: false'),
         lov_sql('select u.full_name || \' - \' || coalesce(u.email, u.user_name)\n'
                 '       || case when u.status_text <> \'Active\' then \' (\' || u.status_text || \')\' end as d,\n'
                 '       u.user_name as r\n  from ptl_admin_user_v u\n order by upper(u.full_name), u.user_name'),
         template='@/required-above', required=True,
         help_text='Type a name or an e-mail address to search.'),
    dom_id(with_css(region('summary', 'Selected user', 'staticContent', 20, parent='pick',
                           template='@/blank-with-attributes'), 'ptl-uaa-summary u-hidden'), 'ptl-uaa-summary'),
    dom_id(static_region('hint', 'Hint', 30, 'Pick a user to see and change their applications.',
                         template='@/blank-with-attributes', parent='pick'), 'ptl-uaa-hint'),
    card('access', 'Application access', 20, css='u-hidden', dom='ptl-uaa-access'),
    section('sec-user', 'As App User', 10, 'access', 'ptl-uaa-sec-user'),
    multi_combobox(P + 'USER_APPS', 'Applications (App User)', 'sec-user', 10, APPS_LOV, None),
    button('select-all-user', 'Select all', 'sec-user', 10, slot='copy', action='da', static_id='ptl-uaa-all-user',
           opts=SMALL_LINK),
    button('clear-user', 'Clear', 'sec-user', 20, slot='edit', action='da', static_id='ptl-uaa-clear-user',
           opts=SMALL_LINK),
    section('sec-admin', 'As App Admin', 20, 'access', 'ptl-uaa-sec-admin'),
    multi_combobox(P + 'ADMIN_APPS', 'Applications (App Admin)', 'sec-admin', 10, APPS_LOV, None)
    .replace('Type to search, pick one or more. Remove one with its x.',
             'An app in both lists makes the user App Admin of it.'),
    button('select-all-admin', 'Select all', 'sec-admin', 10, slot='copy', action='da', static_id='ptl-uaa-all-admin',
           opts=SMALL_LINK),
    button('clear-admin', 'Clear', 'sec-admin', 20, slot='edit', action='da', static_id='ptl-uaa-clear-admin',
           opts=SMALL_LINK),
    section('sec-roles', 'Through roles (read only)', 30, 'access', 'ptl-uaa-roles'),
    button('cancel', 'Cancel', 'access', 10, slot='close', action='da', validate=False, static_id='ptl-uaa-cancel'),
    # Phase D (D0): Save is handled by ptl-access.js: it asks CHECK_NO_ADMIN first and warns before an application loses
    # its only App Admin, then submits with request SAVE
    button('save', 'Save access', 'access', 20, slot='create', hot=True, action='da', static_id='ptl-uaa-save'),
    process('check-no-admin', 'CHECK_NO_ADMIN',
            "begin\n   apex_util.prn(p_clob   => ptl_access_pkg.apps_left_without_admin_json(\n"
            "                                p_user_name  => apex_application.g_x01,\n"
            "                                p_admin_apps => apex_application.g_x02),\n"
            "                 p_escape => false);\nend;", 5, point='ajaxCallback'),
    process('load-user-access', 'LOAD_USER_ACCESS',
            "begin\n   apex_util.prn(p_clob   => ptl_access_pkg.get_user_access_json(p_user_name => apex_application.g_x01),\n"
            "                 p_escape => false);\nend;", 10, point='ajaxCallback'),
    process('save-access', 'Save user app access',
            f"begin\n   ptl_access_pkg.set_user_apps(\n      p_user_name  => :{P}USER_NAME,\n"
            f"      p_admin_apps => :{P}ADMIN_APPS,\n      p_user_apps  => :{P}USER_APPS\n   );\nend;",
            20, when_button='save', success='Access saved. The user sees the change on the next page view.'),
    branch(10, 'USER-APP-ACCESS', name='Back to the same user'),
], comment=CMT_C + ' Module Admin only: replaces the direct access of the user (set_user_apps).', extra_props=ACCESS_JS)

# 75 Users of my app (App Admin of the selected application, or the Module Admin)
P = 'P75_'
MY_APPS = ('select v.app_name || \' (\' || v.app_code || \')\' as d, v.app_code as r\n  from ptl_admin_app_v v\n'
           f' where v.is_active = \'Y\'\n   and ptl_access_pkg.is_app_admin(p_user_name => {ME}, p_app_code => v.app_code) = \'Y\'\n'
           ' order by upper(v.app_name), v.app_code')
pages['p00075-users-of-my-app.apx'] = page(75, 'Users of my app', 'USERS-OF-MY-APP', 'Users of my app', [
    card('pick', 'Application', 10, css='ptl-filter ptl-notitle'),
    item(P + 'APP_CODE', 'selectList', 'Application', 'pick', 10,
         block('settings', 'pageActionOnSelection: submitPage\nexecuteValidations: false'), lov_sql(MY_APPS),
         template='@/optional-above'),
    with_css(ir('app-users', 'Users of the application', 20,
       'select v.app_code, v.user_name, v.full_name, v.email, v.access_level, v.access_level_text, v.status_code,\n'
       '       v.status_text, v.source_text, v.role_codes\n  from ptl_admin_app_user_v v\n where v.app_code = :P75_APP_CODE\n'
       f'   and ptl_access_pkg.is_app_admin(p_user_name => {ME}, p_app_code => v.app_code) = \'Y\'',
       [('APP_CODE', 'Application', 'hidden'), ('USER_NAME', 'User name', 'text'), ('FULL_NAME', 'Full name', 'text'),
        ('EMAIL', 'E-mail', 'text'), ('ACCESS_LEVEL', 'Level code', 'hidden'),
        ('ACCESS_LEVEL_TEXT', 'Level', ('badge', 'ACCESS_LEVEL')), ('STATUS_CODE', 'Status code', 'hidden'),
        ('STATUS_TEXT', 'Status', ('badge', 'STATUS_CODE')), ('SOURCE_TEXT', 'From', 'text'), ('ROLE_CODES', 'Roles', 'text')],
       link=(76, {'P76_APP_CODE': 'APP_CODE', 'P76_USER_NAME': 'USER_NAME'})), 'ptl-card'),
    card('add', 'Add user', 30),
    item(P + 'EMAIL', 'textField', 'E-mail', 'add', 10, template='@/optional-above', maxlen=320,
         help_text='A known e-mail links the existing user; a new e-mail creates the user.'),
    # filled by ptl-access.js: not sent on submit (else session state protection refuses the changed value)
    item(P + 'FOUND', 'displayOnly', None, 'add', 20, block('settings', 'sendOnPageSubmit: false'), template='@/optional-above'),
    item(P + 'FULL_NAME', 'textField', 'Full name', 'add', 30, template='@/optional-above', maxlen=200),
    item(P + 'TEMP_PASSWORD', 'textField', 'Temporary password', 'add', 40,
         block('sessionState', 'storage: request'), template='@/optional-above', maxlen=128,
         help_text='The user must change it at the first sign-in.'),
    password_rules(P, 'add', 45),
    button('generate', 'Generate password', 'add', 10, slot='close', action='da', static_id='ptl-generate'),
    item(P + 'ACCESS_LEVEL', 'selectList', 'Level', 'add', 50, lov_static([('App User', 'APP_USER'), ('App Admin', 'APP_ADMIN')]),
         block('default', 'type: static\nstaticValue: APP_USER'), template='@/optional-above'),
    button('add-user', 'Add user', 'add', 20, slot='create', hot=True),
    process('default-app', 'Application to show', f"begin\n   :{P}APP_CODE := ptl_access_pkg.admin_app_or_default(\n"
            f"                      p_user_name => {ME},\n                      p_app_code  => :{P}APP_CODE);\nend;",
            10, point='beforeHeader'),
    process('find-user', 'FIND_USER',
            "begin\n   apex_util.prn(p_clob   => ptl_access_pkg.find_user_json(p_email => apex_application.g_x01),\n"
            "                 p_escape => false);\nend;", 10, point='ajaxCallback'),
    process('add-user', 'Add user', f"declare\n   l_user ptl_user.user_name%type;\nbegin\n"
            f"   l_user := ptl_access_pkg.create_user_for_app(\n      p_app_code      => :{P}APP_CODE,\n"
            f"      p_email         => :{P}EMAIL,\n      p_full_name     => :{P}FULL_NAME,\n"
            f"      p_temp_password => :{P}TEMP_PASSWORD,\n      p_access_level  => :{P}ACCESS_LEVEL\n   );\n"
            f"   :{P}EMAIL := null;\n   :{P}FULL_NAME := null;\n   :{P}FOUND := null;\nend;",
            20, when_button='add-user', success='User added to the application.'),
    branch(10, 'USERS-OF-MY-APP', name='Back to the list'),
    da_on('generate-password', 'Generate a temporary password', 20,
          'event: click\nselectionType: button\nbutton: @generate',
          [('native-generate', 'action: executeServerSideCode\n' + ACT_EXEC + '\n' + block(
              'settings', 'language: plsql\nplsqlCode:' + code(
                  'plsql', f':{P}TEMP_PASSWORD := ptl_access_pkg.generate_password;')
              + f'\nitemsToReturn: {P}TEMP_PASSWORD'))]),
    refresh_da('app-users'),
], comment=CMT_C + ' App Admin of the selected application (or the Module Admin); the list and every action are '
                   'limited to that application by ptl_access_pkg. Fix C-1: the e-mail lookup is an Ajax call.',
   extra_props=ACCESS_JS)

# 77 App settings (Phase D, D-169): the default theme and mode of one application and whether its users may choose
# their own theme there. App Admin of the selected application, or the Module Admin; ptl_theme_pkg checks it again.
P = 'P77_'
def APP_THEME_SRC(fn):
    return block('source', f'type: expression\nplsqlExpression: ptl_theme_pkg.{fn}(p_app_code => :P77_APP_CODE)'
                           '\nused: always')
SAVE_APP_LOGO = (
    f"begin\n   if :{P}LOGO is null and :{P}LOGO_DARK is null and :REQUEST = 'SAVE_LOGO' then\n"
    "      apex_error.add_error(p_message          => 'Choose a logo file first.',\n"
    "                           p_display_location => apex_error.c_inline_in_notification);\n      return;\n   end if;\n"
    f"   if :{P}LOGO is not null then\n      ptl_admin_pkg.save_app_logo_upload(\n         p_app_code     => :{P}APP_CODE,\n"
    f"         p_variant_code => ptl_brand_pkg.co_variant_light,\n         p_upload_name  => :{P}LOGO\n      );\n   end if;\n"
    f"   if :{P}LOGO_DARK is not null then\n      ptl_admin_pkg.save_app_logo_upload(\n         p_app_code     => :{P}APP_CODE,\n"
    f"         p_variant_code => ptl_brand_pkg.co_variant_dark,\n         p_upload_name  => :{P}LOGO_DARK\n      );\n   end if;\n"
    "   if :REQUEST = 'SAVE_LOGO' then\n      apex_application.g_print_success_message := 'Logo saved.';\n   end if;\nend;")
pages['p00077-app-settings.apx'] = page(77, 'App settings', 'APP-SETTINGS', 'App settings', [
    card('pick', 'Application', 10, css='ptl-filter ptl-notitle'),
    item(P + 'APP_CODE', 'selectList', 'Application', 'pick', 10,
         block('settings', 'pageActionOnSelection: submitPage\nexecuteValidations: false'), lov_sql(MY_APPS),
         template='@/optional-above'),
    # Phase 5 (D-181): the logo (also for the App Admin) and the theme suggested from it
    card('logo', 'Logo', 20),
    plsql_region('logo-preview', 'Logo preview', 10,
                 f"begin\n   ptl_admin_pkg.render_app_logo_preview(p_app_code => :{P}APP_CODE);\nend;",
                 template='@/blank-with-attributes', parent='logo'),
    item(P + 'LOGO', 'fileUpload', 'Logo (light mode)', 'logo', 20, *LOGO_FILE, template='@/optional-above',
         help_text='PNG, SVG, JPG or WebP up to 500 KB. Shown on the portal tile and in the application header.'),
    item(P + 'LOGO_DARK', 'fileUpload', 'Logo for dark mode (optional)', 'logo', 30, *LOGO_FILE,
         template='@/optional-above',
         help_text='Needs a light logo. Without it, the light logo is shown on a white plate in dark mode.'),
    button('remove_logo', 'Remove logo', 'logo', 10, slot='close', danger=True, validate=False,
           confirm='Remove the logo of this application (both modes)? The icon is shown instead.',
           cond=cond_expr(f'ptl_brand_pkg.get_app_logo_url(p_app_code => :{P}APP_CODE) is not null')),
    button('save_logo', 'Save logo', 'logo', 20, slot='create', hot=True),
    card('logo-theme', 'Theme from the logo', 25),
    *logo_theme(P, 'logo-theme', 10,
                'Reads the colours of the logo chosen above, or of the current logo, and suggests themes with a light '
                'and a dark version. Apply makes one the default theme of this application; a newly chosen logo is '
                'saved with it.',
                logo_url=f'ptl_brand_pkg.get_app_logo_url(p_app_code => :{P}APP_CODE)', request='APPLY_LOGO_THEME'),
    card('theme', 'Theme of the application', 30),
    with_css(static_region('order', 'How the theme is chosen', 5,
                           'A user sees their own theme when this application lets them choose; otherwise the theme '
                           'set here; when nothing is set here, the portal default.',
                           slot='regionBody', template='@/blank-with-attributes', parent='theme'), 'ptl-note'),
    item(P + 'THEME', 'selectList', 'Default theme', 'theme', 10,
         lov_sql('select v.choice_label as d, v.choice_value as r\n  from ptl_admin_theme_choice_v v\n'
                 ' where v.app_code is null or v.app_code = :P77_APP_CODE\n order by v.display_seq, upper(v.choice_label)', 'Portal default'),
         template='@/optional-above', source=APP_THEME_SRC('get_app_theme_value'),
         help_text='A TIPL theme or an APEX style. An APEX style sets its own mode.'),
    item(P + 'MODE', 'selectList', 'Default mode', 'theme', 20,
         lov_static([('Light', 'LIGHT'), ('Dark', 'DARK'), ('System (follows the device)', 'SYSTEM')], 'Portal default'),
         template='@/optional-above', source=APP_THEME_SRC('get_app_mode')),
    item(P + 'CHOICE', 'switch', 'Users can choose their own theme in this app', 'theme', 30,
         block('settings', 'useDefaults: false\nonValue: Y\nonLabel: Yes\noffValue: N\noffLabel: No'),
         template='@/optional-above', source=APP_THEME_SRC('get_app_choice_allowed'),
         help_text='Off: everybody sees the theme set here, and the theme picker says the App Admin has fixed it.'),
    # Cancel shows the stored values again for the same application (no cache clearing: the application stays)
    re.sub(r'\n *clearCache: 77', '', button('cancel', 'Cancel', 'theme', 10, slot='close', action='redirect',
                                             target_page=77)),
    button('save', 'Save settings', 'theme', 20, slot='create', hot=True),
    process('default-app', 'Application to show', f"begin\n   :{P}APP_CODE := ptl_access_pkg.admin_app_or_default(\n"
            f"                      p_user_name => {ME},\n                      p_app_code  => :{P}APP_CODE);\nend;",
            10, point='beforeHeader'),
    process('save-settings', 'Save settings', f"begin\n   ptl_theme_pkg.set_app_theme(\n"
            f"      p_app_code       => :{P}APP_CODE,\n      p_theme_value    => :{P}THEME,\n"
            f"      p_mode_code      => :{P}MODE,\n      p_choice_allowed => :{P}CHOICE\n   );\nend;",
            10, when_button='save', success='Settings saved. Users see them on their next page view.'),
    process('save-app-logo', 'Save application logo', SAVE_APP_LOGO, 20, when_request='SAVE_LOGO,APPLY_LOGO_THEME'),
    process('remove-app-logo', 'Remove application logo',
            f"begin\n   ptl_admin_pkg.remove_app_logo(\n      p_app_code     => :{P}APP_CODE,\n"
            f"      p_variant_code => ptl_brand_pkg.co_variant_light\n   );\nend;",
            30, when_button='remove_logo', success='Logo removed.'),
    process('apply-logo-theme', 'Apply the theme from the logo',
            f"begin\n   ptl_logo_theme_pkg.apply_to_app(\n      p_app_code    => :{P}APP_CODE,\n"
            f"      p_choice_json => :{P}SUGGESTION\n   );\nend;",
            40, when_request='APPLY_LOGO_THEME',
            success='The theme is now the default theme of the application. Users see it on their next page view.'),
    branch(10, 'APP-SETTINGS', name='Back to the same application'),
], comment='Phase D (D-169). Admin Console page; the App Admin of the selected application (or the Module Admin) sets '
           'its logo and default theme; changes go through ptl_theme_pkg, ptl_admin_pkg and ptl_logo_theme_pkg (scope '
           'check). Phase 5 (D-181): theme from the logo.',
   extra_props=block('javaScript', f'fileUrls: [\n    {LOGO_THEME_FILE}\n]'))

# 76 App user (dialog): change the level or remove the direct access
P = 'P76_'
# the direct level, shown only to an App Admin of this application (null otherwise: nothing to change)
DIRECT = (f"case when ptl_access_pkg.is_app_admin(p_user_name => {ME}, p_app_code => :{P}APP_CODE) = 'Y' then "
          f"ptl_access_pkg.get_direct_level(p_app_code => :{P}APP_CODE, p_user_name => :{P}USER_NAME) end")
pages['p00076-app-user.apx'] = page(76, 'App user', 'APP-USER', 'User of the application', [
    with_css(region('app-user', 'User of the application', 'staticContent', 10, 'contentBody', '@/blank-with-attributes'),
             't-Form--stretchInputs'),
    buttons_region(),
    item(P + 'APP_CODE', 'displayOnly', 'Application', 'app-user', 10, template='@/optional-above'),
    item(P + 'USER_NAME', 'displayOnly', 'User', 'app-user', 20, template='@/optional-above'),
    item(P + 'ACCESS_LEVEL', 'selectList', 'Level', 'app-user', 30,
         lov_static([('App User', 'APP_USER'), ('App Admin', 'APP_ADMIN')]), cond_expr(f'{DIRECT} is not null'),
         template='@/optional-above', source=block('source', f'type: expression\nplsqlExpression: {DIRECT}\nused: always')),
    with_css(static_region('role-note', 'Access through a role', 20,
                           'This user has the application through a role. It is read only here; '
                           'the Module Admin changes roles.',
                           slot='contentBody', template='@/blank-with-attributes',
                           cond=cond_expr(f'{DIRECT} is null')), 'ptl-note'),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('remove', 'Remove from app', 'buttons', 12, slot='previous', validate=False, danger=True,
           confirm='Remove the direct access of this user to the application?', cond=cond_expr(f'{DIRECT} is not null')),
    button('save', 'Change level', 'buttons', 20, hot=True, cond=cond_expr(f'{DIRECT} is not null')),
    process('save-level', 'Change level', f"begin\n   ptl_access_pkg.set_app_user_level(\n      p_app_code     => :{P}APP_CODE,\n"
            f"      p_user_name    => :{P}USER_NAME,\n      p_access_level => :{P}ACCESS_LEVEL\n   );\nend;",
            10, when_button='save', success='Level changed.'),
    process('remove-user', 'Remove from app', f"begin\n   ptl_access_pkg.remove_app_user(p_app_code  => :{P}APP_CODE,\n"
            f"                                  p_user_name => :{P}USER_NAME);\nend;",
            20, when_button='remove', success='User removed from the application.'),
    close_dialog(requests='SAVE,REMOVE'),
    cancel_da(),
], modal=True, comment=CMT_C + ' Only direct access can be changed; role access is read only.')

# 80 Parameters (5f)
pages['p00080-parameters.apx'] = page(80, 'Parameters', 'PARAMETERS', 'Configuration parameters', [
    ir('params', 'Configuration parameters', 10,
       'select p.param_group, p.param_code, p.param_value, p.data_type, p.description,\n'
       '       case p.is_editable when \'Y\' then \'Yes\' else \'On its own screen\' end as is_editable,\n'
       '       p.default_value, p.updated_by, to_char(p.updated_at, \'YYYY-MM-DD HH24:MI\') as updated_at\n'
       '  from ptl_admin_param_v p',
       [('PARAM_GROUP', 'Group', 'text'), ('PARAM_CODE', 'Parameter', 'text'), ('PARAM_VALUE', 'Value', 'break'),
        ('DATA_TYPE', 'Type', 'text'), ('DESCRIPTION', 'Description', 'text'), ('IS_EDITABLE', 'Editable here', 'text'),
        ('DEFAULT_VALUE', 'Core default', 'text'), ('UPDATED_BY', 'Changed by', 'text'), ('UPDATED_AT', 'Changed', 'nowrap')],
       link=(81, {'P81_PARAM_CODE': 'PARAM_CODE'}),
       default_report=ir_default_report(['PARAM_GROUP', 'PARAM_CODE', 'PARAM_VALUE', 'DESCRIPTION', 'UPDATED_AT'],
                                        'PARAM_GROUP', ['PARAM_CODE'])),
    refresh_da('params'),
], comment=CMT)
P = 'P81_'
pages['p00081-parameter.apx'] = page(81, 'Parameter', 'PARAMETER', 'Configuration parameter', [
    region('param', 'Parameter', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select p.param_code, p.param_value, p.description, p.data_type, p.default_value, p.is_editable,\n       p.min_value, p.max_value, p.allowed_values\n  from ptl_admin_param_v p')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'PARAM_CODE', 'displayOnly', 'Parameter', 'param', 10, source=form_src('param', 'PARAM_CODE', pk=True)),
    item(P + 'DESCRIPTION', 'displayOnly', 'What it controls', 'param', 20, source=form_src('param', 'DESCRIPTION')),
    item(P + 'DATA_TYPE', 'displayOnly', 'Type', 'param', 30, source=form_src('param', 'DATA_TYPE')),
    item(P + 'ALLOWED_VALUES', 'displayOnly', 'Allowed values', 'param', 40, source=form_src('param', 'ALLOWED_VALUES')),
    item(P + 'MIN_VALUE', 'displayOnly', 'Smallest', 'param', 50, source=form_src('param', 'MIN_VALUE', 'number')),
    item(P + 'MAX_VALUE', 'displayOnly', 'Largest', 'param', 60, source=form_src('param', 'MAX_VALUE', 'number'), start_new_row=False),
    item(P + 'DEFAULT_VALUE', 'displayOnly', 'Core default', 'param', 70, source=form_src('param', 'DEFAULT_VALUE')),
    item(P + 'IS_EDITABLE', 'hidden', None, 'param', 75, source=form_src('param', 'IS_EDITABLE')),
    item(P + 'PARAM_VALUE', 'textarea', 'Value', 'param', 80, required=True, maxlen=4000, source=form_src('param', 'PARAM_VALUE')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('restore', 'Restore default', 'buttons', 15, slot='previous', validate=False,
           confirm='Set this parameter back to its core default?',
           cond=block('serverSideCondition', f'type: item=value\nitem: {P}IS_EDITABLE\nvalue: Y')),
    button('save', 'Save', 'buttons', 20, hot=True,
           cond=block('serverSideCondition', f'type: item=value\nitem: {P}IS_EDITABLE\nvalue: Y')),
    form_init('param'),
    process('save-param', 'Save parameter',
            f"begin\n   ptl_admin_pkg.set_param(p_param_code => :{P}PARAM_CODE, p_param_value => :{P}PARAM_VALUE);\nend;",
            20, when_button='save', success='Parameter saved.'),
    process('restore-param', 'Restore default',
            f"begin\n   ptl_admin_pkg.restore_param_default(p_param_code => :{P}PARAM_CODE);\nend;",
            30, when_button='restore', success='Core default restored.'),
    close_dialog(requests='SAVE,RESTORE'),
    cancel_da(),
], modal=True, comment=CMT)

# 82 / 83 Environment settings (Phase 7 step 2a, D-176): every environment value of ptl_env_config, grouped by category,
# with its source; editable keys open the dialog 83 (validation and change log in ptl_env_pkg.set_value); Re-detect runs
# ptl_env_pkg.redetect (detect + the robot's limits); the status line of the robot is rendered by the package (R3).
CMT_ENV = 'Phase 7 step 2a (D-176). Admin Console page, Module Admin only; changes go through ptl_env_pkg.'
pages['p00082-environment-settings.apx'] = page(82, 'Environment settings', 'ENVIRONMENT', 'Environment settings', [
    card('robot', 'Provisioning robot', 5),
    plsql_region('robot-status', 'Robot status', 10, "begin\n   ptl_env_pkg.render_robot_status;\nend;",
                 template='@/blank-with-attributes', parent='robot'),
    button('redetect', 'Re-detect', 'robot', 10, slot='edit', hot=True),
    process('redetect', 'Re-detect',
            "begin\n   ptl_env_pkg.redetect;\nend;", 10, when_button='redetect',
            success='Environment values detected again and the robot checked.'),
    ir('env', 'Environment values', 20,
       'select e.category_seq, e.category_label, e.config_key, e.config_value, e.source_code, e.source_badge,\n'
       '       e.source_label, e.editable_label, e.description,\n'
       '       to_char(e.detected_on, \'YYYY-MM-DD HH24:MI\') as detected_text,\n'
       '       case e.is_editable when \'Y\' then \'fa-edit\' else \'fa-eye\' end as link_icon,\n'
       '       case e.is_editable when \'Y\' then \'Edit \' else \'View \' end || e.config_key as link_label\n'
       '  from ptl_admin_env_v e\n order by e.category_seq, e.config_key',
       [('CATEGORY_SEQ', 'Order', 'hidden'), ('CATEGORY_LABEL', 'Group', 'text'), ('CONFIG_KEY', 'Key', 'text'),
        ('CONFIG_VALUE', 'Value', 'break'), ('SOURCE_CODE', 'Source code', 'hidden'),
        ('SOURCE_BADGE', 'Source badge', 'hidden'),
        ('SOURCE_LABEL', 'Source', ('badge', 'SOURCE_BADGE')), ('EDITABLE_LABEL', 'Editable', 'hidden'),
        ('DESCRIPTION', 'What it is', 'text'), ('DETECTED_TEXT', 'Detected', 'nowrap'),
        ('LINK_ICON', 'Link icon', 'hidden'), ('LINK_LABEL', 'Link label', 'hidden')],
       link=(83, {'P83_CONFIG_KEY': 'CONFIG_KEY'}), link_icon=('LINK_ICON', 'LINK_LABEL'),
       default_report=ir_default_report(['CATEGORY_LABEL', 'CONFIG_KEY', 'CONFIG_VALUE', 'SOURCE_LABEL', 'DESCRIPTION'],
                                        'CATEGORY_LABEL', ['CONFIG_KEY'])),
    refresh_da('env'),
], comment=CMT_ENV)
P = 'P83_'
pages['p00083-environment-value.apx'] = page(83, 'Environment value', 'ENVIRONMENT-VALUE', 'Environment value', [
    region('env', 'Environment value', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select e.config_key, e.config_value, e.category_label, e.source_label, e.description,\n       e.is_editable\n  from ptl_admin_env_v e')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'CONFIG_KEY', 'displayOnly', 'Key', 'env', 10, source=form_src('env', 'CONFIG_KEY', pk=True)),
    item(P + 'DESCRIPTION', 'displayOnly', 'What it is', 'env', 20, source=form_src('env', 'DESCRIPTION')),
    item(P + 'CATEGORY_LABEL', 'displayOnly', 'Group', 'env', 30, source=form_src('env', 'CATEGORY_LABEL')),
    item(P + 'SOURCE_LABEL', 'displayOnly', 'Source', 'env', 40, source=form_src('env', 'SOURCE_LABEL'),
         start_new_row=False),
    item(P + 'IS_EDITABLE', 'hidden', None, 'env', 45, source=form_src('env', 'IS_EDITABLE')),
    item(P + 'CONFIG_VALUE', 'textField', 'Value', 'env', 50,
         block('readOnly', f"type: expression\nplsqlExpression: coalesce(:{P}IS_EDITABLE, 'N') <> 'Y'"),
         required=True, maxlen=4000, source=form_src('env', 'CONFIG_VALUE'),
         help_text='Detected values and the robot\'s limits are read only here. A value you save is kept by Re-detect.'),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('save', 'Save', 'buttons', 20, hot=True,
           cond=block('serverSideCondition', f'type: item=value\nitem: {P}IS_EDITABLE\nvalue: Y')),
    form_init('env'),
    process('save-env', 'Save environment value',
            f"begin\n   ptl_env_pkg.set_value(p_key => :{P}CONFIG_KEY, p_value => :{P}CONFIG_VALUE);\nend;",
            20, when_button='save', success='Environment value saved.'),
    close_dialog(requests='SAVE'),
    cancel_da(),
], modal=True, comment=CMT_ENV)

# 85 Feature switches (5f)
pages['p00085-features.apx'] = page(85, 'Feature switches', 'FEATURES', 'Feature switches', [
    ir('features', 'Feature switches', 10,
       'select f.feature_code, f.feature_name, case f.is_enabled when \'Y\' then \'On\' else \'Off\' end as is_enabled,\n'
       '       f.description, f.updated_by, to_char(f.updated_at, \'YYYY-MM-DD HH24:MI\') as updated_at\n  from ptl_feature f',
       [('FEATURE_CODE', 'Code', 'text'), ('FEATURE_NAME', 'Feature', 'text'), ('IS_ENABLED', 'State', ('badge', 'IS_ENABLED')),
        ('DESCRIPTION', 'What disappears when off', 'text'), ('UPDATED_BY', 'Changed by', 'text'),
        ('UPDATED_AT', 'Changed', 'nowrap')],
       link=(86, {'P86_FEATURE_CODE': 'FEATURE_CODE'})),
    refresh_da('features'),
], comment=CMT)
P = 'P86_'
pages['p00086-feature.apx'] = page(86, 'Feature switch', 'FEATURE', 'Feature switch', [
    region('feature', 'Feature', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select f.feature_code, f.feature_name, f.description, f.is_enabled\n  from ptl_feature f')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'FEATURE_CODE', 'displayOnly', 'Code', 'feature', 10, source=form_src('feature', 'FEATURE_CODE', pk=True)),
    item(P + 'FEATURE_NAME', 'displayOnly', 'Feature', 'feature', 20, source=form_src('feature', 'FEATURE_NAME')),
    item(P + 'DESCRIPTION', 'displayOnly', 'What it controls', 'feature', 30, source=form_src('feature', 'DESCRIPTION')),
    switch(P + 'IS_ENABLED', 'On', 'feature', 40, src=form_src('feature', 'IS_ENABLED')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('save', 'Save', 'buttons', 20, hot=True),
    form_init('feature'),
    process('save-feature', 'Save feature switch',
            f"begin\n   ptl_admin_pkg.set_feature(p_feature_code => :{P}FEATURE_CODE, p_is_enabled => :{P}IS_ENABLED);\nend;",
            20, when_button='save', success='Feature switch saved.'),
    close_dialog(requests='SAVE'),
    cancel_da(),
], modal=True, comment=CMT)

# 87 Hooks (5f)
pages['p00087-hooks.apx'] = page(87, 'Hooks', 'HOOKS', 'Client hooks', [
    static_region('hooks-help', 'About hooks', 5,
                  'A hook is a client procedure package.procedure with the signature (p_hook_code in varchar2, '
                  'p_user_name in varchar2, p_context_json in clob, p_result_json out clob). Its prefix must be listed '
                  'in the parameter CLIENT_PREFIXES. A failing hook never stops the portal; after HOOK_MAX_FAILURES '
                  'failures in a row it is switched off.', template='@/alert',
                  opts='[\n    #DEFAULT#\n    t-Alert--horizontal\n    t-Alert--defaultIcons\n    t-Alert--info\n]'),
    ir('hooks', 'Registered hooks', 10,
       'select h.hook_point_code, h.hook_point_name, h.procedure_name, h.run_seq,\n'
       '       case h.is_enabled when \'Y\' then \'On\' else \'Off\' end as is_enabled, h.on_error_code, h.failure_count,\n'
       '       substr(h.last_error, 1, 200) as last_error\n  from ptl_admin_hook_v h',
       [('HOOK_POINT_CODE', 'Point', 'hidden'), ('HOOK_POINT_NAME', 'Point', 'text'), ('PROCEDURE_NAME', 'Procedure', 'text'),
        ('RUN_SEQ', 'Order', 'text'), ('IS_ENABLED', 'State', ('badge', 'IS_ENABLED')), ('ON_ERROR_CODE', 'On error', 'text'),
        ('FAILURE_COUNT', 'Failures in a row', 'text'), ('LAST_ERROR', 'Last error', 'text')],
       link=(88, {'P88_HOOK_POINT_CODE': 'HOOK_POINT_CODE', 'P88_PROCEDURE_NAME': 'PROCEDURE_NAME'})),
    button('create', 'Register hook', 'hooks', 10, slot='rightOfInteractiveReportSearchBar', hot=True,
           action='redirect', target_page=88),
    refresh_da('hooks'),
], comment=CMT)
P = 'P88_'
pages['p00088-hook.apx'] = page(88, 'Hook', 'HOOK', 'Client hook', [
    region('hook', 'Hook', 'form', 10, 'contentBody', '@/blank-with-attributes',
           block('source', 'location: localDatabase\ntype: sqlQuery\nsqlQuery:' + code('sql', 'select h.hook_point_code, h.procedure_name, h.run_seq, h.is_enabled, h.on_error_code, h.row_version,\n       h.failure_count, h.last_error\n  from ptl_admin_hook_v h')) + '\n' + block('edit', 'enabled: false')),
    buttons_region(),
    item(P + 'HOOK_POINT_CODE', 'selectList', 'Hook point', 'hook', 10,
         lov_sql('select hp.hook_point_name as d, hp.hook_point_code as r\n  from ptl_hook_point hp\n order by hp.display_seq', '- Choose -'),
         required=True, source=form_src('hook', 'HOOK_POINT_CODE', pk=True)),
    item(P + 'PROCEDURE_NAME', 'textField', 'Procedure (package.procedure)', 'hook', 20, required=True, maxlen=261,
         source=form_src('hook', 'PROCEDURE_NAME', pk=True)),
    item(P + 'RUN_SEQ', 'numberField', 'Order', 'hook', 30, required=True, source=form_src('hook', 'RUN_SEQ', 'number')),
    switch(P + 'IS_ENABLED', 'On', 'hook', 40, src=form_src('hook', 'IS_ENABLED')),
    item(P + 'ON_ERROR_CODE', 'selectList', 'On error', 'hook', 50,
         lov_static([('Continue (the portal goes on)', 'CONTINUE'), ('Deny sign-in (After sign-in only)', 'DENY_ON_ERROR')]),
         required=True, source=form_src('hook', 'ON_ERROR_CODE')),
    item(P + 'FAILURE_COUNT', 'displayOnly', 'Failures in a row', 'hook', 60, source=form_src('hook', 'FAILURE_COUNT', 'number')),
    item(P + 'LAST_ERROR', 'displayOnly', 'Last error', 'hook', 70, source=form_src('hook', 'LAST_ERROR')),
    item(P + 'TEST_RESULT', 'displayOnly', 'Test result', 'hook', 80),
    item(P + 'ROW_VERSION', 'hidden', None, 'hook', 90, source=form_src('hook', 'ROW_VERSION', 'number')),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('test', 'Test call', 'buttons', 15, slot='previous'),
    button('save', 'Save', 'buttons', 20, hot=True),
    form_init('hook'),
    process('default-hook', 'New hook defaults', f"begin\n   if :{P}ROW_VERSION is null and :{P}RUN_SEQ is null then\n      :{P}RUN_SEQ := 10;\n      :{P}IS_ENABLED := 'N';\n      :{P}ON_ERROR_CODE := 'CONTINUE';\n   end if;\nend;",
            20, point='beforeHeader'),
    process('save-hook', 'Save hook',
            "begin\n   ptl_admin_pkg.save_hook(\n" + ",\n".join(
                f"      p_{c.lower():<15} => :{P}{c}" for c in
                ['HOOK_POINT_CODE', 'PROCEDURE_NAME', 'RUN_SEQ', 'IS_ENABLED', 'ON_ERROR_CODE', 'ROW_VERSION']) + "\n   );\nend;",
            20, when_button='save', success='Hook saved.'),
    process('test-hook', 'Test hook',
            f"begin\n   :{P}TEST_RESULT := ptl_admin_pkg.test_hook(p_hook_point_code => :{P}HOOK_POINT_CODE,\n"
            f"                                              p_procedure_name  => :{P}PROCEDURE_NAME);\nend;",
            30, when_button='test'),
    close_dialog(requests='SAVE'),
    cancel_da(),
], modal=True, comment=CMT)

# 78 Sign-in log (Phase 10A, D-182): Module Admin only, read only; written and purged by ptl_auth_pkg
P = 'P78_'
pages['p00078-sign-in-log.apx'] = page(78, 'Sign-in log', 'SIGNIN-LOG', 'Sign-in log', [
    card('filter', 'Filter', 10, css='ptl-filter ptl-notitle'),
    item(P + 'USER', 'textField', 'User name contains', 'filter', 10, template='@/optional-above', maxlen=255),
    item(P + 'RESULT', 'selectList', 'Result', 'filter', 20,
         lov_static([('OK', 'OK'), ('Password expired', 'EXPIRED'), ('Wrong password', 'WRONG_PASSWORD'),
                     ('Locked', 'LOCKED'), ('Too many attempts', 'THROTTLED'), ('Unknown user', 'UNKNOWN_USER'),
                     ('Blocked demo user', 'DEMO_BLOCKED'), ('Inactive user', 'INACTIVE'),
                     ('No password set', 'NO_PASSWORD'), ('Refused by a company rule', 'RULE_DENIED')], 'All results',
                    keep_order=True),
         template='@/optional-above', start_new_row=False),
    item(P + 'DAYS', 'selectList', 'Period', 'filter', 30,
         lov_static([('Last 24 hours', '1'), ('Last 7 days', '7'), ('Last 30 days', '30')], 'Everything kept',
                    keep_order=True),
         template='@/optional-above', start_new_row=False),
    button('reset', 'Reset', 'filter', 10, slot='close', action='redirect', target_page=78),
    button('apply', 'Show', 'filter', 20, slot='create', hot=True),
    with_css(ir('signins', 'Sign-ins', 20,
       'select s.signin_id, to_char(s.attempted_at, \'YYYY-MM-DD HH24:MI:SS\') as attempted_text, s.user_name_typed,\n'
       '       s.result_label, s.badge_code, s.client_ip, s.app_alias, s.user_agent, s.forwarded_for\n'
       '  from ptl_admin_signin_v s\n'
       ' where (:P78_USER is null or instr(upper(s.user_name_typed), upper(:P78_USER)) > 0)\n'
       '   and (:P78_RESULT is null or s.result_code = :P78_RESULT)\n'
       '   and (:P78_DAYS is null or s.attempted_at > systimestamp - numtodsinterval(to_number(:P78_DAYS), \'DAY\'))\n'
       ' order by s.signin_id desc',
       [('SIGNIN_ID', 'No.', 'hidden'), ('ATTEMPTED_TEXT', 'When', 'nowrap'),
        ('USER_NAME_TYPED', 'User name as typed', 'break'), ('RESULT_LABEL', 'Result', ('badge', 'BADGE_CODE')),
        ('BADGE_CODE', 'Badge code', 'hidden'), ('CLIENT_IP', 'IP address', 'nowrap'),
        ('APP_ALIAS', 'Application', 'text'), ('USER_AGENT', 'Browser', 'break'),
        ('FORWARDED_FOR', 'Forwarded for', 'break')],
       default_report=ir_default_report(['ATTEMPTED_TEXT', 'USER_NAME_TYPED', 'RESULT_LABEL', 'CLIENT_IP', 'APP_ALIAS',
                                         'USER_AGENT'])), 'ptl-card'),
    branch(90, 'SIGNIN-LOG', name='Stay on the sign-in log'),
], comment='Phase 10A (D-182). Admin Console page, Module Admin only; read only. ptl_auth_pkg writes the rows and purges '
           'those older than SECURITY_SIGNIN_LOG_DAYS.')

# 90 Change log (5f)
pages['p00090-change-log.apx'] = page(90, 'Change log', 'CHANGE-LOG', 'Change log', [
    ir('changes', 'Change log', 10,
       'select c.change_id, to_char(c.changed_at, \'YYYY-MM-DD HH24:MI\') as changed_at, c.changed_by, c.source_code, c.table_name, c.business_key, c.action_code,\n'
       '       c.column_name, c.old_value, c.new_value\n  from ptl_admin_change_v c\n'
       ' where ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) = \'Y\'\n'
       '    or (c.table_name in (\'ptl_app_user\', \'ptl_app_theme\', \'ptl_app_logo\')\n'
       '        and ptl_access_pkg.is_app_admin(p_user_name => ptl_session_pkg.get_user_name,\n'
       '                                        p_app_code  => regexp_substr(c.business_key, \'^[^/]+\')) = \'Y\')',
       [('CHANGE_ID', 'No.', 'text'), ('CHANGED_AT', 'When', 'nowrap'), ('CHANGED_BY', 'Who', 'text'),
        ('SOURCE_CODE', 'Source', 'text'), ('TABLE_NAME', 'Table', 'text'), ('BUSINESS_KEY', 'Record', 'text'),
        ('ACTION_CODE', 'Action', 'text'), ('COLUMN_NAME', 'Column', 'text'), ('OLD_VALUE', 'Old value', 'break'),
        ('NEW_VALUE', 'New value', 'break')],
       default_report=ir_default_report(['CHANGED_AT', 'CHANGED_BY', 'TABLE_NAME', 'BUSINESS_KEY', 'ACTION_CODE',
                                         'COLUMN_NAME', 'OLD_VALUE', 'NEW_VALUE'], sorts=[('CHANGE_ID', 'desc')])),
], comment=CMT + ' Read only.')

# ------------------------------------------------------------------ write the application
# side navigation in five groups (Phase A, D-165): a group is a label without a link (Universal Theme opens and marks
# the group of the current page, class is-current--top); every page link uses the page alias, never the number.
# (entry id, label, icon, page alias, page number for the current-page check)
# 32 Register application (Phase 4, D-170 to D-172): Module Admin only. Cards Application, Technical (live preview of
# App ID, schema and alias, ptl-access.js), App Admin (e-mail lookup like page 75), Look and What the new app gets; one
# transaction in ptl_registry_pkg.register_app (with the logos of ptl_admin_pkg), then the new application's page.
P = 'P32_'
LOGO_BLOCKS = (block('display', 'displayAs: blockDropzone\ndropzoneDesc: PNG, SVG, JPG or WebP up to 500 KB'),
               block('storage', 'type: appTempFiles\nmaxFileSize: 500'))
REGISTER_BRANCH = '\n'.join([
    'branch (', '    name: Open the new application', ind(block('execution', 'sequence: 10'), 4),
    ind(block('behavior', 'target: {\n    page: 31\n    clearCache: 31\n    items: {\n        P31_APP_CODE: &P32_NEW_CODE.\n'
                          '    }\n}'), 4),
    ind(block('serverSideCondition', 'whenButtonPressed: @register'), 4), ')'])
pages['p00032-register-application.apx'] = page(32, 'Register application', 'REGISTER-APP', 'Register application', [
    card('app', 'Application', 10),
    item(P + 'APP_NAME', 'textField', 'Name', 'app', 10, template='@/required-above', required=True, maxlen=200,
         help_text='Shown on the portal tile. The schema name is planned from it.'),
    item(P + 'APP_CODE', 'textField', 'Short code', 'app', 20, template='@/required-above', required=True, maxlen=30,
         help_text='Unique: capital letters, digits and _, starting with a letter. Cannot be changed later.'),
    item(P + 'APP_GROUP_NAME', 'textField', 'Group (category)', 'app', 30, template='@/optional-above', maxlen=100),
    item(P + 'DESCRIPTION', 'textarea', 'Description', 'app', 40, template='@/optional-above', maxlen=1000),
    item(P + 'ICON_CLASS', 'textField', 'Icon (Font APEX class)', 'app', 50, block('default', 'type: static\nstaticValue: fa-cube'),
         template='@/required-above', required=True, maxlen=100, help_text='For example fa-folder or fa-truck.'),
    item(P + 'COLOR_HEX', 'colorPicker', 'Colour', 'app', 60, COLOR_SETTINGS, template='@/required-above', required=True,
         help_text='The accent colour of the tile.'),
    card('tech', 'Technical', 20),
    item(P + 'APEX_MODE', 'radioGroup', 'APEX application', 'tech', 10,
         lov_static([('Create automatically (schema and APEX application)', 'CREATE'),
                     ('Link an existing APEX application', 'LINK')]),
         block('default', 'type: static\nstaticValue: CREATE'), template='@/optional-above'),
    item(P + 'LINK_ALIAS', 'selectList', 'Existing APEX application', 'tech', 20,
         lov_sql('select x.application_name || \' (\' || x.application_id || \', \' || x.apex_app_alias || \')\' as d,\n'
                 '       x.apex_app_alias as r\n  from ptl_admin_apex_app_v x\n where x.app_code is null\n'
                 '   and not exists (select null from ptl_app a where a.apex_app_id = x.application_id)\n'
                 ' order by upper(x.application_name)', 'Choose an application'),
         template='@/optional-above',
         help_text='Applications of the workspace that no application uses yet. Its App ID and schema are taken over.'),
    item(P + 'TECH_APP_ID', 'displayOnly', 'App ID', 'tech', 30, block('settings', 'sendOnPageSubmit: false'), template='@/optional-above'),
    item(P + 'TECH_SCHEMA', 'displayOnly', 'Schema name', 'tech', 40, block('settings', 'sendOnPageSubmit: false'), template='@/optional-above', start_new_row=False),
    item(P + 'TECH_ALIAS', 'displayOnly', 'APEX alias', 'tech', 50, block('settings', 'sendOnPageSubmit: false'), template='@/optional-above', start_new_row=False),
    item(P + 'CODE_MESSAGE', 'displayOnly', None, 'tech', 60, block('settings', 'sendOnPageSubmit: false'), block('advanced', 'cssClasses: ptl-field-error'),
         template='@/optional-above'),
    with_css(static_region('tech-note', 'About the technical values', 70,
                           'The App ID is reserved when you register. With Create automatically the schema and a copy '
                           'of the starter application are made right after Register (one to two minutes); the '
                           'application page then shows the result.',
                           slot='regionBody', template='@/blank-with-attributes', parent='tech'), 'ptl-note'),
    card('admin', 'App Admin', 30),
    item(P + 'ADMIN_EMAIL', 'textField', 'E-mail', 'admin', 10, template='@/required-above', required=True, maxlen=320,
         help_text='A known e-mail links the existing user (password untouched); a new e-mail creates the user.'),
    item(P + 'ADMIN_FOUND', 'displayOnly', None, 'admin', 20, block('settings', 'sendOnPageSubmit: false'), template='@/optional-above'),
    item(P + 'ADMIN_FULL_NAME', 'textField', 'Full name', 'admin', 30, template='@/optional-above', maxlen=200),
    item(P + 'ADMIN_PASSWORD', 'textField', 'Temporary password', 'admin', 40,
         block('sessionState', 'storage: request'), template='@/optional-above', maxlen=128,
         help_text='The App Admin must change it at the first sign-in.'),
    password_rules(P, 'admin', 45),
    button('generate', 'Generate password', 'admin', 10, slot='close', action='da', static_id='ptl-generate'),
    card('look', 'Look (optional)', 40),
    item(P + 'LOGO', 'fileUpload', 'Logo (light mode)', 'look', 10, *LOGO_BLOCKS, template='@/optional-above',
         help_text='PNG, SVG, JPG or WebP up to 500 KB. Without a logo the icon is shown.'),
    item(P + 'LOGO_DARK', 'fileUpload', 'Logo for dark mode', 'look', 20, *LOGO_BLOCKS, template='@/optional-above',
         help_text='Needs a light logo.'),
    # Phase 5 (D-181): optional, the suggestion chosen here is applied with the registration
    *logo_theme(P, 'look', 40,
                'Optional: let the portal suggest a default theme from the colours of the logo chosen above.',
                theme_item=P + 'THEME'),
    item(P + 'THEME', 'selectList', 'Default theme', 'look', 30,
         lov_sql('select v.choice_label as d, v.choice_value as r\n  from ptl_admin_theme_choice_v v\n'
                 ' where v.app_code is null\n order by v.display_seq, upper(v.choice_label)', 'Portal default'),
         template='@/optional-above', help_text='The App Admin can change it later in App settings.'),
    card('gets', 'What the new app gets', 50),
    plsql_region('gets-list', 'What the new app gets list', 10, "begin\n   ptl_registry_pkg.render_checklist;\nend;",
                 template='@/blank-with-attributes', parent='gets'),
    button('cancel', 'Cancel', 'gets', 10, slot='close', action='redirect', target_page=30),
    button('register', 'Register application', 'gets', 20, slot='create', hot=True, static_id='ptl-register'),
    plsql_region('register-progress', 'Register progress', 20, "begin\n   ptl_registry_pkg.render_register_progress;\nend;",
                 template='@/blank-with-attributes', parent='gets'),
    item(P + 'NEW_CODE', 'hidden', None, 'gets', 90),
    process('preview', 'PREVIEW',
            "begin\n   apex_util.prn(p_clob   => ptl_registry_pkg.preview_json(\n"
            "                                p_app_name   => apex_application.g_x01,\n"
            "                                p_app_code   => apex_application.g_x02,\n"
            "                                p_apex_mode  => apex_application.g_x03,\n"
            "                                p_link_alias => apex_application.g_x04),\n"
            "                 p_escape => false);\nend;", 5, point='ajaxCallback'),
    process('find-user', 'FIND_USER',
            "begin\n   apex_util.prn(p_clob   => ptl_access_pkg.find_user_json(p_email => apex_application.g_x01),\n"
            "                 p_escape => false);\nend;", 10, point='ajaxCallback'),
    process('register', 'Register application',
            "declare\n   l_code ptl_app.app_code%type;\nbegin\n   l_code := ptl_registry_pkg.register_app(\n"
            + ",\n".join(f"      {k:<17} => {v}" for k, v in [
                ('p_app_name', f':{P}APP_NAME'), ('p_app_code', f':{P}APP_CODE'),
                ('p_app_group_name', f':{P}APP_GROUP_NAME'), ('p_description', f':{P}DESCRIPTION'),
                ('p_icon_class', f':{P}ICON_CLASS'), ('p_color_hex', f':{P}COLOR_HEX'),
                ('p_apex_mode', f':{P}APEX_MODE'), ('p_link_alias', f':{P}LINK_ALIAS'),
                ('p_admin_email', f':{P}ADMIN_EMAIL'), ('p_admin_full_name', f':{P}ADMIN_FULL_NAME'),
                ('p_admin_password', f':{P}ADMIN_PASSWORD'), ('p_theme_value', f':{P}THEME')])
            + "\n   );\n"
            f"   if :{P}LOGO is not null then\n      ptl_admin_pkg.save_app_logo_upload(\n         p_app_code     => l_code,\n"
            f"         p_variant_code => ptl_brand_pkg.co_variant_light,\n         p_upload_name  => :{P}LOGO\n      );\n   end if;\n"
            f"   if :{P}LOGO_DARK is not null then\n      ptl_admin_pkg.save_app_logo_upload(\n         p_app_code     => l_code,\n"
            f"         p_variant_code => ptl_brand_pkg.co_variant_dark,\n         p_upload_name  => :{P}LOGO_DARK\n      );\n   end if;\n"
            f"   if :{P}SUGGESTION is not null then\n      ptl_logo_theme_pkg.apply_to_app(\n         p_app_code    => l_code,\n"
            f"         p_choice_json => :{P}SUGGESTION\n      );\n   end if;\n"
            f"   :{P}NEW_CODE := l_code;\n"
            "   apex_application.g_print_success_message := ptl_registry_pkg.next_step_message(p_app_code => l_code);\nend;",
            20, when_button='register'),
    # Phase 7 step 2b and fix 2b-1 (D-175): Create automatically after the registration; provision_app commits it,
    # checks and starts the background run (never raises for a failed step: status FAILED with the reason); the
    # application page shows each step
    process('provision', 'Create schema and application',
            f"begin\n   if :{P}APEX_MODE = ptl_registry_pkg.co_apex_create then\n"
            f"      ptl_registry_pkg.provision_app(p_app_code => :{P}NEW_CODE);\n"
            f"      apex_application.g_print_success_message :=\n"
            f"         ptl_registry_pkg.next_step_message(p_app_code => :{P}NEW_CODE);\n   end if;\nend;",
            25, when_button='register'),
    REGISTER_BRANCH,
    da_on('generate-password', 'Generate a temporary password', 20,
          'event: click\nselectionType: button\nbutton: @generate',
          [('native-generate', 'action: executeServerSideCode\n' + ACT_EXEC + '\n' + block(
              'settings', 'language: plsql\nplsqlCode:' + code(
                  'plsql', f':{P}ADMIN_PASSWORD := ptl_access_pkg.generate_password;')
              + f'\nitemsToReturn: {P}ADMIN_PASSWORD'))]),
], comment='Phase 4 (D-170 to D-172). Admin Console page, Module Admin only; the registration is one call of '
           'ptl_registry_pkg.register_app (status, App Admin, theme, change log) plus the logos (ptl_admin_pkg).',
   extra_props=block('javaScript', f'fileUrls: [\n    #APP_FILES#ptl-access.{AVERSION}.min.js\n    {LOGO_THEME_FILE}\n]'))

# 34 Remove application (Phase 7 step 2b, D-175): Module Admin only, for an application that never went live
# (ptl_registry_pkg.can_remove). The name must be typed exactly; ptl_registry_pkg.remove_app removes the APEX
# application and the schema the robot made (the robot's refusal is shown as is), then the portal rows.
P = 'P34_'
pages['p00034-remove-application.apx'] = page(34, 'Remove application', 'REMOVE-APP', 'Remove application', [
    plsql_region('summary', 'What is removed', 5,
                 f"begin\n   ptl_registry_pkg.render_remove_summary(p_app_code => :{P}APP_CODE);\nend;",
                 slot='contentBody', template='@/blank-with-attributes'),
    region('confirm', 'Confirm', 'staticContent', 10, 'contentBody', '@/blank-with-attributes'),
    buttons_region(),
    item(P + 'APP_CODE', 'hidden', None, 'confirm', 10),
    item(P + 'CONFIRM_NAME', 'textField', 'Type the name of the application to confirm', 'confirm', 20,
         template='@/required-above', required=True, maxlen=200,
         help_text='Exactly as shown on the application page. This cannot be undone.'),
    button('cancel', 'Cancel', 'buttons', 10, slot='close', action='da', validate=False),
    button('remove', 'Remove application', 'buttons', 20, hot=True, danger=True),
    process('remove-app', 'Remove application',
            f"begin\n   ptl_registry_pkg.remove_app(\n      p_app_code     => :{P}APP_CODE,\n"
            f"      p_confirm_name => :{P}CONFIRM_NAME\n   );\nend;",
            10, when_button='remove', success='Application removed.'),
    branch(10, 'APPLICATIONS', name='Back to the applications', when_button='remove'),
    cancel_da(),
], modal=True, comment='Phase 7 step 2b (D-175). Admin Console dialog, Module Admin only; the removal is one call of '
                       'ptl_registry_pkg.remove_app.')


# 84 Health check (Phase 6, D-177): Module Admin only. Run check runs ptl_health_pkg.run_check in the page request
# (read only on what it checks, no job); the findings of the last run with an action per row. No delete or drop.
CMT_HEALTH = ('Phase 6 (D-177). Admin Console page, Module Admin only; the check and Mark as known go through '
              'ptl_health_pkg. Nothing is deleted or dropped from here.')
pages['p00084-health-check.apx'] = page(84, 'Health check', 'HEALTH-CHECK', 'Health check', [
    card('summary', 'Summary', 10),
    plsql_region('summary-body', 'Summary of the last run', 10, "begin\n   ptl_health_pkg.render_summary;\nend;",
                 template='@/blank-with-attributes', parent='summary'),
    button('run_check', 'Run check', 'summary', 10, slot='next', hot=True),
    with_css(ir('findings', 'Findings', 20,
                'select h.finding_id, h.type_group, h.severity_label, h.badge_code, h.object_name, h.explanation,\n'
                '       h.known_reason, h.action_html, h.severity_seq, h.display_seq\n'
                '  from ptl_admin_health_v h\n'
                ' order by h.type_group, h.severity_seq, h.display_seq',
                [('FINDING_ID', 'Id', 'hidden'), ('TYPE_GROUP', 'Type', 'text'),
                 ('SEVERITY_LABEL', 'Severity', ('badge', 'BADGE_CODE')), ('BADGE_CODE', 'Code', 'hidden'),
                 ('OBJECT_NAME', 'Object', 'break'), ('EXPLANATION', 'What was found', 'text'),
                 ('KNOWN_REASON', 'Known because', 'text'), ('ACTION_HTML', 'Action', 'markup'),
                 ('SEVERITY_SEQ', 'Severity order', 'text'), ('DISPLAY_SEQ', 'Found order', 'text')],
                # fix 6-1: grouped by type (header with the count), errors first inside a group
                default_report=ir_default_report(
                    ['TYPE_GROUP', 'SEVERITY_LABEL', 'OBJECT_NAME', 'EXPLANATION', 'KNOWN_REASON', 'ACTION_HTML'],
                    'TYPE_GROUP', ['SEVERITY_SEQ', 'DISPLAY_SEQ'])),
             'ptl-card ptl-health-findings'),
    process('run-check', 'Run check', "begin\n   ptl_health_pkg.run_check;\nend;", 10, when_button='run_check',
            success='The check ran. Nothing was changed.'),
    branch(90, 'HEALTH-CHECK', name='Stay on the health check'),
], comment=CMT_HEALTH)

# 89 Mark as known (Phase 6, D-177): a normal narrow page (links from the report carry the finding id with a
# checksum); the reason is required; Unmark takes the known record away again. Both write the change log.
P = 'P89_'
KNOWN = f"ptl_health_pkg.finding_known(p_finding_id => :{P}FINDING_ID) = 'Y'"
pages['p00089-health-known.apx'] = page(89, 'Mark as known', 'HEALTH-KNOWN', 'Mark as known', [
    card('finding', 'Finding', 10),
    plsql_region('finding-body', 'The finding', 10,
                 f"begin\n   ptl_health_pkg.render_finding(p_finding_id => :{P}FINDING_ID);\nend;",
                 template='@/blank-with-attributes', parent='finding'),
    item(P + 'FINDING_ID', 'hidden', None, 'finding', 20),
    item(P + 'REASON', 'textarea', 'Reason', 'finding', 30, required=True, maxlen=1000, template='@/required-above',
         source=fn_src(f'ptl_health_pkg.known_reason(p_finding_id => :{P}FINDING_ID)'),
         help_text='Why this finding is accepted, for example: schema of the content system, created by the DBA.'),
    button('cancel', 'Cancel', 'finding', 10, slot='close', action='redirect', target_page=84),
    button('mark', 'Mark as known', 'finding', 20, slot='next', hot=True),
    button('unmark', 'Unmark', 'finding', 30, slot='previous', validate=False,
           confirm='Show this finding as a problem again?', cond=cond_expr(KNOWN)),
    process('mark-known', 'Mark as known', f"begin\n   ptl_health_pkg.mark_known(\n"
            f"      p_finding_id => :{P}FINDING_ID,\n      p_reason     => :{P}REASON\n   );\nend;", 10,
            when_button='mark', success='Marked as known.'),
    process('unmark-known', 'Unmark', f"begin\n   ptl_health_pkg.unmark_known(p_finding_id => :{P}FINDING_ID);\nend;",
            20, when_button='unmark', success='The finding counts as a problem again.'),
    branch(90, 'HEALTH-CHECK', name='Back to the health check'),
], comment=CMT_HEALTH)


NAV_GROUPS = [
    ('grp-overview', 'Overview', 'fa-home', [
        ('home', 'Dashboard', 'fa-dashboard', 'HOME', 1)]),
    ('grp-applications', 'Applications', 'fa-th-large', [
        ('applications', 'Applications', 'fa-cubes', 'APPLICATIONS', 30),
        ('register-app', 'Register application', 'fa-plus-circle', 'REGISTER-APP', 32),
        ('menus', 'Menus', 'fa-bars', 'MENUS', 40),
        ('categories', 'Menu categories', 'fa-tags', 'CATEGORIES', 50)]),
    ('grp-access', 'Users & access', 'fa-users', [
        ('users', 'Users', 'fa-user', 'USERS', 70),
        ('user-app-access', 'User app access', 'fa-user-plus', 'USER-APP-ACCESS', 73),
        ('signin-log', 'Sign-in log', 'fa-list-alt', 'SIGNIN-LOG', 78),
        ('roles', 'Roles (legacy)', 'fa-key', 'ROLES', 60)]),
    ('grp-look', 'Look & feel', 'fa-desktop', [
        ('branding', 'Branding', 'fa-image', 'BRANDING', 10),
        ('sign-in', 'Sign-in page', 'fa-sign-in', 'SIGN-IN', 11),
        ('themes', 'Themes', 'fa-paint-brush', 'THEMES', 20),
        ('customizer', 'Theme customizer', 'fa-magic', 'THEME-CUSTOMIZER', 21)]),
    ('grp-system', 'System', 'fa-cog', [
        ('parameters', 'Parameters', 'fa-sliders', 'PARAMETERS', 80),
        ('environment', 'Environment settings', 'fa-server', 'ENVIRONMENT', 82),
        ('features', 'Feature switches', 'fa-toggle-on', 'FEATURES', 85),
        ('hooks', 'Hooks', 'fa-plug', 'HOOKS', 87),
        ('health', 'Health check', 'fa-heartbeat', 'HEALTH-CHECK', 84),
        ('change-log', 'Change log', 'fa-history', 'CHANGE-LOG', 90)]),
    # Phase C (D-166): the group of the App Admin (the Module Admin sees it too)
    ('grp-my-apps', 'My applications', 'fa-briefcase', [
        ('users-of-my-app', 'Users of my app', 'fa-users', 'USERS-OF-MY-APP', 75),
        ('app-settings', 'App settings', 'fa-gear', 'APP-SETTINGS', 77),
        ('my-change-log', 'Change log', 'fa-history', 'CHANGE-LOG', 90)]),
]
# entries without the Module Admin scheme; my-change-log only for an App Admin who is not the Module Admin (the Module
# Admin has the Change log entry of System)
NAV_CONSOLE = {'grp-my-apps', 'users-of-my-app', 'app-settings', 'my-change-log'}
NAV_CONDITION = {'my-change-log': "ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) = 'N'"}


def nav_guard(eid):
    out = ''
    if eid not in NAV_CONSOLE:
        out += '\n' + block('security', 'authorizationScheme: @ptl-module-admin')
    if eid in NAV_CONDITION:
        out += '\n' + block('serverSideCondition', f'type: expression\nplsqlExpression: {NAV_CONDITION[eid]}')
    return ind(out, 16)


EXTRA_CURRENT = {11: [12], 30: [31], 40: [41, 42], 50: [51], 60: [61], 70: [71, 72], 75: [76], 80: [81], 82: [83], 84: [89], 85: [86], 87: [88]}


def pages_arr(pg):
    extra = EXTRA_CURRENT.get(pg, [])
    if not extra:
        return str(pg)
    return '[\n' + '\n'.join(f'                        {x}' for x in [pg] + extra) + '\n                    ]'


def main():
    if DST.exists():
        shutil.rmtree(DST)
    shutil.copytree(SRC, DST)
    (DST / 'starter-manifest.json').unlink()
    for f in ['p09100-theme-coverage.apx', 'p00001-home.apx', 'p09000-coming-soon.apx']:
        (DST / 'pages' / f).unlink()
    for name, text in pages.items():
        (DST / 'pages' / name).write_text(text, encoding='utf-8')
    # application
    app = (DST / 'application.apx').read_text()
    app = app.replace('app PTL-STARTER (\n    name: PTL Starter', 'app PTL-ADMIN (\n    name: Admin Console')
    app = app.replace('        list: @ptl-app-menu', '        list: @admin-menu')
    app = app.replace('            t-TreeNav--styleA\n            js-navCollapsed--hidden\n', '            t-TreeNav--styleA\n')
    app = app.replace('        scheme: @ptl-has-app-access', '        scheme: @ptl-admin-console')
    app = app.replace(f'            #APP_FILES#ptl-login.{VERSION}.min.css\n',
                      f'            #APP_FILES#ptl-login.{VERSION}.min.css\n            #APP_FILES#ptl-admin.{AVERSION}.min.css\n')
    app = app.replace(f'        fileUrls: #APP_FILES#ptl-theme-switcher.{VERSION}.min.js',
                      f'        fileUrls: [\n            #APP_FILES#ptl-theme-switcher.{VERSION}.min.js\n            #APP_FILES#ptl-admin.{AVERSION}.min.js\n        ]')
    # module-v2b: the console has no application menu of Phase 04 (the starter has it since module-v2 PART D): its
    # files, its Ajax processes, its Page 0 region and deep linking are not copied; the admin script takes its place
    app = app.replace(f'            #APP_FILES#ptl-shell.{VERSION}.min.css\n', '')
    app = app.replace(f'            #APP_FILES#ptl-shell.{VERSION}.min.js\n', f'            #APP_FILES#ptl-admin.{AVERSION}.min.js\n')
    app = app.replace('        deepLinking: true\n', '')
    app = re.sub(r'checksumSalt: [0-9A-F]+', 'checksumSalt: ' + secrets.token_hex(32).upper(), app)
    app = app.replace('            staticValue: PTL Starter', '            staticValue: Admin Console')
    app = re.sub(r'    appSetting APP_CODE \(.*?\n    \)\n', '    appSetting APP_CODE (\n        value {\n            onUpgradeKeepValue: true\n        }\n    )\n', app, flags=re.S)
    app = re.sub(r'\n    appSetting PTL_STARTER_VERSION \(.*?\n    \)\n', '\n', app, flags=re.S)
    (DST / 'application.apx').write_text(app)
    procs = (DST / 'shared-components/app-processes.apx').read_text()
    procs = re.sub(r'appProcess ptl-(save-menu-pref|reset-menu-pref|app-search) \(.*?\n\)\n\n?', '', procs, flags=re.S)
    (DST / 'shared-components/app-processes.apx').write_text(procs)
    gp = (DST / 'pages/p00000-global-page.apx').read_text()
    gp = re.sub(r'    region ptl-app-menu \(.*?\n    \)\n\n', '', gp, flags=re.S)
    (DST / 'pages/p00000-global-page.apx').write_text(gp)
    for f in (DST / 'shared-components/static-files').glob('ptl-shell.*'):
        f.unlink()
    # authorization: own scheme, evaluated on every page view (a revoked administrator is refused at once)
    # Phase C (D-166): the console opens for the Module Admin and every App Admin; ptl-module-admin guards the
    # portal-level pages, ptl-app-admin the pages of one application: the user is App Admin of the application of
    # P<page>_APP_CODE or, when that one is empty or no longer theirs, of at least one application (the page then shows
    # the first one); ptl_access_pkg checks the application of every action again
    (DST / 'shared-components/authorizations.apx').write_text(textwrap.dedent('''\
    authorization ptl-admin-console (
        name: PTL Admin Console
        type: plSqlFunctionBody
        settings {
            plsqlFunctionBody: return ptl_admin_pkg.is_console_user = 'Y';
        }
        advanced {
            evaluationType: perPageView
        }
        error {
            errorMessage: The Admin Console is only for the Module Admin and App Admins.
        }
    )

    authorization ptl-module-admin (
        name: PTL Module Admin
        type: plSqlFunctionBody
        settings {
            plsqlFunctionBody: return ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) = 'Y';
        }
        advanced {
            evaluationType: perPageView
        }
        error {
            errorMessage: This page is only for the Module Admin.
        }
    )

    authorization ptl-app-admin (
        name: PTL App Admin
        type: plSqlFunctionBody
        settings {
            plsqlFunctionBody: return ptl_access_pkg.is_app_admin(p_user_name => ptl_session_pkg.get_user_name, p_app_code => ptl_access_pkg.admin_app_or_default(p_user_name => ptl_session_pkg.get_user_name, p_app_code => v('P' || v('APP_PAGE_ID') || '_APP_CODE'))) = 'Y';
        }
        advanced {
            evaluationType: perPageView
        }
        error {
            errorMessage: This page is only for the App Admins of the selected application.
        }
    )
    '''))
    # navigation list
    lists = (DST / 'shared-components/lists.apx').read_text()
    lists = re.sub(r'    entry menu-(customize|reset) \(.*?\n    \)\n\n?', '', lists, flags=re.S)
    entries = []
    for g, (gid, glabel, gicon, children) in enumerate(NAV_GROUPS, 1):
        entries.append(textwrap.dedent(f'''\
            entry {gid} (
                label: {glabel}
                icon {{
                    imageIconCssClasses: {gicon}
                }}
                layout {{
                    sequence: {g * 100}
                }}{nav_guard(gid)}
            )
        '''))
        for i, (eid, label, icon, alias, pg) in enumerate(children, 1):
            entries.append(textwrap.dedent(f'''\
            entry {eid} (
                label: {label}
                icon {{
                    imageIconCssClasses: {icon}
                }}
                layout {{
                    sequence: {g * 100 + i * 10}
                    parentEntry: @{gid}
                }}
                link {{
                    target: {{
                        page: {alias}
                    }}
                }}
                isCurrent {{
                    type: pages
                    pages: {pages_arr(pg)}
                }}{nav_guard(eid)}
            )
            '''))
    lists += '\nlist admin-menu (\n    name: Admin Console Menu\n\n' + '\n'.join(ind(e, 4) for e in entries) + '\n)\n'
    (DST / 'shared-components/lists.apx').write_text(lists)
    # static files: admin css/js
    sf = (DST / 'shared-components/static-files.apx').read_text()
    sf = re.sub(r'file "ptl-shell\.[^"]*" \(.*?\n\)\n\n?', '', sf, flags=re.S)
    for f, mime in ((f'ptl-admin.{AVERSION}.min.css', 'text/css'), (f'ptl-admin.{AVERSION}.min.js', 'application/javascript'),
                    (f'ptl-access.{AVERSION}.min.js', 'application/javascript'),
                    (f'ptl-material-color.{AVERSION}.min.js', 'application/javascript'),
                    ('ptl-material-color-LICENSE.txt', 'text/plain'),
                    (f'ptl-logo-theme.{AVERSION}.min.js', 'application/javascript')):
        sf += f'\nfile "{f}" (\n    mimeType: {mime}\n    charSet: utf-8\n)\n'
    (DST / 'shared-components/static-files.apx').write_text(sf)
    print('generated', len(pages), 'pages into', DST)


main()

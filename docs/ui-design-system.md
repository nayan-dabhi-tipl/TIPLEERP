# UI design system

Introduced by Phase 11 (2026-12-16, D-183). It extends `docs/ui-standard.md` (rules for Admin Console pages) and is valid for
**every** page of the module: portal, console, starter, all business applications, and the local pages of the desktop app.

## 1. How it is built

| Layer | File (`core/assets/`) | Content |
|---|---|---|
| Colour | `PTL_THEME_CSS` (database) | the 26 colours of the theme in effect, `--ptl-*` |
| Mapping | `css/ptl-ut.css` | gives these colours to the Universal Theme; maps an APEX style back to the same names |
| **Tokens, base, components** | `css/ptl-ui.css` | this document; loaded by every application |
| Area | `css/portal.css`, `ptl-shell.css`, `ptl-login.css`, `ptl-admin.css` | only what exists in one area |
| Profile | `css/ptl-design.css` | glass, capsules and floating bars of Advance and Liquid Glass; always last |
| Behaviour | `js/ptl-ui.js` | drawer, phone cards of reports, names for icon buttons, busy buttons |

Load order: theme colours, `ptl-ut`, the area file, `ptl-ui`, `ptl-design`. Rules: no colour literal in a component, only tokens
(the only exception is the black scrim behind a drawer or on a picture). No inline style. A new component gets a class `ptl-<name>` in `ptl-ui.css`,
not a rule for one page. Both files are core-owned and reach every application with `core/tools/sync_apps.py`.

## 2. Tokens

### 2.1 Colour roles (from the active theme; they work with TIPL, APEX, custom and logo themes)

| Role | Token |
|---|---|
| page, card, soft surface | `--ptl-bg`, `--ptl-surf`, `--ptl-surf2` |
| text, secondary text | `--ptl-ink`, `--ptl-mute` |
| hairline, strong field border | `--ptl-line`, `--ptl-ui-field` |
| action and its text | `--ptl-btn`, `--ptl-btnink` |
| accent (links, focus, active) and its tint | `--ptl-acc`, `--ptl-accbg` |
| header, side menu | `--ptl-hd` / `--ptl-hdink`, `--ptl-side` / `--ptl-navink` |
| success, warning, danger | `--ptl-ok`, `--ptl-warn`, `--ptl-bad` |
| tints made in CSS | `--ptl-ui-hover`, `--ptl-ui-press`, `--ptl-ui-soft` (mixes of ink and surface, so they follow light and dark) |

### 2.2 Type

Inter for text, Montserrat for titles and the brand (both self-hosted). Figures in reports and tiles use tabular numbers.

| Token | Size / line | Use |
|---|---|---|
| `--ptl-fs-xs` | 12 / 16 | badges, captions, help text |
| `--ptl-fs-sm` | 13 / 20 | labels, table cells, menu groups |
| `--ptl-fs-md` | 14 / 20 | body, fields, buttons, menu entries |
| `--ptl-fs-lg` | 16 / 24 | card titles |
| `--ptl-fs-xl` | 22 / 28 | page titles (20 on a phone) |
| `--ptl-fs-2xl` | 28 / 32 | key figures |

Fields use 16 px on a phone (a smaller size makes iOS zoom into the page).

### 2.3 Space, shape, depth, motion

| Group | Tokens |
|---|---|
| Space (4 px grid) | `--ptl-sp-1` 4, `-2` 8, `-3` 12, `-4` 16, `-5` 20, `-6` 24, `-8` 32, `-10` 40 |
| Radius | `--ptl-r-sm` 6 (chips, menu entries), `--ptl-r-md` 8 (fields, buttons), `--ptl-r-lg` 12 (cards, dialogs), `--ptl-r-full` |
| Border | 1 px `--ptl-line`; a field uses `--ptl-ui-field` (3 : 1 against the surface) |
| Elevation | `--ptl-e1` cards, `--ptl-e2` menus and raised cards, `--ptl-e3` dialogs and drawers |
| Motion | `--ptl-mo-fast` 120 ms (hover), `--ptl-mo` 200 ms (drawer, menus); 0 ms with `prefers-reduced-motion` |
| Focus | `--ptl-ring`: 2 px accent line with a 2 px gap; on fields an accent border with a 3 px soft ring |
| Control height | `--ptl-ctl` 40 px, 44 px up to 640 px wide; `--ptl-ctl-sm` 32 px (toolbars, desktop only) |
| Layers | menu 790, its lists 820, drawer scrim 890, drawer 900; dialogs use the Universal Theme values above them |
| Breakpoints | phone up to 640, tablet up to 960, laptop, wide from 1600 px; content at most 1600 px, forms at most 960 px |

## 3. Components and states

| Component | Default | Hover | Focus | Active / selected | Disabled / read-only | Error / busy |
|---|---|---|---|---|---|---|
| Field (text, number, date, select, LOV, textarea) | surface, field border | border gets darker | accent border and soft ring | - | soft surface, no shadow, normal text | danger border, message with icon under the field |
| Combobox with chips | same, grows with its chips | same | same | chip: soft surface, x on the right | soft surface | same |
| Checkbox, radio, switch | 20 px box, 40 x 24 switch | soft tint | ring | action colour | 55 % | message under the group |
| Upload zone | dashed border, icon, text, button | accent border, accent tint | ring | file name with size | 55 % | danger border |
| Button primary | action colour | 8 % darker | ring | 15 % darker | 55 %, no pointer | spinner, label stays, no second click |
| Button secondary | surface, hairline | soft tint | ring | pressed tint | 55 % | spinner |
| Button tertiary | accent text only | accent tint | ring | - | 55 % | - |
| Button danger | in a bar: danger text and border; confirmation: full colour | filled | ring | - | 55 % | spinner |
| Report row | hairline below | soft tint | ring on the link | accent tint | - | skeleton or spinner over the region |
| Menu entry | icon, text | soft tint | ring inside | accent tint, bold, 3 px bar at the edge | 55 % | - |
| Tile, card with link | card | raised by 2 px, accent border | ring | accent border | - | - |
| Badge | dot and text on a tint of its colour; never colour alone | - | - | - | - | - |

### 3.1 Forms

- The label is **always above** the field (`@/optional-above`, `@/required-above`; both are the defaults of the theme, so new
  pages get them). A required field has a red asterisk after its label. Help text and error text stand below the field.
- Two columns from 768 px where the fields are short and belong together, one column on a phone.
- One form page has at most 1100 px width; password fields at most 480 px.

### 3.2 Buttons

One primary button per card or dialog, at the bottom right. Cancel and other secondary buttons are at the left. A destructive
button is red text, not a red block, until it is the question of a confirmation. On a phone the buttons of a card fill the width,
the primary one first. Icon buttons always have an accessible name.

### 3.3 Reports

One frame: the card. Toolbar with search, Actions and at the right the primary button. Header 13 px bold on the table header
colour, only horizontal lines, rows at least 44 px, numbers at the right. No zebra (status colours and hover stay readable).
An empty report shows an icon, "No rows found" and what to do. Up to 640 px every row is a card: label left, value right.
A list page shows the columns a person needs; the other columns stay available under Actions > Columns.

### 3.4 Frame of a page

Header 56 px: menu button, logo or badge, company, application, environment, then All apps and the user with initials. Side menu
256 px, at 960 px and below a drawer with scrim (Esc, scrim and x close it, focus goes back). Breadcrumb, page header (40 px icon,
title, subtitle), cards with 16 px between them, footer of one line. Dialogs have no breadcrumb and become full screen on a phone.

### 3.5 Print

Reports print without header, menu, toolbar, buttons and footer, black on white.

## 4. Review of a change

`node tools/dev/shoot_ui.js` takes pictures of all pages with the files of the working copy (`--local 1`), before anything is
imported: 390, 768, 1366 and 1920 px, Light and Dark, DCM, Advance and one APEX style. A cut text, an overlap, a page that
scrolls sideways, a field without a label above it or two primary buttons in one card is a defect.

# Phase 03 - Portal landing page

| Item | Value |
|---|---|
| Status | **CLOSED** on 2026-12-03. All tests passed, review signed (PO-65), defects fixed, deferred or accepted. See section 16. |
| Started | 2026-12-03 |
| Closed | 2026-12-03 |
| Requirements | FR-05, FR-07 to FR-17 (and the landing part of FR-02, FR-08 and FR-09); see `docs/05-functional-spec.md` |

## 1. Objective
Build application `DCM-PORTAL` (id **1101**, D-022): the page every user sees after login. It must look and behave **the same as the
approved wireframe** `docs/reference/wireframe-dcm-erp-landing.html` (landing part only): layout, colours, fonts, spacing, tiles, cards,
hover behaviour and texts. It shows only the applications the user may open, their menus, the recent pages and the most used applications.
In addition it must pass a security audit (strict Content-Security-Policy, no inline CSS or JS) and reach the Lighthouse targets in section 9.

This document is the plan. It was written after reading the whole wireframe (markup, CSS and JavaScript), `docs/05-functional-spec.md`,
`dcm_portal_pkg` and its JSON, the APEXlang 26.1 inventory and the APEX 26.1 CSP documentation. Facts that could not be proven by reading
are listed as **spikes** (section 5) and are done first.

## 2. Entry criteria
- Phase 02 closed (2026-12-03): login, authorization, page-visit log, theme css and header html work in `DCM-MASTER`, `DCM-FIN`, `DCM-INV`.
- Answers to the questions in section 11 (at least Q22 to Q27, which change the design).

## 3. Scope
**In scope (landing page of the wireframe):** application `DCM-PORTAL` with its sign-in page, the landing page `HOME`, the header of the
landing page (brand, global menu search, notifications button, user menu with *Reset menu preferences* and *Sign out*), greeting and
counts, the *My applications* strip, the menu panel, *Quick access*, the build rules of section 2.1, the database addendum of section 6,
`portal.css`, `portal.js`, self-hosted fonts, security headers.

**Out of scope:** theme customizer drawer and its header button / menu entry (Phase 05), the customize-menu dialog and the in-application menu
shell (Phase 04), full phone verification (Phase 06; the responsive CSS of the wireframe is built now), the 28 other application shells and
all 280 menu pages (Phase 07). The wireframe's yellow **Demo bar** and its user-picker login are prototype aids and are not built.

### 3.1 Non-negotiable build rules (D-046, also in CLAUDE.md section 7, valid for all phases)
1. **No HTML copied into Static Content regions.** Native APEX components first (Cards, Template Components, Lists, Universal Theme
   templates and template options). Where nothing native fits, build a reusable **Template Component plug-in** (for example *application
   tile*, *menu panel*, *quick-access row*). Plug-in source is APEXlang under `apex/<app>/shared-components/plugins/`.
2. **No inline CSS or JS in pages:** no `<style>`, no `<script>` with code, no `style=""`, no inline event handlers (`onclick=`), no page-level
   CSS or JavaScript code attributes. All CSS and JS is in versioned, minified static files linked by URL.
3. **Security-audit ready:** Content-Security-Policy without `unsafe-inline`, authorization on every page, session state protection on every
   page and item, all output escaped, no sensitive data in URLs, secure HTTP headers.
4. **No external CDN or font service:** Montserrat and Inter are self-hosted static files.
5. **Lighthouse targets** and WCAG 2.1 AA (section 9).

## 4. Findings from the study that change the plan
These are facts found while reading; each has a proposal in section 11.

1. **The wireframe is built entirely by JavaScript** (`innerHTML` strings with inline `style="--c:..."` per tile) and its docs
   (`docs/02-architecture.md`, "Landing page load") assumed the same. Both are against rules 1 and 2. The plan therefore renders the page
   **on the server with Template Components** and uses JavaScript only to enhance (hover/focus switching, arrows, filter, search). The per-application
   colour is delivered as CSS classes in a generated stylesheet, not as `style=""` (section 7.3). `docs/02-architecture.md` must be corrected when Q22 is answered.
2. **The wireframe's default colours fail WCAG AA for normal text** (calculated with the standard contrast formula, theme token values of the
   wireframe and of `dcm_theme_token`):

   | Pair in the wireframe | Ratio | Needed |
   |---|---|---|
   | white on brand blue `#0090c9` (primary button, *Open app*, avatar, logo badge) | **3.60** | 4.5 |
   | *Continue* card small text (white 78 % on `#0090c9`) | **2.77** | 4.5 |
   | link colour `#007bb0` on selected-item background `#e3f3fa` | **4.14** | 4.5 |
   | muted text `#6b6f75` on `#e3f3fa` | 4.44 | 4.5 |
   | muted text on page background `#f4f5f6` | 4.63 (passes) | 4.5 |

   Lighthouse *Accessibility 100* cannot be reached with these exact colours. `#007bb0` as background for white text gives 4.71. This is a
   data decision (`dcm_theme_token` values), not a code decision: see Q24.
3. **Icons:** the wireframe draws stroke-style SVG icons inline. The project rule (CLAUDE.md section 7) is Font APEX classes stored in the data
   (`fa-inr`, `fa-database` ...; confirmed in the JSON of `get_user_apps_json`). The glyph shapes will differ slightly from the wireframe (Q25).
4. **APEX itself may emit inline code.** The APEX 26.1 documentation says APEX works towards CSP compliance with nonces and that "not all
   APEX components are fully CSP-compliant". Whether the Universal Theme page of this workspace passes a strict policy must be measured, not
   assumed (spike PS-1).
5. **Applications that do not exist yet.** RAHUL sees 10 tiles but only `DCM-FIN` (and `DCM-INV` for others) exist, with only a Home page (Q28, Q29).

## 5. Spikes (done first, before the build; each result goes into this README)

| Id | Question | How | Decides |
|---|---|---|---|
| PS-1 | Does a page of Universal Theme in this workspace run under `Content-Security-Policy-Report-Only` with nonce and without `unsafe-inline`? Which violations come from APEX itself? | Set the header on `DCM-FIN`'s Home through `app.security.httpResponseHeaders`, open it with the console open. | Section 8, Q37 |
| PS-2 | Can APEXlang 26.1 author what we need: a custom page template and region template in the application's theme, and a **template component plug-in** (type `templateComponent`, report with group break, partial, slots, own static files)? Does `apex validate` and `apex import` accept it, and does the import round-trip (export gives the same source)? | Build one throw-away plug-in (the application tile) and a page that uses it. | Section 7 |
| PS-3 | Does a report-type template component give two nested levels (application, then category, then menu) or only one group break? Can one query serve the pre-rendered panels? | Same throw-away page, with data from the view of section 6. | Section 7.2 |
| PS-4 | Which Universal Theme parts do we keep, and does the wireframe layout (full-width header 58 px, 1360 px content, no left navigation, no breadcrumb) need a custom page template or only template options + CSS? | Compare the rendered page with the wireframe at 1280 px. | Section 7.1 |
| PS-5 | Can the session-not-valid / login redirect of the shared authentication scheme go to the portal login page and come back to a validated deep link? | Change the scheme in a throw-away copy. | Section 10 |
| PS-6 | Which headers does APEX/ORDS on Autonomous send for static application files and for application-process responses (the css process), and which can we set? | `curl -I` on a page, a static file and the css process. | Section 8 |

Spikes use ids outside 1100-1139 (as S1 and S2 did) and are removed afterwards.

### 5.1 Spike results (2026-12-03)
Method: throw-away applications 9301 to 9305 (outside the reserved ids), built from copies of `DCM-FIN` with the shared subscriptions, imported, opened in headless Chrome
(puppeteer-core, real sign-in with a temporary DEV user `ZZSPIKE` whose random password was never printed; the console and `securitypolicyviolation` events were
recorded). Afterwards: all five applications removed, the temporary user and the 17 activity rows it produced deleted, password file shredded, scratch sources kept outside the repository.
State after the spikes: 4 users, 27 activity rows, 2 error rows, 3 real applications, 0 spike applications, 0 invalid objects.

| Spike | Result | Evidence |
|---|---|---|
| **PS-1** CSP | **Answered: passes.** Header set through `app.security.httpResponseHeaders` (APEXlang block `security { httpResponseHeaders: ``` ... ``` }`, validated, imported, stored in `apex_applications.http_response_headers`). With `Content-Security-Policy-Report-Only: default-src 'self' #APEX_CSP_NONCE#; script-src 'self' #APEX_CSP_NONCE#; style-src 'self' #APEX_CSP_NONCE#; img-src 'self' data:; font-src 'self'; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'self'`: the Universal Theme Home page (server HTML: 0 `style=`, 0 `<style>`, 3 inline `<script>` all with `nonce`, 0 event handlers; 0 violations), and a page with a Cards region, a text item and a button (0 violations; the Cards data is an inline `application/json` block, which is not executable; 11 `style` attributes exist only in the live DOM, set by APEX's JavaScript through CSSOM, which CSP allows). The only violations seen came from the ORDS 400 error page, which the application does not control. | `#APEX_CSP_NONCE#` resolved to `'nonce-...'` in the response header; console and violation list empty on both pages. |
| **PS-2** Custom Template Component in APEXlang | **Partly answered: authoring and import work, using it in a page does not yet.** A plug-in of type `templateComponent` (`availableAs: report`, own `reportBody`, `reportRow` and `partial` templates, one attribute group, five attributes) validates and imports; the dictionary lists it as *Template Component* "DCM App Tile" with its attributes (`apex_appl_plugins`, `apex_appl_plugin_attributes`). Findings: the identifier must be lower case letters and digits only (no hyphen); the template syntax is `#ATTRIBUTE#`, `{if ATTR/}`, `#APEX$ROWS#`, `#APEX$PARTIAL#`, `#APEX$ROW_IDENTIFICATION#` (read from the built-in `THEME$CONTENT_ROW` in `apex_appl_plugins`). **Not solved:** the syntax by which a page region supplies values for the plug-in's attributes (8 forms tried, all `Invalid property`), and a page with the region returned HTTP 400; and `apex export` of the application that holds the plug-in failed with ORA-01403 (so round trip is unproven). | Validator output of each attempt; export error `ORA-01403 ... WWV_FLOW_EXPORT_INT`. |
| **PS-2 (variant)** Custom Classic Report template (a theme component with a row template) | **Imports and round-trips; cannot be selected.** The template validates, imports (`apex_application_temp_report`: "DCM App Tile") and `apex export` returns the same source. But the region property `componentAppearance.template` accepts only the built-in template names (`Reference not found: @/dcm-app-tile`), so a region cannot use it in validated APEXlang source. | Export of application 9303 contained `classic-report-templates/dcm-app-tile.apx`; the reference error. |
| **PS-3** Nested panels in one query | **Data proven, rendering not.** The `json_table` query over `get_user_apps_json` with `nested path` returns 280 rows, 30 applications and 99 application/category groups for DCM_ADMIN (D-048), so one view can feed every panel. Whether a report template can break at application and again at category was not reached because PS-2 blocked the custom template. The **built-in Cards region renders on the client**: the page HTML holds only placeholders and an inline JSON block, and APEX's widget draws the cards (CSP clean, but not server-rendered HTML). Per-card colour works through `iconAndBadge.iconCssClasses: fa &ICON. dcm-app-&APP_CODE.` (substitution of column values, no `style=`). | Page 2 of spike D, `raw` HTML and DOM counts. |
| **PS-4** Universal Theme parts and page template | **Partly answered.** The validator accepts only the built-in page templates (`blank`, `left-and-right-side-columns`, `left-side-column`, `login`, `marquee`, `minimal-no-navigation`, `right-side-column`, `standard`): a custom page template cannot be selected in validated APEXlang source (same restriction as in PS-2). The built-in `minimal-no-navigation` (header, no navigation) is the closest to the wireframe layout; header, content width and spacing then come from `portal.css`. A placeholder for the global search in the header has no native slot; not proven. | Enum list of `page.appearance.pageTemplate` in the inventory; compile output. |
| **PS-5** Login redirect to the portal | **Not proven.** The authentication scheme has `sessionNotValid.redirectTo: url` with `invalidSessionUrl`, a complex value. Four forms for another application were tried: `application`+`page` and `app`+`page` (both "not recognized"), `url` (not recognized) and a plain string (validates but the import fails with ORA-40441 JSON syntax error). Only a page of the same application was not tried. | Validator and import output. |
| **PS-6** Headers | **Answered.** Pages: our `Content-Security-Policy`(-Report-Only), `Permissions-Policy`, `Cross-Origin-Opener-Policy` are sent; the platform adds `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin`, `Cache-Control: no-store`, `Strict-Transport-Security` (`max-age=31536000`, also repeated by ORDS with `max-age=10368000`), and `X-Content-Type-Options: nosniff` **twice** (our line plus the platform's), so our `X-Content-Type-Options` line is dropped. Static application files: `Cache-Control: max-age=315360000, immutable` with a version in the path (`/files/static/v2461378052114/...`), gzip, ETag, `nosniff`, HSTS. APEX files under `/i/26.1.5/`: `max-age=7776000, public`, gzip. The theme-css process: `text/css`, `no-cache`. The app-level CSP header is **not** sent on static files and process responses (only on pages). | `curl`/CDP response headers of pages, static files and the css process. |

**What this means for the plan.** The strict CSP (PS-1) and the header set (PS-6) are confirmed. The server-rendered **custom** Template Component route (D-047, section 7) is
**not yet usable** because of PS-2 and PS-3. Section 7 is therefore the target design; the route to reach it is the open question Q38.

## 6. Data and database addendum (new objects, tested in `database/tests/phase_03_db_tests.sql`)
Rule: no business SQL in pages, no logic copied. The existing JSON functions stay the single source of the access rules.

| Id | Object | Purpose |
|---|---|---|
| PDB-01 | Views `dcm_user_app_v`, `dcm_user_menu_v`, `dcm_recent_page_v`, `dcm_most_used_app_v` (files in `database/ddl/views/`). Each is a projection with `json_table` over `get_user_apps_json`, `get_recent_pages_json` or `get_most_used_apps_json` of `sys_context('APEX$SESSION','APP_USER')`. | Gives APEX regions and template components a normal row source (explicit columns, no `select *`) while the package stays the only place that knows who may see what. A user can only ever see own rows. |
| PDB-02 | `dcm_portal_pkg.get_greeting_text(p_user_name)`, `get_relative_time_text(p_timestamp)` (texts from the wireframe: "just now", "N min ago", "N hours ago", "yesterday", "N days ago"). Hour limits in `dcm_config_param` (new codes `GREETING_AFTERNOON_HOUR` 12, `GREETING_EVENING_HOUR` 17). | Greeting and "ago" texts are rendered by the server so they exist without JavaScript. |
| PDB-03 | `dcm_portal_pkg.serve_app_colour_css` (application process `DCM_APP_COLOUR_CSS`) writes `.dcm-app-FIN{--c:#0090c9}` for every active application from `dcm_app.color`, `no-cache`, same pattern as `DCM_THEME_CSS` (D-028). | Per-application colour without `style=""` (rule 2). |
| PDB-04 | Search index process: Ajax callback `DCM_MENU_SEARCH` returning `get_user_apps_json(:APP_USER)` for the signed-in user. | Header search (FR-05), reusable in every application in Phase 04. |
| PDB-05 | Parameters `SEARCH_MAX_RESULTS` (9, the wireframe value), `SEARCH_MIN_CHARS` (1). | No hardcoded limits. |

All new package code follows CLAUDE.md section 5 (named exceptions, `dcm_log_pkg`, no commit, 120 characters).

## 7. Design: wireframe element by APEX component

> **The final element table (as built) is section 15.1.** Revision after the spikes (section 5.1): The "TC" entries below are the target. A custom Template Component cannot be used in a page yet (PS-2, PS-3), a custom page template cannot be selected (PS-4), and the built-in Cards region draws on the client. Q38 chooses the route: (R1) built-in Cards, Content Row, Media List and Classic Report templates plus `portal.css`; (R2) a further time-boxed spike PS-2b to solve the plug-in attribute binding and the export error; (R3) a *PL/SQL Dynamic Content* region whose HTML is built and escaped in a package. The recommendation is R2 first (at most half a day), R1 as the fallback.

### 7.1 Application and page structure
- `DCM-PORTAL` id 1101, alias `DCM-PORTAL`, `APP_CODE` empty (it is not a row of `dcm_app`; the page-visit process is skipped for an empty
  `APP_CODE` since D-044, so the portal Home is correctly not counted as a "recent page").
- Subscribes to `DCM-MASTER` (1100) for authentication (custom login, workspace session sharing), the header application item and
  computation, the logo and theme css processes, the forced password change process, as the two shells do (README of phase 02 section 4.5).
- **Authorization:** a new scheme `dcm-is-active-user` (`plSqlFunctionBody`: `dcm_portal_pkg.is_active_user(:APP_USER) = 'Y'`, per session, D-023),
  defined in `DCM-MASTER` and subscribed by the portal, assigned to the whole application and to every page except the public sign-in page
  (rule 3). Not `has_app_access`, because the portal is not an application with a code.
- Pages: `1 HOME` (landing), `9999 LOGIN` (wireframe-styled, Q27), `9998 CHANGE_PASSWORD` (the template page of phase 02).
- Theme: Universal Theme kept as the base (core JS/CSS, accessibility behaviour, grid), with a **custom page template `DCM Portal`**
  (theme component, version controlled in `apex/dcm-portal/shared-components/themes/`): only the 58 px sticky header and a centred 1360 px
  content area, no left navigation, no breadcrumb bar, no footer. The wireframe's `body`, header, `.wrap` and spacing come from `portal.css`
  on top of the `--dcm-*` tokens. PS-4 decides whether template options on the standard template are enough.
- The wireframe CSS custom properties (`--hd`, `--surf`, ...) map one to one to the existing `--dcm-*` names served by `DCM_THEME_CSS`
  (`dcm_theme_token`, 26 tokens). `portal.css` only reads `var(--dcm-...)`; it never contains a colour literal except as the fallback of `var()`.
- Responsive rules of the wireframe (breakpoints 960, 760, 640, 600 px, `prefers-reduced-motion`) are copied into `portal.css` now.

### 7.2 Element table

"Native" = a built-in APEX component or Universal Theme feature. "TC" = Template Component plug-in written by us (reusable).
A TC is only chosen where PS-2 to PS-4 show that no native component reaches the wireframe (rule 1). Where a native candidate exists it is tried first.

| # | Wireframe element and behaviour | FR | APEX build | Why |
|---|---|---|---|---|
| 1 | **Header**, sticky, 58 px: logo or short-name badge + company name | FR-04 | Page template slot with the existing `DCM_HEADER_HTML` logo (phase 02). Restyled by `portal.css`. | Already built, data-driven, escaped in the package. |
| 2 | **Global search** in the header: placeholder "Search any menu across your applications"; type to see up to 9 results (menu, application, category, application icon in its colour); the first result is highlighted; **Enter opens it**; Esc closes; a click outside closes; below 760 px a search icon opens a full-width bar | FR-05 | Native text field item (`P0_SEARCH`, never submitted, no session state) in the header slot. Results list built by `portal.js` with `createElement`/`textContent` (no `innerHTML`, so escaping is guaranteed) from the Ajax callback `DCM_MENU_SEARCH` (PDB-04), fetched once on first focus with `apex.server.process`. Result list is an ARIA `listbox` (`role="combobox"`, `aria-expanded`, `aria-activedescendant`). | The search must work in every application later (Phase 04), so the data comes from one shared callback, not from the page DOM. |
| 3 | **Search icon button** (below 760 px) | FR-33 (Phase 06) | Native button in the header with `aria-label="Search menus"`; CSS only now. | Wireframe `.sbtn`. |
| 4 | **Theme customizer button** | FR-06 | **Not built** in Phase 03 (Phase 05, role `ERP_ADMIN`). See Q31. | Out of scope. |
| 5 | **Notifications button** (bell) | FR-07 | Native button with `aria-label="Notifications"`, inert, `aria-disabled="true"` (the wireframe button has no behaviour; "to be defined"). | FR-07 says behaviour is open. Q30. |
| 6 | **User menu**: avatar with initials; panel with name, designation, unit; *Reset menu preferences* (calls `reset_menu_pref`, then a toast "Menu preferences cleared. You will be asked again."); *Sign out*. (*Theme customizer* entry: Phase 05.) | FR-08 | Native **Menu Button**-style region/Navigation Bar entry with a shared **List** (`DCM_USER_MENU`) and the Universal Theme menu popup, or a TC if the native popup cannot take the 3-line identity block (PS-4). *Reset* = native Dynamic Action *Execute Server-side Code* calling `dcm_portal_pkg.reset_menu_pref(:APP_USER)` then a native *success message*; *Sign out* = native logout URL. Initials/name from `get_user_profile_json` through a view. | Native menu, list and DA cover click, keyboard and `aria-expanded`. |
| 7 | **Greeting**: "Good morning/afternoon/evening, {first name}", line "{designation} · {unit}" | FR-09 | Native **Page items / Template Component (partial)** *Heading*, text from `get_greeting_text` (PDB-02). | Server-rendered, no JS. `autoTimeZone` is switched on so the hour follows the user's browser. |
| 8 | **Counts**: applications, menus available, recent pages | FR-09 | Native **Badge** template component (3 rows) or one small TC *stat*; values from the profile/apps views. | Native badge tried first. |
| 9 | **My applications strip**: title, "N of 30 applications assigned to you" (30 from `dcm_app` active count, not literal) | FR-10 | Region with a heading + text. | |
| 10 | **Application tiles**: icon in the application colour, name, "N menus"; horizontal scroll with snap; selected tile highlighted | FR-10, FR-11 | **TC `DCM App Tile` (report type)** on `dcm_user_app_v`. Each tile is an `<a>` to the application home (`apex_page.get_url` with application and page alias) so it works with no JS (opens the app), and `portal.js` turns hover/focus/tap into "show this application in the panel". Colour from class `dcm-app-<CODE>` (PDB-03). | Native Cards cannot do a one-row snap scroller with the wireframe tile; a TC keeps the markup reusable (also for the Phase 04 switcher). Candidate checked first: Cards region. |
| 11 | **Previous / next arrows**, disabled at the ends; **arrow keys** on the strip; scroll by 80 % of the visible width | FR-10 | Two native buttons with `aria-label` and `aria-controls`; behaviour in `portal.js` (`scrollBy`, `scroll` event). Tiles are links in the tab order; the strip itself has `tabindex="0"` and `aria-label="Applications"` as in the wireframe. | Same as the wireframe. |
| 12 | **Hover / focus / tap** on a tile selects it (90 ms delay on hover), highlights it, switches the menu panel, with a 0.22 s fade; click or tap selects (does not leave the page) | FR-11 | `portal.js` toggles a class and the `hidden` attribute on pre-rendered panels; no server call. A click on a tile selects it; the **Open app** button and the menu links open the application (so a tile click does not navigate). | "Hover only switches data already in the page" (architecture). All panels are rendered once, so the switch is instant. |
| 13 | **Menu panel** header: application icon, name, description, "N menus in M categories", filter box "Filter menus in this app", **Open app** button | FR-12 | **TC `DCM Menu Panel`**: one block per application (`hidden` unless selected), generated from `dcm_user_menu_v` grouped by application, then category (PS-3). *Open app* = native Button (link) to the application home alias. | One structure for 1 to 30 applications; no JS-built HTML. |
| 14 | **Menus grouped by category**, category icon and count, each menu with its icon, a hover arrow; click opens that page in the application; `fade` animation | FR-12, FR-17 | Same TC: category block with `<h3>`, `<ul>` of `<a href="...">` built with `apex_page.get_url(p_application => alias, p_page => page_alias)`. Menu icon from `dcm_menu.icon`. | Real links: middle click, copy link, keyboard, screen reader. |
| 15 | **Filter box** hides non-matching menus and shows "No menu matches this filter." | FR-12 | `portal.js`: toggles `hidden` on menu `li`; empty-state paragraph in the template. | Client side, instant. |
| 16 | **Initial selection**: application of the last page opened, else the first | FR-16 | Server: the panel of that application is rendered without `hidden` (from the first row of `dcm_recent_page_v`); `portal.js` only highlights the matching tile. | Correct without JS. |
| 17 | **Quick access card**: title and history icon | FR-13 | Native region (card look from `portal.css`). | |
| 18 | **Continue where you left off**: last page title, chip "application · category", time ago, **Resume** button | FR-13 | **TC `DCM Continue Card`** (partial type) on the first row of `dcm_recent_page_v`; empty text "No recent pages yet." Resume = link to the page. | Single-row partial template. |
| 19 | **Recent pages**: next pages with icon in application colour, title, application, "ago" | FR-14 | Native **Content Row** template component with avatar (icon), title, description and a trailing time; falls back to a TC `DCM Quick Row` if PS-4 shows it cannot match the row. Count from `RECENT_PAGE_COUNT`. | Content Row is the native candidate. |
| 20 | **Most used applications**: name, "N visits", a bar in the application colour; click selects the tile and scrolls it into view | FR-15 | **TC `DCM Usage Bar`** (the bar width is a CSS class from rank steps `w-10 ... w-100`, not `style="width:..%"`; or a native `<progress>`/`<meter>` with a value attribute, which is not CSS). Click handled by `portal.js`. | Rule 2 forbids `style="width:.."`; `<meter value max>` is accessible and CSP safe. |
| 21 | Toast messages | FR-08 | Native APEX success/notification message region. | |
| 22 | **Demo bar** | - | Not built. | Prototype aid. |

### 7.3 Data flow and JSON
- The five package functions named in the task are all used. Four are read through the views of PDB-01 so APEX regions can render them
  server-side: `get_user_profile_json` (greeting, initials), `get_user_apps_json` (tiles, panels, counts), `get_recent_pages_json` (continue card, recent
  pages, initial selection), `get_most_used_apps_json` (bars). `get_branding_json` is read by the header computation of phase 02 (already
  built, `DCM_HEADER_HTML`) and by `portal.js` only for the document title.
- **Ajax callbacks** (application processes, `ajaxCallback`): `DCM_MENU_SEARCH` returns `get_user_apps_json`; nothing else needs a round trip.
  Processes and validations call packages only (CLAUDE.md section 7).
- Session state protection is `Enabled` on the application, every page and every item; the search item is `Unrestricted` but `Is Required`
  `No` and never stored (`Value Protected`). Links to other applications carry the session through `apex_page.get_url`, never the user name.
  No parameter on any URL names a user or a token. `P9999_...` login items follow the master template.

### 7.4 Static files (rule 2, rule 4)
| File (source in `assets/`) | Content |
|---|---|
| `assets/css/portal.css` -> `portal.<version>.min.css` | Wireframe CSS for the landing page and the header, ordered base, header, strip, panel, quick access, responsive, reduced motion. Reads `--dcm-*`. |
| `assets/js/portal.js` -> `portal.<version>.min.js` | Strip arrows and keys, tile hover/focus/tap with 90 ms delay, panel switch and fade, filter, search, user menu toggle (`aria-expanded`), reset-preferences toast. Strict mode, no globals except a `dcmPortal` namespace, no `eval`, no `innerHTML` with data, every handler through `addEventListener` (no inline handlers), initialised by the file itself on `DOMContentLoaded` (no inline initialisation call, so the page has no inline JS at all; configuration such as URLs is read from `data-` attributes of the root element). |
| `assets/fonts/Montserrat-VF.woff2`, `Inter-VF.woff2` | Variable fonts, Latin subset, from the Fontsource packages (SIL Open Font License; the licence text is committed next to them). `@font-face` with `font-display: swap`; `<link rel="preload" as="font" crossorigin>` for the two files in the page template header (a link, not code). Wireframe weights used: Montserrat 500/600/700, Inter 400/500/600. |
| `assets/css/dcm-header.css` (phase 04 reuse) | Optional split of the header rules so Phase 04 can reuse them without `portal.css` (Q32). |

**Minify and version:** a dev-only script `tools/build-assets.sh` (Node `esbuild`, installed with `npx`, no runtime dependency in APEX) writes the
`.min` files with the version from a `VERSION` file in the file name (`portal.1.0.0.min.css`), so a new release changes the URL and the browser cache is
never stale. Both the source and the `.min` file are committed and uploaded as application static files by the APEXlang `file` component; the page
templates link the versioned `.min` URL (`#APP_FILES#portal.1.0.0.min.css`). Q35.

**What of Universal Theme we keep or override:** keep the framework (apex JS, jQuery, `t-Button`, grid, popup menu behaviour, a11y helpers, dark/light switch
off); override the page template, the header and the colours through `portal.css` rules scoped under `.dcm-portal` (class on `body` through the page template's
`body` css class attribute). No UT file is edited.

## 8. Security design (rule 3)
**Header set in `app.security.httpResponseHeaders` (APEXlang, max 4000 characters), proposed final policy:**
```
Content-Security-Policy: default-src 'self' #APEX_CSP_NONCE#; script-src 'self' #APEX_CSP_NONCE#; style-src 'self' #APEX_CSP_NONCE#;
   img-src 'self' data:; font-src 'self'; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'self'
Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()
Cross-Origin-Opener-Policy: same-origin
```
(written as separate header lines, `Content-Security-Policy-Report-Only` first; `X-Content-Type-Options` is not set by us because the platform already sends it, PS-6; `X-Robots-Tag: noindex` is added, D-058; `#APEX_CSP_NONCE#` is the substitution documented for 26.1.)
Also application attributes: `embedInFrames: deny` (X-Frame-Options), `referrerPolicy: strict-origin` (already default), `browserCache: false`,
`htmlEscapingMode: extended` (already `E`), `deepLinking` disabled, session cookie `Secure`/`HttpOnly`/`SameSite` as set by ORDS (checked in PS-6).
`Strict-Transport-Security` is a property of the Autonomous Database / load balancer, not of the application; it is checked in PS-6 and, if absent,
raised to the DBA (it cannot be set from APEX for every response).

**What APEX 26.1 can and cannot do (from the documentation read, spike PS-1 proves it on this workspace):**
- Can: the header text above through *Security Attributes > Browser Security > HTTP Response Headers*; nonces on APEX's own inline script and
  style tags (`#APEX_CSP_NONCE#`, `#APEX_CSP_NONCE_ATTRIBUTE#`); file URLs for css and js; escaping of all column and item output.
- Cannot be promised: that every APEX or Universal Theme component is free of `style=""` attributes or inline handlers (the documentation says
  "not all APEX components are fully CSP-compliant"). Our own code has zero violations by rule; violations that come from APEX core are listed after PS-1 and
  decided in Q37 (for example `style-src-attr`), never hidden.
- Responses from application processes (the theme css, the logo) are written by `owa_util`/`htp`; their headers are set in the package
  (`Content-Type`, `Cache-Control`, `X-Content-Type-Options: nosniff`, already `Content-Security-Policy: default-src 'none'; sandbox` on the logo).

Other security points: authorization on every page (rule 3, test PO-30); no sensitive data in URLs; all output through the template component
substitutions with `HTML` escaping (default escape mode `html`; the logo html is the only `RAW` and is built and escaped in the package, D-027);
menu names, user names and application names containing `<script>`, quotes and `&` are tested (PO-34); the search never inserts HTML; the Ajax
callback returns JSON only and requires an authenticated session and the same authorization scheme.

## 9. Lighthouse and accessibility targets
Measured with Lighthouse in a clean Chrome profile, signed in as RAHUL, on the DEV database, desktop and mobile preset, three runs each (median).

| Category | Target | Reason / condition |
|---|---|---|
| Accessibility | **100** | Colours changed as in D-049 (`colour-comparison.html`), labels on every control, one `<h1>`, landmarks, no duplicate ids. |
| Best Practices | **100** | HTTPS, no console errors (CSP violations count), no deprecated APIs, images with size attributes, a CSP present. |
| SEO | **all audits pass except "Page is blocked from indexing"** (D-058) | `noindex` is required for an internal ERP, so that one audit fails by decision and the score is below 100; the drop is measured and recorded. Everything else (`<title>`, `<meta name="description">`, `lang`, viewport, font sizes, link text, tap targets) must pass. |
| Performance | **desktop 90+, mobile 75+** (stated as realistic, not guaranteed) | The page is server-rendered (good LCP, no layout shift: icons are font glyphs, fonts are preloaded with `swap`). APEX loads jQuery and its own libraries on every page (about 0.3 MB compressed), which costs 10 to 20 mobile points that the application cannot remove; a Lighthouse "simulated slow 4G, 4x CPU" mobile score of 100 is not realistic on APEX. Targets are revised after the first measurement (PO-52). |

WCAG 2.1 AA checks: keyboard-only use of every function (PO-40 to PO-43), visible focus (`:focus-visible` as in the wireframe), ARIA for the strip
(`aria-label`, `aria-controls`, `aria-current` on the selected tile), the arrows (`aria-label`, `disabled`), the hover panel (`role="region"`,
`aria-live="polite"` announcement of "Showing menus of Finance and Accounts", panel switches also on focus so keyboard and screen-reader users
get the same result as hover users), the search (`combobox`/`listbox`), the user menu (`aria-haspopup`, `aria-expanded`, Esc), contrast, text spacing,
`prefers-reduced-motion`, 44 px touch targets for the arrows and tiles, zoom to 200 % without loss.

## 10. Links, login flow and testing without Phase 07
**Links.** Every tile, menu, Resume, Recent page, search result and *Open app* goes to `DCM-<APP_CODE>` by **application alias** and **page alias**
(`apex_page.get_url(p_application => <alias>, p_page => <page alias>)`; aliases from `dcm_app.apex_app_alias`, `dcm_menu.apex_page_alias`, D-018). *Open app* goes to
`dcm_app.home_page_alias`. Target access is re-checked by the target's authorization scheme (FR-03).

**Testing links now (Q28, Q29).** Only `DCM-FIN` (1110) and `DCM-INV` (1112) exist and only with `HOME`. Proposal, without doing Phase 07 early:
a small dev script `tools/generate_placeholder_pages.sh` reads the `dcm_menu` rows of those two applications (about 30 rows) and writes one placeholder
APEXlang page per row (alias = `apex_page_alias`, title = menu name, one region "This page is built in a later phase", authorization = the
application's), all under a **build option `DCM_PLACEHOLDER`** (status *Exclude*) so they can be removed in one step when Phase 07 generates the real
shells. Tiles of applications that are not built yet (28 of 30) link to their alias; in DEV they end on the APEX "application not found" page, which is
the documented, accepted limit until Phase 07 (PO-27 checks the link target is correct, not that the page exists).

**Login flow (Q26, PS-5). Proposal:** `DCM-PORTAL` owns the sign-in page and it is the **only** one used by users. Each application's authentication scheme (shared, subscribed) sends an
unauthenticated or expired session to `DCM-PORTAL` `LOGIN` with a `next` parameter that is **not a URL** but the pair `<app alias>:<page alias>`. The portal
validates it against `dcm_app` and `dcm_menu`/`home_page_alias` (allow-list, so no open redirect), and after a successful login opens that page, otherwise `HOME`. Users who type the portal address land on `HOME`. A user who has no
rights for the requested page sees the target's refusal (FR-03). The shells' own `LOGIN` pages of phase 02 stay as a fallback and for the test shells until PS-5 is proven. Alternative (no change): keep one login page per application and always land on the requested page.

**Responsive.** The wireframe rules for the landing page are built now (header buttons collapse to icons below 760 px, the search becomes an icon opening a full-width bar,
the columns stack below 960 px, report cards below 640 px, tiles stay 138 px wide and scroll). Verification on real phones and the 360/400/768/1280 matrix is Phase 06;
Phase 03 checks 1280 px and 360 px (PO-20, PO-21).

## 11. Questions and answers

### Answered on 2026-12-03 (decisions D-047 to D-062)
| Id | Answer | Decision |
|---|---|---|
| Q22 | Server-rendered Template Components; JavaScript only for interaction. | D-047 |
| Q23 | Views over the package JSON. | D-048 |
| Q24 | Yes, where text sits on the colour: `btn`, `mark` (badge and avatar) and `hero` to `#007bb0`; icons, bars, lines keep `#0090c9`; link/selected pair fixed by `#00749f` and `#676b71`. Comparison: `colour-comparison.html`. | D-049 |
| Q25 | Accept Font APEX icons. | D-050 |
| Q26 | Single portal sign-in with an allow-listed `next`, after PS-5 proves it (not proven yet, Q39). | D-051 |
| Q27 | Wireframe-styled sign-in page in this phase. | D-052 |
| Q28 | Placeholder pages for FIN and INV under a build option that Phase 07 removes. | D-053 |
| Q29 | Link normally in DEV; before a client demo only FIN and INV are granted. | D-054 |
| Q30 | Notifications button inert. | D-055 |
| Q31 | Theme customizer hidden until Phase 05. | D-056 |
| Q32 | Header as a shared component for Phase 04. | D-057 |
| Q33 | `noindex` wins; SEO below 100 for that one audit. | D-058 |
| Q34 | Lighthouse targets as stated, SEO adjusted. | D-059 |
| Q35 | `esbuild` dev-only, never needed at runtime. | D-060 |
| Q36 | Self-hosted fonts under the SIL OFL, licence files kept with the fonts. | D-061 |
| Q37 | Narrowest exception for APEX core only, listed in the security review; PS-1 shows none is needed for the tested pages. | D-062 |

### Answers to the new questions (2026-12-03, project lead)
| Id | Answer | Decision |
|---|---|---|
| Q38 | No PS-2b. R1 where it matches, R3 (package-generated markup) for the rest, with rules; list in section 15.1. | D-063 |
| Q39 | No PS-5b. Phase 02 login page stays in each application; after login in `DCM-PORTAL` the user lands on the landing page. | D-064 |
| Q40 | No PS-4b. Header search in the R3 header on the `blank` page template. | D-065 |
| - | Colour changes of D-049 accepted. | D-066 |

### Questions as asked after the spikes (answered above)
| Id | Question | Recommendation |
|---|---|---|
| Q38 | **Build route** (section 5.1): the custom Template Component cannot be used in a page yet. Choose: R1 built-in components only (Cards draws on the client; panels with Classic Report built-in templates and break formatting, not proven to match the wireframe); R2 one more time-boxed spike PS-2b (half a day) to solve the plug-in attribute binding and the export error, then R1 if it fails; R3 a PL/SQL Dynamic Content region with markup built and escaped in a package. | **R2, then R1.** R3 puts HTML into PL/SQL and is the hardest to audit; use it only if both fail and you approve the exception to rule 1. |
| Q39 | **Single sign-in** (PS-5): the scheme's redirect target for another application was not accepted in 4 forms. Try a Before-Header branch on each application's `LOGIN` page (redirect to the portal `LOGIN` with the allow-listed `next`) in PS-5b, and keep per-application login if that fails? | **Yes**, as PS-5b with the same half-day limit; the phase 02 login pages remain the fallback. |
| Q40 | **Header search** (PS-4): the built-in page templates have no search slot. Options: a text item in a region at the header position of `minimal-no-navigation`, or in the navigation bar list. Accept that the header search is built after the build route (Q38) is fixed? | **Yes**; decided in PS-4b together with Q38. |

## 12. Work plan (after the answers)
| Step | Work |
|---|---|
| 0 | Answers recorded as decisions D-047 onward. |
| 1 | Spikes PS-1 to PS-6 done (section 5.1). Next: PS-2b, PS-4b, PS-5b (Q38 to Q40), then README sections 7 and 8 corrected from the results. |
| 2 | Database addendum PDB-01 to PDB-05 with `phase_03_db_tests.sql` and a full run of the phase 01 and 02 test scripts. |
| 3 | Fonts, `portal.css`, `portal.js`, build script; first visual comparison at 1280 and 360 px. |
| 4 | `apex/dcm-portal/` (validate, import 1101): template components, page template, `HOME`, `LOGIN`, user menu, search, headers. |
| 5 | Placeholder pages (Q28), link tests, security and Lighthouse runs, defect fixing. |
| 6 | Browser tests by the project lead (run sheet at the end of `test-plan.md`), review checklist, close. |

## 13. Exit criteria
Testing is done only by the project lead and Claude Code (D-068). **All criteria are ticked; Phase 03 closed on 2026-12-03.**
- [x] Questions Q22 to Q37 answered and recorded as decisions (D-047 to D-062)
- [x] Questions Q38 to Q40 answered (D-063 to D-066)
- [x] Spikes PS-1 to PS-6 done: PS-1 and PS-6 answered, PS-2 to PS-5 answered in part (README 5.1); the open follow-up spikes PS-2b, PS-4b and PS-5b were dropped by decision (D-063 to D-065). Evidence: section 5.1.
- [x] Database addendum installed, its tests and the phase 01 and 02 regressions pass (Run 2: 28 + 48 + 24 PASS; to be run once more after the final import, PO-64)
- [x] `DCM-PORTAL` (1101) validated and imported; every test of `test-plan.md` passed except PO-65 (review): group A in Runs 4 and 5, group B in Run 6 (PO-16 simulated, see Run 4)
- [x] Visual comparison with the wireframe at 1280 px and 360 px (sign-in pages and landing page at 360 to 1920 px passed in Run 3; PO-20, PO-21 and PO-25 PASS (PO-20 after the heading weight fix, Run 5); PO-22 is group B, the project lead's eyes)
- [x] Lighthouse scores recorded and meeting section 9 (headless Run 1 and 2; real Chrome Run 6: sign-in page Performance 98, A11y 100, BP 100, SEO 63 by decision D-058; landing and FIN page all targets met)
- [x] No inline CSS or JS in any page (PO-45), no CSP violation in the console (PO-44): Run 1 and Run 2
- [x] Colours and theme accepted by the project lead (D-068, PO-18 PASS)
- [x] Browser run sheet done by the project lead (`browser-run-sheet.md`) and the tests of group A run by Claude Code, results in `test-results.md` (group A done in Runs 4 and 5, group B done by the project lead in Run 6, all PASS; only step 21, the review, is open)
- [x] Defects fixed or accepted by the project lead: DEF-03-05 to DEF-03-08 and DEF-03-10 fixed and re-tested; DEF-03-09 deferred to Phase 08 (D-069); DEF-03-11 accepted by the project lead (Run 6)
- [x] README complete; review checklist signed (`review-checklist.md`, PO-65: PASS, Nayan Dabhi, 2026-12-03)

## 14. Known limits (planned)
- The notifications button has no behaviour (FR-07).
- 28 of 30 applications do not exist until Phase 07; their tiles lead to an APEX error in DEV.
- Real phone verification and the full width matrix belong to Phase 06.
- Font APEX icons look slightly different from the wireframe icons (Q25).

## 15. As built (2026-12-03)

### 15.1 Element -> component -> route (R1 built-in, R3 package-generated markup)
R3 rules (D-063): every value through `apex_escape`; no `style` attribute, script or event handler; CSP clean under the PS-1 policy; no console error;
no external host; never HTML in a Static Content region (the portal has none). Built in `database/packages/dcm_portal_ui_pkg.pkb`; every landing part is its own region with its own function (feedback point 2), and the functions are small and documented in the package specification.

| # | Wireframe element | FR | Built with | Route | Reason |
|---|---|---|---|---|---|
| 1 | Page frame (no template header, no navigation, no breadcrumb) and **page layout** | - | Built-in page template `blank`; page attribute *CSS classes* `dcm-portal`; `portal.css` makes `main` a grid: the header region spans the full width, the other regions use the full width with only the wireframe gutter (`max(2vw, 16px)`), Quick access 360 px + Menus on wide screens, one column below 960 px | R1 | No wrapper markup, no max width: the page uses the whole browser width (feedback point 3). |
| 2 | Page head: `robots` and `description` meta tags, font preload links | - | Page attribute *HTML Header* (markup only) | R1 | Native attribute; no code. |
| 3 | Security headers (CSP with nonce, `Permissions-Policy`, COOP, `X-Robots-Tag: noindex, nofollow`) | - | Application attribute `security.httpResponseHeaders` | R1 | PS-1, PS-6, D-058. |
| 4 | **Header** (region *Header*, class `dcm-r-hdr`): brand, global menu search, notifications button, user menu (name, designation, unit, Reset menu preferences, Sign out), skip link | FR-04, 05, 07, 08 | `get_header_html` (brand html = `DCM_HEADER_HTML` of phase 02) | **R3** | The `blank` template has no header slot; the navigation bar list cannot hold a combobox search and the 3-line identity block; D-065. |
| 5 | Greeting and the three counts (region *Greeting and counts*, `dcm-r-greet`) | FR-09 | `get_greeting_html` (uses `get_greeting_text`) | **R3** | Not prototyped as a native Badge component: the wireframe's large number above a small label, right aligned, is not what the Badge component renders; may move to R1 in a later pass. |
| 6 | My applications strip (region *My applications*, `dcm-r-strip`): tiles (icon, name, menu count, application colour), "N of 30" text, arrows, selected state | FR-10, 11 | `get_strip_html` | **R3** | The built-in Cards region draws on the client (PS-3), has no snap scroller, no selection or `aria-current` state, and no hover/focus switching. |
| 7 | Quick access (region *Quick access*, `dcm-r-qa`): Continue card, Recent pages, Most used applications (bars) | FR-13, 14, 15 | `get_quick_access_html` | **R3** | The Content Row component and Classic Report built-in templates were not prototyped against the wireframe rows (time); the bars need width classes (no `style=`), which the generated css file provides. |
| 8 | Menu panel for every application (region *Menus*, `dcm-r-menu`: header, filter, Open app, menus by category) and the first selection | FR-12, 16 | `get_panels_html` (all panels in the page, one visible) | **R3** | A grouped, instant-switching hover panel has no built-in equivalent (no nested grouping in a built-in region, PS-3). |
| 9 | Interaction: hover/focus/tap switch (90 ms), arrows, arrow keys, filter, search results, user menu, Esc | FR-05, 10, 11, 12 | `portal.js` (static file) | - | Behaviour only; elements made with `createElement`/`textContent`. |
| 10 | Reset menu preferences | FR-08 | Page process (executeCode -> `dcm_portal_pkg.reset_menu_pref`) on request `RESET_PREFS` + native success message | **R1** | Native process and message. |
| 11 | Sign out | FR-08 | Built-in substitution `&LOGOUT_URL.` | **R1** | Native. |
| 12 | Application colour classes and bar widths | FR-10 | Application process `DCM_APP_COLOUR_CSS` (`serve_app_colour_css`) linked as css | **R1** | Same pattern as the theme css (D-028). |
| 13 | Colours and fonts | FR-04 | `DCM_THEME_CSS` (tokens), `portal.1.2.3.min.css`, `dcm-login.1.2.3.min.css`, self-hosted fonts | **R1** | Static files, no inline css. |
| 14 | Menu index for search in other applications (Phase 04) | FR-05 | Application process `DCM_MENU_SEARCH` in the master | **R1** | Not used by the portal page (it searches the links in the page). |
| 15 | Access: any active user | D-023 | Authorization scheme `dcm-is-active-user` (master, subscribed) | **R1** | Native. |
| 16 | **Sign-in page, left brand panel** (brand, headline, text, 18 application icons): all four applications | FR-01 | `get_login_brand_html` in region *Brand* of page 9999 (`p_subtitle`: "ERP Portal" in the portal, the application name in the others) | **R3** | Brand panel, headline and the icon grid of the wireframe have no built-in equivalent; the data is public (icons of the active applications) and escaped. |
| 16a | **Sign-in page, right panel**: title, Username, Password, Sign In, error message | FR-01 | Built-in region (template `standard`, class `dcm-lg-form`), page items (template *Optional - Above*), button and `APEX_AUTHENTICATION.LOGIN` process, all native; `dcm-login.1.2.3.min.css` | **R1** | The page template is `blank`; the page is a two-column grid like the wireframe (one column below 760 px). |
| 17 | Placeholder pages of `DCM-FIN` (15) and `DCM-INV` (11) | D-053 | `tools/generate_placeholder_pages.py`, build option `DCM_PLACEHOLDER` with status Include | **R1** | Page text without HTML tags. |
| 18 | **Live data**: Quick access and the counts stay current after Back, after a link and after another tab (DEF-03-10, D-069) | FR-09, FR-13 to FR-15 | `portal.js` (`initLive`): on `pageshow` (persisted) and on `visibilitychange` / `focus` (at most every 5 s) it fetches the page again and replaces the two regions `dcm-r-greet` and `dcm-r-qa` (DOMParser + `importNode`) | **R1** | The page is `no-store`, but the back/forward cache and a tab that stays open show old data. No inline script, no `innerHTML`. |
| 19 | Skip link | WCAG 2.4.1 | Own link `get_header_html` (first tab stop); the page-template link of APEX is hidden by `portal.css` and `dcm-login.css` (DEF-03-07) | R3 / R1 | The APEX link has no working target on the `blank` template. |

### 15.2 What was built (files)
- Database: `database/data/dcm_config_param_phase_03_data.sql` (4 parameters), `dcm_theme_token_data.sql` (5 values) and `dcm_theme_token_phase_03_data.sql`, views `ddl/views/dcm_user_menu_v.sql`, `dcm_user_app_v.sql`, `dcm_recent_page_v.sql`, `dcm_most_used_app_v.sql`, package `packages/dcm_portal_ui_pkg.pks`/`.pkb`, `install/install_phase_03_db.sql`, `tests/phase_03_db_tests.sql`.
- Master (`apex/dcm-master/`): authorization `dcm-is-active-user`, application processes `DCM_APP_COLOUR_CSS` and `DCM_MENU_SEARCH`.
- `apex/dcm-portal/` (id 1101): pages `HOME` (1), `CHANGE_PASSWORD` (9998), `LOGIN` (9999); subscriptions to the master for authentication, authorization, application item and computation, `APP_CODE` and 6 processes; application attributes for css and js files, auto time zone and the security headers; 7 static files (`portal.1.2.3.min.css`, `portal.1.2.3.min.js`, `dcm-login.1.2.3.min.css`, 2 fonts, 2 licence texts); page `HOME` has 5 regions (Header, Greeting and counts, My applications, Quick access, Menus), page `LOGIN` has 2 (Brand, Sign in).
- `apex/dcm-fin/` (15) and `apex/dcm-inv/` (11): placeholder pages `p00101-...` and the build option. `apex/dcm-master/`, `dcm-fin` and `dcm-inv`: sign-in page `LOGIN` rebuilt like the portal one, plus `dcm-login.1.2.3.min.css` and the two fonts in their static files (static files cannot be subscribed, so each application carries a copy; `tools/build-assets.sh` copies them).
- Static sources: `assets/css/portal.css`, `assets/css/dcm-login.css`, `assets/js/portal.js`, `assets/fonts/`, `assets/VERSION`, minified files in `assets/dist/`; tools `tools/build-assets.sh`, `tools/generate_placeholder_pages.py`, `tools/placeholder_menus.tsv`.
- Evidence of the colour decision: `colour-comparison.html`. The colours and theme are final, accepted by the project lead on 2026-12-03 (D-068); the client takes no part in any Phase 03 test.

### 15.3 How to install or reproduce
1. `@database/install/install_phase_03_db.sql` (as WKSP_TIPLERP; re-runnable), then `@database/tests/phase_03_db_tests.sql`, `phase_02_db_tests.sql`, `phase_01_tests.sql`.
2. After a change of `assets/css/portal.css`, `assets/css/dcm-login.css`, `assets/js/portal.js` or `assets/VERSION`: `tools/build-assets.sh` (dev only, needs Node; D-060) and, when the version changes, the file names in `application.apx` and `static-files.apx` of the four applications.
3. `apex import` (all four, because every application carries the sign-in css) in this order: `dcm-master` (1100), `dcm-fin` (1110), `dcm-inv` (1112), `dcm-portal` (1101).
4. Placeholder pages: `python3 tools/generate_placeholder_pages.py` rewrites them from `tools/placeholder_menus.tsv`.

### 15.4 Results without a browser (details in `test-results.md`, Run 1 and Run 2)
Lighthouse (headless Chrome, desktop and mobile, landing page signed in and the sign-in page): **Accessibility 100, Best Practices 100, SEO 63** on both pages (only `is-crawlable`, the
`noindex` decision D-058; the sign-in page now has a meta description). Performance could not be scored (Lighthouse error NO_LCP in headless Chrome); measured by hand (landing page): TTFB 0.64 to 0.87 s,
first contentful paint 0.74 to 0.98 s, layout shift 0, 140 KB in 22 requests. No CSP violation and no console error in the full flow (login, tile hover, filter, search, menu link, return, reset,
sign out) and on the sign-in pages. Server HTML of the landing page: 0 `style=`, 0 `<style>`, 2 inline scripts both with the nonce, 0 handlers (the only `style` attribute in the live DOM is APEX's own
`--js-sticky-top` on `html`, set by APEX JavaScript). Screenshots at 360, 400, 768, 1024, 1280, 1440 and 1920 px: `screenshots/` (28 files plus 2 of the wrong-password message); no sideways scroll at any width, no element outside the page.

### 15.5 Known limits and open points
- **Sign-in page:** built as the wireframe's two panels in all four applications (R3 brand panel, native form). Not built: the wireframe's demo user cards (demo only). The password visibility button of APEX is kept (accessibility).
- **Performance score** and the exact Lighthouse numbers on the project lead's machine: PO-50, PO-52.
- Menu grid: on very wide screens an application with few categories leaves free space to the right of the last category (the wireframe's `auto-fill` grid); the page itself uses the full width.
- Greeting, counts and Quick access are R3 although native components may match (rows 5 and 7); revisit if the project lead or the auditor wants more native components.
- `portal.css` source has long lines (rule per line, generated from the wireframe); the minified file is what runs.
- Menu links are absolute URLs with `session=` (APEX standard); no user name or token.
- A tile of an application that does not exist yet (28 of 30) opens an APEX error page (D-054: before a client demo grant only FIN and INV).
- Not built by decision: theme customizer button (Phase 05), notifications behaviour, single portal sign-in (D-064).
- **Application debugging** (`debug=YES` in a URL switches on APEX debug mode for any signed-in user, DEF-03-09) is deferred to Phase 08 (D-069, checklist in `docs/01-phase-plan.md`).
- The skip link of the page template is hidden only on the landing page and the four sign-in pages; the placeholder pages of `DCM-FIN` and `DCM-INV` (standard template) still show APEX's own skip link, which does not move the focus there either. Phase 04 builds the application shell and checks it.
- Live refresh: a tab that stays open refreshes its Quick access at most every 5 seconds when it gets the focus; the selected application, filter text and scroll position are kept.
- **DEF-03-11 (accepted, no fix):** when a tab with an ended session is redirected to the sign-in page, the console can show 2 theme-css messages (APEX automatic time zone reload cancels the css requests). Low, intermittent, cosmetic.

## 16. Completion summary (closed 2026-12-03)

**What was built.** Application `DCM-PORTAL` (id 1101): the landing page `HOME` in five regions (Header with search, bell and user menu; Greeting and counts; My applications; Quick access; Menus), the wireframe's two-panel sign-in page in all four applications, `CHANGE_PASSWORD`, strict security headers (CSP with nonce, no `unsafe-inline`, `noindex`), self-hosted fonts, static files version **1.2.3** (`portal`, `dcm-login`), live refresh of Quick access and counts, 26 placeholder pages in `DCM-FIN` and `DCM-INV`. Database: four views, package `dcm_portal_ui_pkg` (route R3, D-063), parameters and the final colour tokens (D-049, D-066, D-068). Decisions D-046 to D-069.

**Test totals.**
- Database tests: `phase_03_db_tests.sql` 30 PASS, `phase_02_db_tests.sql` 48 PASS, `phase_01_tests.sql` 24 PASS (102 checks, last run after the final import and cleanup, Run 5).
- `test-plan.md`: 64 tests (PO-01 to PO-78); 63 were run and passed, **PO-61 was dropped by decision D-064**. PO-18 closed by decision D-068. PO-16 was verified by static checks and import on a machine that still has Node (Run 4). PO-31 to PO-34, PO-36, PO-37 and PO-38 passed in the headless runs (Run 1, Run 4) and were used by the project lead in real Chrome (Run 3, Run 6). Runs: Run 1 and Run 2 (build, database and headless), Run 3 (project lead, Chrome, Step 40), Run 4 (group A), Run 5 (fixes and re-test), Run 6 (group B, real Chrome, Orca).
- Quality: axe 0 violations in 6 states; Lighthouse sign-in page Performance 98, Accessibility 100, Best Practices 100, SEO 63 (only the `noindex` audit, D-058); landing page and FIN page met all targets (project lead, Chrome); 0 CSP violations and no console error in normal use; no inline CSS or JS; server time for 30 applications and 280 menus median 0.70 s.

**Defects.** DEF-03-01 to DEF-03-04 (feedback round 1) fixed. Group A: **fixed** DEF-03-05 (heading weight), DEF-03-06 (avatar name), DEF-03-07 (skip link), DEF-03-08 (Most used links), DEF-03-10 (stale Quick access and counts); **deferred** DEF-03-09 (`debug=YES`, to Phase 08); **accepted** DEF-03-11 (console message on the sign-in page after a session redirect).

**Carried to later phases.**
- Phase 04: the header inside an application (app switcher, All apps, app menu, breadcrumb, search, user menu); APEX's own skip link on the `DCM-FIN` and `DCM-INV` placeholder pages (standard template) shows first and does not move the focus; the shared header component (D-057).
- Phase 05: theme customizer button and drawer (D-056).
- Phase 06: real phone verification and the full width matrix.
- Phase 07: the 28 missing applications and the removal of the placeholder pages (build option `DCM_PLACEHOLDER`); before a client demo only FIN and INV are granted (D-054).
- Phase 08: application debugging off for TEST and PROD (DEF-03-09); the `dbms_crypto` password hash (D-045); notifications behaviour (FR-07, D-055) if wanted.

## 17. Later change: CR-01 (2026-12-04)
The landing page layout was changed by change request CR-01 (D-100, D-111): in windows of at least 961 px by 600 px the page does not scroll, the top band is compact and Quick access and Menus scroll inside their own areas; the data, texts and functions of this phase are unchanged. The measured sizes quoted in this README (for example the region heights of the Phase 03 build) describe the build before CR-01. See `docs/phases/cr-01-one-screen-landing/README.md`.

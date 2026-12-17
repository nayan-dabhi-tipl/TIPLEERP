# Phase 04 - Application menu shell

| Item | Value |
|---|---|
| Status | **BUILT in module-v2 PART D** (2026-12-10, branch `module-v1`), replacing "Phase 04 lite"; see section 0. Browser test by the project lead pending (final checklist). |
| Started | 2026-12-10 |
| Closed | - |
| Requirements | FR-17 to FR-23, and the in-application part of FR-04, FR-05, FR-08 (header items), see `docs/05-functional-spec.md` |

## 0. What was built (module-v2 PART D, 2026-12-10)

Decision D-158 (PROPOSED, autonomous): Q41, Q42, Q44 to Q48, Q51, Q52 as recommended; deviations Q43 (pages keep the
Universal Theme `standard` template and header), Q49 (pages keep their own `h1`), Q50 (files `ptl-shell.<v>`).

| Part | What |
|---|---|
| Database (core 1.4.0) | `upgrade/0011_menu_shell.sql`: column `description` on `ptl_menu_position` and `ptl_menu_display` (texts filled only where empty). `ptl_portal_pkg`: `get_menu_pref_json` adds `scope` (APP, ALL, NONE); `save_menu_pref` accepts only codes of the two lookup tables and Y/N (`e_invalid_menu_pref`, -20209). New package `ptl_shell_ui_pkg`: `has_app_menu`, `can_customize_menu`, `render_app_menu` (escaped R3 markup: switcher, search, Dashboard, categories, Customize button, the `<dialog>`), `serve_save_menu_pref`, `serve_reset_menu_pref`, `serve_app_search_json`. `ptl_shell_pkg.render_breadcrumb`: Home > Application > **Category** > Page. |
| Master | Ajax processes `PTL_SAVE_MENU_PREF`, `PTL_RESET_MENU_PREF`, `PTL_APP_SEARCH` (authenticated users only). |
| Starter 1.2.0 (synced to every business application) | Page 0 region "Application menu" (slot breadcrumbBar, sequence 5, condition `has_app_menu`); subscriptions of the three processes; user menu entries "Customize menu" and "Reset menu preferences" (condition `can_customize_menu`); static files `ptl-shell.1.6.0.min.css/js`; `security { deepLinking: true }` (CR-03). |
| Positions and styles | TOP: a bar under the header, categories open as disclosure menus (click, arrow keys, Esc). LEFT / RIGHT: a fixed column (16rem; 4.5rem rail for Icon only, names as tooltips on hover and focus and as the accessible name). Label only hides the icons. Phone (640 px and less): every position becomes one strip, no sideways scroll. The Universal Theme navigation list is hidden where the menu is shown. Premium profiles: glass bar or floating glass column, accent pill for the current entry (`ptl-design.css`). |
| First visit and Customize | Native `<dialog>`: position and style cards with a small picture and the description from the data, a live preview of the first four categories, "Use this setting for all my applications" (checked unless the user has a choice for this application only), Skip (saves the configured default) / Cancel / Apply. The first-visit dialog opens by itself and cannot be closed with Esc. Saving reloads the page in the new layout. Reset asks for confirmation, removes every preference row of the user and shows the first-visit dialog again (Q46). |
| Search and switcher | The search covers every menu of every application of the user (Q51, feature GLOBAL_SEARCH), "/" focuses it, arrow keys and Enter open a result. The switcher lists the user's applications with the current one marked. |
| Skip link | With the menu on the page the skip link focuses the main content itself, so the menu is bypassed too (`ptl-shell.js`). |
| Tests | `core/database/tests/module_v2_menu_tests.sql` MS-01..MS-12 (preference API) all PASS; `tools/test/check_menu_shell.js` MN-01..MN-12 (first visit, Esc, Skip, TOP disclosure, switcher, search, Customize from the user menu, breadcrumb category, Reset, CR-03 deep link, refusal, and every theme x 3 positions x 3 styles: shown, UT navigation hidden, content not covered, style applied, no sideways scroll, axe 0, no JavaScript error); `tools/test/check_app_shell.js` updated for the new menu. |

## 1. Objective
Inside every business application the user sees the same shell as in the approved wireframe (`docs/reference/wireframe-dcm-erp-landing.html`,
section "APPLICATION SHELL" and "CUSTOMIZE MODAL"): a header (brand, **All apps**, **application switcher**, menu search, **Customize menu**,
user menu), the application's own menu in the position (Top, Left, Right) and style (Icon + label, Label only, Icon only) the user chose,
and a breadcrumb. The first time a user enters an application with no saved layout a dialog asks once. The shell is built once, in the shared
master application and shared packages, and reached by `DEMO-FIN` (1110) and `DEMO-INV` (1112) by subscription, so Phase 07 only repeats it.

This document is the plan. It was written after reading `CLAUDE.md`, `docs/01-phase-plan.md`, `docs/05-functional-spec.md`, the Phase 03 README
and its decisions D-046 to D-070, the whole in-application part of the wireframe (markup, CSS, JavaScript), the Phase 01 to 03 packages and the
APEXlang sources of `PTL-MASTER`, `DEMO-FIN`, `DEMO-INV`, plus read-only queries on the DEV database.

## 2. Entry criteria
- Phase 03 closed (2026-12-03, D-070). Met.
- Answers to the open questions of section 9 (Q41 to Q49 change the design).
- Spikes AM-S1 to AM-S7 (section 7) done first; their results are written into section 7.1.

## 3. Scope

### 3.1 In scope
| # | Item | FR | Wireframe part |
|---|---|---|---|
| 1 | Application header on every page of `DEMO-FIN` and `DEMO-INV`: brand, All apps, application switcher, search, Customize menu, bell (inert, D-055), user menu | FR-04, 05, 08, 19, 21, 22 | `section#appv > header.hdr.apphdr` |
| 2 | **Application switcher**: lists the user's other applications; choosing one opens its Dashboard | FR-21 | `.sw`, `.swp` |
| 3 | **All apps** button: back to the portal landing page with this application selected | FR-22 | `#toHome` |
| 4 | **Application menu**: Dashboard entry, then categories with this application's menus only; Top bar with category dropdowns, Left and Right sidebar, Icon + label, Label only, Icon only (72 px rail, tooltip per item; dropdown items keep labels in the top bar) | FR-17, 20 | `.topnav`, `.side`, `.icononly`, `.noicon`, `.rail` |
| 5 | **First-visit dialog** (once per user and application unless "use for all" was chosen): position cards with a small picture, style cards, live preview, "Use this setting for all my applications" (checked), buttons "Skip, use default (Top)" and "Apply and open" | FR-18 | `#ov` modal, `askPrefs(first)` |
| 6 | **Customize menu** button: same dialog, title "Customize menu - <app>", button "Apply", no Skip | FR-19 | `#cust`, `askPrefs(false)` |
| 7 | Saving and applying the preference: `save_menu_pref` (apply-to-all or per application), effective layout from `get_menu_pref_json` | FR-18, 19 | `closeModal`, `pref()` |
| 8 | **Breadcrumb** Home > Application > Category > Page (Dashboard: Home > Application > Dashboard) | FR-23 | `.crumb` |
| 9 | **Global menu search** in the application header (shared process `PTL_MENU_SEARCH`), results with menu, application, category; Enter opens the first; Esc closes | FR-05 | `#s2`, `attachSearch(2)` |
| 10 | **User menu** in the application: name, designation, unit, Reset menu preferences, Sign out | FR-08 | `#ump2` |
| 11 | Opening a menu from landing page, Quick access or search lands on that page of that application (already works; re-tested inside the shell) | FR-17 | `openPage` |
| 12 | Carried item: the APEX "Skip to Main Content" link on the `DEMO-FIN` / `DEMO-INV` pages must work (section 5.8) | WCAG 2.4.1 | - |
| 13 | Static files `ptl-header.<v>.min.css/js` (shared header, D-057) and `menu-layout.<v>.min.css/js`; the portal moves its header rules and header JavaScript into the shared files | D-057 | - |
| 14 | Responsive CSS of the wireframe for the shell (breakpoints 960, 760, 640, 600 px); checked for no sideways scroll at 360, 400, 768, 1024, 1280 px | FR-32 (partly) | `@media` blocks |
| 15 | Database addendum (section 5.9), tests `phase_04_db_tests.sql` | - | - |

### 3.2 Out of scope
- Theme customizer button and entry (Phase 05, D-056); notifications behaviour (D-055).
- Real phone verification and the full width matrix, phone search bar behaviour, swipeable top bar, report cards (Phase 06). The responsive CSS is built now, as in Phase 03.
- The other 28 applications and the Dashboard content of each (FR-24, Phase 07). In Phase 04 the Dashboard entry opens the `HOME` page of `DEMO-FIN` / `DEMO-INV`.
- Page content, KPI tiles, tables and forms of the wireframe's sample pages (`renderPage`): they are demo content, not part of the shell.
- Changing the placeholder pages beyond what the shell needs (the `Home` static region with `<p>` text is replaced by plain text, section 5.8).
- Single portal sign-in (dropped, D-064).

## 4. What already exists and Phase 04 must reuse
Facts from the repository and read-only queries (2026-12-03).

| Area | Finding | Consequence for Phase 04 |
|---|---|---|
| `PTL-MASTER` 1100 | Subscribable shared components only: auth scheme, authorizations (`ptl-has-app-access`, `ptl-is-active-user`), application item `PTL_HEADER_HTML` and its computation (logo/brand html, before header), application processes `PTL_BRAND_LOGO`, `PTL_THEME_CSS`, `PTL_FORCE_PASSWORD_CHANGE`, `PTL_RECORD_PAGE_VISIT`, `PTL_APP_COLOUR_CSS`, `PTL_MENU_SEARCH`, setting `APP_CODE`, lists `navigation-bar` / `navigation-menu` (one entry "Home"), one breadcrumb. **Page 0 is empty** and a process cannot live on page 0 (D-040). Pages are not subscribable. | Shell logic lives in packages and in subscribable application processes. Anything on a page (region) is copied per application by the generator. Whether a **region** can live on page 0 is spike AM-S1. |
| Theme css | `PTL_THEME_CSS` (26 `--ptl-*` tokens, no-cache) and static `ptl-theme.css` are loaded by every application (`css.fileUrls`). | The shell CSS reads only `var(--ptl-...)`; no colour literals. |
| Static files | `portal.1.2.3.min.css/js`, `ptl-login.1.2.3.min.css`, 2 fonts; **static files cannot be subscribed**, so `tools/build-assets.sh` copies them into each application. `portal.css` header rules are scoped under `.ptl-portal` (class set on the page). | A new shared `ptl-header.css/js` is split out of `portal.css` / `portal.js` (header, search, user menu); applications get it by the build script. Version number rises (`assets/VERSION`, now 1.2.3). |
| Tables | `ptl_menu_position` (TOP, LEFT, RIGHT), `ptl_menu_display` (ICON_LABEL, LABEL, ICON), `ptl_user_pref` (user, nullable app, position, display; empty today: 0 rows), `ptl_menu` (280 rows, `icon_class`, `category_code`, `apex_page_alias`), `ptl_menu_category` (MASTER, TRANSACTION, APPROVAL, REPORT, SETUP with icons). Parameters `DEFAULT_MENU_POSITION` = TOP and `DEFAULT_MENU_DISPLAY` = ICON_LABEL, `SEARCH_MIN_CHARS` 1, `SEARCH_MAX_RESULTS` 9. | The preference model needs no new table. The position and display tables have a name but **no description or picture text** (the wireframe's "Menu bar under the header", "Easier to scan", ...): see Q45. |
| `ptl_portal_pkg` | `get_menu_pref_json` (position, display, `isSet` Y/N; app row wins over all-apps row), `save_menu_pref(p_apply_to_all)` (Y deletes every row of the user and inserts one all-apps row, as the wireframe), `reset_menu_pref`, `get_user_apps_json` (per app: code, name, alias, homePage, icon, colour, categories with menus: code, name, pageAlias, icon), `get_user_profile_json`, `get_branding_json`, `log_page_visit`. | Most of the data API exists. **Gap:** the JSON does not say whether the active row is the all-apps row or a per-app row, which the Customize dialog needs to set its checkbox (wireframe: `!ST.prefs[appId]`). Small addition in section 5.9. |
| `ptl_portal_ui_pkg` | R3 functions: `get_header_html` (portal: skip link, brand, search with `data-search-url`, bell, avatar and user menu with reset and sign out), `app_url`, `esc`, `attr`, `icon`, `get_panels_html`, `get_app_colour_css`, `serve_menu_search_json`. Four views `ptl_user_app_v`, `ptl_user_menu_v`, `ptl_recent_page_v`, `ptl_most_used_app_v`. | The in-application header and menu are new functions in the same style (D-063). `serve_menu_search_json` returns the whole `get_user_apps_json` for the signed-in user. |
| `portal.js` | `initSearch` builds its index from the **menu links already in the portal page** (D-065), not from Ajax; `initUserMenu`; reset preferences is a page process on `request=RESET_PREFS`. | Inside an application the page has no such links: the shared search must read the Ajax callback (`PTL_MENU_SEARCH`, already in the master) and build result links itself. Reset in an application cannot be a page process on page 0 (D-040): an application process is needed. |
| `DEMO-FIN` 1110 / `DEMO-INV` 1112 | Page template `standard` (Universal Theme header, left navigation list with one entry "Home", UT breadcrumb bar) on `HOME` and 15 (FIN) / 11 (INV) placeholder pages under build option `PTL_PLACEHOLDER`; `HOME` has a Static Content region with a `<p>` text; logo = `&PTL_HEADER_HTML!RAW.`; CSP header is set (D-062); sign-in page is the two-panel page on `blank`. Only `DEMO-FIN` and `DEMO-INV` exist of the 30 applications. | The two shells are the only test targets. Universal Theme's own header, navigation and breadcrumb are replaced by the PTL shell: which page template makes that clean is spike AM-S3. |
| Links | Links use application alias and page alias through `ptl_portal_ui_pkg.app_url` (`apex_page.get_url`, session in the URL, no user data). | Switcher, menu items, breadcrumb and search results use the same function. |
| Access | `ptl-has-app-access` is per session (D-024); a user typing another application's URL is refused (FR-03). | The switcher shows only applications the user may open (`get_user_apps_json`), so the refusal page is only seen by URL typing. |

## 5. Proposed design

Principles: follow D-046 (no inline CSS or JS, no HTML in Static Content regions, CSP clean, self-hosted fonts, Lighthouse and WCAG 2.1 AA), D-057
(shared header with its own CSS and JS files), D-063 (R1 native where it matches, R3 package-generated and escaped markup for the rest). Everything
user-visible is built once in packages and shared files; the applications only carry thin references.

### 5.1 Where the header and the menu live
- **Markup** is produced by new package functions in a new package `ptl_shell_ui_pkg` (spec and body, same rules as `ptl_portal_ui_pkg`): `get_app_header_html`, `get_app_menu_html`, `get_breadcrumb_html`, `get_menu_dialog_html`. Every value goes through `apex_escape`; no `style` attribute, script or event handler. The portal-only `ptl_portal_ui_pkg.get_header_html` and the new in-application header share one private builder for brand, search, bell and user menu (D-057), so a header change is made once.
- **Where it is shown.** Proposal: a region **"PTL Shell"** (type PL/SQL dynamic content, source = one call of `ptl_shell_ui_pkg`) on **Page 0** of each business application, at the top of the page body. Page 0 is not subscribable, so the region is the same few lines in each application and is written by the generator of Phase 07 (as the placeholder pages are by `tools/generate_placeholder_pages.py`). If a region on Page 0 does not validate or import in APEXlang 26.1 (spike AM-S1), the fallback is the same region on every page, also generated.
- **Shared parts (subscribed from `PTL-MASTER`, as proven in S1/D-029):** new application processes `PTL_SAVE_MENU_PREF` and `PTL_RESET_MENU_PREF` (Ajax callbacks calling `ptl_portal_pkg`), the existing `PTL_MENU_SEARCH` and `PTL_APP_COLOUR_CSS`, the authorization schemes and `APP_CODE`. A change in the master reaches a shell by regenerating its source and importing it again (D-029).
- **Page template.** The portal uses the built-in `blank` template and its own R3 header (D-065). The in-application shell does the same so both headers are one component. Whether business pages keep `standard` and hide UT's own header and navigation with a template option, or use `blank` / `minimal-no-navigation`, is spike AM-S3; the recommendation is `blank` (Q43).
- **Names of files:** `assets/css/ptl-header.css`, `assets/js/ptl-header.js` (brand, search, bell, user menu; used by the portal too), `assets/css/menu-layout.css`, `assets/js/menu-layout.js` (menu, switcher, dialog, breadcrumb), as named in the phase plan. All versioned and minified by `tools/build-assets.sh`; the shell page loads them through application attributes `css.fileUrls` and `javascript.fileUrls` (`#APP_FILES#...min`).

### 5.2 How the menu is rendered (native list or R3)
Candidates, in this order (rule 1 of D-046):
1. **R1 native:** a dynamic *List* (SQL query on `ptl_user_menu_v` for `APP_CODE`: category = parent, menu = child) shown by a Universal Theme list template (side navigation menu, top navigation menu / mega menu). **Likely not enough:** in Universal Theme the position (side or top) is a property of the application/page template and the same for every user, the icon-only rail, the label-only and the per-item tooltip are not options of those templates, and the top bar needs a dropdown per category. Spike AM-S4 tests this for at most 2 hours.
2. **R3 package markup (expected result):** `get_app_menu_html(p_user, p_app_code, p_position, p_display, p_current_page_alias)` renders **one `<nav aria-label="<App> menu">`** whose structure depends on the position: TOP = `ul` of categories, each a disclosure `button aria-expanded` with a dropdown `ul` of links; LEFT and RIGHT = categories as headings with their `ul` of links always visible. The style adds a class (`ptl-disp-icon`, `ptl-disp-label`, `ptl-disp-both`); the CSS hides or shows icon and label. In icon-only mode the text stays in the DOM (visually hidden class) so every link keeps an accessible name, and `title` plus a CSS tooltip give the visible name. The Dashboard entry is first (`home_page_alias`), the current page link has `aria-current="page"`. Every item is a real link made with `app_url`.
3. `menu-layout.js` only adds behaviour (open/close dropdown, Esc, arrow keys, close on outside click, the phone "Menu" collapse); no HTML building from data except the dialog preview, which uses `createElement` and `textContent`.

Icons: Font APEX classes from `ptl_menu.icon_class` and `ptl_menu_category.icon_class` (D-050). The Dashboard icon is a named constant.

### 5.3 How position and style are stored and applied
- **Stored** in `ptl_user_pref` (D-008): one row with `app_id` null = all applications, or one row per application; the application row wins. No new table.
- **Read** at every page view by the shell region: `ptl_portal_pkg.get_menu_pref_json(:APP_USER, APP_CODE)` (extended, section 5.9). The server then renders the correct markup. No flash of the wrong layout, no cookie, no `localStorage`, no inline script.
- **Applied** by CSS classes the server writes on the shell wrapper, for example `<div class="ptl-shell ptl-pos-left ptl-disp-icon">`. The two-column layout (sidebar left or right of the page regions) is made by `menu-layout.css` from those classes (grid on the page body, proof in AM-S3; if the page has an unknown number of regions the sidebar is `position: sticky` in its own column).
- **Defaults** come from `DEFAULT_MENU_POSITION` and `DEFAULT_MENU_DISPLAY` (parameters, rule 3); the constants `co_` hold the codes `TOP`, `LEFT`, `RIGHT`, `ICON_LABEL`, `LABEL`, `ICON`.
- **Saved** from the dialog by `menu-layout.js` with `apex.server.process('PTL_SAVE_MENU_PREF', ...)` (Ajax callback, session state protection and authorization of the application apply); the callback calls `save_menu_pref`, which validates the codes against the two lookup tables; on success the page reloads, so the server renders the new layout. Errors show in the dialog as text, never as an alert.

### 5.4 How "Use this setting for all my applications" works
Behaviour is the wireframe's and the existing `save_menu_pref`: checked = one all-apps row and **every per-app row of the user is deleted**; unchecked = a per-app row only (an existing all-apps row stays for the other applications). On first visit the box is checked. In the Customize dialog the box starts checked when the user has no per-app row for this application (the wireframe's `!ST.prefs[appId]`); this needs the new `scope` item in the JSON (5.9). A first visit is "no all-apps row and no row for this application". Known consequence, same as the wireframe: choosing "all" silently removes the user's earlier per-app choices (listed as a known limit).

### 5.5 First-visit dialog and Customize menu
- One native **`<dialog>`** element in the shell markup (`get_menu_dialog_html`), opened with `showModal()` by `menu-layout.js`: focus trap, `inert` background, Esc and `aria-modal` behaviour come from the browser (WCAG 2.1 AA). It carries `aria-labelledby`, the two option groups as `role="radiogroup"` of buttons (or real radio inputs styled as cards, to be chosen in the build for the best keyboard behaviour), a preview line, the checkbox and the buttons. The small pictures of Top/Left/Right are CSS shapes (`i` elements with classes), not images and not `style=`.
- **First visit** (`isSet = N`): the wrapper has `data-first-visit="Y"`, the dialog opens on load, **cannot be dismissed with Esc or a click outside** (wireframe), buttons "Skip, use default (Top)" and "Apply and open". Skip saves the defaults with the box as it is (checked), exactly as the wireframe's `closeModal(true)`; so the dialog appears once.
- **Customize menu**: the header button opens the same dialog with the current values, title "Customize menu - <application>", button "Apply", no Skip, Esc closes without saving, focus returns to the button.
- **Live preview**: `menu-layout.js` redraws the line "Dashboard-style first four categories, icons and labels according to the choice, shown across the top or in a left/right sidebar" from `data-` attributes the server writes (first four categories with their icon and name). No server call.
- **Why not a modal page in the master (the phase plan wording):** a modal dialog page belongs to one application and cannot be shared by subscription; opening a master page from `DEMO-FIN` would leave the application. See Q41.

### 5.6 Switcher, All apps, search, user menu, breadcrumb
| Item | Build |
|---|---|
| **App switcher** (FR-21) | Button with the current application's icon (in its colour class from `PTL_APP_COLOUR_CSS`) and name, a disclosure panel "Switch application" listing the user's applications from `get_user_apps_json` (`ptl_user_app_v`); the current one is marked `aria-current`; each entry is a link to that application's Dashboard (`app_url(alias, home_page)`). Disclosure pattern (`aria-expanded`, Esc, outside click), as the portal user menu. Full width on phones (CSS). |
| **All apps** (FR-22) | A link to the portal `HOME` (`apex_page.get_url(p_application => 'PTL-PORTAL', p_page => 'HOME')`; the portal alias is a named constant). The selected tile comes from FR-16 (the application of the last page opened), which is this application because the visit was just recorded; no parameter is added to the URL. Verified by AM-26; if it fails, an allow-listed request value is added (Q47). |
| **Search** (FR-05) | The shared `ptl-header.js` search, data from the existing Ajax callback `PTL_MENU_SEARCH` (fetched once on first focus, cached in memory), index = application, category, menu name; at most `SEARCH_MAX_RESULTS`, minimum `SEARCH_MIN_CHARS`; combobox/listbox pattern already built for the portal; results are `a` elements made with `createElement`/`textContent`; the link of a result is built from a URL template written in the markup by the server (`data-link-template`, made with `apex_page.get_url` and two placeholders replaced by the alias values from the JSON). Needs the application alias and page alias in the JSON: both are there. Spike AM-S6. |
| **User menu** (FR-08) | The same markup as the portal (name, designation, unit), entries **Reset menu preferences** and **Sign out**. Reset calls `PTL_RESET_MENU_PREF` through `apex.server.process`, then reloads the page, so the first-visit dialog shows at once (Q46). *Theme customizer*: hidden until Phase 05 (D-056). |
| **Customize menu** button (FR-19) | Header button with label (hidden under 760 px, icon stays), opens the dialog (5.5). |
| **Breadcrumb** (FR-23) | `get_breadcrumb_html(p_app_code, p_page_alias)`: `<nav aria-label="Breadcrumb"><ol>` Home (portal) > Application (its Dashboard) > Category (text) > Page name (`aria-current="page"`). Category and page come from `ptl_menu` by `APP_CODE` and page alias; for the Dashboard the category is omitted (wireframe); for a page that is not a menu (for example `CHANGE_PASSWORD`) the page title is used and the category is omitted. R3 inside the shell. A native APEX breadcrumb region per page is the alternative (Q48). |
| **Page title** | The wireframe shows one `h1` with the page name under the breadcrumb. The shell writes it so every page has one `h1` (Q49). |

### 5.7 Static files, security and quality rules
- No inline CSS or JS (server HTML is checked by grep and by the CSP report as in PO-44/PO-45). The strict CSP of D-062 is already set in `DEMO-FIN`/`DEMO-INV`; it is re-checked on the shell pages, including the `<dialog>` and the dropdowns.
- CSS and JS read data only from `data-` attributes and the Ajax callbacks; no `innerHTML`, no `eval`.
- Authorization on every page stays `ptl-has-app-access`; the shell shows only data of the signed-in user (the packages decide, D-048). The Ajax callbacks require the session and the application authorization.
- Fonts are the self-hosted Montserrat and Inter already in each application.
- Lighthouse and WCAG targets of D-059 apply to the shell pages: Accessibility 100, Best Practices 100, SEO 63 (the `noindex` audit only, D-058), Performance as high as APEX allows (record only, targets from the Phase 03 measurement). `prefers-reduced-motion`, visible focus, 44 px touch targets in the sidebar and rail, tooltips that also appear on keyboard focus (WCAG 1.4.13).

### 5.8 Carried item: the APEX "Skip to Main Content" link
Phase 03 hid APEX's link only on the landing page and the four sign-in pages (DEF-03-07, `blank` template) and wrote its own link in the R3 header. The `standard` template pages of `DEMO-FIN` and `DEMO-INV` still show APEX's link first and it does nothing. Phase 04 must make skipping work on every shell page. Plan:
1. Diagnose in spike AM-S2: read the rendered link, its `href`, the id it points to and whether that target exists and can take focus on the `standard` template; check the `<base href>` effect (Phase 03 already found that fragment links resolve against `<base>`, DEF-03-08), and which of the template or the application attributes writes the link.
2. If the shell uses `blank` (Q43): the shell's own skip link is the first tab stop (as in the portal), its target is `main` (or the first region of the page) with `tabindex="-1"`, and the link is handled by `ptl-header.js` (`focus()` on the target, no URL change) so it works even with `<base>`; APEX's own link is hidden by CSS as in DEF-03-07.
3. If the shell stays on `standard`: the APEX link is made to work by giving its target `tabindex="-1"` through the shell and the same small handler; the duplicate link is removed.
4. Pass rule (AM-44): the first Tab stop is a skip link; Enter moves keyboard focus into the main content (`document.activeElement` is the main landmark or its first heading), the URL and scroll position of the page stay valid, there is no second skip link, axe `bypass` rule passes, and Orca announces it.
Also in this step: the placeholder `HOME` static region text becomes plain text without markup tags.

### 5.9 Database addendum (tested in `database/tests/phase_04_db_tests.sql`)
Proposed, small, all in packages or `database/ddl/changes/` (D-035), follows CLAUDE.md section 5:
| Id | Object | Purpose |
|---|---|---|
| ADB-01 | `ptl_portal_pkg.get_menu_pref_json` gets a new item `scope` = `APP` (a row for this application), `ALL` (all-apps row) or `NONE` (never chosen); `isSet` stays for compatibility | Initial state of "use for all" in the Customize dialog. |
| ADB-02 | `ptl_portal_pkg.save_menu_pref` validates that position and display codes exist in the two lookup tables (named exception `e_invalid_menu_pref`, new error number in the -202xx range) | A forged Ajax call cannot save junk. |
| ADB-03 | New package `ptl_shell_ui_pkg`: header, menu, breadcrumb and dialog markup functions, a private shared builder with `ptl_portal_ui_pkg`, `get_current_page_info` for the breadcrumb (category and menu name for an app and page alias) | R3 markup of D-063. |
| ADB-04 | Two application processes in the master (`PTL_SAVE_MENU_PREF`, `PTL_RESET_MENU_PREF`) calling one package procedure each (a wrapper that reads the Ajax parameters and the user from `:APP_USER`, never from a parameter) | Ajax save and reset from any application. |
| ADB-05 | Optional (Q45): columns `description` (and `picture_code`) on `ptl_menu_position` and `ptl_menu_display` by a change script, texts seeded from the wireframe | Dialog texts come from data, not from the code. |
| ADB-06 | New parameter codes if needed: for example `SHELL_DASHBOARD_ICON` is a named constant instead; no new parameter is planned | Rule 3. |

## 6. Step list for the build
Each step is small and ends with a check. A step that fails is not left behind.

| Step | Work | Check |
|---|---|---|
| 0 | Answers to section 9 recorded as decisions D-071 onward; this README corrected | Decision log updated |
| 1 | Spikes AM-S1 to AM-S7 (section 7), each result written into 7.1; throw-away applications use ids outside 1100-1139 and are removed afterwards | Result table filled |
| 2 | Database: ADB-01, ADB-02 (and ADB-05 if accepted), `phase_04_db_tests.sql` for them; regression of phase 01 to 03 scripts | AM-01 to AM-08 |
| 3 | `ptl_shell_ui_pkg`: menu markup for all 9 combinations, breadcrumb, current-page info, dialog markup; escaping tests with hostile names | AM-06, AM-09 |
| 4 | Shared header: split `ptl-header.css/js` out of `portal.css/js`; the portal now loads them; portal regression (landing page unchanged) | AM-57 |
| 5 | `menu-layout.css/js`: the 3 positions, the 3 styles, dropdown behaviour, phone rules; `tools/build-assets.sh` extended (new files copied to the apps) | AM-14, AM-40 |
| 6 | Master: application processes `PTL_SAVE_MENU_PREF`, `PTL_RESET_MENU_PREF`; import master (`-id 1100`) | AM-23 (server part) |
| 7 | `DEMO-FIN`: shell region, application attributes (css, js, page template as decided), subscriptions; skip link fix (5.8); validate and import (`-id 1110`) | AM-10, AM-44 |
| 8 | Menu in FIN with default layout; Dashboard entry, categories and links; current-page highlight | AM-13, AM-28 |
| 9 | Dialog: first visit, Skip, Apply, per-app and all-apps saving, Customize, preview | AM-15 to AM-22 |
| 10 | Switcher, All apps, search, user menu, Reset, breadcrumb, page title | AM-24 to AM-30 |
| 11 | `DEMO-INV` (1112) the same way; check that nothing is FIN-specific | AM-10 to AM-31 for INV |
| 12 | Quality: axe on all states, CSP and console, keyboard, headers, Lighthouse, responsive screenshots, wireframe comparison | AM-40 to AM-52 |
| 13 | Browser run sheet written for the project lead (group B), results recorded in `test-results.md` | group B |
| 14 | Review checklist, README "as built", exit criteria, `docs/01-phase-plan.md` status, `docs/02-architecture.md` (in-application section), work log and decisions | AM-58 |

## 7. Spikes (done before the build)
All spikes use throw-away applications outside 1100-1139 and a temporary DEV user whose password is never printed (as in Phase 03); everything is removed afterwards and the counts are written in the result. A spike that fails does not stop the phase: the fallback is stated. Each result goes into 7.1.

| Id | Goal | Pass rule | If it fails |
|---|---|---|---|
| **AM-S1** Shell region on Page 0 | Can APEXlang 26.1 validate and import a **region on Page 0** (PL/SQL dynamic content calling a package function) that renders at the top of every page of the application, in the body slot, in order before the page's own regions, and not on the login and change-password pages (server condition)? | `apex validate` and `apex import` succeed; the region appears once on `HOME` and on a placeholder page; absent on `LOGIN` (9999) and `CHANGE_PASSWORD` (9998); `apex export` returns the same source. | One generated shell region on every page instead (more files, same content). |
| **AM-S2** Skip link | Find out why the APEX skip link shows first and does nothing on the `standard` template, and prove the fix of 5.8 on both a `standard` and a `blank` page. | Pass rule of AM-44 on both templates with Chrome (headless, `Tab` then `Enter`, `document.activeElement`) and the result noted for Orca (done by the project lead in the browser run). | Hide APEX's link by CSS and keep one working shell link (needs `blank`, Q43). |
| **AM-S3** Page template and two-column layout | Which built-in page template (`blank`, `minimal-no-navigation`, `standard` with template options) gives the wireframe shell: no UT header, no UT navigation and breadcrumb bar, full width like the portal, and a sidebar left or right of an unknown number of page regions (CSS grid with the sidebar spanning the rows, or sticky column) without wrapper markup and without `style=`. Also check that IG, forms and a modal dialog page still work on that template. | At 1280 and 360 px: sidebar left, sidebar right, top bar and rail show the wireframe layout with 1 and with 4 content regions; no sideways scroll; a modal dialog page opens and closes; no console error. | Fix a wrapper through the shell region (the shell region renders the page frame) or accept `standard` plus CSS that hides UT parts. |
| **AM-S4** Native navigation menu fit | Can a dynamic List with a built-in Universal Theme list template give per-user Top / Left / Right, the three styles and the category dropdown? Time box: 2 hours. | All 9 combinations from one list without changing the page template per user, with keyboard navigation and tooltips. (Expected to fail; recorded so that R3 is a documented decision, D-063.) | R3 `get_app_menu_html` (the planned route). |
| **AM-S5** Native `<dialog>` under APEX and CSP | Does `showModal()` from a static JS file work on a UT page under the strict CSP, with APEX's own focus handling, and can the first-visit dialog block Esc (`cancel` event) while Customize allows it? Does `apex.server.process` from the dialog save and reload without a console message? | CSP report empty; focus is trapped and returns to the opener; Esc rules as stated; axe 0 violations for the open dialog. | A dialog built as a hidden region with `role="dialog"` and a hand-made focus trap. |
| **AM-S6** Shared search and processes inside an application | Does a subscribed `PTL_MENU_SEARCH` work from `DEMO-FIN` (session, authorization, JSON), and can the shared JS build correct result links from the JSON and a server URL template (alias and page alias) that open the right page with the session? Do the two new application processes subscribe and run in the shells? | Search in FIN finds menus of other applications, Enter opens the first result, the link keeps the session; the save and reset callbacks run in FIN and INV after a master import and re-import of the shell; dictionary shows subscriptions in sync. | Return ready-made URLs in the JSON (`app_url` per menu) instead of a template. |
| **AM-S7** All apps selects this application | After opening a page in FIN, does the portal landing page open with FIN selected without any parameter (FR-16 and `record_page_visit`), also when the visit was recorded in the same second? | The FIN tile has `aria-current` and the FIN panel is visible in 5 of 5 tries for RAHUL. | Add an allow-listed request value `APP=<code>` read by `get_selected_app_code` (Q47). |

### 7.1 Spike results
_To be filled when the spikes are done._

## 8. Risks
| Id | Risk | Effect | Mitigation |
|---|---|---|---|
| R-1 | Page 0 region or a custom page template cannot be used in APEXlang 26.1 (Phase 03 PS-2 and PS-4 found similar limits) | Shell region has to be on every page | AM-S1, AM-S3 first; generator writes the region |
| R-2 | The top bar dropdown, the sidebar and the icon rail all in one CSS file become hard to keep correct (9 combinations, 2 languages of layout, 4 breakpoints) | Visual defects, slow reviews | Server renders only the markup of the chosen position; one test matrix (AM-14, AM-48); screenshots compared with the wireframe |
| R-3 | Accessibility of the icon-only rail and the top bar dropdowns (names, tooltips on focus, arrow keys, `aria-expanded`) | Lighthouse and axe below 100, WCAG fail | Real links with text in the DOM, disclosure pattern, axe on every state, Orca by the project lead |
| R-4 | The wireframe's `section#appv` shows the shell inside a demo that has no real Universal Theme page; Universal Theme CSS may fight the shell (spacing, header height, `.t-Body` grid) | Extra CSS overrides | AM-S3 picks the least intrusive template; the shell CSS is scoped under `.ptl-shell` |
| R-5 | `:has()`/grid support, `<dialog>` support | Old browsers | Targets are current Chrome, Edge, Firefox, Safari; stated in the README |
| R-6 | The shared header split changes the portal, which is closed | Regression of Phase 03 | Portal regression subset (AM-57), version bump, the Phase 03 tests PO-20, 22, 25, 42, 44, 45 re-run |
| R-7 | Subscriptions: a master change reaches the shells only after regenerating and importing them (D-029); import without `-id` creates stray applications (seen in Phase 03) | Out-of-sync shells, stray applications | Import order and `-id` written in the README and the run sheet; dictionary check `subscription_needs_refresh` |
| R-8 | "Use for all" deletes per-app rows (wireframe behaviour) | User surprise | Documented known limit; only if the client asks, a separate decision |
| R-9 | A user without a preference who is on a phone sees a dialog that is hard to use | Poor first impression | Dialog layout at 360 px tested (AM-48); phone verification is Phase 06 |
| R-10 | Time: header split + shell + dialog + two templates is more than Phase 03's landing page layout | Phase overrun | Spikes first; shell for FIN complete before INV; Lighthouse and wireframe comparison last |
| R-11 | Menu items whose page does not exist in a shell (28 applications do not exist, D-054) | Error page after click | Only FIN and INV in DEV demos; Phase 07 removes the limit |

## 9. Open questions for the project lead
Numbering continues after Q40 of Phase 03. Each has a recommended answer; none is final until answered and written as a decision.

| Id | Question | Recommendation |
|---|---|---|
| Q41 | The phase plan says "customize dialog page in the master application". A modal page cannot be subscribed and would leave the application. Build the dialog as a native `<dialog>` inside the shell markup instead (5.5)? | **Yes.** Same dialog in every application, no page copy, native accessibility. The plan wording is corrected. |
| Q42 | Menu route: try the native navigation list for at most 2 hours (AM-S4) and then use R3 package markup if it cannot give 9 combinations from one list? | **Yes**, R3 expected. The spike makes the decision documented. |
| Q43 | Page template for business application pages: the built-in `blank` with the PTL shell (as the portal, D-065), instead of `standard` with Universal Theme's header and navigation? AM-S3 confirms. | **`blank`**, so the portal and the applications have one header and the skip link is under our control. |
| Q44 | Where does the shell sit: one region on Page 0 of each application (copied by the generator), fallback the same region on every page? | **Yes**, region on Page 0 (AM-S1). |
| Q45 | Dialog texts ("Menu bar under the header", "Easier to scan", ...) and the small pictures: add `description` columns to `ptl_menu_position` and `ptl_menu_display` by a change script (D-035), or keep the texts as named constants in the package? | **Columns**, so texts and later positions are data (rule 3). |
| Q46 | "Reset menu preferences" inside an application: reload at once so the first-visit dialog shows now, or only a message "You will be asked again" (as in the wireframe, which has no app open at that moment)? | **Reload and ask now**, with a short message line before the dialog. |
| Q47 | "All apps" returns to the portal with this application selected. Rely on FR-16 (last page opened) with no URL parameter, and add an allow-listed `APP` request only if AM-S7 fails? | **Yes.** No data in the URL unless needed. |
| Q48 | Breadcrumb: package markup in the shell (5.6, also gives the page `h1`), or a native APEX breadcrumb region on each page? | **Package markup**: one place, data from `ptl_menu`, no region on every page. |
| Q49 | The shell writes the one `h1` page title under the breadcrumb (wireframe `.ph h1`), and page-specific buttons are added by pages later (Phase 07)? | **Yes**, one `h1` per page and the page's own region adds buttons. |
| Q50 | Static file plan: new `ptl-header.<v>` shared with the portal, new `menu-layout.<v>`, version bump of all files (1.3.0 proposed), portal regression re-run? | **Yes.** It is the shared header of D-057. |
| Q51 | Scope of search inside an application: all of the user's applications as in the wireframe (placeholder "Search menus"), not only the current application? | **All applications**, as in the wireframe and FR-05. |
| Q52 | Phone: build the wireframe's responsive CSS of the shell now and verify only "no sideways scroll" (Phase 06 does the full phone check), as in Phase 03? | **Yes.** |

## 10. Exit criteria (from the phase plan, made testable)
- [ ] Questions Q41 to Q52 answered and recorded as decisions
- [ ] Spikes AM-S1 to AM-S7 done and written into 7.1
- [ ] Database addendum installed; `phase_04_db_tests.sql` and the Phase 01 to 03 regression scripts pass
- [ ] All 3 positions x 3 styles work in `DEMO-FIN` and `DEMO-INV` (AM-14, AM-48, AM-51)
- [ ] First-visit dialog appears once, Skip and Apply work, "use for all" works both ways, Customize reopens it (AM-15 to AM-22)
- [ ] Header items work in both applications: All apps, switcher, menu, breadcrumb, search, user menu (AM-24 to AM-31)
- [ ] The skip link works on every shell page (AM-44); the placeholder pages show no duplicate skip link
- [ ] No inline CSS or JS, no CSP violation, no console error (AM-45, AM-46)
- [ ] axe 0 violations in every state; Lighthouse Accessibility 100, Best Practices 100, SEO 63 (noindex only) on a FIN and an INV page (AM-40, AM-41); keyboard and Orca checks passed (AM-42, AM-43)
- [ ] Portal regression passed after the header split (AM-57)
- [ ] README "as built", test results, review checklist signed (AM-58), work log and decision log complete

## 11. Known limits (planned)
- The notifications button stays inert (D-055); the theme customizer entry is not built (D-056).
- Real phone verification is Phase 06; the Dashboard content of each application is Phase 07.
- 28 of 30 applications do not exist; their switcher entries and menu links end on an APEX error page in DEV (D-054).
- Choosing "use for all" removes per-application choices (wireframe behaviour).
- The shell targets current versions of Chrome, Edge, Firefox and Safari (`<dialog>`, `:has()` if used).

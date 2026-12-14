# Change requests

Changes to the approved wireframe or to a closed phase that come from the project lead, the manager or the client. Each has an id, an owner and a decision.
A change request does not change code until its status is **Confirmed**; the decision then goes into `docs/decision-log.md`.

| Id | Date | From | Title | Status | Planned |
|---|---|---|---|---|---|
| CR-07 | 2026-12-12 | Project lead | Phase D: the theme picker previews and saves only on Apply; APEX Universal Theme styles and the user's own themes as choices; a default theme per application with an App Admin switch for the user's choice | **CONFIRMED and BUILT 2026-12-12 (D-167, D-168, D-169)** | Phase D (after Phase C) |
| CR-09 | 2026-12-14 | Project lead | Phase 6: Health check page (System group) with Mark as known, Dashboard health tile; a new application only through Register application (or `add_repo_app` for repository applications) - the console no longer creates an application on any other screen | **CONFIRMED and BUILT 2026-12-14 (D-177)**; not tested yet (development only) | Phase 6 |
| CR-08 | 2026-12-14 | Project lead | Phase 4: application registration with a status model; new applications only through Register application; the application form becomes the application page with its status actions | **CONFIRMED and BUILT 2026-12-14 (D-170, D-171, D-172)** | Phase 4 (after Phase D) |
| CR-05 | 2026-12-12 | Project lead | Small fix 1: multi-select Combobox (chips) instead of the shuttles on the role and user forms of the Admin Console | **CONFIRMED and BUILT 2026-12-12**; tested by the project lead in the browser | Small fix after Phase A |
| CR-06 | 2026-12-12 | Project lead | Phase C: application access in two levels (App Admin / App User) by direct grant besides the legacy roles; User app access screen; App Admin scope in the Admin Console (Users of my app); Admin Console tile also for App Admins. Changes the closed module-v1 Admin Console and the access rule of the portal (D-166) | **CONFIRMED and BUILT 2026-12-12**; to be tested by the project lead in the browser | Phase C |
| CR-04 | 2026-12-12 | Project lead | Phase A: Admin Console menu in groups; one sign-in background picture per layout (also on phones) | **CONFIRMED and BUILT 2026-12-12 (D-164, D-165)**; tested by the project lead in the browser | Phase A (after module-v2b) |
| CR-03 | 2026-12-04 | Project lead | After sign-in, open the page the user asked for (deep linking), safely | **CONFIRMED 2026-12-04 (D-118); BUILT 2026-12-10 in module-v2 PART D (D-158)**: starter `deepLinking: true`, copied to every business application; `check_access.js` part 4 expects the requested page | Phase 04 |
| CR-02 | 2026-12-04 | Project lead | Ready-made themes with Light and Dark mode, chosen by the user | **RECORDED 2026-12-04 (D-113); ownership clarified 2026-12-07 (D-137).** Q-CR02-1 (the "Original wireframe" colours) answered the same day, see below | User-facing theme switcher only for this demo task |
| CR-01 | 2026-12-03 | Manager (via the project lead) | The portal landing page scrolls too much | **CLOSED 2026-12-04, review PASS (D-112)**: built, tested and checked in real Chrome (`docs/phases/cr-01-one-screen-landing/`, T01 to T12) | One small step after Phase 03b and before Phase 03c (about 1 day) |

## CR-01 - Landing page scrolls too much

### Request and decision
The manager finds that the portal landing page scrolls too much. **Decision of the project lead, 2026-12-03 (D-100):** the target is a **1366x768 laptop screen (browser viewport about 650 px high)**. The landing page fits in one screen with **no page scroll**; the top band is compact; **Quick access and Menus each scroll inside their own area**; **1920x1080 also fits with no page scroll**; phone layout (and the stacked layout below 960 px) unchanged. This is a **change from the approved wireframe** (`docs/reference/wireframe-dcm-erp-landing.html`, landing part) and touches FR-09, FR-10, FR-12 and FR-13 to FR-15 as drawn there. The wireframe file itself stays as the original reference.

### Measurement (2026-12-03, no CSS changed)
Method: headless Chrome 158 (puppeteer-core), signed in to the DEV portal with temporary users `ZZCR1_RAHUL`, `ZZCR1_PRIYA`, `ZZCR1_AMIT` (roles copied from RAHUL, PRIYA, AMIT; one random password, never printed or stored in the repository; users, their activity rows and the script and password file removed afterwards: 4 users, 0 temporary users, 0 invalid objects). The page height is the bottom of the lowest region plus its 40 px bottom margin. RAHUL and AMIT opened 8 different pages first (the first page after sign-in plus the default `RECENT_PAGE_COUNT` of 7 recent pages); PRIYA had no history. Browser chrome (tabs, address bar, taskbar) takes about 120 px, so the viewport of a 768 px high screen is about 650 px; both are shown.

**Page height (px) of the landing page**
| User | Applications | History | Page height |
|---|---|---|---|
| RAHUL | 10 | 8 visits | **1107** |
| AMIT | 20 | 8 visits | **1136** |
| PRIYA | 5 | none | **877** |

**Overflow = pixels scrolled beyond one screen (0 = fits)**
| User | 1366x768 | 1366x650 (768 screen) | 1440x900 | 1440x780 (900 screen) | 1920x1080 | 1920x950 (1080 screen) |
|---|---|---|---|---|---|---|
| RAHUL (10 apps, history) | 339 | 457 | 207 | 327 | 27 | 157 |
| AMIT (20 apps, history) | 368 | 486 | 236 | 356 | 56 | 186 |
| PRIYA (5 apps, no history) | 109 | 227 | 0 | 97 | 0 | 0 |
So **today the page fits in one screen only for a user without history on a tall screen**; every user with history scrolls on every tested size, including 1920x1080 (27 to 56 px).

### Which region causes the height
Region heights (px) at 1366 wide; the columns start at y = 377 for every user:
| Region | Height | Notes |
|---|---|---|
| Header | 58 | sticky |
| Greeting and counts | 100 | greeting 37, stat block 49, spacing |
| My applications (strip) | 203 | tile 140, track 144, heading 20; **the same for 5, 10 and 20 applications** (the strip scrolls sideways), so the number of applications does not change the height |
| Gaps above the columns | 16 | |
| **Quick access** (left column, 360 px wide) | **301 empty, 690 (RAHUL), 719 (AMIT)** | Continue card plus Recent pages (7 rows) plus Most used (5 rows); this is the **tallest region and decides the page height for every real user** |
| **Menus panel** (right column) | **460 for every application** | CSS `.mp{min-height:460px}`; the real content is about 350 px (header 81 to 101, grid 232 to 248), so the panel is padded to 460; all 10 and 20 panels measured were exactly 460, none taller |
| Bottom margin | 40 | |
Causes in order of effect: (1) **Quick access list** (690 to 719 px with history), (2) the **top band** greeting plus strip (303 px plus gaps, 49% of a 768 px viewport and 58% of a 650 px viewport) which leaves only 391 px (768) or 273 px (650) for the columns, (3) the **460 px minimum height** of the Menus panel (110 px more than its content).

### Approach (decided in outline; details are the task list of the CR-01 step; no CSS has been changed yet)
Design budget (viewport about 650 px): header 58 + a compact top band of at most about 190 px (greeting on one line about 48 px; strip about 120 px with a smaller tile) + gaps leaves about 380 px at a 650 px viewport and about 500 px at 768 px for the columns.
1. **Page fits the viewport** on screens of 961 px width and more and 600 px height and more: `main` uses the viewport height (`100dvh` minus the 58 px header) with the page itself not scrolling; below that the page scrolls as today, so the **phone layout and the 960 px stacked layout are unchanged**.
2. **Menus panel and Quick access scroll inside their own area** (internal scrolling regions with a visible focus ring and `tabindex="0"` plus an accessible name so keyboard users can scroll them); the 460 px minimum height is removed.
3. **Compact top band:** greeting and counts on one row; strip tiles about 104 px high; the strip stays a horizontal scroller.
4. Quick access keeps its 7 recent rows but scrolls inside its own area (decision of the project lead); `RECENT_PAGE_COUNT` stays a parameter.
5. Wireframe and spec: the wireframe stays the approved visual reference; the change is recorded as a decision after confirmation and noted in `docs/05-functional-spec.md` (FR-10, FR-12) and in the Phase 03 README as a later change.
Risks: nested scrolling is an accessibility cost (WCAG 2.1.1 keyboard, 1.4.10 reflow, 1.4.4 resize): at 200% zoom or on narrow windows the layout falls back to a normal scrolling page (the media query above); Lighthouse and axe must stay 100.

### As built (2026-12-04, D-111; measured numbers in `docs/phases/cr-01-one-screen-landing/test-results.md`, Run C1)
- **Fit mode** is one media query, `min-width: 961px` and `min-height: 600px`; below it the page is the page it was before (phones, the stacked layout below 961 px, 200% zoom on a laptop, low windows).
- In fit mode the page does not scroll: **overflow 0 in all 60 measured cells** (3 users, with and without history, 10 windows: 1366x650, 1366x768, 1366x620, 1440x780, 1440x900, 1536x730, 1280x600, 1920x950, 1920x1080, 1024x768). Before: 56 to 566 px of overflow with history.
- Top band: greeting 56 px, strip 126 px (tile 104 px), together at most 182 px (was 303 px). Quick access and Menus fill the rest (508 px each at 1366x768) and scroll inside themselves: the smallest scroll areas over all cells are 338 px (Quick access) and 256 px (Menus list); the 460 px minimum height is gone in fit mode.
- Both scroll areas are focusable and named (`tabindex="0"`, "Menus of <application>"), have a 2 px focus ring and scroll with PageDown; `RECENT_PAGE_COUNT` stays 7.
- Stacked layout at 360, 400 and 768 px wide equals the baseline (18 of 18 comparisons within 4 px). A 1024 px wide window is in fit mode (no page scroll at 1024x768).
- Quality unchanged: axe 0 violations in 7 states, CSP 0, console 0, Lighthouse Accessibility 100, Best Practices 100, SEO 63 (only `is-crawlable`).
- Files: `core/assets/css/portal.css`, `core/assets/js/portal.js`, `core/database/packages/ptl_portal_ui_pkg.pkb` (three attributes), static files version 1.4.0 in the four applications.
- Closed 2026-12-04: the project lead checked it in real Chrome on a 1366x768 laptop and at 1920x1080 (RAHUL, AMIT, DCM_ADMIN, keyboard, 200% zoom, 360 px, console clean, acceptable to the manager); review PASS (D-112).

### Planned step (after 03b, before 03c and Phase 04; about 1 day)
| Step | Work |
|---|---|
| 1 | Decision is made (D-100); write the CR-01 task list (`docs/phases/cr-01-one-screen-landing/tasks.md`) when Phase 03b closes |
| 2 | `portal.css` (and `portal.js` only if needed for the scroll regions); static files version bump; rebuild |
| 3 | Re-measure with the method above for the three users at the six sizes: page height equals the viewport (overflow 0) at 1366x650, 1366x768, 1440x780, 1440x900, 1920x950 and 1920x1080 for RAHUL, PRIYA and AMIT with and without history; the two regions scroll inside; 360, 400, 768, 1024 px unchanged |
| 4 | axe 0 violations, CSP clean, Lighthouse Accessibility 100 and Best Practices 100, keyboard reach of the two scroll regions, 200% zoom; project lead looks in real Chrome |

## CR-04 - Grouped Admin Console menu and one sign-in picture per layout

### Request (project lead, 2026-12-12, Phase A)
Changes the closed module-v2b work (D-160): the Admin Console side navigation is grouped in five groups with links by page
alias, and every sign-in layout gets its own background picture with a placement designed for it, shown on phones too.

### Built (2026-12-12)
- Upgrade `0013_signin_background_per_layout.sql` (core 1.6.0), `ptl_brand_pkg`, `ptl_admin_pkg`, view
  `ptl_admin_signin_layout_v`, `ptl-login.css` and `ptl-admin.css` (assets 1.8.0), console pages 11 and 12, list
  "Admin Console Menu". Details in D-164 and D-165 and in `docs/work-log.md` (2026-12-12, Phase A).
- Tests: by the project lead in the browser (the brief excluded automated tests for this step).

## CR-03 - Deep linking after sign-in

### Request (project lead, 2026-12-04)
After sign-in, open the page the user asked for (a bookmark, a link in a mail), **safely**: only a page inside the same
application, and only when the signed-in user is authorized for that application and page; otherwise the application's home.

### What was found (Phase 03c T03, 2026-12-04)
Deep linking is **disabled** in every application (`deepLinking`, the APEX default; no source sets it). Today a menu page opened
without a session asks for sign-in and then shows the application's **home** page, not the page that was asked for. Nothing in the
functional spec requires more; the Phase 03c tests (`tools/test/check_access.js` part 4) expect this behaviour.

### Placement and notes for the design (Phase 04)
- Built in Phase 04 (application menu shell), in the master and therefore in the starter and every business application.
- Enable deep linking per application, or keep the target page in the session at the redirect to sign-in and send the user there
  after sign-in; the target is an application page alias of the **same** application, never a URL from the request (no open
  redirect), checked against the page's authorization and the user's access from `ptl_` tables; a refused or unknown target
  falls back to home without saying why.
- Works together with the session fixation guard of D-115 (a deep link never continues a signed-in session of another user).
- Tests: allowed page opens, refused page goes home, a page of another application or an external URL is ignored, CSP clean.

### Built (module-v2 PART D, 2026-12-10, D-158)
- APEX deep linking is enabled in `PTL-STARTER` (`security { deepLinking: true }`) and reaches every business application through
  `sync_apps.py`. APEX keeps only a page of the **same** application (an application page URL, no free redirect target), so there is
  no open redirect; the session fixation guard of D-115 is unchanged.
- **Deviation:** a deep link into an application the user may not use is not sent to home. The user gets the application's
  authorization refusal (the same text as any other refused access, nothing of the application is shown). Reason: APEX runs the
  application authorization before any page, and the refusal is already the tested behaviour of the access matrix.
- Tests (`tools/test/check_access.js` part 4): for every business application with a menu page, sign-in through the deep link lands
  on the requested page; a user without access to the application is refused. CSP: the Lighthouse and CSP steps of suite R are unchanged.

## CR-02 - Ready-made themes with Light and Dark mode

### Request (project lead, 2026-12-04; standard approach, decided)
1. **Eight ready-made themes, each with a Light and a Dark variant (16 variants):** DCM (the current colours of dcmshriram.com and the logo handling), Original wireframe (the colours of the very first wireframe, before the DCM colours and logo were applied), Slate (neutral grey), Ocean (blue), Forest (green), Royal (purple), Sunset (orange), High contrast (accessibility).
2. **Who chooses (like APEX end-user theme styles):** the administrator sets the **company default theme and default mode** and the **list of themes users may pick**. Each user picks a theme from that list and a mode **Light / Dark / System** (System follows the operating system). The choice is saved per user (`ptl_user_pref`) and applies to the portal and every application.
3. **Switcher** in the header user menu (portal, and the in-app header from Phase 04). A selection applies immediately without a page reload and is kept at the next sign-in. No flash of the wrong theme on page load. Content-Security-Policy clean: no inline style or script.
4. **Ownership:** the eight shipped themes are core reference data (a core upgrade may update them). A theme that a client creates or edits in the customizer is client configuration and is never overwritten by an upgrade. The Phase 05 customizer stays: an administrator copies a ready theme and adjusts its 26 tokens, logo and company name.
5. **Quality:** every theme in both modes passes WCAG AA contrast for text, links, focus ring and buttons (automated check); in Dark mode the logo uses the white plate option automatically when needed; axe 0 and Lighthouse Accessibility 100 in every theme; status colours stay readable.
6. **Feature switch** `THEME_SWITCHER` in `ptl_feature` (on by default), so a client can lock everyone to the company theme.

### Placement
| Phase | Work |
|---|---|
| 03c (now) | Only the switch: `THEME_SWITCHER` is seeded in `ptl_feature` (T15), default on, and recorded in T20 (enforced when the switcher is built, like `THEME_CUSTOMIZER`). **Nothing else of CR-02 is built in 03c.** |
| 04 | The in-app header user menu **reserves the entry** "Theme and mode" (hidden or disabled, no logic, no data), so Phase 05 only fills it. |
| 05 | Built as part of the Admin Console theme module: data model (theme, variant, tokens), shipped theme seed (16 variants), admin settings (default theme, default mode, allowed list), user switcher (portal and in-app header), per-user preference, contrast check, tests, guide. |

### Design notes (for Phase 05; to be confirmed there)
- **Data:** `ptl_theme`, `ptl_theme_variant` and per-variant token values. Core owns the seven generic shipped themes; client-specific themes are supplied from the client's `clients/<code>/` files. Company default theme and mode are configuration parameters. User theme/mode choices are stored in the additive `ptl_user_theme_pref` table (D-138), separate from menu layout preferences.
- **No flash, no inline code:** the served theme css (today `PTL_THEME_CSS`) emits one block per variant keyed by `html[data-ptl-theme="<code>"][data-ptl-mode="light|dark"]`; a small external script file loaded in the `<head>` before the first paint sets the two attributes (from a first-party cookie or the saved preference rendered as data attributes; System uses `prefers-color-scheme`). Selecting applies by changing the two attributes and saving by an application process; no reload, no `style` attribute.
- **Contrast check:** extends check C-09's contrast tool (`check_contrast.py`) to all 16 variants: text on surface, links, focus ring (3:1), primary and secondary buttons, the logo badge, status colours as markers.
- **Sign-in page** (no user yet): company default theme and default mode (System allowed).

### Ownership clarification (2026-12-07; D-137)
To preserve the core/client boundary, the DCM theme and its DCM palette are client-owned data under `clients/dcm/`. Core ships seven generic themes: Original wireframe, Slate, Ocean, Forest, Royal, Sunset and High contrast. The DCM deployment offers those seven plus its DCM theme, for eight choices total. Core defaults remain neutral; DCM-specific company defaults are configured by the client seed. The generic shipped palette values are permitted only in the dedicated core theme-reference data and checker files; C-09 still rejects client names and client-specific colours in `core/`.

For this user-facing demo slice, no Admin Console, customizer or editable allowed-theme list is included; all active themes are available. The project lead's choice of a separate per-user table (D-138) supersedes the earlier `ptl_user_pref` wording above. The implementation uses additive theme tables so both generic core themes and client-provided themes can be loaded without core code referencing client objects.

### Original wireframe colours: what was found
- `docs/reference/wireframe-dcm-erp-landing.html` exists in two versions in git (`06cabbf` Phase 00, `f94fb41` Phase 01). **Both already use the DCM colours** as their defaults (`--hd #1c1f24`, brand blue `#0090c9`, text `#383838`, line `#d9d9d9`; the work log of 2026-12-02 says they were taken from www.dcmshriram.com when the wireframe was built). No earlier version of the wireframe, no other colour document and no decision-log entry with a pre-DCM palette exists in the repository, `docs/reference/` or the working tree.
- What the wireframe does contain: its theme customizer presets, six palettes (the DCM default; "DCM blue header"; "White header"; "Agri green" header `#1e5631`, accent `#2a7a3f`, background `#f4f6f2`; "Corporate grey" header `#2b2f36`; "Night" (dark) background `#0f1620`, surface `#17212c`, text `#e6edf3`, accent `#4cc3f0`). They are good starting points for Forest, Slate and the dark variants, but they are **not** a pre-DCM palette.
- **Q-CR02-1 answered (project lead, 2026-12-04):** the first wireframe version of the earliest planning chat, before the DCM colours were applied, had **10 tokens with light and dark values** (CSS `light-dark()`). They are the **source of the "Original wireframe" theme**:

| Token | Light | Dark |
|---|---|---|
| `--bg` | `#f4f3ef` | `#111614` |
| `--surf` | `#ffffff` | `#1a201e` |
| `--surf2` | `#f8f7f4` | `#161b19` |
| `--ink` | `#1b1f1d` | `#e8ecea` |
| `--mute` | `#5d6661` | `#9ba6a1` |
| `--line` | `#e2e0da` | `#2b3431` |
| `--hd` | `#0f3d36` | `#0b2a25` |
| `--acc` | `#0f6b5c` | `#5fd0b5` |
| `--accbg` | `#e3f1ec` | `#183832` |
| `--hot` | `#e8553d` | `#e8553d` |

- **Phase 05 rule for this theme:** the remaining tokens of the 26 (buttons and their text, secondary button, logo badge and its text, icons, bars, menu bar and its text, table header, Continue card and its text, header text, status colours `ok` / `warn` / `bad`) are **derived from these ten values**; every pair is checked for AA contrast; a value is adjusted **only where the contrast check fails**, and **each adjustment is recorded** (token, derived value, adjusted value, ratio before and after) in the Phase 05 test results.
- **Forest vs Original wireframe:** the Original wireframe theme is already teal-green, so **Forest is based on the wireframe customizer's "Agri green" preset** (header `#1e5631`, accent `#2a7a3f`, icon and bar `#3c9a52`, background `#f4f6f2`, line `#dde5dc`, accent background `#e6f2e8`, table header `#eef5ef`), a clearly different green. Where useful, the **dark variants are based on the wireframe's "Night" preset** (background `#0f1620`, surface `#17212c`, soft panel `#1c2835`, text `#e6edf3`, secondary text `#93a4b3`, line `#2a3846`, header `#0b121a`, accent `#4cc3f0`, accent background `#123247`, status `#4cc38a` / `#f0b44c` / `#f2836f`); each theme keeps its own hue. Every dark variant is contrast-checked like the rest.
- No open question remains for CR-02.

### Project lead palette revision (2026-12-07; D-141, superseded by D-142)

This decision was superseded by D-142. The original D-141 scope was a three-theme DCM catalogue: DCM, Original Wireframe,
and Stormy Teal, each in Light and Dark mode.

### Project lead palette expansion (2026-12-07; D-142)

For the DCM demo, retain DCM and Original Wireframe and offer all 11 three-colour palettes supplied by the project lead:
Stormy Teal (`#006d77`, `#83c5be`, `#edf6f9`), Ivory Ember (`#f6f7eb`, `#e94f37`, `#393e41`), Pop Spectrum
(`#fe218b`, `#fed700`, `#21b0fe`), Peach Indigo (`#f4f1de`, `#e07a5f`, `#3d405b`), Desert Slate
(`#dd6e42`, `#e8dab2`, `#4f6d7a`), Coral Current (`#ef767a`, `#456990`, `#49beaa`), Pacific Ember
(`#f18f01`, `#048ba8`, `#2e4057`), Indigo Amber (`#3d348b`, `#7678ed`, `#f7b801`), Bubblegum Aqua
(`#ff6978`, `#fffcf9`, `#b1ede8`), Dusk Apricot (`#485696`, `#e7e7e7`, `#f9c784`), and Parchment Coral
(`#f2efea`, `#fc7753`, `#66d7d1`). All 13 choices have Light and Dark variants; DCM / Light remains the company default.

The three colour values are client-owned source data under `clients/dcm/`; all 26 semantic tokens are derived for each
mode, with contrast adjustments recorded in the generated data. The client allow-list migration changes only the exact
previous default list and preserves deliberate custom configuration. Do not remove any core reference rows. This expands
the picker only; no theme customizer or Admin Console is included. The project lead later authorized a DEV data-only
deployment under D-143; the browser test is still pending.

### module-v1 theme set (2026-12-09; D-147, supersedes the D-142 expansion)

The project lead's module-v1 brief replaces the 13-choice picker with exactly 7 themes, each with Light and Dark: DCM,
Original wireframe, Midnight Indigo (`#1E1B4B`, `#6366F1`, `#EEF2FF`), Mocha Mousse (`#3B2A20`, `#A47864`, `#F7F1EC`),
Crimson Charcoal (`#1F2937`, `#BE123C`, `#FFF1F2`), Navy & Gold (`#0F172A`, `#CA8A04`, `#F8FAFC`) and Olive Sage
(`#2F3A23`, `#6B7F3A`, `#F4F7EE`). The five new ones are shipped core themes (read-only, upgrade 0008); the 11 D-142
palettes and Stormy Teal are removed from DCM; users who had chosen a removed theme fall back to the company default
(their mode is kept). Every Universal Theme component follows the theme (`ptl-ut` static file), the switcher (Theme and
Mode Light/Dark/System) applies at once in the portal and every application. The Admin Console part of CR-02 (customizer,
enable/disable, client themes) follows in module-v1 STEP 5.

### module-v1 Admin Console (2026-12-09; D-148 to D-152, brings Phase 05 forward)

The project lead's module-v1 brief brings the Admin Console of Phase 05 forward: core application `PTL-ADMIN`
(ERP administrators only, tile on the portal) with branding, themes and the wireframe's theme customizer (closes the
Admin Console part of CR-02), applications, menus with sync from APEX, categories, roles and access, users, parameters,
feature switches, hooks (with check C-08, moved from 03c) and the change log viewer. Two additions to the wireframe:
an application or menu may be registered before its APEX application or page exists and then opens a portal "Coming
soon" page (D-150); the menu "Reset menu preferences" and the header search follow feature switches. Details:
`docs/phases/module-v1/README.md` (STEP 5) and `core/docs/admin-guide.md`.

## CR-07 - Theme picker with preview and Apply, APEX styles, own themes, three levels

### Request and decision
The project lead's Phase D brief (2026-12-12) changes the theme switcher of CR-02 (D-147), which applied and saved a choice at once:
- the switcher becomes a drawer: a theme card only previews; **Apply** saves; Cancel, Esc and close restore the look the page had;
- besides the TIPL themes it offers the **APEX Universal Theme styles** of the instance (D-167) and the user's **own themes** made from four
  colours with a contrast check (D-168);
- an application can have its **own default theme** and can fix it for its users (Admin Console, My applications, App settings; D-169).

### What changed
Upgrade 0015 (core 1.8.0): `ptl_user_theme_pref` gets `apex_style_code` and `custom_theme_code`; new tables `ptl_user_custom_theme` and
`ptl_app_theme`; parameters `THEME_USER_CHOICE_ALLOWED` and `THEME_CUSTOM_MAX`. `ptl_theme_pkg` resolves the three levels; the core static
files are version 1.9.0 (theme drawer, boot script, `ptl-ut.css`), the console files 1.10.0. New application processes PTL_THEME_CUSTOM and
PTL_THEME_STYLE in the master, subscribed by the portal, the starter (and so the console and every business application).

## CR-08 - Application registration and status model

### Request and decision
The project lead's Phase 4 (B1) brief (2026-12-14, rules agreed 2026-12-12): only the Module Admin registers applications; no application reaches
the portal without registration; an application in set-up is seen only by its admins; the schema ERP_<NAME> is planned now and created in phase 7.

### What changed
- Upgrade 0016 (core 1.9.0): `ptl_app` gets `lifecycle_code`, virtual `status_code`, `status_message`, `apex_app_id`, `schema_name`,
  `registered_by/on`, `live_by/on`; trigger `ptl_app_status_biu`; parameter APP_ID_RANGE. No existing row changed (D-170).
- New package `ptl_registry_pkg` (status constants, planning, registration, status actions, phase 7 stub). `ptl_access_pkg.has_app_access`
  applies the status; tiles and switcher show In setup; the landing page shows a set-up banner to admins of applications in set-up.
- Admin Console (assets 1.12.0): new page 32 Register application (group Applications); page 30 shows status, App ID, schema, App Admins,
  users, registered on, next step and a status filter, and its button "Register application" replaces "Add application"; page 31 changes from
  a modal dialog to a normal page with a Status card (badge, next step, App ID, schema) and the actions Go live, Enable, Retry setup, Disable,
  Archive, Users of this app, App settings; Save is offered only for an existing application, Active only for a live or disabled one.
  `ptl_admin_pkg.save_app` itself still creates rows (used by the existing admin tests and tools).
- Core static files 1.10.0 (badge and banner in `portal.css` and `ptl-shell.css`); the 13 DCM applications synced and imported.

### Note 2026-12-14 - Phase 7 step 2b (D-175)
Within the confirmed scope of CR-08 (phase 7 puts the schema creation and the starter copy into `provision_app`): page 32 "Create
automatically" now creates the schema and installs the application while the request runs (progress panel); page 31 gets a Schema card,
Retry setup also for a REGISTERED row and the action Remove application; new modal page 34 Remove application (typed name, only for an
application that never went live). Page 82: view icon on read-only rows. No change to the wireframe.

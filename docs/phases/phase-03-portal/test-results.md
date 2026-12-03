# Phase 03 - Test results

Add one section per test run. Never edit a past run; add a new one.

## Run 1

| Item | Value |
|---|---|
| Date | YYYY-MM-DD |
| Tester | |
| Environment | DEV / TEST / PROD, browser, device |
| Build | commit id or install date |

| Id | Result (PASS / FAIL / BLOCKED) | Notes |
|---|---|---|
| XX-01 | | |

### Defects

| Defect | Test | Description | Fix | Retest result |
|---|---|---|---|---|

## Run 1 - Build and checks without a browser, 2026-12-03

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent) for the project lead. Headless Chrome (puppeteer-core) signed in with a temporary DEV user `ZZPORTAL` (role ERP_ADMIN, random password never printed, user and its 27 rows removed afterwards: 4 users, 27 activity rows, 2 error rows, 0 invalid objects). No project-lead browser test yet. |
| Environment | DEV, APEX 26.1.5. Applications 1100, 1101, 1110, 1112 as imported in this run. |
| Not covered | Everything that needs eyes or a real browser session of the project lead: visual comparison, keyboard-only walk, screen reader, real Lighthouse performance, touch. |

### Database (auto)
| Script | Result |
|---|---|
| `database/install/install_phase_03_db.sql` | Installed; second run merged/updated 0 rows (re-runnable); 0 invalid objects. |
| `database/tests/phase_03_db_tests.sql` | **26 of 26 PASS** (PO-01a to e, PO-02a to c, PO-03a, PO-04a, PO-05a to i, PO-06, PO-18a, b). |
| `phase_02_db_tests.sql` (regression) | **48 of 48 PASS** |
| `phase_01_tests.sql` (regression) | **24 of 24 PASS** |

Defects found and fixed on the way (all in my own new code or test, none in earlier phases): `put` failed on a null text (ORA-06502); the first version of PO-05g committed its test data because `apex_session.create_session` commits (three rows changed for a few minutes, restored by hand, test reordered); `dbms_session.reset_package` clears the SQLcl output buffer (test prints at the end); the menu search index used the icon span as menu name; `portal.css` let the Universal Theme wrapper widen the page to 1392 px; `.dcm-portal` Continue card contrast; the placeholder build option defaulted to Exclude (pages 404); the sign-out process made a 404 (replaced by `&LOGOUT_URL.`); the app colour css process was not subscribed in the portal.

### Application and page (auto, headless Chrome)
| Test | Result | Evidence |
|---|---|---|
| PO-10 | PASS | `apex validate` and `apex import -id` of master, FIN, INV, portal: "Import successful."; the portal source has no Static Content region and no HTML in any page; the only markup comes from `dcm_portal_ui_pkg`. |
| PO-11 | PASS | Portal id 1101, alias `DCM-PORTAL`, 6 subscribed processes + authentication, authorization, item, computation in sync (0 needing refresh); `APP_CODE` empty; shells: 4 subscribed processes, 0 needing refresh; build option `DCM Placeholder` Include with 15 + 11 pages. |
| PO-12 | PASS | `grep` for external hosts in the portal source, `portal.css`, `portal.js`: none. |
| PO-13 | PASS (landing page) | Server HTML of `dcm-portal/home`: 0 `style=`, 0 `<style>`, 2 inline `<script>` both with the nonce, 0 event handlers, 0 `javascript:`. Sign-in page: not counted separately; its console and CSP events are clean. |
| PO-14 | PASS | Versioned files `portal.1.0.0.min.css` (15 092 of 16 924 bytes) and `.js` (5 473 of 10 389); linked as `/files/static/v<number>/...`; `cmp` shows `assets/dist/` and the application source identical. |
| PO-15 | PASS | Inter and Montserrat loaded (`document.fonts`), no failed request, no request to another host in the source. |
| PO-17 | PASS | Both OFL licence texts next to the fonts. |
| PO-30 | PASS | Application-level scheme `DCM Is Active User` (pages inherit it); session state protection "Arguments Must Have Checksum" on pages 1, 9998, 9999; `curl` of a page without a session gives 302. |
| PO-44 | PASS | Enforced policy `default-src 'self' nonce; script-src ...; style-src ...`; across login, landing, hover, filter, search, menu link, return, reset, sign out: 0 `securitypolicyviolation` events and 0 console errors or warnings. |
| PO-45 | PASS | DOM of the landing page: 1 `style` attribute, set by APEX JavaScript (CSSOM), none by our code. |
| PO-46 (part) | PASS | `Content-Security-Policy` (nonce), `X-Robots-Tag: noindex, nofollow`, `Permissions-Policy`, `Cross-Origin-Opener-Policy`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin`, `Cache-Control: no-store`, `nosniff`; static files `max-age=315360000, immutable`. |
| PO-27 (part) | PASS | Menu link `/ords/r/tiplerp/dcm-fin/chart-of-accounts?session=...` opens the placeholder page "Chart of Accounts"; the tile of PUR links to `f?p=DCM-PUR:HOME` (application not built, expected). |
| PO-31/32/33/36/37 (part) | PASS | Hover on the 5th tile selects it and shows only its panel; arrow buttons exist; filter `zzz` shows the empty text; search `journal` returns "Journal Voucher, Finance & Accounts > Transactions"; user menu opens (`aria-expanded`), has *Reset menu preferences* and *Sign out*; reset shows "Menu preferences cleared..."; sign out returns to the sign-in page. |
| PO-34 (part) | PASS | After opening the placeholder page: Continue card "Chart of Accounts", Recent pages and Most used ("Finance & Accounts 2 visits") appear; stat "30/280/2"; clicking a most-used row selects its tile. |
| PO-21 (part) | PASS | At 360 px: `scrollWidth` = `clientWidth` = 360. At 1280 px: `scrollWidth` 1280 (after the CSS fix). |
| PO-50 (part) | see below | Lighthouse (headless): Accessibility **100**, Best Practices **100**, SEO **63** (only `is-crawlable`, the `noindex` decision), Performance not scored (NO_LCP in headless Chrome). |

### Lighthouse (2026-12-03, signed in, `throttlingMethod: provided`)
| Page | Form factor | Performance | Accessibility | Best Practices | SEO | Note |
|---|---|---|---|---|---|---|
| Landing | desktop | n/a (NO_LCP) | 100 | 100 | 63 | FCP 1.0 s, TBT 0 ms, CLS 0 |
| Landing | mobile | n/a (NO_LCP) | 100 | 100 | 63 | FCP 1.3 s |
First run: Accessibility 96 (Continue card small text 3.48:1 and chip 3.74:1); fixed in `portal.css`, then 100. By hand (3 runs, headless Chrome 1350 px): TTFB 605 to 647 ms, FCP 700 to 764 ms, CLS 0, DOM interactive 730 to 760 ms, 140 134 bytes in 21 requests. LCP could not be read in headless Chrome.

### Visual check by Claude Code (screenshots, not a sign-off)
Landing page at 1280 and 360 px compared with the wireframe screenshot: same structure, fonts, spacing, tiles, cards and panel; differences are the accepted ones (no demo bar, no theme button, icon glyphs, `#007bb0` colours, different data). The sign-in page is **not** two-panel like the wireframe (README 15.5).

### Tests not run yet
PO-16 (build on a machine without Node), PO-18 (client colour sign-off), PO-20 to PO-25 (project lead's visual comparison), PO-26, PO-28, PO-29, PO-35, PO-39 (four users, access, greeting by time), PO-40 to PO-43 (keyboard, screen reader, axe, contrast), PO-47 (XSS strings in the browser; escaping proven in the database test PO-05g), PO-48, PO-49, PO-50 to PO-52 (Lighthouse and performance on your machine), PO-60, PO-62 to PO-66.

### Defects open
- (Run 1) Sign-in page was not the wireframe's two-panel layout: fixed in Run 2 (DEF-03-01 to DEF-03-04).

## Run 2 - after the feedback of the project lead (2026-12-03)

| Item | Value |
|---|---|
| Change | Feedback points 1 to 4: two-panel sign-in page in all four applications, one region and one function per landing part, full-width layout, responsive check at 7 widths. Static files version 1.1.0. |
| Tester | Claude Code (AI agent). Headless Chrome (puppeteer-core) signed in with a temporary DEV user (random password never printed; user and rows removed afterwards: 4 users, 27 activity rows, 2 error rows, 0 invalid objects). No browser test by the project lead yet. |

### Defects from the feedback (recorded, fixed, re-tested)
| Id | Defect | Cause | Fix | Re-test |
|---|---|---|---|---|
| DEF-03-01 | Sign-in card stuck to the left edge, "Sign In" button without visible text | Universal Theme `login` template restyled by overriding rules (container and button colours not applied) | Page rebuilt on template `blank` as two regions (R3 brand panel, native form) with its own grid and button style in `dcm-login.css` | Screenshots `login-*` at 7 widths: panels side by side from 761 px, stacked below; button text visible; PASS |
| DEF-03-02 | Sign-in page not like the wireframe | Only restyled | Two-panel page for `DCM-PORTAL`, `DCM-FIN`, `DCM-INV` and `DCM-MASTER` (same page source, same css file) | Visual comparison with the wireframe at 1280 and 360 px; PASS (browser sign-off pending) |
| DEF-03-03 | One big region for the landing page | Single `plSqlDynamicContent` region | Five regions with five package functions (`get_header_html`, `get_greeting_html`, `get_strip_html`, `get_quick_access_html`, `get_panels_html`) | DB test PO-05j, page renders the same content; PASS |
| DEF-03-04 | Empty space left and right on wide screens | Wrapper with `max-width: 1360px` | Removed; `main` is a grid with the wireframe gutter `max(2vw, 16px)` | Screenshots 1280, 1440, 1920 px: content from gutter to gutter; PASS |
| (found while testing) | The error message of a wrong password pushed the sign-in page down by 130 px (message span was a grid item); button of the sign-in form was shown above the fields; white strip right and below the form; sub title started with a dot on its own line; filter placeholder clipped at 360 px; 40 px gap between Quick access and Menus when stacked | Button slot `next`; template margins; text dot; flex rule; margin | Message spans taken out of the grid flow (`position: absolute`, the message itself is a fixed toast); slot `bottom`; css reset of the region; dot drawn by css only when on the same line; filter takes its own row below 760 px; margin 16 px | Screenshots after the fix; PASS |

### Database tests
| Script | Result |
|---|---|
| `phase_03_db_tests.sql` | **28 PASS** (new: PO-05j one function per region, PO-05k sign-in brand panel; PO-05c to PO-05h now run on the concatenation of the four region functions) |
| `phase_02_db_tests.sql` | 48 PASS |
| `phase_01_tests.sql` | 24 PASS (DB-10 failed once while the temporary test user existed, passed after its removal) |

### Headless checks (landing page signed in; sign-in pages public)
| Test | Result | Evidence |
|---|---|---|
| PO-70 Sign-in page, two panels, 4 applications | PASS | `screenshots/login-portal|fin|inv-<width>.png` (7 widths each); `DCM-MASTER` imported from the same source, not screenshotted |
| PO-71a Wrong password on the sign-in page (non-existent user name, no data created) | PASS | Toast "Invalid username or password" top right, page not shifted, at 1280 and 360 px (`screenshots/login-portal-error-*.png`) |
| PO-71 Landing page, five regions | PASS | DOM: header, greeting, strip, quick access and menu regions are siblings in `main`; content unchanged (30 tiles for the admin-role test user, 29 panels hidden, stat 30/280/n) |
| PO-72 Full width at 1280, 1440, 1920 px | PASS | `screenshots/landing-1280|1440|1920.png`; `scrollWidth` = `clientWidth` at every width |
| PO-73 Responsive at 360, 400, 768, 1024, 1280, 1440, 1920 px | PASS | 30 screenshots in `docs/phases/phase-03-portal/screenshots/` (28 widths + 2 wrong-password); script checks: no horizontal page scroll, no element outside the page (the tiles of the strip scroll inside their own track by design), no clipped text |
| PO-44 CSP / console on the new pages | PASS | 0 `securitypolicyviolation` events and 0 console errors on sign-in (3 applications), landing, tile hover, filter, search, user menu, menu link, return, reset, sign out |
| PO-45 No inline css/js | PASS | Landing HTML: 0 `style=`, 0 `<style>`, 2 inline scripts with the nonce, 0 handlers, 0 `javascript:`; sign-in HTML contains no `style=` either (live DOM: only APEX `--js-sticky-top` on `html`) |
| PO-50 Lighthouse (headless, 2026-12-03) | PASS (as decided) | Landing desktop and mobile: A11y 100, Best Practices 100, SEO 63. Sign-in desktop and mobile: A11y 100, Best Practices 100, SEO 63 (only `is-crawlable`; `meta-description` fixed). Performance not scored (NO_LCP in headless). |
| Performance by hand (landing, 3 runs) | info | TTFB 644 / 865 / 643 ms, FCP 764 / 976 / 744 ms, CLS 0, 140 155 bytes, 22 requests |

### Not tested by me
Anything that needs a real browser and the project lead's judgement: side-by-side comparison with the wireframe, touch behaviour, keyboard walk, Lighthouse in Chrome with Performance, Edge/Firefox/Safari. See the run sheet at the end of `test-plan.md` (steps 14 to 18 are for this change).

## Run 3 - browser check by the project lead (2026-12-03)

| Item | Value |
|---|---|
| Change tested | Step 39 (two-panel sign-in page, landing page in five regions, full width, responsive 360 to 1920 px), static files version 1.1.0 |
| Tester | Project lead, in a real Chrome browser (Step 40). Recorded here by Claude Code from the project lead's report; not re-run by the agent. |
| Date | 2026-12-03 |

| Test | Result | What the project lead checked |
|---|---|---|
| PO-70 Sign-in pages, 1280 px | PASS | `DCM-PORTAL`, `DCM-FIN` and `DCM-INV` match the wireframe sign-in; the Sign In button text is visible. |
| PO-73 (part) Sign-in pages, 360 and 400 px | PASS | One column, icon grid hidden, no clipped text. |
| PO-71 Wrong and right password | PASS | Wrong password: toast top right, page does not move. Right password: lands on the landing page. |
| PO-72 Landing page (RAHUL), 1440 and 1920 px | PASS | No empty band at the sides; header runs edge to edge. |
| PO-73 Landing page (RAHUL), 360, 400, 768 and 1024 px | PASS | No sideways scroll except the tile strip; Quick access sits above Menus below 960 px. |
| PO-74 `DCM-PORTAL` page 1 in App Builder | PASS | Five regions, no Static Content region. |

Run sheet steps 14 to 18 are done. `DCM-MASTER` sign-in page was not part of this check (same source as the other three).
Defects found in this run: none. DEF-03-01 to DEF-03-04 are confirmed fixed by the browser check.
Still open: see "Tests not run yet" in Run 1; PO-70 to PO-74 are no longer open.

## Decision record (2026-12-03, no test run)
| Id | Result | Notes |
|---|---|---|
| PO-18 Colour sign-off | PASS (by decision) | D-068: the client takes no part in any Phase 03 test; the colours and theme are final, accepted by the project lead on 2026-12-03. The "client colour sign-off" mentioned in Run 1 is therefore closed. |

## Run 4 - group A tests run by Claude Code (2026-12-03)

| Item | Value |
|---|---|
| Tests | PO-16, PO-20, PO-21, PO-23, PO-24, PO-25, PO-27, PO-28, PO-29, PO-35, PO-39, PO-40, PO-42, PO-43, PO-48, PO-49, PO-52, PO-60 (forced password change), PO-63, PO-64, PO-66 |
| Tester | Claude Code (AI agent), headless Chrome 158 (puppeteer-core, axe-core 4) signed in with temporary DEV users `ZZP3_RAHUL`, `ZZP3_PRIYA`, `ZZP3_ADMIN`, `ZZP3_NOROLE`, `ZZP3_INACT`, `ZZP3_MUST`, `ZZP3_NEW`, `ZZP3_DEMO` (roles copied from the sample users, one random password, never written to a repository file; the passwords of RAHUL, PRIYA, AMIT and DCM_ADMIN were not used or changed). |
| Environment | DEV, APEX 26.1.5, applications 1100, 1101, 1110, 1112 as imported in Step 39 (not re-imported in this run, see PO-64). Before the run: only change was a comment line in `dcm_portal_ui_pkg.pks` (spec and body recompiled, 0 invalid objects). |
| Build | static files version 1.1.0 |

### Results
| Id | Result | Notes |
|---|---|---|
| PO-16 | PASS (simulated) | No `esbuild`, `node`, `npm` or `npx` in `database/`, `apex/` or `docs/04-environment-setup.md` (grep). The `.min` files and fonts in the static files of all four applications are byte-identical to `assets/dist` and `assets/fonts` (`cmp`). The import chain is SQLcl (Java) only. Limit: this machine still has Node installed, so a real Node-free machine was not tested. |
| PO-20 | **FAIL** | At 1280 px, header 58 px, strip, tiles (138 px), card radius 14 px, Montserrat headings and Inter text, columns 360 px + 16 px gap all equal the wireframe (computed styles, no difference). Content width is now the full page by D-067, not 1360 px. Difference: headings `h1` and `h2` have `font-weight` 500 in the portal and 700 in the wireframe: **DEF-03-05**. Other differences are data only (user without history, different menu counts). |
| PO-21 | PASS | 360 px: `scrollWidth` 360 = `clientWidth` 360; search field hidden, search icon button shown and opens a full-width fixed bar (360 px) with focus in the field; header buttons are icons with `aria-label` only; counts hidden; one column, Quick access (y 384) above Menus (y 700); the tile strip scrolls inside itself (tiles 138 px). |
| PO-23 | PASS | No logo: badge `DCM` 34 x 34 px and "DCM Shriram", header 58 px. With the DEV test logo (`dev_set_test_logo.sql`): image 100 x 30 px (natural 120 x 36), alt "DCM Shriram", loaded. **Restored:** `dev_remove_test_logo.sql` run; `dcm_brand_asset` row `HEADER_LOGO` is back to no file, no type, no content, `show_on_plate` Y (same as before). |
| PO-24 | PASS | Every text of the test plan list exists in both the wireframe and the portal (page, package or `portal.js`). The `aria-label`, `placeholder` and `title` sets differ only by: wireframe demo bar "Hide" and "Theme customizer" (not built by decision); portal extras "Search results", "User menu", "Menus of the selected application", "Skip to main content" (accessibility additions). Greeting, empty states and toast text identical. |
| PO-25 | PASS | 33 widths from 1280 to 360 px: layout changes only at 960 px (columns 5 to 3, same as the wireframe 2 to 1) and 760 px (search to icon, counts hidden), as in the wireframe; no sideways scroll, no clipped text, no element outside the page at any width (also at 961/960/959, 761/760/759, 641/640/639, 601/600/599). With `prefers-reduced-motion: reduce` every transition and animation is 0 s (tile hover 0.15 s in normal mode). |
| PO-27 | PASS | RAHUL (10 tiles, 10 Open app buttons, 100 menu links): no link holds an application id or page number; built applications use `/ords/r/tiplerp/dcm-fin/<page alias>?session=...`, an unbuilt one `f?p=DCM-PUR:HOME` (alias form). Open app (FIN), a menu (Chart of Accounts), a search result (Journal Voucher), Resume and a Recent page all open without a second login. The unbuilt application PUR ends on an ORDS "404 Not Found" page (accepted, README 10 and D-054). |
| PO-28 | PASS | PRIYA typing the FIN URL: 400 "You are not allowed to use this application."; RAHUL typing the INV URL: same text. A FIN menu link rendered before the role was removed (temporary user, DB change, undone by the cleanup): refused after the removal, and the portal then shows 0 tiles. |
| PO-29 | PASS | Inactive user with the right password: stays on the sign-in page with the same message as a wrong password ("Invalid username or password."). Active user with no role: portal opens (200), 0 tiles, "0 applications / 0 menus available", texts "No recent pages yet.", "Pages you open will appear here.", "No application is assigned to you yet."; no error text, no console error. |
| PO-35 | PASS | User without history: first application FIN selected (tile, `aria-current`, panel). Admin after visiting an INV page: INV selected although FIN is the first tile; after a FIN page: FIN selected again; the Continue card follows the last page. |
| PO-39 | PASS | All 24 local hours tested with browser time zones `Etc/GMT-14..+12`: hours 0 to 11 "Good morning", 12 to 16 "Good afternoon", 17 to 23 "Good evening" (same rule as the wireframe, limits 12 and 17 from the parameters). Designation and unit line correct. First names by the package function for the four sample users (no sign-in): Rahul, Priya, Amit, System (the full name of `DCM_ADMIN` is "System ..."). |
| PO-40 | PASS (with DEF-03-07) | 30 tab stops in a logical order (skip link, search, bell, avatar, strip, 10 tiles, next arrow, Resume, recent rows, panel filter, Open app, menu links), then the focus leaves the page: no trap. 0 stops without a visible focus style (2 px outline `#00749f`), 0 invisible stops. Enter and Down in search open and select a result; Esc closes the list (`aria-expanded`); avatar button opens the menu with Enter, Esc closes it and returns the focus; outside click closes; the bell is `aria-disabled`; Right on the strip scrolls it; Shift+Tab works; one `h1`, one header, one main, one search landmark. Defect found: the first tab stop is APEX's own "Skip to Main Content" link and it does nothing (DEF-03-07); the portal's own skip link works. Focus stays on the avatar button when the menu opens (not moved into the menu). |
| PO-42 | **FAIL** | axe-core (WCAG 2 A/AA, 2.1 A/AA, best practices) in 6 states (default, search open, user menu open, panel filter, 360 px, admin with 30 tiles): 1 violation in every state, rule `label-content-name-mismatch` (serious) on the avatar button `#dcm-hav`: visible text "RZ" is not in the accessible name "User menu" (WCAG 2.5.3): **DEF-03-06**. No other violation. Two "needs review" colour-contrast items on the counts and user menu were checked by computation (PO-43): no failure. |
| PO-43 | PASS | Contrast computed for 23 distinct text/background pairs in 4 states (default, tile hovered, user menu open, search open): lowest 4.71:1 (white on `#007bb0`), 0 below 4.5:1 (large text 3:1). Focus ring `#00749f`, 2 px. Zoom 200 % (640 px) and 400 % (320 px): no sideways scroll, no clipped text. WCAG 1.4.12 text spacing (line height 1.5, letter spacing 0.12 em, word spacing 0.16 em): no sideways scroll, no clipped box. Reduced motion: PO-25. Forced colours (`forced-colors: active`): text, tiles, cards, search and buttons stay readable, tile borders stay; the avatar button has no border (only its initials show). |
| PO-48 | PASS (note DEF-03-09) | 115 requests in the flow, one origin, 0 URLs with a user name, password, token or e-mail. Extra item `P0_SEARCH=x`, unknown item `P1_X=1` and `request=RESET_PREFS` without checksum: "Session state protection violation" (400). Session id reused in a second browser without cookie (portal and FIN) and by `fetch`: sign-in page / 302. After Sign out: sign-in page; Back button shows the sign-in page, no portal content; the old session id gives the sign-in page. The session id is in APEX URLs (standard, README 15.5). Note: `debug=YES` in the URL is accepted for a signed-in user (debug mode switches on; links then carry `debug=YES`): DEF-03-09. |
| PO-49 | PASS | Two ORDS session cookies: `Secure`, `HttpOnly`, `SameSite=Lax`, path `/ords/`. Page header `X-Frame-Options: DENY` and CSP `frame-ancestors 'self'`: an iframe of the portal and of the sign-in page from another origin (`http://localhost`) is refused (frames end on `chrome-error`). |
| PO-52 | PASS | Server response (TTFB, 5 runs): 5 applications 187 / 124 / 132 / 177 / 135 ms (median 135); 30 applications and 280 menus 1270 (first, cold) / 693 / 893 / 702 / 646 ms (median 702, below 1 s). CLS 0.000 in all runs; FCP 280 ms and 800 ms (median); LCP not reported for the 30-application page in headless Chrome. HTML 33 KB and 141 KB compressed, 22 requests. No script in `<head>`; all scripts at the end of the body; the two fonts are preloaded. No `Server-Timing` header. |
| PO-60 | PASS | Forced password change (`ZZP3_MUST`): after sign-in the user lands on `CHANGE_PASSWORD`; typing the portal home or the FIN home leads back to it (`dcm-fin/change_password`); wrong confirmation: "The new password and the confirmation are not the same."; weak password: "The password must have at least 10 characters."; valid change: opens the portal home with the tiles. |
| PO-63 | PASS | Three portal home visits: 0 rows in `dcm_activity_log` for the user (empty `APP_CODE`, D-044). One FIN page (`CHART-OF-ACCOUNTS`): 1 row. `dcm_error_log` unchanged (2 rows). |
| PO-64 | BLOCKED (re-import only) | `phase_03_db_tests.sql` **28 of 28 PASS**, `phase_02_db_tests.sql` **48 of 48 PASS**, `phase_01_tests.sql` **24 of 24 PASS** (run after the cleanup, DB-10 PASS). `apex validate` of `dcm-master`: "Validation successful.". The `apex import` of the four applications was refused by the tool permission check, so it was not run (the applications are those imported in Step 39; the source did not change). Dictionary: authentication, authorization, items, computations, processes and pages of 1110 and 1112 have 0 subscriptions needing refresh; the only two flagged rows are the application setting `APP_CODE` of 1110 and 1112 (own value FIN / INV against the empty value of the master, by design). |
| PO-66 | PASS | Temporary user with a temporary role for FIN and INV only (2 tiles, 26 menu links): 29 distinct pages opened (tiles, Open app, every menu link, Resume, 6 Recent pages, 19 distinct search results): all 200, no error page, no "not allowed" or "not found". The two Most-used rows have `href="#dcm-panel"` (selected by `portal.js`, no page to open; see DEF-03-08). |

### Defects (not fixed in this run)
| Id | Test | Description | Cause | Proposed fix |
|---|---|---|---|---|
| DEF-03-05 | PO-20 | Headings (`h1` greeting, `h2` section titles, the application name in the panel) are lighter than the wireframe: `font-weight` 500 instead of 700. | `portal.css` sets the family, letter spacing, margin and line height for `h1,h2,h3` but not the weight; the wireframe shows the browser default (bold), Universal Theme sets 500. | In `assets/css/portal.css` add `font-weight:700` to the rule `.dcm-portal h1,.dcm-portal h2,.dcm-portal h3` (line 22), check the weights of the other headings against the wireframe, rebuild `assets/dist`, bump the version, update the four applications, re-measure PO-20. |
| DEF-03-06 | PO-42 | axe rule `label-content-name-mismatch` (serious) on the user-menu button: visible initials "RZ", accessible name "User menu" (WCAG 2.5.3 Label in Name). | `get_header_html` sets `aria-label="User menu"` on a button whose visible text is the initials. | Start the label with the visible text, for example `aria-label="RZ, user menu"` (initials from the same value), or give the initials `aria-hidden` and keep a name that contains them; re-run axe. |
| DEF-03-07 | PO-40 | The first tab stop is APEX's own "Skip to Main Content" link; pressing Enter does nothing (focus stays on it). The portal's own "Skip to main content" link (second stop) works. Two skip links are announced. | The `blank` page template renders its built-in skip link whose target (`#t_Body_content`) does not exist on this page. | Hide APEX's link with one rule in `portal.css` and `dcm-login.css` (for example `.dcm-portal #t_Body_skipToContent{display:none}`) so the portal link is the only one; re-run PO-40. |
| DEF-03-08 | PO-66 (side finding) | The "Most used applications" rows are links with `href="#dcm-panel"`. Under the APEX `<base href=".../ords/">` such a link resolves to `/ords/#dcm-panel` (the ORDS landing page) when `portal.js` does not handle the click: middle click, "open in new tab", copy link, or JavaScript off. A normal click is handled by `portal.js` and works (Run 1). | Fragment-only `href` plus `<base>`. | Use a `button` for these rows, or set the `href` to the application home URL (as the tile) and let `portal.js` keep the select-on-click behaviour. |
| DEF-03-09 | PO-48 (observation, low) | `debug=YES` in a URL switches on APEX debug mode for any signed-in user. | Application attribute *Debugging* is enabled (APEX default). | Set `security.debugging` off (or restrict it) before TEST and PROD; record the setting in Phase 08. Not needed in DEV. |

### Cleanup (done at the end of the run)
- Removed: 8 temporary users (`ZZP3_*`), the temporary role `ZZP3_DEMO_ROLE` with its 2 role-application rows, all their `dcm_activity_log` rows. Restored: the test logo (PO-23), the roles of `ZZP3_RAHUL` (temporary user). Not run: the XSS scripts (group B).
- Counts after the cleanup and after the three test scripts: **users 4** (RAHUL, PRIYA, AMIT, DCM_ADMIN), temporary users 0, temporary roles 0, **invalid objects 0**, `dcm_error_log` 2 rows (unchanged), `dcm_activity_log` 39 rows, none from a temporary user. The 11 rows above the earlier 28 are visits of RAHUL and PRIYA made between 12:38 and 12:46 today in the project lead's own browser test; they were left untouched.
- The password file of the run was shredded; scratch scripts and screenshots stay outside the repository (session scratchpad).
- The only change to project files before the run: the 125-character comment line in `database/packages/dcm_portal_ui_pkg.pks` split into two lines (comment only; spec and body recompiled, `dcm_portal_ui_pkg` valid).

## Run 5 - fixes of DEF-03-05 to DEF-03-10 and re-test (2026-12-03)

| Item | Value |
|---|---|
| Change | Static files version **1.2.3** (`portal`, `dcm-login`): headings weight 700, hidden page-template skip link, live refresh of Quick access and counts in `portal.js`. Package `dcm_portal_ui_pkg`: avatar `aria-label`, Most used rows are real links. Database tests PO-05l and PO-05m added. Applications 1100, 1110, 1112 and 1101 re-imported (all four with `-id`, in that order, three times because the static file version changed twice more during the fix of the live refresh). |
| Tester | Claude Code (headless Chrome 158, puppeteer-core, axe-core 4) with temporary DEV users `ZZP3_RAHUL`, `ZZP3_ADMIN`, `ZZP3_FRESH` (roles copied from the sample users, one random password, never in a repository file); the passwords of the sample users were not used. |
| Import incident | The first `apex import` of `dcm-master` ran without `-id 1100` and created a stray application 150 (`DCM-MASTER150`). It was removed (with the project lead's approval) and the real import was run with `-id 1100`. After the run: only applications 1100, 1101, 1110, 1112 exist. |
| Subscriptions | `DCM-MASTER` shared components did not change (only the sign-in css file name and its static file), so no subscription refresh was needed. Dictionary after the imports: 0 subscriptions needing refresh except the application setting `APP_CODE` of 1110 and 1112 (own value against the empty master value, by design). |

### Cause of DEF-03-10 (stale Quick access and counts)
Reproduced in headless Chrome with the back/forward cache switched on (as in a real Chrome): the portal answers with `Cache-Control: no-store`, but after a menu page in FIN and **Back** the browser restored the old page from the back/forward cache (`pageshow` with `persisted = true`): counts "0 recent pages", no Continue card, although a page was opened. Opening the portal by **a link or its address** is rendered by the server again and was current at once (tested: "2 recent pages", Continue card correct), so that way needs no code. A third way: a portal tab that stays open while a page is used in another tab keeps the data of its load time.

### Results
| Id | Result | Notes |
|---|---|---|
| DEF-03-05 / PO-20 / PO-78 | PASS | `font-weight` of `h1`, `h2` and the panel title is 700 as in the wireframe; menu category titles 600 as in the wireframe. Header, strip, tiles, radii, fonts, columns 360 px + 16 px unchanged and equal. The only differences are data (menu counts, history). |
| DEF-03-06 / PO-42 / PO-77 | PASS | axe-core: **0 violations** in all 6 states (default, search open, user menu open, panel filter, 360 px, admin with 30 tiles). The avatar button is now "RZ, user menu". Database test PO-05m PASS. (Two "needs review" contrast items under open pop-ups were computed in Run 4: no failure.) |
| DEF-03-07 / PO-40 / PO-77 | PASS | The page-template skip link is `display:none` on the landing page and on the sign-in pages of the portal, FIN, INV and master (checked). The first tab stop of the landing page is the portal's own "Skip to main content" and it works (`#main`). 30 tab stops, no trap, 0 stops without a visible focus style, Esc, Enter and arrow keys as before. Note: the placeholder pages of FIN and INV use the standard template and still show APEX's own skip link first, which does not move the focus there (README 15.5; Phase 04). |
| DEF-03-08 / PO-76 | PASS | "Most used applications" rows are links to the application home (`/ords/r/tiplerp/dcm-fin/home?...`), no `#...`. A plain click selects the tile and stays on the page; Ctrl+click and middle click are not intercepted (default not prevented), so a new tab opens the application, never the ORDS page. Database test PO-05l PASS. |
| DEF-03-10 / PO-75 | PASS | (a) **Back / back/forward cache** (`pageshow persisted`): "0 recent pages" before, after Back the counts and Quick access showed "1 recent pages", Continue card "Chart of Accounts", "Finance & Accounts 1 visits" within about 1 second; the selected tile and the filter text were kept. (b) **Link / address:** current at once (already the case). (c) **Other tab:** a page opened in a second tab, return to the portal tab after at least 5 seconds: the Continue card changed from "Home" to "Store Locations" without a refresh. (d) **Session ended in another tab:** the tab shows the sign-in page. After the swap the Most used rows still work (delegated click). No CSP violation and no console error in these flows (see below for one intermittent sign-in page message). |
| CSP / console, landing and sign-in pages | PASS | Sign-in pages of the portal, FIN, INV: 0 console messages, 0 `securitypolicyviolation`. Landing page, after hover, filter, search and user menu, after a FIN page and Back (live refresh), after Sign out: 0 console messages, 0 violations. A page with an unknown session id lands on the sign-in page: 0 messages. |
| PO-64 | PASS | `phase_03_db_tests.sql` **30 of 30 PASS** (new: PO-05l, PO-05m), `phase_02_db_tests.sql` **48 of 48 PASS**, `phase_01_tests.sql` **24 of 24 PASS** (run after the cleanup, DB-10 PASS). `apex validate` of all four applications "Validation successful."; all four re-imported with `-id` ("Import successful."). Subscriptions in sync (see above). |

### New defect found while testing
| Id | Test | Description | Cause | Proposed fix |
|---|---|---|---|---|
| DEF-03-11 (low, intermittent, not caused by the fixes) | PO-75 (d) | When a tab whose session has ended is sent to the sign-in page by a redirect (the session ended in another tab, or expired), the console sometimes shows 2 messages "Refused to apply style ... `APPLICATION_PROCESS=DCM_THEME_CSS` / `DCM_APP_COLOUR_CSS` ... MIME type ''". Seen in about 1 of 3 runs of that edge case, never on a direct visit of the sign-in page, never on a typed address, never on a manual reload (tested several times). The sign-in page then renders with the default colours. | The sign-in page is first loaded with a new session and then reloaded by APEX with `&tz=...` (application attribute *Automatic time zone*); the css requests of the first load are cancelled by that reload, so the browser reports an empty MIME type. | Decision for the project lead: accept (cosmetic, only in this edge case), or switch off *Automatic time zone* for the sign-in page. Not changed in this run. |

### Defects: status
| Id | Status |
|---|---|
| DEF-03-05 heading weight | **Fixed**, re-tested PASS (static files 1.2.3). |
| DEF-03-06 avatar name | **Fixed**, re-tested PASS (PO-42, PO-05m). |
| DEF-03-07 skip link | **Fixed** on the landing and sign-in pages, re-tested PASS; the FIN and INV placeholder pages are Phase 04. |
| DEF-03-08 Most used links | **Fixed**, re-tested PASS (PO-76, PO-05l). |
| DEF-03-09 `debug=YES` | **Deferred to Phase 08** (D-069); item added to the Phase 08 checklist in `docs/01-phase-plan.md`. |
| DEF-03-10 stale Quick access and counts | **Fixed**, re-tested PASS (PO-75). |
| DEF-03-11 sign-in redirect console message | Open, low, awaiting the project lead's decision. |

### Cleanup (done at the end of the run)
- Removed: the temporary users `ZZP3_RAHUL`, `ZZP3_ADMIN`, `ZZP3_FRESH` and all their `dcm_activity_log` rows; the password file was shredded. The temporary role of Run 4 was already removed. The XSS scripts were not run.
- Counts after the cleanup and after the three test scripts: **users 4** (RAHUL, PRIYA, AMIT, DCM_ADMIN), temporary users 0, temporary roles 0, **invalid objects 0**, `dcm_error_log` 2 rows (unchanged), `dcm_activity_log` 39 rows (none from a temporary user; same count as at the end of Run 4), **applications 4** (1100, 1101, 1110, 1112; the stray application 150 is gone).

## Run 6 - group B browser tests by the project lead (2026-12-03)

| Item | Value |
|---|---|
| Tests | `browser-run-sheet.md` steps 1 to 20 (PO-22, PO-26, PO-41, PO-47, PO-50, PO-51, PO-62, PO-75 Back-button check). Step 21 (PO-65, review) is not done. |
| Tester | Project lead, real Chrome in Incognito (screen reader: Orca on Ubuntu). Recorded here by Claude Code from the project lead's report; not re-run by the agent. |
| Build | static files 1.2.3, applications 1100, 1101, 1110, 1112 as imported in Run 5. |

| Id | Result | Notes (as reported by the project lead) |
|---|---|---|
| PO-22 | PASS | Six states and application colours compared with the wireframe (steps 5 and 8). |
| PO-26 | PASS | Tile counts as expected: DCM_ADMIN 30, RAHUL 10, PRIYA 5, AMIT 20. |
| PO-41 | PASS | Screen reader Orca on Ubuntu: headings, search, user menu and tiles announced correctly. (NVDA and VoiceOver were not used.) |
| PO-47 | PASS | XSS strings in the application name, menu name, unit and company name shown as plain text; no alert; layout fine. |
| PO-50 | PASS | Landing page in Chrome Lighthouse: all targets met (the individual scores were not sent). |
| PO-51 | PASS | Sign-in page: Performance 98, Accessibility 100, Best Practices 100, SEO 63 (only the `noindex` audit, D-058). FIN page: all targets met. |
| PO-62 | PASS | Steps 2, 3, 9, 16 and 19 (MA-03, MA-05, MA-06, MA-07, MA-08, MA-42): sign-in first for a typed URL, one login for several applications, FIN and INV refused for the users without access. |
| PO-75 | PASS | Back-button refresh of the counts and Quick access, in real Chrome (step 9). |

Steps 2 to 20: all PASS. Defects found in this run: none.

### Confirmation of the cleanup of PO-47 (read-only queries by Claude Code, after the project lead ran `phase_03_xss_cleanup.sql`)
Application `PUR` = "Purchase"; menu `FIN` / `BALANCE_SHEET` = "Balance Sheet"; unit of `RAHUL` = "Corporate Office, New Delhi"; `COMPANY_NAME` = "DCM Shriram". 0 rows with `<` or `onerror` in `dcm_app`, `dcm_menu`, `dcm_user` or `dcm_config_param`. 0 invalid objects, 0 temporary users. The cleanup was not run again.

### Decision on DEF-03-11
**DEF-03-11 (console message on the sign-in page after a session redirect) is ACCEPTED as a known limit by the project lead (2026-12-03); no fix.** Reason: low severity, intermittent, only in the edge case of a redirect to the sign-in page, cosmetic (default colours). It is listed in README 15.5.

### Status after Run 6
All tests of `test-plan.md` have a PASS except **PO-65** (review checklist, waiting for the project lead's signature) and the case of PO-16 that is simulated (README, Run 4). All defects are fixed, deferred (DEF-03-09, Phase 08) or accepted (DEF-03-11).

## Run 7 - review and close (2026-12-03)
| Id | Result | Notes |
|---|---|---|
| PO-65 | PASS | `review-checklist.md` refreshed against the final build (static files 1.2.3) by Claude Code and signed by Nayan Dabhi (project lead), 2026-12-03, decision PASS; doubts D1 to D5 accepted (D-070). No check failed on the refresh. |

**Final totals.** Database tests 30 + 48 + 24 PASS. `test-plan.md`: 64 tests, 63 run and PASS, PO-61 dropped by decision (D-064), PO-18 closed by decision (D-068). Defects: 11 recorded; DEF-03-01 to DEF-03-08 and DEF-03-10 fixed, DEF-03-09 deferred to Phase 08, DEF-03-11 accepted. Phase 03 closed on 2026-12-03.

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

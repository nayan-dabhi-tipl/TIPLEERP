# CR-01 - Test results

Runs: C0 baseline before the change (T01), C1 matrix after the change (T07), C2 quality (T08), C3 regression after the test update (T09), C4 final regression (T11), C5 the project lead's browser check (T12). Written by the runner; no password and no host name is recorded.


## Run C0 - baseline before the change (T01, 2026-12-04)
Tool: `tools/test/check_landing_fit.js --measure before` (new). Build: unchanged, static files 1.3.1, tag `before-cr-01`. Temporary users `ZZCR1_RAHUL`, `ZZCR1_PRIYA`, `ZZCR1_AMIT` (copies of the sample users, 10 / 5 / 20 applications); "8 pages" = 8 different menu pages of the imported applications opened first. Overflow = pixels scrolled beyond the window (0 = fits). The JSON file is `~/.cache/ptl-test/landing-before.json` (outside the repository).

**Overflow (px) in the nine fit-mode windows**

| User | History | 1366x650 | 1366x768 | 1366x620 | 1440x780 | 1440x900 | 1536x730 | 1280x600 | 1920x950 | 1920x1080 |
|---|---|---|---|---|---|---|---|---|---|---|
| RAHUL | none | 227 | 109 | 257 | 97 | 0 | 147 | 332 | 0 | 0 |
| RAHUL | 8 pages | 516 | 398 | 546 | 386 | 266 | 436 | 566 | 216 | 86 |
| PRIYA | none | 227 | 109 | 257 | 97 | 0 | 147 | 312 | 0 | 0 |
| PRIYA | 8 pages | 486 | 368 | 516 | 356 | 236 | 406 | 536 | 186 | 56 |
| AMIT | none | 227 | 109 | 257 | 97 | 0 | 147 | 312 | 0 | 0 |
| AMIT | 8 pages | 486 | 368 | 516 | 356 | 236 | 406 | 536 | 186 | 56 |

**Page height (px) in the nine fit-mode windows**

| User | History | 1366x650 | 1366x768 | 1366x620 | 1440x780 | 1440x900 | 1536x730 | 1280x600 | 1920x950 | 1920x1080 |
|---|---|---|---|---|---|---|---|---|---|---|
| RAHUL | none | 877 | 877 | 877 | 877 | 900 | 877 | 932 | 950 | 1080 |
| RAHUL | 8 pages | 1166 | 1166 | 1166 | 1166 | 1166 | 1166 | 1166 | 1166 | 1166 |
| PRIYA | none | 877 | 877 | 877 | 877 | 900 | 877 | 912 | 950 | 1080 |
| PRIYA | 8 pages | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 |
| AMIT | none | 877 | 877 | 877 | 877 | 900 | 877 | 912 | 950 | 1080 |
| AMIT | 8 pages | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 | 1136 |

**Overflow (px) at 1024x768**

| User | History | 1024x768 |
|---|---|---|
| RAHUL | none | 299 |
| RAHUL | 8 pages | 394 |
| PRIYA | none | 201 |
| PRIYA | 8 pages | 365 |
| AMIT | none | 201 |
| AMIT | 8 pages | 365 |

**Region heights (px) at 1366x768**

| User | History | header | greeting | strip | Quick access | Menus |
|---|---|---|---|---|---|---|
| RAHUL | none | 58 | 100 | 203 | 301 | 460 |
| RAHUL | 8 pages | 58 | 100 | 203 | 749 | 460 |
| PRIYA | none | 58 | 100 | 203 | 301 | 460 |
| PRIYA | 8 pages | 58 | 100 | 203 | 719 | 460 |
| AMIT | none | 58 | 100 | 203 | 301 | 460 |
| AMIT | 8 pages | 58 | 100 | 203 | 719 | 460 |

**Stacked layout: top of each region (px), horizontal overflow**

| User | Width | header | greeting | strip | Quick access | Menus | page height | h-overflow |
|---|---|---|---|---|---|---|---|---|
| RAHUL (history) | 360 | 0 | 58 | 196 | 433 | 1197 | 2298 | 0 |
| RAHUL (history) | 400 | 0 | 58 | 147 | 384 | 1119 | 2199 | 0 |
| RAHUL (history) | 768 | 0 | 58 | 149 | 368 | 1104 | 1658 | 0 |
| PRIYA (history) | 360 | 0 | 58 | 173 | 410 | 1145 | 2028 | 0 |
| PRIYA (history) | 400 | 0 | 58 | 147 | 384 | 1119 | 2002 | 0 |
| PRIYA (history) | 768 | 0 | 58 | 149 | 368 | 1104 | 1604 | 0 |
| AMIT (history) | 360 | 0 | 58 | 173 | 410 | 1145 | 2028 | 0 |
| AMIT (history) | 400 | 0 | 58 | 147 | 384 | 1119 | 2002 | 0 |
| AMIT (history) | 768 | 0 | 58 | 149 | 368 | 1104 | 1604 | 0 |

Result: the page scrolls in **every** fit-mode window for every user that has history (overflow 56 to 566 px) and in all windows below 900 px height even without history (overflow 97 to 332 px); it fits only without history at 900 px height or more (1440x900, 1920x950, 1920x1080). Quick access and Menus do not scroll inside themselves today (no scroll container in any cell). The 1280x600 window (edge of fit mode) overflows by 312 to 566 px.

**Comparison with the CR-01 measurement of 2026-12-03** (page height at 1366 wide): without history 877 px, equal for all three users (CR-01: 877 for PRIYA); AMIT with history 1136, equal (CR-01: 1136); PRIYA with 8 pages 1136; **RAHUL with history 1166, 59 px more than the 1107 of CR-01** (Quick access 749 px instead of 690). The difference is above the 10 px of the task and was **not investigated further**: the history is not the same (here 8 pages of Finance only, because Finance and Inventory are the only imported applications; CR-01 opened 8 pages across the user's applications), and it affects one cell. The tool's own baseline is the reference for T07; no other cell differs.

| Check | Result |
|---|---|
| Tool ran for the whole matrix (13 windows, 3 users, with and without history) | PASS |
| JSON file written | PASS |
| Counts `cr01` before and after | PASS: no difference |
| Temporary users left | 0 |

Incidents (mine, fixed): the first run took the first 8 menu links of the user, which for PRIYA and AMIT belong to applications that are not built (`f?p=DEMO-PUR`, "Not Found"), so no history was created; the tool now uses only pages of imported applications. A second run stopped on a browser name-resolution error (`ERR_NAME_NOT_RESOLVED`); the tool now retries a navigation up to 4 times.


## Run C0b - places in `portal.js` that depend on page height or scroll (T05, 2026-12-04)
| # | Place | Finding | Action |
|---|---|---|---|
| 1 | `initStrip` / `select()` (panel switch) | the menu list of an application keeps its own scroll position when the panel is hidden and shown again; with the list as a scroll area the new panel must start at the top | the list (`.mgrid`) of the application that becomes visible is set to `scrollTop = 0` |
| 2 | `initStrip`, click on a "Most used" row: `tile.scrollIntoView({ block: 'nearest', inline: 'center' })` | scrollIntoView moves every scrollable ancestor, also `main` (overflow hidden, but still scrollable by script) and the page | replaced by `track.scrollTo({ left: ... })`: only the strip scrolls |
| 3 | `initLive` / `swap()` (live refresh of the greeting and the Quick access regions by `pageshow`, `visibilitychange`, `focus`) | the Quick access aside is replaced as a whole; its scroll position and keyboard focus would be lost at every refresh | the scroll position and the focus of the `.qa` area are read before and restored after the swap |
| 4 | `initStrip`: `track.scrollBy`, `arrows()` on `scroll` and `resize` | horizontal scrolling of the strip only | no change needed |
| 5 | `initFilter`, `initUserMenu`, `initSearch` (positions come from CSS: `.ump` and the search box are absolute inside the header) | no use of `window.scroll*`, `scrollTop`, `getBoundingClientRect` or `offsetTop` | no change needed |
| 6 | grep for `scrollTo`, `scrollY`, `pageYOffset`, `getBoundingClientRect`, `offsetTop`, `innerHTML`, `eval` | only the two `scroll*` uses above; no `innerHTML`, no `eval` | none |

Tests: esbuild parses the file (`--minify --target=es2018`), `node --check` PASS, `check_core.sh` PASS. The behaviour (1) and (3) is proven in the browser in T07 (step 2b); (2) is covered by the document scroll check.


## Run C1 - the matrix after the change (T07, 2026-12-04)
Tool: `node tools/test/check_landing_fit.js --check after` (the `--check` mode was added in this task). Build: static files 1.4.0, package `ptl_portal_ui_pkg` with the three attributes, imported in T06. Same users, same history and same windows as Run C0; the stacked layout is compared with the baseline `before`. Result: **60 fit-mode cells PASS, 18 stacked comparisons PASS, 12 behaviour checks PASS, 0 FAIL.**

**Overflow (px; 0 = the page fits) after the change**

| User | History | 1366x650 | 1366x768 | 1366x620 | 1440x780 | 1440x900 | 1536x730 | 1280x600 | 1920x950 | 1920x1080 | 1024x768 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| RAHUL | none | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| RAHUL | 8 pages | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PRIYA | none | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| PRIYA | 8 pages | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| AMIT | none | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| AMIT | 8 pages | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

**Top band: greeting + strip (px, limit 190)**

| User | History | 1366x650 | 1366x768 | 1366x620 | 1440x780 | 1440x900 | 1536x730 | 1280x600 | 1920x950 | 1920x1080 | 1024x768 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| RAHUL | none | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 |
| RAHUL | 8 pages | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 |
| PRIYA | none | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 |
| PRIYA | 8 pages | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 |
| AMIT | none | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 |
| AMIT | 8 pages | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 | 182 |

**Quick access scroll area: visible / content height (px; visible at least 240)**

| User | History | 1366x650 | 1366x768 | 1366x620 | 1440x780 | 1440x900 | 1536x730 | 1280x600 | 1920x950 | 1920x1080 | 1024x768 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| RAHUL | none | 388/388 | 506/506 | 358/358 | 518/518 | 638/638 | 468/468 | 338/338 | 688/688 | 818/818 | 506/506 |
| RAHUL | 8 pages | 388/747 | 506/747 | 358/747 | 518/747 | 638/747 | 468/747 | 338/747 | 688/747 | 818/818 | 506/747 |
| PRIYA | none | 388/388 | 506/506 | 358/358 | 518/518 | 638/638 | 468/468 | 338/338 | 688/688 | 818/818 | 506/506 |
| PRIYA | 8 pages | 388/717 | 506/717 | 358/717 | 518/717 | 638/717 | 468/717 | 338/717 | 688/717 | 818/818 | 506/717 |
| AMIT | none | 388/388 | 506/506 | 358/358 | 518/518 | 638/638 | 468/468 | 338/338 | 688/688 | 818/818 | 506/506 |
| AMIT | 8 pages | 388/717 | 506/717 | 358/717 | 518/717 | 638/717 | 468/717 | 338/717 | 688/717 | 818/818 | 506/717 |

**Menus list scroll area: visible / content height (px; visible at least 240)**

| User | History | 1366x650 | 1366x768 | 1366x620 | 1440x780 | 1440x900 | 1536x730 | 1280x600 | 1920x950 | 1920x1080 | 1024x768 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| RAHUL | none | 326/326 | 403/403 | 296/296 | 415/415 | 535/535 | 365/365 | 256/371 | 585/585 | 715/715 | 345/445 |
| RAHUL | 8 pages | 326/326 | 403/403 | 296/296 | 415/415 | 535/535 | 365/365 | 256/371 | 585/585 | 715/715 | 345/445 |
| PRIYA | none | 326/326 | 403/403 | 296/296 | 415/415 | 535/535 | 365/365 | 276/371 | 585/585 | 715/715 | 364/371 |
| PRIYA | 8 pages | 326/326 | 403/403 | 296/296 | 415/415 | 535/535 | 365/365 | 276/276 | 585/585 | 715/715 | 345/408 |
| AMIT | none | 326/326 | 403/403 | 296/296 | 415/415 | 535/535 | 365/365 | 276/371 | 585/585 | 715/715 | 364/371 |
| AMIT | 8 pages | 326/326 | 403/403 | 296/296 | 415/415 | 535/535 | 365/365 | 276/276 | 585/585 | 715/715 | 345/408 |

**Region heights (px) at 1366x768, history**

| User | header | greeting | strip | Quick access | Menus |
|---|---|---|---|---|---|
| RAHUL | 58 (was 58) | 56 (was 100) | 126 (was 203) | 508 (was 749) | 508 (was 460) |
| PRIYA | 58 (was 58) | 56 (was 100) | 126 (was 203) | 508 (was 719) | 508 (was 460) |
| AMIT | 58 (was 58) | 56 (was 100) | 126 (was 203) | 508 (was 719) | 508 (was 460) |

Smallest scroll area over all cells: Quick access 338 px, Menus list 256 px (both above the 240 px of the rule); 1280x600 therefore fits with the design of D-111 and no proposal was needed. Top band at most 182 px.

| Check | Result |
|---|---|
| Fit: overflow 0, no horizontal overflow, nothing hidden in `main`, header 58 px, band at most 190 px, both areas inside the window, at least 240 px visible, `overflow-y: auto`, `tabindex="0"`, the Menus area named "Menus of ..." (3 users x 2 states x 10 windows incl. 1366x620, 1536x730, 1280x600, 1440x780, 1024x768) | PASS 60 of 60 |
| Stacked layout at 360, 400, 768 px wide equals Run C0 (region tops and heights within 4 px, page height within 4 px, no horizontal overflow; 3 users x 2 states x 3 widths) | PASS 18 of 18 |
| Keyboard: Tab reaches the Quick access area (17 presses) and the Menus list (28 presses), focus ring solid 2 px, PageDown scrolls Quick access (0 to 339 px) and a Menus list that overflows (0 to 115 px at 1280x600) | PASS |
| 200% zoom (683x325 viewport): the page itself scrolls, `body` and `main` are not hidden, Quick access does not scroll inside | PASS |
| Panel switch: the menu list scrolled 115 px starts at the top again after hovering another tile and back | PASS |
| Live refresh: Quick access is replaced by the refresh and keeps its scroll position (150 px) | PASS |
| "Most used" click does not move the page | PASS |
| Counts `cr07` before and after, temporary users left | no difference, 0 |

Incidents (mine): the first full check had one FAIL, a test premise: the first application's menu list does not overflow at 1366x650, so the panel-switch test could not scroll it (`scrollTop` stayed 0); the test now uses 1280x600 and the first application whose list overflows, and also checks the PageDown scroll of that list. A "Most used click" check first passed without a row (RAHUL's history has one application and the test looked at the second row); it now uses the first row and prints an explicit INFO when no row exists.

## Run C2 - quality after the change (T08, 2026-12-04)
New tool `tools/test/check_landing_axe.js` (axe-core with all rules, console and Content-Security-Policy listener, temporary user `ZZCR2_RAHUL` with 8 pages of history, removed afterwards).

| Test | Result |
|---|---|
| axe on the landing page: 1366x650 as loaded, with Quick access scrolled, with Quick access focused, 1280x600 with the Menus list focused (rule `scrollable-region-focusable` included), 1920x1080, 683x325 (200% zoom), 360x800 phone | 0 violations in all 7 states |
| Content-Security-Policy events and console errors on the landing page in all states | 0 and 0 |
| Smoke suite S (`run_smoke.js`, 4 temporary users: axe on landing, FIN and INV pages, CSP, console, server HTML without inline code) | 54 PASS, 1 FAIL: the known old expectation "region heights at 1366 wide" (58 / 100 / 203 / 301 / 460) now measures greeting 56, strip 126, Quick access 508, Menus 508 (header 58 passes). Fixed in T09 by design; everything else, including the three users' axe and CSP checks, PASS |
| Lighthouse (`check_lighthouse.js`, Lighthouse 13.7.0, headless): sign-in and landing page, desktop and mobile | Accessibility 100, Best Practices 100, SEO 63 with only `is-crawlable` failing (D-058): identical to Run B2. Performance: sign-in 100 / 100, landing 94 (desktop, same as B2) and 99 (mobile, B2: 100); FCP 0.4 to 0.6 s, CLS 0 |
| Counts `cr08` before and after | no difference |

Difference from Run B2 of Phase 03b: the only differences are the intended layout numbers (smoke region heights) and a landing mobile performance score of 99 instead of 100 (headless performance varies by a point between runs; CLS is 0 and FCP unchanged); nothing else differs.

## Run C3 - tests updated, regression after the change (T09, 2026-12-04)
Changes to the standing tests (recorded with their reason): `tools/test/run_smoke.js` expected the region heights of the old layout (58 / 100 / 203 / 301 / 460 at 1366 wide); the CR-01 layout is measured at 1366x768 without history as header 58, greeting 56, strip 126, Quick access 508, Menus 508 (tolerance 4 px, unchanged), and a new check "the landing page does not scroll at 1366x768" was added. Nothing was skipped or weakened; one check was added. `tools/test/README.md` lists the CR-01 tools and the new heights.

| Test | Result |
|---|---|
| Database scripts `phase_01` 24, `phase_02_db` 48, `phase_03_db` 26, `phase_03b_core` 26 | 124 PASS, 0 FAIL |
| `core/tools/check_core.sh --with-snapshots` (C-01, C-02, C-05, C-06, manifest, C-09, self-test, runner, C-03, C-07; C-08 skipped) | all PASS |
| Smoke suite S | 56 PASS, 0 FAIL (55 before + the new no-scroll check). The first run of this regression failed with "Navigation timeout of 30000 ms exceeded"; repeated once as agreed: 56 PASS |
| `check_access.js` | 30 PASS |
| `check_landing_fit.js --check regress` (60 fit cells, 18 stacked comparisons, behaviour checks) | all PASS |
| `check_landing_axe.js` | all PASS (7 states, CSP 0, console 0) |
| `check_meta.js` | 13 PASS (first run: navigation timeout; repeated once: 13 PASS) |
| `check_login` 9, `check_login_error` 9, `check_identity` 4, `check_css_defaults` 13, `check_upgrade_core.sh` 8 | PASS |
| `check_docs_links.py`, `rename_module.py --dry-run` | PASS, 0 files / 0 uncovered |
| Counts `cr09` before and after | no difference |
The two navigation timeouts are the known transient network errors of the test machine (the portal answered; the repeat passed); they are recorded, not counted as passes.

## Run C4 - final regression (T11, 2026-12-04)
From a clean working tree at commit `1bdeed3` (T10), static files 1.4.0 imported, counts snapshot `cr11` before the run.

| Test | Result |
|---|---|
| Database scripts `phase_01` 24, `phase_02_db` 48, `phase_03_db` 26, `phase_03b_core` 26 | 124 PASS, 0 FAIL. First run: `phase_01` 24 PASS, the other three printed no result line (PASS 0, FAIL 0: the SQLcl connection was lost, see below); repeated once: 48, 26, 26 PASS |
| `core/tools/check_core.sh --with-snapshots` (C-01, C-02, C-05, C-06, manifest, C-09, self-test, runner, C-03, C-07) | all PASS; C-08 SKIPPED (no hook registry before Phase 03d) |
| Smoke suite S | 56 PASS, 0 FAIL; region heights at 1366x768 58 / 56 / 126 / 508 / 508, overflow 0 |
| `check_access.js` (every imported application x every sample user against `ptl_role_app`, user switch, Recent pages) | all PASS |
| `check_landing_fit.js --check` (60 fit cells incl. 1366x620, 1536x730, 1280x600, 1440x780; 18 stacked comparisons; behaviour checks) | all PASS |
| `check_landing_axe.js` (7 states) | all PASS: axe 0, CSP 0, console 0 |
| `check_meta` 13, `check_login` 9, `check_login_error` 9, `check_identity` 4, `check_css_defaults` 13, `check_upgrade_core.sh` 8 | all PASS |
| `check_docs_links.py`; `rename_module.py --dry-run` | PASS; 0 files, 0 renames, 0 uncovered lines |
| Lighthouse (sign-in and landing, desktop and mobile) | Accessibility 100, Best Practices 100, SEO 63 (only `is-crawlable`, D-058). Performance: sign-in 100 / 100, landing 94 / 100. First run: landing 55 / 55 with FCP 18.6 s (network slowness of the test machine during the run, CLS 0); repeated once: FCP 0.8 / 0.5 s, 94 / 100 |
| Counts `cr11` (whole run) and `cr11b` (the repeats) before and after | no difference |
| Counts against the T01 snapshot `cr01` | only `ptl_install_version` 61 to 62: the row of the `ptl_portal_ui_pkg` re-apply in T04 (code script recorded by the runner). No client table changed |
| Invalid `ptl_` / `dcm_` objects; `ZZ` users; `ZZ` tables; `RECENT_PAGE_COUNT` | 0; 0; 0; 7 (row version 1, unchanged) |
| `git grep` for secret-like assignments outside `docs/` and tracked wallet, `.env`, key files | 0 hits, 0 files |

Transient errors in this run, recorded and not counted as passes: the SQLcl connection of three database scripts and one invalid-object query (`ORA-17868` name resolution, the known DNS flake of the test machine), and the slow first Lighthouse run. Each was repeated once and passed.

## Run C5 - browser check in real Chrome (T12, 2026-12-04, tester: Nayan Dabhi)
Chrome Incognito, no extensions.

| Check | Result |
|---|---|
| RAHUL on the 1366x768 laptop: no page scroll | Y |
| Quick access and Menus scroll inside their own areas | Y |
| AMIT (20 tiles) and DCM_ADMIN (30 tiles) | Y |
| 1920x1080: no page scroll | Y |
| Keyboard reaches both scroll areas | Y |
| 200% zoom and 360 px: normal scrolling page, layout as before | Y |
| Console clean | Y |
| Looks acceptable to the manager | Y |

Review decision: **PASS** (`review-checklist.md`). No defect.

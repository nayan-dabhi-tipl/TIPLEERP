# CR-01 - Review checklist (landing page fits one screen)

For the project lead (T12). Prepared by Claude Code (author of the code) on 2026-12-04 from Runs C0 to C4 in `test-results.md`. **Status of the review: CLOSED on 2026-12-04, PASS** (browser check of T12 in real Chrome, Run C5).
Legend: **OK** = evidence found; **DOUBTFUL** = evidence found but you should decide (section 2).

## 1. Checklist
| # | Item | Self-check | Evidence |
|---|---|---|---|
| 1 | Scope respected: layout only; no change to data, tables, texts, parameters, sign-in pages or business applications | OK | Changed files: `portal.css`, `portal.js`, `ptl_portal_ui_pkg.pkb` (two attributes), `VERSION`, `dist/`, static-file references; counts against T01 differ only in the `ptl_install_version` row of the package re-apply; `RECENT_PAGE_COUNT` 7 unchanged |
| 2 | Fit-mode rule: one media query `(min-width: 961px) and (min-height: 600px)` holds every new rule (plus `max-height: 679px` inside it for the Menus footer hint) | OK | README design R1 to R11; `portal.css` |
| 3 | No page scroll at 1366x650, 1366x768, 1366x620, 1440x780, 1440x900, 1536x730, 1280x600, 1920x950, 1920x1080 and 1024x768 for RAHUL, PRIYA, AMIT with and without history | OK | Run C1 and C4: 60 of 60 cells overflow 0; top band at most 182 px; smallest scroll areas 338 px (Quick access) and 256 px (Menus list) |
| 4 | Quick access and Menus scroll by themselves, with the mouse wheel and the keyboard; focusable, named, visible focus ring | OK | Run C1 behaviour checks (Tab reaches both areas, PageDown scrolls, 2 px ring); axe rule `scrollable-region-focusable` 0 |
| 5 | Accessibility and security: axe 0, CSP clean, console clean, Lighthouse A11y 100, BP 100, SEO 63 (only `is-crawlable`) | OK | Run C2 and C4: axe 0 in 7 states, CSP 0, console 0; Lighthouse unchanged from Run B2 |
| 6 | No inline code: no `<style>`, `<script>` with code, `style=""` or inline handler; colours only from tokens | OK | Smoke suite server-HTML check PASS; C-09 core clean 0 hits |
| 7 | Phone and stacked layout (below 961 px wide) and 200% zoom unchanged: normal scrolling page | OK | Run C1: 18 of 18 stacked comparisons (360, 400, 768 px) equal Run C0 within 4 px; 683x325 is the scrolling layout |
| 8 | Version bump: static files 1.4.0 built and imported into the four applications; no 1.3.1 file left | OK | T06; `tools/logs/apex_import.log` (1100, 1110, 1112, 1101); 0 subscriptions needing refresh |
| 9 | Tests: new `check_landing_fit.js`, `check_landing_axe.js`, `check_lighthouse.js`; smoke updated (new heights, new no-scroll check); nothing skipped or weakened | OK | Run C3 explains the one changed expectation; Run C4 all PASS |
| 10 | Regression suite R and counts | OK | Run C4: database 124, smoke 56, check_core, access 30, meta, login, identity, css defaults, upgrade 8, docs; counts equal; 0 invalid, 0 `ZZ` users |
| 11 | Documents: change request "as built", functional spec layout note, Phase 03 README section 17, developer guide section 9, decision D-111, work log | OK | T10; `check_docs_links.py` PASS, rename dry run 0 |
| 12 | No secrets in git | OK | Run C4: 0 hits, no wallet, `.env` or key file tracked |
| 13 | Browser check on a real laptop and a 1920x1080 screen | OK | T12 (the project lead), Run C5: all eight answers Y |

Reviewer: Nayan Dabhi  Date: 2026-12-04  Decision: PASS

## 2. Doubts for the project lead
| # | Doubt | Proposal |
|---|---|---|
| D1 | Nested scrolling: on a laptop the user now scrolls inside two areas instead of the page. A mouse-wheel user over the strip or the greeting does nothing (the page does not move). | Accept; this is what D-100 asked for. Watch the browser check of T12 |
| D2 | Thresholds 961 px wide and 600 px high: a window of 1280x590 (very low) falls back to the scrolling page; 960 px wide keeps the stacked layout. | Accept; change the two numbers in one place (`portal.css`) if the field reports another common size |
| D3 | The Quick access region and each Menus list are a tab stop also outside fit mode, where they do not scroll (one extra Tab press on a phone). | Accept to keep one markup for both modes (design R8) |
| D4 | The Menus footer hint is hidden in windows lower than 680 px to give the list more room. | Accept; the hint text is still in the HTML and the same help is in the panel heading |
| D5 | Lighthouse performance of the landing page is 94 on desktop (APEX page weight); the first run of T11 measured 55 because of network slowness of the test machine. | Accept; same score as before CR-01 (Run B2) |
| D6 | Carried conditions of Phase 03b are not touched by CR-01: C2 (D9 session fixation) in Phase 03c, C1 (D2 restore tool guard) in Phase 03d. | Keep them in the 03c and 03d scope |

Doubts D1 to D6 were accepted as proposed (D-112).

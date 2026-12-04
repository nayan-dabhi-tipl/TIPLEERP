# CR-01 - Landing page fits one screen

| Item | Value |
|---|---|
| Status | **CLOSED 2026-12-04, review PASS (D-112)**: T01 to T12 done, final regression Run C4 all PASS, browser check Run C5 all Y, tag `cr-01-ready`; merged by the project lead; before: planned, task list written 2026-12-04 (decision D-100 of 2026-12-03; starts after Phase 03b, before Phase 03c). Run by `/next-step` from the task list `tasks.md`; branch `cr-01` |
| Request | `docs/change-requests.md` CR-01: the manager finds that the portal landing page scrolls too much |
| Requirements touched | FR-09 (greeting and counts), FR-10 (applications strip), FR-12 (Menus panel), FR-13 and FR-14 (Quick access): layout only, no function changes |
| Decision | D-100: 1366x768 laptop (viewport about 650 px high) and 1920x1080 show the landing page with **no page scroll**; compact top band; Quick access and Menus scroll inside their own areas; phone and stacked layout (below 961 px wide) unchanged |
| Not changed | database tables, client data, business applications, sign-in pages, the data and text of any region, parameters (`RECENT_PAGE_COUNT` stays 7) |

## Objectives
1. No page scroll in fit mode (`min-width: 961px` and `min-height: 600px`) for every user type, with and without history (matrix of nine viewports including the real-laptop sizes 1366x620, 1536x730 and 1280x600, three users).
2. The two areas that can be longer than the screen scroll by themselves, with the keyboard and with the mouse wheel.
3. No quality regression: axe 0 violations, CSP clean, no console error, Lighthouse Accessibility 100, Best Practices 100, SEO 63 (only `is-crawlable`).
4. The layout falls back to the normal scrolling page at 200% zoom, narrow windows and phones (reflow, WCAG 1.4.10).

## Design
Written in task T02 (2026-12-04) from `core/assets/css/portal.css`, `core/assets/js/portal.js` and `ptl_portal_ui_pkg`. Every rule has a number that the next tasks cite.

**Page structure today.** `main.t-Body-contentInner` is one grid (columns: gutter, 360 px, 16 px, rest, gutter). Its children are the APEX regions `.ptl-r-hdr` (sticky, 58 px), `.ptl-r-greet` (`.greet`), `.ptl-r-strip` (`.strip` with `.strip-h` and the `.track` of `.tile` buttons), `.ptl-r-qa` (`<aside class="card qa">`: `.card-h`, `.resume`, `.sub`, `.rl`, `.mu`) and `.ptl-r-menu` (`<section class="card mp" id="ptl-panel">` with one `.mpb` per application: `.mp-h`, `.mgrid`, `.empty`, `.mp-f`). Everything is in normal flow, so the page height is the sum of the regions; the 460 px `min-height` of `.mp` and the long Quick access list make it 877 px (no history) to 1166 px (with history) at every window size (Run C0).

**Fit mode.**
- **R1 (when).** One media query `@media (min-width: 961px) and (min-height: 600px)` holds every new rule. Outside it the page is exactly today's page (below 961 px wide: the stacked layout, phones, 200% zoom on a laptop; below 600 px high: normal scrolling). The existing `@media (max-width: 960px)` rules are not touched.
- **R2 (page).** In fit mode `body.ptl-portal` and `main.t-Body-contentInner` get `height: 100vh; height: 100dvh; overflow: hidden`; the grid rows are `58px auto auto minmax(0, 1fr)` (header, greeting, strip, columns). The page itself never scrolls; the sticky header stays.
- **R3 (top band, target at most 190 px).** Greeting: one row, the heading at about 24 px and the designation and unit beside it, the three counts on the right (`.greet` padding 8px 0, target 56 px). Strip: padding 8px, the heading `.strip-h` stays in the HTML for assistive technology but is visually hidden in fit mode (a visually-hidden class: clip, not `display: none`), tile height about 104 px, strip about 124 px. The strip stays a horizontal scroller with `scroll-snap`. Gap between the strip and the columns 8 px, bottom margin 12 px.
- **R4 (columns).** `.ptl-r-qa` and `.ptl-r-menu` fill the last grid row (`min-height: 0; margin: 8px 0 12px`). The `.mp` 460 px minimum is removed in fit mode only (`min-height: 0; height: 100%`).
- **R5 (Quick access scrolls).** The `<aside class="card qa">` is the scroll area (`overflow-y: auto; overscroll-behavior: contain`); its `.card-h` is `position: sticky; top: 0` with the card background so the title stays. It keeps 7 recent rows and 5 most-used rows (`RECENT_PAGE_COUNT` stays 7).
- **R6 (Menus scroll).** The visible `.mpb` is a flex column (`display: flex; flex-direction: column; height: 100%`; the `hidden` attribute still hides the others): `.mp-h` fixed (compact: icon 40 px, heading 18 px, the description line on one row, the filter and "Open app" beside it), `.mgrid` is the scroll area (`flex: 1 1 auto; min-height: 0; overflow-y: auto`), `.mp-f` fixed. In windows lower than 680 px the `.mp-f` hint is hidden (`@media (max-height: 679px)` inside fit mode) to give its 36 px to the list.
- **R7 (keyboard and names).** Each scroll area is focusable and named: the Quick access `aside` gets `tabindex="0"` (it already has `aria-label="Quick access"`); each `.mgrid` gets `tabindex="0" role="region" aria-label="Menus of <application name>"` (name escaped with `esc`). Focus ring: the existing `:focus-visible` outline (2 px, accent token), with `outline-offset: -2px` inside the two areas so it is not cut by `overflow`. `prefers-reduced-motion` already disables the animations; no `scroll-behavior: smooth` on the two areas.
- **R8 (markup change, only this).** In `ptl_portal_ui_pkg`: the Quick access opening tag gets ` tabindex="0"`; the `<div class="mgrid">` of `get_panels_html` becomes `<div class="mgrid" tabindex="0" role="region" aria-label="Menus of ...">`. No other markup changes. The attributes are also present outside fit mode (harmless: a focusable region with a name; outside fit mode they do not scroll, so they are one extra tab stop; accepted, to keep one markup for both modes).
- **R9 (script).** `portal.js` is changed only if T05 finds code that depends on the page height or page scroll; the Menus area scrolls back to the top when another application is selected.
- **R10 (colour).** No colour literal: tokens only (C-09). **R11 (files).** New version 1.4.0 (`core/assets/VERSION`), then rebuild and import in T06.

**Budget (px), header 58 + band + gaps, columns get the rest.**
| Window | Band (56 + 124 + 8) | Bottom 12 | Columns area | Quick access scroll body (after 46 header) | Menus list (after about 60 header, 36 footer; footer hidden below 680 px) |
|---|---|---|---|---|---|
| 1366x650 | 188 | 12 | 392 | 346 | 296 |
| 1366x620 | 188 | 12 | 362 | 316 | 302 (footer hidden) |
| 1440x780 | 188 | 12 | 522 | 476 | 426 |
| 1536x730 | 188 | 12 | 472 | 426 | 376 |
| 1280x600 | 188 | 12 | 342 | 296 | 282 (footer hidden) |
| 1920x1080 | 188 | 12 | 822 | 776 | 726 |
The smallest usable heights (Quick access body 296 px: the Continue card of about 140 px and 3 list rows; Menus list 282 px: about 6 menu rows) are above the 240 px that the task T07 requires; **1280x600 therefore fits and no proposal is needed**. If T07 finds that a region is below 240 px the thresholds are the first thing to change (proposal then, not forced).

**Stacked layout (below 961 px wide).** Unchanged by construction (R1): the numbers of Run C0 at 360, 400 and 768 px wide are the reference. **1024x768** is wider than 960 px and is in fit mode.

**What does not change.** Data, texts, the order of the regions, the hover and filter behaviour, parameters, the sign-in page, the business applications.

## As built
Measured numbers: `test-results.md` Run C1 (matrix), C2 (quality), C3 (regression), C4 (final regression). Summary (T10, 2026-12-04):
- Fit mode: one media query (`min-width: 961px` and `min-height: 600px`) plus a second one (`max-height: 679px`) that hides the Menus footer hint. Version 1.4.0 of the static files.
- Page overflow 0 in all 60 cells (3 users x with and without history x 10 windows including the real laptop sizes 1366x620, 1536x730, 1280x600, 1440x780 and 1024x768).
- Top band: greeting 56 px + strip 126 px = at most 182 px. At 1366x768 Quick access and Menus are 508 px each; the smallest scroll areas over all windows are 338 px (Quick access) and 256 px (Menus list). 1280x600 fits; no proposal was needed.
- Keyboard: Tab reaches both areas, 2 px focus ring, PageDown scrolls; 200% zoom (683x325) is the normal scrolling page; the menu list starts at the top after a panel switch; the live refresh keeps the Quick access scroll position.
- Stacked layout (360, 400, 768 px) equals the baseline of Run C0 within 4 px.
- Quality: axe 0 in 7 states, CSP 0, console 0, Lighthouse A11y 100, BP 100, SEO 63 (only `is-crawlable`).
- Changed files: `core/assets/css/portal.css`, `core/assets/js/portal.js`, `core/database/packages/ptl_portal_ui_pkg.pkb`, `core/assets/VERSION`, `core/assets/dist/`, the static files and references of the four applications; tests `tools/test/check_landing_fit.js`, `check_landing_axe.js`, `run_smoke.js`.

## Exit criteria
- [x] Overflow 0 at 1366x650, 1366x768, 1366x620, 1440x780, 1440x900, 1536x730, 1280x600 (or the rule decided in T02), 1920x950, 1920x1080 for RAHUL, PRIYA, AMIT with and without history (T07)
- [x] 360, 400 and 768 px wide: numbers equal the baseline of Run C0; 1024x768: no page scroll (T07)
- [x] axe 0, CSP clean, Lighthouse Accessibility 100 and Best Practices 100 (T08)
- [x] Regression suite R PASS, counts equal (T09, T11)
- [x] Documents updated (T10)
- [x] Review checklist ready (T11, `review-checklist.md`)
- [x] The project lead's browser check in real Chrome and the review (T12, Run C5, PASS)

## Files
`tasks.md` (the runner reads it), `defects.md`, `test-results.md` (runs C0 to C5), `review-checklist.md` (written in T11).

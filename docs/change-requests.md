# Change requests

Changes to the approved wireframe or to a closed phase that come from the project lead, the manager or the client. Each has an id, an owner and a decision.
A change request does not change code until its status is **Confirmed**; the decision then goes into `docs/decision-log.md`.

| Id | Date | From | Title | Status | Planned |
|---|---|---|---|---|---|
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

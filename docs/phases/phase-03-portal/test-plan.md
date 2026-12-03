# Phase 03 - Test plan

Written before the build (2026-12-03). It will be refined after the answers to the open questions (README section 11) and after the spikes;
a refinement is recorded in the work log, never silently.
Users: RAHUL (10 applications), PRIYA (5), AMIT (20), DCM_ADMIN (30). Passwords are typed by the tester and never written down.
Tools: Chrome (current), Chrome DevTools (Console, Network, Lighthouse, device toolbar), the axe DevTools extension, `curl`, SQLcl.
Type: auto = script or SQL, manual = a person with a browser. The wireframe is `docs/reference/wireframe-dcm-erp-landing.html` opened in the same browser at the same width.

## A. Database addendum (auto, `database/tests/phase_03_db_tests.sql`)

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| PO-01 | FR-02, FR-09 | auto | In an APEX session of each user select from `dcm_user_app_v`, `dcm_user_menu_v`, `dcm_recent_page_v`, `dcm_most_used_app_v` (explicit columns). | Row counts equal the JSON of `get_user_apps_json` and the others: RAHUL 10 apps, PRIYA 5, AMIT 20, DCM_ADMIN 30. Without an APEX session the views return no rows. A user never sees another user's rows. |
| PO-02 | FR-09 | auto | `get_greeting_text` at hours 05, 11, 12, 16, 17, 23 (hour limits from `GREETING_AFTERNOON_HOUR`, `GREETING_EVENING_HOUR`); `get_relative_time_text` for 0 s, 30 s, 5 min, 59 min, 61 min, 5 h, 23 h, 25 h, 3 days. | "Good morning", "Good afternoon", "Good evening" at the limits; "just now", "5 min ago", "1 hour ago", "5 hours ago", "yesterday", "3 days ago" as in the wireframe. Changing a parameter changes the result. |
| PO-03 | FR-02 | auto | `serve_app_colour_css` output. | One rule `.dcm-app-<CODE>{--c:<#hex>}` per active application; nothing for an inactive one; every colour is `#rrggbb`; `Cache-Control: no-cache`. |
| PO-04 | FR-05 | auto | `DCM_MENU_SEARCH` source for PRIYA and for DCM_ADMIN. | The JSON equals `get_user_apps_json`; PRIYA's JSON holds no FIN menu. |
| PO-05 | standard | auto | Run `phase_03_db_tests.sql`, then `phase_02_db_tests.sql` and `phase_01_tests.sql`. | Every line PASS; 0 invalid DCM objects; no `select *`, no commit, no `dbms_output` in the new package code (greps as MA-32). |
| PO-06 | D-023 | auto | `is_active_user` for an active, an inactive and an unknown user (also used by the authorization scheme). | `Y`, `N`, `N`. |

## B. Build and security of the page source (auto)

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| PO-10 | rule 1 | auto | `apex validate` and `apex import -id 1101` of `apex/dcm-portal/`. Then search the source: `grep -rn -i "static content\|<div\|<ul\|<li" apex/dcm-portal/pages`. | "Validation successful.", "Import successful."; no region of type Static Content holding HTML; no HTML tags in any page source; all markup lives in templates and template components. |
| PO-11 | CLAUDE.md 7 | auto | Compare aliases and subscriptions in the dictionary. | `DCM-PORTAL` is id 1101; authentication, authorization, items, computation and processes subscribed to 1100 with `subscription_needs_refresh` = No; `APP_CODE` empty; page aliases upper case. |
| PO-12 | rule 4 | auto | `grep -rn -E "googleapis|gstatic|cdn\.|cdnjs|unpkg|jsdelivr|http://|https://" apex/dcm-portal assets/css/portal.css assets/js/portal.js`. | No external host in any source or static file (links to the project's own aliases only). |
| PO-13 | rule 2 | auto | `curl` the page of RAHUL with his session cookie, save the HTML. Count with `grep -c`: `<style`, ` style=`, `<script>` without `src`, ` on[a-z]+=`, `javascript:`. | All five counts are **0** on the landing page and on the sign-in page. (A violation caused by APEX core is listed as such and decided in Q37; one caused by our code fails the test.) |
| PO-14 | rule 2 | auto | List the static files of the application and the `<link>` / `<script src>` URLs of the page. | CSS and JS are `portal.<version>.min.*` files served by APEX; the `.min` files are minified (no comments, one line or less than 70 % of the source size); the version in the file name equals `VERSION`; sources and `.min` are committed and identical to the uploaded files (`diff`). |
| PO-16 | D-060 | auto | On a machine **without Node**, install the application from the committed files (`apex import`, static files) and open the page. Then `grep -rn "esbuild\|node" database/ apex/ docs/04-environment-setup.md`. | The page works; the `.min` files in the application are the committed ones; no install script, package, process or page calls esbuild or Node. |
| PO-15 | rule 4 | auto | `curl -I` of the font files and the Network tab at page load. | Both `.woff2` files served from the application (200, `Content-Type: font/woff2`, cache headers present), the only font requests; no request to another origin of any kind (Network tab "Domain" column: one domain). |

## C. Visual fidelity to the wireframe (manual)

For each check open the wireframe (landing screen, user RAHUL) and `DCM-PORTAL` side by side at the stated width, with the same data as far as possible.
"Same" means: no difference visible when the two are overlaid or flipped, except the accepted differences of README section 4 (icon glyphs Q25, contrast-corrected colours Q24).

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| PO-20 | all | manual | 1280 x 800, RAHUL. Compare header, greeting and counts, strip, Quick access, menu panel, spacing and fonts. Use the DevTools ruler / computed styles for font family, size and weight, padding and the 1360 px content width. | Header 58 px, content max width 1360 px, columns 360 px + rest with 16 px gap, strip padding 14 / 52 px, tile 138 px wide and at least 112 px high, radius 14 / 12 / 10 / 8 px, Montserrat for headings and Inter for text. Differences are listed in the result with a screenshot. |
| PO-21 | FR-32 (build), all | manual | 360 x 740 (device toolbar). Same checks. | Columns stacked, search behind an icon, header buttons without labels, no sideways scroll of the page (`document.documentElement.scrollWidth <= 360`), tiles scroll inside the strip. |
| PO-22 | all | manual | Compare 6 states side by side: first load, tile hovered, tile focused with the keyboard, tile selected, filter typed, search results open. Also dark text on every tile in all 8 application colours (DCM_ADMIN). | Same colours, borders, shadows, the selected tile has the coloured bottom bar and tint; the panel fades in over 0.22 s. |
| PO-23 | FR-04 | manual | With no logo and then with the DEV test logo. | Badge `DCM` and "DCM Shriram", then the picture; same sizes as the wireframe (34 px badge, logo max 30 px high). |
| PO-24 | all | manual | Text check: compare every visible text of the page with the wireframe (greeting, "My applications", "N of 30 applications assigned to you", "Quick access", "Continue where you left off", "Resume", "Recent pages", "Most used applications", "Open app", placeholder texts, empty states, toast text, ARIA labels). | Identical wording (the demo bar is not part of the product). |
| PO-25 | all | manual | Resize from 1280 to 360 px slowly. | The layout changes only at the wireframe breakpoints (960, 760, 640, 600 px); no overlap or clipped text at any width; reduced-motion turns animation off (OS setting). |

## D. Behaviour and access (manual unless stated)

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| PO-26 | FR-02 | manual | Sign in as each of the four users. | The strip shows exactly 10, 5, 20 and 30 tiles; counts in the header block match; "N of 30" text correct; PRIYA sees no FIN tile. |
| PO-27 | FR-17 | manual | RAHUL: click *Open app* for FIN and a menu of FIN. PRIYA: a menu of INV. Search a result of FIN. Resume. A Recent page. A tile of an application that is not built (RAHUL, PUR). Inspect the links with "copy link address". | Each opens the right application and page by alias (no application id or page number in any URL), without a second login (FR-01). The unbuilt application shows the APEX "not found" page (accepted, README 10); the link target itself is correct. |
| PO-28 | FR-03 | manual | PRIYA types a FIN URL; RAHUL types an INV URL; each opens a menu link of an application that was granted at page render but is removed meanwhile (database change, undone). | "You are not allowed to use this application." |
| PO-29 | D-023 | manual | Set RAHUL inactive (DEV, undone), sign in; set him active, remove all roles, sign in. | Inactive: generic login failure. Active with no role: portal opens with 0 tiles and the text of the empty state (no error page). |
| PO-30 | rule 3 | auto | For every page of `DCM-PORTAL` check authorization and session state protection in the dictionary (`apex_application_pages`, `apex_application_page_items`); request each page without a session. | Every page has an authorization scheme except `LOGIN`; session state protection enabled on all; unauthenticated request: 302 to the login page. |
| PO-31 | FR-10 | manual | Strip with 20 or 30 tiles (AMIT, DCM_ADMIN): click the arrows; use Left and Right keys with the strip focused; scroll with trackpad; resize. | Arrows scroll 80 % of the visible width, snap to a tile, the left arrow is disabled at the start and the right arrow at the end (and both disabled when everything fits, PRIYA with 5 tiles at 1280 px); keys do the same; state updates after resize. |
| PO-32 | FR-11 | manual | Hover each of 5 tiles quickly, then slowly; focus with Tab; tap with a touch device or device toolbar touch; click. | Panel switches after about 90 ms on hover, immediately on focus and tap; the tile is highlighted; moving the mouse away keeps the last selection; a click or tap selects and **does not leave the page**; the panel announces the change (screen reader). |
| PO-33 | FR-12 | manual | Open the panel of FIN (4 categories). Check header, counts "N menus in M categories", category icons and counts, menu icons, hover arrow, filter ("Journal" and "zzz"), *Open app*, click a menu. | Counts equal `dcm_menu` for the application; filter hides non-matching menus and categories and shows "No menu matches this filter." when none; empty filter restores all; *Open app* opens the home page; a menu opens its page. |
| PO-34 | FR-13 to FR-15 | manual | RAHUL opens 3 pages (placeholder pages), return to the portal. Check Continue card, Recent pages (newest first, one row per page, `RECENT_PAGE_COUNT` rows), Most used (count, bar order, `MOST_USED_APP_COUNT`), click a most-used row. A new user with no history. | Continue card shows the last page, its application and category and "just now" / "N min ago"; Resume opens it; recent list excludes it; the bars are proportional; clicking a most-used row selects that tile, scrolls it into view and shows its panel; a new user sees "No recent pages yet." and "Pages you open will appear here." and an empty most-used block. |
| PO-35 | FR-16 | manual | User with history, then without history; reload after visiting another application's page. | The panel shows the application of the last visited page; without history the first application. |
| PO-36 | FR-05 | manual | Type "jour", "fin", "stock", a name with no match, a single character; use Down/Up, Enter, Esc, click outside; PRIYA searches "journal"; widths 1280 and 360. | Up to 9 results with menu, application, category and the application icon; the first is highlighted; Enter opens it; Esc and outside click close; PRIYA finds no FIN menu; no match shows "No menu found in your applications."; at 360 px the search icon opens a full-width bar. |
| PO-37 | FR-08 | manual | Open the user menu; check name, designation, unit; *Reset menu preferences*; check `dcm_user_pref`; *Sign out*; open the menu with the keyboard and close with Esc and a click outside. | Identity of RAHUL shown; reset removes the user's rows and shows the toast text of the wireframe; sign out ends the session in all applications (open FIN afterwards: login page); the menu has no "Theme customizer" entry (Phase 05). |
| PO-38 | FR-07 | manual | Click and focus the notifications button. | The button is present, labelled, does nothing and is `aria-disabled` (Q30). |
| PO-39 | FR-09 | manual | Greeting at three browser time zones / the three hour ranges (change the OS clock or the browser time zone); first name for the four users. | "Good morning/afternoon/evening, Rahul" by the user's local hour; designation and unit line correct. |

## E. Accessibility, keyboard, CSP, performance

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| PO-40 | WCAG 2.1 AA | manual | Keyboard only (no mouse): Tab through the page from the address bar; operate search, notifications, user menu, strip arrows, tiles, panel filter, *Open app*, a menu, Resume, recent rows, most-used rows; Esc closes the search list and the user menu; Shift+Tab backwards. | Every control reachable and operable; logical order (header, greeting, strip, quick access, panel); visible focus ring on every control (2 px, as the wireframe); no keyboard trap; a "Skip to main content" link works. |
| PO-41 | WCAG 2.1 AA | manual | Screen reader (NVDA or VoiceOver): landmarks and headings; strip and arrows; selected tile; panel change on focus; search results; user menu; counts. | One `h1`; `header`, `nav`/`search`, `main` landmarks; tile `aria-current`/selected state announced; panel change announced politely; every icon-only button has a name. |
| PO-42 | WCAG 2.1 AA | auto | axe DevTools full scan on the page in six states (default, search open, user menu open, panel filter active, 360 px, DCM_ADMIN with 30 tiles). | 0 violations, 0 "needs review" that are real failures. |
| PO-43 | WCAG 2.1 AA | manual | Contrast: measure every text/background pair of the page (DevTools contrast picker or the WCAG formula; list the pairs in the result). Zoom 200 % and 400 %; text spacing override; `prefers-reduced-motion`; forced colours (Windows high contrast) quick check. | All normal text at least 4.5:1, large text and icons at least 3:1 (with the Q24 decision applied); content readable and not clipped at 200 % zoom; animations off with reduced motion. |
| PO-44 | rule 3 | manual | Open DevTools Console with the final policy (not report-only) and reload the landing page, the sign-in page, then use every function once (hover, filter, search, menu, arrows, resume). Also check the `Content-Security-Policy` response header on the page, a static file and the css process. | **No CSP violation message** in the Console; no other console error or warning; the header equals README section 8; the same policy blocks a test injection `javascript:alert(1)` in a menu name (PO-47). |
| PO-45 | rule 2 | auto | The check of PO-13 repeated on the final build for all pages, and in the DevTools Elements panel: no `style` attribute, no `<style>`, no inline `<script>`; `portal.js` sets variables only with `element.style.setProperty` (CSSOM, allowed) if at all. | 0 / 0 / 0 (APEX-core exceptions listed per Q37). |
| PO-46 | rule 3 | auto | Response header scan with `curl -I` for the page, `portal.min.css`, `portal.min.js`, a font, the theme css process, the logo process. | Page: CSP, `X-Robots-Tag: noindex` and the robots meta tag (D-058), `X-Content-Type-Options: nosniff` (sent by the platform, once or twice is accepted), `X-Frame-Options`/`frame-ancestors`, `Referrer-Policy`, `Permissions-Policy`, `Cache-Control: no-store` or equivalent; static files: correct `Content-Type` and long cache by version; HSTS present (checked at the Autonomous Database edge; if absent it is reported to the DBA). |
| PO-47 | rule 3 | manual | In DEV set a menu name, an application name, the unit of a user and the company name to `<img src=x onerror=alert(1)>`, `"><script>alert(1)</script>`, `a&b "q" 'x'`; open the portal, panel, search, recent list, header; then undo. | All shown as plain text, no alert, no HTML interpreted anywhere (including the search list and tooltips); no console error. |
| PO-48 | rule 3 | manual | Session and URL review: inspect every request in the Network tab; open the page URL, a menu link and the logout link. Try to change `P0_SEARCH` or a page item through the URL; reuse a session id in another browser; open the page after sign-out with the Back button. | No user name, token or personal data in any URL or log of the request; URL tampering is rejected by session state protection; the second browser is refused; after sign-out the Back button shows the login page, not cached content. |
| PO-49 | rule 3 | manual | Cookies and framing: inspect the session cookie; try to embed the page in an iframe from another origin. | `Secure`, `HttpOnly`, `SameSite` set (as served by ORDS, PS-6); framing refused. |
| PO-50 | Lighthouse | manual | Lighthouse (navigation mode, Chrome incognito, no extensions), RAHUL, **desktop** and **mobile**, three runs each; record the median of Performance, Accessibility, Best Practices, SEO and the main metrics (LCP, CLS, TBT). | Accessibility 100, Best Practices 100; SEO: every audit passes except "Page is blocked from indexing" (D-058), the score is recorded as measured; Performance desktop 90+, mobile 75+ (README section 9). Any lower score is recorded with the failed audits; the project lead decides to fix or to accept with a reason. |
| PO-51 | Lighthouse | manual | Lighthouse on the sign-in page and on a placeholder page of `DCM-FIN`. | Accessibility 100, Best Practices 100 and the same SEO result as PO-50 for the sign-in page; scores recorded for the placeholder page. |
| PO-52 | Performance | manual | Network and Performance panels: total transfer, number of requests, render-blocking resources, font load, layout shift on load, time of server render (`Server-Timing` or TTFB) for 5 and for 30 applications. | Landing page for DCM_ADMIN (30 applications, 280 menus) renders in under 1 s server time; CLS 0; no render-blocking script of ours; fonts preloaded; results used to confirm or revise the Performance targets (decision of the project lead). |

| PO-17 | D-061 | auto | List `assets/fonts/`. | Each font file has its SIL OFL licence text next to it; no font file without a licence. |
| PO-18 | D-049 | manual | Open `colour-comparison.html` with the client; after the colour seed script, compare the portal with the left and right panel. | The client signs the colour version (proposed or wireframe); the Phase 03 seed script holds the signed values; `reset_theme` returns the signed default. |

## F. Login flow and regression

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| PO-60 | FR-01, D-064 | manual | Sign-in page of the portal at 1280 and 360 px; wrong password; correct password; a user with the forced password change. | Dark page, white card, headline "All your applications, one sign-in.", Username, Password, Sign In (the wireframe's two-panel layout is not built, README 15.5); generic failure message; success opens the landing page; a user who must change the password is sent to the change page first (phase 02). |
| PO-61 | D-064 | - | Single portal sign-in with an allow-listed `next` page. | **Dropped by decision D-064**; each application keeps its phase 02 login page. |
| PO-62 | FR-01, FR-03 | manual | The browser tests MA-03, MA-05, MA-06, MA-07, MA-08, MA-42 of phase 02 repeated once with the portal as the entry point. | All still PASS. |
| PO-63 | FR-25 | manual | Open portal `HOME` several times, then a FIN page. Query `dcm_activity_log` and `dcm_error_log`. | No row for the portal home (empty `APP_CODE`, D-044), one row for the FIN page, no error row. |
| PO-64 | regression | auto | Run `phase_01_tests.sql`, `phase_02_db_tests.sql`, `phase_03_db_tests.sql` after the final import; re-import the master and the shells in order. | All PASS; shells still in sync with the master (0 subscriptions needing refresh). |
| PO-65 | review | manual | Phase 03 code review checklist (`review-checklist.md`, written at the end of the phase). | Signed by the reviewer. |

| PO-66 | D-054 | manual | **Demo readiness.** Before a client demo: grant the demo users only FIN and INV (database change, undone afterwards), sign in, click every tile, menu, Resume, Recent page, search result and *Open app*. | No APEX error page appears anywhere; every link opens a built page (placeholder pages of Q28 included). |

## Browser run sheet (for the project lead)

Base URL `https://<host>/ords/r/tiplerp/`. Start at `dcm-portal/login`. Passwords are the ones you typed in phase 02. Use Chrome. Open the wireframe file
`docs/reference/wireframe-dcm-erp-landing.html` in a second window and sign in there as Rahul for the side-by-side checks.

| Step | Tests | User, URL | Do | Expect |
|---|---|---|---|---|
| 1 | PO-20, PO-22, PO-24 | RAHUL, `dcm-portal/login` then the landing page; wireframe as Rahul; both windows 1280 px wide | Compare header, greeting, counts, strip, Quick access, menu panel, fonts, spacing, texts. | Same layout and wording. Accepted differences only: no demo bar, no theme button, Font APEX icons, AA colours (buttons, badge, Continue card `#007bb0`), your own data. Note every other difference. |
| 2 | PO-21, PO-25 | RAHUL, DevTools device toolbar 360 x 740, wireframe the same | Compare; scroll; resize slowly to 1280. | No sideways page scroll; search is an icon; counts hidden below 760 px; columns stack; same behaviour as the wireframe. |
| 3 | PO-26, PO-31 | RAHUL, PRIYA, AMIT, DCM_ADMIN | Count the tiles; use the arrows, the Left/Right keys, the trackpad. | 10, 5, 20, 30 tiles; PRIYA has no FIN tile; left arrow disabled at the start, right at the end (both disabled when all fit). |
| 4 | PO-32, PO-33, PO-35 | RAHUL | Hover quickly and slowly over tiles; Tab to a tile; tap (touch mode); type in the filter (`journal`, `zzz`); click *Open app* of Finance. | Panel switches (about 90 ms on hover, at once on focus/tap), tile highlighted, fade; a click or tap selects and does not leave the page; filter hides menus and shows "No menu matches this filter."; *Open app* opens `DCM-FIN` Home. |
| 5 | PO-27, PO-34, PO-35 | RAHUL | Click *Chart of Accounts* (placeholder page opens), return to the portal; check Continue card, Recent pages, Most used; click *Resume* and a most-used row. | Continue card shows the page, "Finance & Accounts" and a time ago; Resume opens it; most-used row selects its tile and panel; the page opened last is selected on load. |
| 6 | PO-36 | RAHUL, then PRIYA | Type `jour`, `stock`, `zzz`; use Up/Down, Enter, Esc, click outside; at 360 px use the search icon. | Up to 9 results with application and category; Enter opens the first/active one; PRIYA finds no FIN menu; "No menu found in your applications." for no match. |
| 7 | PO-37, PO-38 | RAHUL | Open the avatar menu; *Reset menu preferences*; then *Sign out*; click the bell. | Name, designation and unit shown; reset shows "Menu preferences cleared. You will be asked again."; sign out returns to the sign-in page and `dcm-fin/home` asks for a login; the bell does nothing. |
| 8 | PO-28, PO-29 | PRIYA; no session | PRIYA types `dcm-fin/home`; open `dcm-portal/home` in a private window. | FIN refused ("You are not allowed to use this application."); the private window shows the sign-in page. |
| 9 | PO-40, PO-41 | RAHUL, keyboard only | Tab through the whole page; use search, strip, filter, user menu; Esc. | Everything reachable, visible focus ring, "Skip to main content" works, no trap. |
| 10 | PO-44, PO-45, PO-47, PO-48 | RAHUL, DevTools | Console while using every function; Elements (no `style=` / `<style>` written by us); Network (all requests to the same host, fonts and css/js from `/files/static/v...`). | No CSP violation or error in the Console; one origin only; versioned file names. |
| 11 | PO-50, PO-51, PO-52 | RAHUL, Chrome Lighthouse (desktop and mobile, incognito) | Run it on the landing page and on the sign-in page. | Accessibility 100, Best Practices 100; SEO about 63 because of `noindex` (D-058); write down Performance and LCP (headless Chrome could not score it). |
| 12 | PO-18 | the client | Open `colour-comparison.html`. | The client chooses the AA colours or the wireframe colours. |
| 13 | PO-66 | demo users | Before a demo grant only FIN and INV, click every tile, menu, Resume, search result. | No APEX error page. |
| 14 | PO-70 | no session, `dcm-portal/login`, `dcm-fin/login`, `dcm-inv/login`; wireframe sign-in beside it | At 1280 px: compare with the wireframe sign-in. | Two panels, centred form, visible Sign In button. |
| 15 | PO-71 | RAHUL | Wrong password, then the right one. | Error message, no layout break; then the landing page. |
| 16 | PO-72 | RAHUL, 1440, 1920 px and wider (zoom out to 50 % if the screen is small) | Look at both sides of the landing page. | No empty band left or right. |
| 17 | PO-73 | RAHUL, device toolbar 360, 400, 768, 1024 px | Landing page and sign-in page at each width; compare with `screenshots/`. | No sideways scroll (except the tile strip), no overlap, no clipped text. |
| 18 | PO-74 | App Builder, `DCM-PORTAL` page 1 | Look at the regions. | Five regions, no Static Content. |

After the run send the results; they are written to `test-results.md` as Run 2.

## Added after the feedback of 2026-12-03 (browser run sheet, steps 14 to 18)
| Id | Test | Expected |
|---|---|---|
| PO-70 | Open `dcm-portal/login`, `dcm-fin/login`, `dcm-inv/login` at 1280 px next to the wireframe sign-in | Two panels: dark brand panel (brand, headline, text, 18 icons) left, form right; Username, Password and a visible **Sign In** button in the centre of the right panel; at 760 px or less one column, icon grid hidden |
| PO-71 | Wrong password, then a right one | Error message shown, no layout break; right password lands on the portal landing page |
| PO-72 | Landing page at 1280, 1440, 1920 px and wider | No empty band left or right; header full width; content from the 2 % gutter to the other gutter; Quick access 360 px, Menus take the rest |
| PO-73 | Landing and sign-in at 360, 400, 768, 1024, 1280, 1440, 1920 px | No sideways scroll (except the tile strip), nothing overlapping, no clipped text; below 960 px the columns stack (Quick access, then Menus) |
| PO-74 | Page Designer / page source of `HOME` in `DCM-PORTAL` | Five regions (Header, Greeting and counts, My applications, Quick access, Menus), each one function of `dcm_portal_ui_pkg`; no Static Content region |

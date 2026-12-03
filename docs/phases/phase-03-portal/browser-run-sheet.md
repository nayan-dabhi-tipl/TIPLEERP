# Phase 03 - Browser run sheet (for the project lead)

Written 2026-12-03. Only you and Claude Code test Phase 03 (D-068); the client is not part of any test.
Everything in this sheet needs you in a real Chrome browser. Everything else is run by Claude Code (group A, list at the end).

## Before you start
- Use **Chrome in an Incognito window with no extensions** (Lighthouse needs this). Open the wireframe `docs/reference/wireframe-dcm-erp-landing.html`
  in a second tab.
- Base address: `https://<host>/ords/r/tiplerp/` (the same host as in phase 02). Start pages: `dcm-portal/login`, `dcm-fin/home`, `dcm-inv/home`.
- You type every password yourself. No password is written in any file.
- The sheet is in the order of the users, so you sign in to each user once. Sign out at the end of each user's block.
- After each step write **PASS** or **FAIL** and one line of notes. For Lighthouse write the scores. Send the list to Claude Code; it is recorded as Run 4 in `test-results.md`.
- Only step 13 needs SQLcl. The two scripts are in `database/tests/`. Claude Code has **not** run them. Run them yourself when step 13 says so.

## Block 0 - nobody signed in

| Step | Test | Open | Do | You should see |
|---|---|---|---|---|
| 1 | PO-51 | `dcm-portal/login` in a new Incognito window | Open DevTools (F12), tab **Lighthouse**. Run it for **Desktop**, then for **Mobile**, three times each (Navigation mode, all four categories). Write the median of each score, and LCP, CLS, TBT. | Accessibility 100, Best Practices 100. SEO about 63: the only failed audit is "Page is blocked from indexing" (this is decided, D-058). Write the Performance number as it comes. |

## Block 1 - DCM_ADMIN (30 applications)

| Step | Test | Open | Do | You should see |
|---|---|---|---|---|
| 2 | PO-62 (MA-05) | In a **new Incognito window** with no session, type `dcm-inv/home` | Look at the page. Sign in as DCM_ADMIN. | The sign-in page appears first. After you sign in, the INV home page opens (the page you asked for). |
| 3 | PO-62 (MA-03, MA-42) | Same window. Type `dcm-fin/home`. Then type it again with `?session=` removed or added (as you like). | Look for a login page. Look at the user name in the header. | FIN opens at once, no second login, same user name. |
| 4 | PO-26 | `dcm-portal/home` | Count the application tiles (use the arrows). Read the line under "My applications". | 30 tiles. Text "30 of 30 applications assigned to you". The stat block shows 30 applications. |
| 5 | PO-22 | Same page | Scroll the tile strip to see all 30 tiles. Look at the icon colour and the white or dark text of each tile, and select a few (hover). | Every tile text is readable. The 8 application colours look like the wireframe. The selected tile has the coloured bottom bar. |
| 6 | - | Header menu (avatar) | Click **Sign out**. | The sign-in page opens. |

## Block 2 - RAHUL (10 applications)

| Step | Test | Open | Do | You should see |
|---|---|---|---|---|
| 7 | PO-26 | `dcm-portal/login`, sign in as RAHUL | Count tiles. Read the greeting and the line under it. | 10 tiles. "Good morning / afternoon / evening, Rahul" for your local time. Text "10 of 30 applications assigned to you". |
| 8 | PO-22 | Wireframe tab (choose Rahul in its demo bar) next to the portal tab, both at the same width | Compare these 6 states in both: (1) first load, (2) a tile hovered, (3) a tile focused with the Tab key, (4) a tile selected (clicked), (5) text typed in the menu filter (try `journal`), (6) search results open (type `jour` in the top search). | Same colours, borders and shadows. The selected tile has the coloured bottom bar and tint. The menu panel fades in. Only the accepted differences: no demo bar, no theme button, slightly different icon shapes, the darker blue of D-049. |
| 9 | PO-62 (MA-06) | Portal, panel **Finance and Accounts**, click **Open app** | Then type `dcm-inv/home` in the address bar. Afterwards open a FIN menu page (for example **Chart of Accounts**), press the browser **Back** button, and look at "recent pages", Continue card and Recent pages (PO-75). | FIN opens. INV shows "You are not allowed to use this application." and no page content. After Back the counts and Quick access already show the page you just opened, with no manual refresh (PO-75). |
| 10 | PO-51 | In FIN, open a menu (for example **Chart of Accounts**) | Lighthouse on that page, Desktop and Mobile, three runs each. | Accessibility 100, Best Practices 100. Write all scores. |
| 11 | PO-50 | `dcm-portal/home` | Lighthouse on the landing page, **Desktop** and **Mobile**, three runs each. Write the median of Performance, Accessibility, Best Practices, SEO, and LCP, CLS, TBT. | Accessibility 100, Best Practices 100, SEO about 63 (noindex only). Performance: aim desktop 90 or more, mobile 75 or more. A lower number is written down with the failed audits; you decide to fix or to accept. |
| 12 | PO-41 | `dcm-portal/home` | Turn on a screen reader (NVDA on Windows, VoiceOver on Mac). Move through: the page title and headings, the top search, the user menu, the tile strip and its arrows, a selected tile, the menu panel after a tile gets focus, the search results. | One main heading. The regions are announced (header, main). A tile says it is selected. A panel change is announced politely. Every icon-only button has a name. If you have no screen reader, write BLOCKED and tell Claude Code. |
| 13 | PO-47 | SQLcl (as WKSP_TIPLERP) from the repository folder: `@database/tests/phase_03_xss_setup.sql`. Then reload the portal tab. | Look at: the brand text in the header, the user menu (unit line), the tile "Purchase", the Finance panel (the menu "Balance Sheet"), the top search (type `bal` and `pur`), hover tooltips, and click **Balance Sheet** once, then return to the portal and look at the Continue card and Recent pages. Open the Console (F12). | The test texts (`<img src=x onerror=alert(1)>`, `"><script>alert(1)</script>`, `a&b "q" 'x'`) are shown as **plain text**. No alert box, no broken layout, no red error in the Console. When done, run in SQLcl `@database/tests/phase_03_xss_cleanup.sql` and reload: the normal names are back (DCM Shriram, Purchase, Balance Sheet, Corporate Office, New Delhi). **Run the cleanup even if a check failed.** |
| 14 | - | Header menu | Click **Sign out**. | The sign-in page opens. |

## Block 3 - PRIYA (5 applications)

| Step | Test | Open | Do | You should see |
|---|---|---|---|---|
| 15 | PO-26 | `dcm-portal/login`, sign in as PRIYA | Count tiles and look for Finance. Read the first name in the greeting. | 5 tiles, no Finance tile. "Priya" in the greeting. |
| 16 | PO-62 (MA-07) | Portal, open an INV menu or INV **Open app** | Then type `dcm-fin/home`. | INV opens. FIN is refused ("You are not allowed to use this application."). |
| 17 | - | Header menu | **Sign out**. | The sign-in page opens. |

## Block 4 - AMIT (20 applications)

| Step | Test | Open | Do | You should see |
|---|---|---|---|---|
| 18 | PO-26 | `dcm-portal/login`, sign in as AMIT | Count tiles. Use the arrows and the Left and Right keys. | 20 tiles. The left arrow is off at the start, the right arrow at the end. |
| 19 | PO-62 (MA-08) | Portal, open INV, then type `dcm-fin/home` | Look at both results. | INV opens. FIN is refused. |
| 20 | - | Header menu | **Sign out**. | The sign-in page opens. |

## Block 5 - review (no browser)

| Step | Test | Open | Do | You should see |
|---|---|---|---|---|
| 21 | PO-65 | `docs/phases/phase-03-portal/review-checklist.md` | Read the 17 items and the doubts. Fill in reviewer name and date, decide the doubts, set the decision. | Status PASS (or a list of returned items). |

**21 steps** (20 in a browser, step 13 also needs SQLcl, step 21 is the review). After your results are recorded, Claude Code runs the group A tests.

## Which tests are in this sheet (group B) and which are not (group A)

Group B (you): PO-22 (steps 5, 8), PO-26 (steps 4, 7, 15, 18), PO-41 (12), PO-47 (13), PO-50 (11), PO-51 (1, 10), PO-62 (2, 3, 9, 16, 19), PO-65 (21).
Group A (Claude Code, headless Chrome, SQLcl, scripts), run after this sheet: PO-16, PO-20, PO-21, PO-23, PO-24, PO-25, PO-27, PO-28, PO-29, PO-35, PO-39,
PO-40, PO-42, PO-43, PO-48, PO-49, PO-52, PO-60 (forced password change part), PO-63, PO-64, PO-66. PO-18 is closed (D-068).

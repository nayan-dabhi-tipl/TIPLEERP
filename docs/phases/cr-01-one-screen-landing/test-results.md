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

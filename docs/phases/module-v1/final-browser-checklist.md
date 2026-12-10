# Module v1 - final browser checklist (project lead)

What to test by hand in Chrome before merging `module-v1`. Every item below was also run by the automated checks
(results in [test-results.md](test-results.md)); this list is the human look: layout, colours, wording, keyboard.

> **Rule (D-153, accepted with this condition):** never run suite R or `tools/test/fixture_window.sh` while a client
> demo is running on DEV. Tell Claude Code before a demo; it then runs only read-only checks and the demo check.

Sign in with the five demo users (their own passwords; nothing here changes them). Use a normal Chrome window at
1366 x 768 or larger, then repeat the marked items at phone width 360 (DevTools > Toggle device toolbar > 360 x 740).

## 1. Per demo user

| User | Expected on the portal | Check |
|---|---|---|
| DEMO_ADMIN | all 13 DCM applications + **Admin Console** tile (gear) at the end of the strip | [ ] |
| DEMO_PLANT | DPID, MOC, ILMS, TPMS, CMIS, HWD, VEHMS, CMA; no Admin Console tile | [ ] |
| DEMO_HR | IDEA, RNRSS, RNRAPP, VMS, PAMA, VEHMS; no Admin Console tile | [ ] |
| DEMO_SAFETY | ILMS, MOC, TPMS, HWD, CMA; no Admin Console tile | [ ] |
| DEMO_EMP | IDEA, RNRSS, VMS, PAMA; no Admin Console tile | [ ] |

For each user:
- [ ] Sign-in works; the greeting shows the user's name; the strip shows exactly the applications above.
- [ ] Hover / click a tile: the menu panel switches; open one menu: the application opens on that page or on its
      Coming soon page with the menu name as title.
- [ ] Inside an application: the menu shows only that application's entries; **All apps** returns to the portal.
- [ ] Type an application address that is not granted (for example `.../r/tiplerp/dcm-moc/home` as DEMO_EMP): the page
      says "You are not allowed to use this application".
- [ ] User menu > **Sign out**; the Back button does not show the portal again without signing in.
- [ ] Phone width 360: portal header, strip arrows, menu panel and Sign out are usable.

## 2. Themes (each of the 7, Light and Dark = 14 variants)

DCM, Original wireframe, Midnight Indigo, Mocha Mousse, Crimson Charcoal, Navy & Gold, Olive Sage.
- [ ] User menu > Theme: choosing a theme or mode applies at once, without reload or flash; reload keeps it.
- [ ] In each variant look at: portal header, tiles, Quick access, menu panel; one business application home and one
      report page; the Admin Console Applications list (Interactive Report) and one dialog. No unreadable text, no
      leftover blue Universal Theme colour.
- [ ] Mode System follows the operating system setting.

## 3. Admin Console (as DEMO_ADMIN) - every screen

Open the console from the Admin Console tile. On every screen: the heading is right, Tab reaches every control with a
visible focus ring, nothing overflows at width 360.

- [ ] **Dashboard** - counts plausible (13 active applications), latest changes and errors listed.
- [ ] **Branding** - change the company name and save; the header preview and the portal header show it; change it
      back. Upload a PNG logo under 500 KB (accepted) and a file over 500 KB or a GIF (refused with a reason). Remove
      logo returns to the short name.
- [ ] **Themes** - hide one shipped theme for users and save: it disappears from the user Theme dialog; allow it again.
      Company default theme and mode save. Copy a theme into a client theme (for example `ZZ_TEST`).
- [ ] **Theme customizer** - open `ZZ_TEST`: change a colour, the live preview follows at once; **Check contrast**
      lists the pairs; **Reset** brings back the stored colours; **Copy CSS** puts the CSS on the clipboard; **Save**
      works only for client themes (shipped themes show no Save). Then hide `ZZ_TEST` for users on **Themes**; the
      console never deletes a theme, so the rows stay until the cleanup below.
- [ ] **Applications** - add an application `ZZ_DEMO` with alias `ZZ-DEMO` (no APEX application): give it to a role
      you hold, then on the portal its tile and menus open the portal's **Coming soon** page. Edit name, icon, colour
      and order; the code is read only after the first save. Deactivate it at the end.
- [ ] **Menus** - choose an application, add a menu linked to a page alias that does not exist (Coming soon), edit,
      reorder, deactivate.
- [ ] **Menu sync** - choose a DCM application: the preview shows New / Changed / Removed lines (or none); apply
      nothing unless you mean to.
- [ ] **Menu categories** - add one, edit it; deleting a category that menus use is refused.
- [ ] **Roles and access** - open a role; the shuttle shows its applications; ERP_ADMIN cannot be deactivated.
- [ ] **Users** - add a test user, give a role, **Lock** / **Unlock**, **Reset password** (typed twice, never shown
      again; the user must change it at the next sign-in), deactivate. Locking your own account is refused.
- [ ] **Parameters** - open one: a wrong value (text in a number, out of range) is refused with the reason; Restore
      default works.
- [ ] **Feature switches** - turn GLOBAL_SEARCH off: the portal search box disappears; turn it on again. The same for
      QUICK_ACCESS, RECENT_PAGES, MOST_USED and THEME_SWITCHER (Theme entry of the user menu).
- [ ] **Hooks** - the screen explains the contract; registering needs a client package (none in DEV): no action.
- [ ] **Change log** - every change above is listed with user, time, old and new value; no password anywhere.
- [ ] Clean up what you added: set the switches and the company name back; deactivate the test application, menu and
      user. The console only deactivates, so test rows with `ZZ` codes (theme `ZZ_TEST`, application `ZZ_DEMO`, the
      menu, the user) stay in DEV; tell Claude Code to remove them (ZZ test-data rule, CLAUDE.md section 9). Change log
      rows of your actions stay: they are the audit trail.

## 2a. Premium themes (module-v2 PART B): Advance and Liquid Glass, Light and Dark = 4 variants

Screenshots of every screen below are in [premium-themes/](premium-themes/) (method and tokens in its README).
- [ ] User menu > Theme lists 9 themes with a swatch, Advance and Liquid Glass included; the choice applies at once and
      is kept after a reload and after signing in again (saved per user). DCM stays the company default.
- [ ] Advance: floating frosted header and menu column, accent gradient on hot buttons and the current menu entry,
      window-style dialogs with the three coloured buttons, toasts top right.
- [ ] Liquid Glass: lighter glass, capsule buttons, fields and tabs (segmented), sheet dialogs with a grabber, toasts
      top centre, solid accent buttons.
- [ ] In each of the 4 variants: sign-in, landing, one application home, one report page, one modal dialog, the user
      menu open, the Admin Console theme page. No unreadable text on the brightest or darkest part of the background.
- [ ] DCM (and the other six themes) look exactly as before. The PART E pixel comparison found the report pages
      identical; the landing differs only by the time-of-day greeting; the application home differs because PART D
      replaced the side navigation by the application menu (the baseline predates PART D). Please confirm by eye that
      `premium-themes/classic-dcm-*` show DCM colours, header and cards as before (test-results.md, PART E).
- [ ] Optional: Chrome DevTools > Rendering > "Emulate CSS prefers-reduced-transparency: reduce" and "prefers-reduced-
      motion: reduce": solid surfaces, no motion.
- [ ] Admin Console > Theme customizer, a copy of Advance: the "Design (premium themes)" region lists the tokens;
      change ACCENT_START / ACCENT_END and save: the accent changes (README section 5).

## 2b. Application menu (module-v2 PART D, Phase 04 full)

As DEMO_ADMIN, then once as DEMO_EMP:
- [ ] First time in an application: the dialog "How do you want the <application> menu?" opens by itself; Esc does
      not close it; Skip gives the default (Top, Icon + label).
- [ ] Top: the categories open as menus (click, arrow keys, Esc); the switcher lists your applications; the search
      ("/" focuses it) finds menus of other applications too and Enter opens one.
- [ ] User menu > **Customize menu**: try Left and Right with Icon + label, Label only and Icon only (tooltips on
      hover and on keyboard focus); with "Use this setting for all my applications" unticked only this application
      changes.
- [ ] Repeat a few combinations in Advance and Liquid Glass (floating glass column) and in one classic theme.
- [ ] Breadcrumb of a menu page: Home > Application > Category > Page.
- [ ] Tab from the top of a page: the skip link is first; Enter moves the focus past the header and the menu.
- [ ] User menu > **Reset menu preferences** > OK: the first-visit dialog opens again.
- [ ] Copy the address of a menu page, sign out, paste it: after signing in you land on that page (CR-03); as
      DEMO_EMP an application that is not granted is still refused.
- [ ] Phone width 360: the menu is one strip under the header, no sideways scrolling.

## 4. Decisions D-144 to D-154

Accepted by the project lead on 2026-12-09 (D-153 with the demo condition above).

| Id | Topic |
|---|---|
| D-144 | Code that uses objects of numbered upgrades runs after them (`# after_upgrades` in the manifest) |
| D-145 | `users.csv` column `admin` grants ERP_ADMIN; the loader never removes it |
| D-146 | The 17 removed DCM applications were deleted, not deactivated |
| D-147 | 7 themes x Light/Dark, full Universal Theme coverage by one static file, retired core themes switched off |
| D-148 | Admin Console as core application PTL-ADMIN, own per-page authorization, all writes through `ptl_admin_pkg` |
| D-149 | Users: administrator lock without automatic unlock; password reset typed by the administrator; last-admin protection |
| D-150 | Applications may be registered before their APEX application exists (portal Coming soon page) |
| D-151 | Parameter rules table; feature switches enforced in the portal (NOTIFICATIONS reserved) |
| D-152 | Client hooks: registry, guards, fail-open; not yet called by the core flows |

## 4a. Decisions D-155 to D-159 (PROPOSED, autonomous, module-v2)

| Id | Topic |
|---|---|
| D-155 | Design profile mechanism (data-driven profiles and tokens, attributes on `<html>`, `ptl-design.css`) |
| D-156 | Advance theme (core theme, offered to DCM by the allow-list migration) |
| D-157 | Liquid Glass theme |
| D-158 | Phase 04 full: application menu (deviations Q43 standard template, Q49 own h1, Q50 file names) |
| D-159 | NOTIFICATIONS stays a placeholder (PART C4) |

## 5. Open defects and open items

See [test-results.md](test-results.md), section "Open items". In short:
- ~~Hook points not yet called by the core flows~~: done in module-v2 PART C1.
- NOTIFICATIONS is a reserved switch; the bell is a placeholder (D-159).
- MENU_CUSTOMIZE_DIALOG now also switches the in-application Customize menu and Reset entries (module-v2 PART D).
- PART C3 partly done: the module-v2 tests (hook, theme, menu) use only temporary ZZ data and run in suite R; the older
  suite R steps still need the sample fixture window (D-153). See test-results.md, open items.
- New classic screenshot baseline needed after PART D before the next theme change (module-v2 PART E).
- D-155 to D-159 are PROPOSED (autonomous): accept or change them.

## 5a. module-v2 PART E state (2026-12-10)

| Item | State |
|---|---|
| Suite R | `mv2-e2` PASS 7 of 7 after the DEF-mv2-01 fix (with the passed steps of `mv2-e`: all 31 steps PASS) |
| Demo check | 52 PASS, 0 FAIL; counts equal |
| Menu shell check (full) | MN-01..MN-12 PASS, 99 combinations; counts equal |
| Screenshots | 28 `advance-*`, 28 `liquid-*`, 9 `phone-*`, 9 `classic-*` in `premium-themes/` |
| Backup | `~/dcm-backups/20261210-140059`, manifest OK |
| Leftovers | 0 `ZZ` rows, 0 invalid objects, no password file; fixture window closed, 13 client applications active |
| Tag | `module-v2-ready` on the PART E commit (local only) |

## 6. Merge and push (project lead only; Claude Code never pushes or merges)

```bash
cd ~/projects/ptl-erp-portal
git status                       # must be clean
git log --oneline before-module-v1..module-v1
git push origin module-v1 --tags # branch and the tags before-module-v1, module-v1-ready, module-v2-ready
# merge into the main line after review:
git checkout phase-03b
git merge --no-ff module-v1 -m "Merge module-v1"
git push origin phase-03b
```

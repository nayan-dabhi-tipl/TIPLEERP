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

## 5. Open defects and open items

See [test-results.md](test-results.md), section "Open items". In short:
- Hook points are registered and testable from the console but not yet called by the core flows (D-152).
- NOTIFICATIONS is a reserved switch; the bell is a placeholder.
- MENU_CUSTOMIZE_DIALOG hides only "Reset menu preferences" in the portal.

## 6. Merge and push (project lead only; Claude Code never pushes or merges)

```bash
cd ~/projects/ptl-erp-portal
git status                       # must be clean
git log --oneline before-module-v1..module-v1
git push origin module-v1 --tags # branch and the tags before-module-v1, module-v1-ready
# merge into the main line after review:
git checkout phase-03b
git merge --no-ff module-v1 -m "Merge module-v1"
git push origin phase-03b
```

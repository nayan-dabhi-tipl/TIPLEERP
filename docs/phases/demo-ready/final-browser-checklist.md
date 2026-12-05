# Demo ready - Final combined browser checklist (the project lead)

The only manual browser test of Phase 03c and of the demo (D-130). Everything below was already proven by the automated
tests (`test-results.md` Runs D1 to D9); this checklist is what a person must see once with their own eyes before the merge.
Time: about 45 minutes. Write the results into the template at the end and give them to `/next-step` (task T14).

## 0. Before you start
1. **Demo password.** If not done yet: SQLcl, connected as WKSP_TIPLERP, in `clients/dcm/database/scripts`, run
   `@set_demo_passwords.sql` (hidden prompt; answer `A` for all list users; for the demo, answer `N` to "must change at first
   sign-in" unless you want the change-password page in the demo).
2. Chrome, **Incognito window, no extensions**. Address: the portal of the workspace, `.../ords/r/tiplerp/ptl-portal/home`.
3. Open F12 > Console once at the start and keep an eye on it: **no red error** anywhere (item 1.4).
4. The five demo users belong to these access groups (`clients/dcm/users.csv` says who is who):

   | Group (role) | Applications | Not granted - use for the refusal check |
   |---|---|---|
   | `DCM_ACCESS_01` | 15 | `dcm-idea` |
   | `DCM_ACCESS_02` | 10 | `dcm-idea` |
   | `DCM_ACCESS_03` | 8 | `dcm-hwd` |
   | `DCM_ACCESS_04` | 5 | `dcm-hwd` |
   | `DCM_ACCESS_ALL` | 30 | - (has every application) |

## 1. Phase 03c checks (the old T23, adapted to the demo data)
The sample users RAHUL, PRIYA and AMIT are **inactive** for the demo (D-135, `samples/demo/deactivate_samples.sql`);
DCM_ADMIN is the emergency local administrator and stays active.
1. **Sample users.** Sign-in as RAHUL is refused (inactive). DCM_ADMIN signs in and sees an empty portal (its role grants only
   the inactive sample applications) - expected.
2. **Session switch** (browser check B of 03c T08): sign in as a user of group 01, open one application and one menu entry
   (Coming soon). Press Back until the sign-in page, sign in as a user of group 04: the `session=` number in the address is
   **new**, the tiles and Recent pages are only those of the second user. Paste the first user's old address: the **sign-in
   page** appears. The application of step 2 opens or is refused as the second user's group allows.
3. **Sign-out** (03c T08a): Sign out from the user menu (top right); paste the address of before the sign-out: the **sign-in
   page** appears.
4. **Console:** no red error during 1.1 to 1.3.

## 2. Demo checks per demo user (repeat for each of the five users)
| # | Check | Expected |
|---|---|---|
| 2.1 | Sign in on the portal | the landing page with the greeting and the user's name |
| 2.2 | Tiles / application strip | exactly the number of applications of the user's group (table in 0.4), with their icons |
| 2.3 | Open an application **with its own menus** (most of them) | header: company brand and the application name; left menu: Home, the categories, the menu entries; the home page shows the application name and one card per menu |
| 2.4 | Open an application with the **standard menu set** (any of `DCM-IDEA`, `DCM-HWD`, `DCM-VMS`, `DCM-CMA`, `DCM-PTW` that the user has) | six entries: Dashboard, Masters, Transactions, Approvals, Reports, Setup |
| 2.5 | Click a menu entry (left menu or card) | the **Coming soon** page: the menu name as title, application and category, "This screen is under development.", buttons to the application home and All apps; breadcrumb Home > Application > menu name; the entry is highlighted in the left menu |
| 2.6 | "All apps" (top right) | back on the portal, still signed in; Recent pages / Continue shows the menu just opened |
| 2.7 | Portal: open a menu of another application from the Menus panel | the Coming soon page of that application, same session |
| 2.8 | Refusal: change the address to the application of column 3 of table 0.4 (`.../ords/r/tiplerp/<alias>/home`) | "You are not allowed to use this application" |
| 2.9 | Phone width: F12 > device toolbar, **360 x 800** | portal and one application: no sideways scrolling; the left menu is behind its button (hamburger) and opens on a tap; the header still shows the application name |
| 2.10 | Sign out | the sign-in page; Back does not show the user's pages |

Shortcut: do the full table for one user of group 01 and the ALL user; for groups 02, 03 and 04 check 2.1, 2.2, 2.8 and 2.10.

## 3. Demo script (about 10 minutes)
1. **Sign-in page** - "one sign-in for all 30 applications".
2. Sign in as the **ALL** user: the landing page with all 30 applications, grouped tiles, the greeting; type in the search
   ("permit", "canteen") - menus of every application are found.
3. Open **Permit to Work** (or any key application): the common header, the application's own menu on the left, the home with
   its screens as cards. "Every application looks and works the same."
4. Click a screen: the **Coming soon** page - "the screens are built one by one; the menu, access and navigation are ready".
5. **All apps** back to the portal: Recent pages and Continue already show where you were.
6. Sign out, sign in as a **group 04** user: only 5 applications - "each user sees only what the roles allow"; type the address
   of an application not granted: refused.
7. Phone (device toolbar 360): the same portal and application on a phone.
8. Close: "the lists of applications and users are loaded from two spreadsheets; a new client is configuration, not code".

## 4. Results (copy, fill in, give to `/next-step`)
```
password set (Y/N)=
03c 1.1 sample users as expected (Y/N)=
03c 1.2 new session id, no earlier data, old address shows sign-in (Y/N)=
03c 1.3 sign-out: old address shows sign-in (Y/N)=
03c 1.4 console clean (Y/N)=
demo group 01 (Y/N, notes)=
demo group 02 (Y/N, notes)=
demo group 03 (Y/N, notes)=
demo group 04 (Y/N, notes)=
demo group ALL (Y/N, notes)=
phone 360 ok (Y/N)=
03c review decision (PASS / PASS WITH CONDITIONS / RETURN)=
demo decision (PASS / RETURN)=
merged and pushed (Y/N)=
```
The 03c review: read `docs/phases/phase-03c-extensibility/review-checklist.md` and fill in reviewer, date and decision
(condition C-03c-1 stays for Phase 08).

## 5. Merge and push (only after PASS; run them yourself - Claude Code never pushes)
`demo-ready` contains `phase-03c` (it was made from it), so one merge brings both to `main`.
```
cd ~/projects/ptl-erp-portal
git status --short                      # must be empty
git switch main
git merge --no-ff demo-ready -m "Merge Phase 03c and demo-ready into main"
git push origin main
git push origin phase-03c demo-ready
git push origin --tags                  # before-demo, phase-03c-ready, demo-ready and the earlier tags
git switch demo-ready
```
If the test finds a problem: do not merge; write the result template with RETURN and the notes, and type `/next-step`.

# Demo ready - Test plan

| Id | Area | Pass rule |
|---|---|---|
| SH | in-app shell (T02) | `tools/test/check_app_shell.js`: header (company, application name), All apps to the portal in the same session, user menu with sign-out, left menu equals the database (categories and menus the user may see), breadcrumb Home > App > Page, exactly one h1, the skip link moves the focus to the main content, keyboard reaches the menu, phone width 360: menu collapsed, no horizontal scroll; axe 0, CSP clean, no console error |
| CS | Coming soon (T03) | every menu entry without a page opens Coming soon with application, menu and category; an unknown or foreign menu code shows a neutral text; links back work; no free text in the URL |
| SM | standard menus, home cards (T04) | an application without menus gets the six standard entries; the home page shows the application name and one card per menu |
| LD | loader (T05) | `core/tools/test/test_load_client_lists.py`: every validation error found before anything is loaded (nothing loaded on any error); codes and aliases generated; roles per user group; no password in any file |
| DR | dry run (T06) | the 30 sample applications generated from the starter in the test range, one login, shell, menu, Coming soon, refusal; everything removed again (applications, rows), counts equal |
| DS | demo settings (T07) | debugging off (a `debug=YES` URL does not switch on debug), no developer toolbar, an unexpected error shows the friendly page and is logged |
| TH | ready-made themes (CR-02, D-142) | contrast checker passes all 38 core and client Light/Dark variants; DCM picker shows DCM, Original Wireframe and all 11 project-lead palettes; Light and Dark apply across portal and an app, preferences persist and follow the user; sign-in remains on company default; axe 0 and CSP clean |
| R | regression | `bash tools/test/run_suite_r.sh <label>` PASS (stops at any FAIL) |
| DM | demo check (T11) | `tools/test/check_demo.js` for every demo user: tiles equal their applications, every application opens, every menu opens Coming soon (or its page), a non-granted application is refused, sign-out ends the session |

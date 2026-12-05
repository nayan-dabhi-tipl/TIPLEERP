# Demo ready - Test results

Runs are added by the tasks (Run D0, D1, ...). Suite R runs through `tools/test/run_suite_r.sh` (DEF-03c-03).

## Run D0 - safe point and baseline (T01, 2026-12-05)
| Check | Result |
|---|---|
| tag `before-demo` | on `93fc37b` |
| backup `~/dcm-backups/20261205-172447` (`backup_all.sh ptl`) | 252 files, manifest verified (`sha256sum -c`), `RESTORE.md`, mode 700; a first call without the prefix used the old default `dcm` and wrote only an empty DDL folder: renamed `20261205-172307.incomplete` |
| counts snapshot `demo0` | written |
| `run_suite_r.sh --selftest` | PASS |
| baseline of the tests | Run P18 of Phase 03c (same code, 15:01 to 16:05) |

## Run D1 - in-app shell (T02, 2026-12-05)
| Check | Result |
|---|---|
| `check_app_shell.js` (DEMO-FIN as RAHUL, DEMO-INV as PRIYA, temporary ZZSH users) | 48 PASS, SUMMARY all PASS: header brand and app name, left menu equals the DB (after expandAll), breadcrumb Home > App > Page, one h1, axe 0, skip link bypasses header and nav, keyboard focus in the tree, All apps and Sign out, menu page marked current, phone 360 (nav hidden, toggle visible, no overflow), All apps opens the portal in the same session, no CSP event or console error, temporary users removed |
| Lighthouse app home (desktop and mobile) | Accessibility 100, Best Practices 100 (mobile was 90 before the navigation bar labels were made visually hidden instead of `display:none` below 479 px); SEO not judged on app pages (bar: A11y and BP) |
| `run_suite_r.sh demo-t02` (phase_01, phase_02, phase_03, phase_03b, check_core, smoke, access, starter, sync_check, docs_links, counts) | SUITE R PASS, 21 min |

## Run D2 - Coming soon (T03, 2026-12-05)
| Check | Result |
|---|---|
| `check_app_shell.js` with part "Coming soon" (temporary menu entry `ZZ_SOON` without a page in DEMO-FIN and DEMO-INV; counts snapshot `t03` / compare: no difference) | 73 PASS, SUMMARY all PASS: left menu links the entry to `coming-soon?request=ZZ_SOON` (with checksum); h1 = menu name, one h1; application and category; "This screen is under development."; links to the application home and All apps; breadcrumb Home > App > menu name; entry marked current; axe 0; visit recorded as the menu entry (alias and name); a changed request value is refused by APEX and never shown; the portal links the entry (Menus, Recent pages) to Coming soon and the link opens it in the same session; temporary menus and users removed |
| `upgrade_core.py` | 3 scripts applied (`ptl_shell_pkg` spec and body, `ptl_portal_ui_pkg` body), 0 invalid objects |
| `run_suite_r.sh demo-t03` (database scripts, check_core, smoke, access, starter, sync_check, docs_links, counts) | SUITE R PASS, 21 min |

## Run D3 - app home cards (T04, 2026-12-05)
| Check | Result |
|---|---|
| `check_app_shell.js` with part "home" (counts snapshot `t04` / compare: no difference) | SUMMARY all PASS: h1 = application name; one card per menu entry of the database in menu order (DEMO-FIN 16 incl. the temporary `ZZ_SOON`, DEMO-INV 12); one heading per category; the card of an entry without a page opens Coming soon; every card link in the same session; axe 0 |
| `check_lighthouse.js` | sign-in, landing and the DEMO-FIN home (cards), desktop and mobile: Accessibility 100, Best Practices 100; SEO 63 with only is-crawlable failing on the public/portal pages (D-058) |
| `run_suite_r.sh demo-t04` | SUITE R PASS, 20 min |
| standard menu set | created by the loader; tested with T05 (Run D4) |

## Run D4 - loader of the client lists (T05, 2026-12-05)
| Check | Result |
|---|---|
| `upgrade_core.py` | `ptl_loader_pkg` spec and body applied, 0 invalid objects (first body attempt failed: a private function used inside SQL, ORA-00904; fixed with a local variable) |
| `test_load_client_lists.py --db` (counts snapshot `t05` and `t05b` / compare: no difference) | 38 PASS, SUMMARY all PASS: 14 planted errors refused with nothing loaded, all errors listed in one run, plan (codes, aliases, categories, standard set, roles per group, no password), load into the database (2 applications, standard set `DASHBOARD..SETUP`, users and group roles, no password set), second load merges and deactivates, a user with an outside role refused with nothing changed, `remove_client` refuses a real client, test client removed (0 rows) |
| `load_client_lists.py --client dcm --check` on the templates | CHECK OK, nothing changed |
| suite R parts: database scripts, check_core, docs_links, counts | first check_core FAIL: C-09 found the client name `dcm` in the usage text and test of the core tool; made neutral (`<code>`, `ab`); then SUITE R PASS |
| `set_demo_passwords.sql` | not run (project lead only, hidden prompt); no password in any file |

## Run D5 - dry run with the 30 sample applications (T06, 2026-12-05)
| Check | Result |
|---|---|
| `dry_run_apps.py load` (test client `zz`: 30 applications with their menus and categories from the sample data, users ZZ_DR_ONE with 3 applications and ZZ_DR_ALL with ALL; random password only in `~/.cache/ptl-test`) | loader PLAN 30 applications, 2 roles, 2 users; APPLIED |
| `dry_run_apps.py generate` (new_app.py, ids 1140 to 1169 temporarily allowed, aliases ZZ-...) | 30 PASS (first attempt refused every import: `tools/apex_import.sh` accepts only `build/apex/` as build folder; copies moved there; second attempt all PASS) |
| `check_dry_run.js` | 11 PASS, SUMMARY all PASS: 30 applications imported and registered; ZZ_DR_ALL: every application opens with h1 = name, one card and one left menu entry per menu; home and Coming soon axe 0; a card opens Coming soon with the menu name; the portal links all 30; no CSP event or console error; ZZ_DR_ONE: a granted application opens, the portal links exactly the 3 granted, a fourth is refused |
| `dry_run_apps.py remove` | 30 applications removed (`wwv_flow_imp.remove_application`, only ZZ- aliases in 1140-1169), test client removed; 0 applications in the range; 0 ZZ users; build folders removed; id range removed from `tools/apex_allowed_ids.txt`; password file removed |
| counts snapshot `dryrun` / compare | every client and core data table equal; the only differences are `ptl_install_version` +2 and one package (spec and body), the T07 package `ptl_error_pkg` installed during the run - not from the dry run |

## Run D6 - demo settings (T07, 2026-12-05)
| Check | Result |
|---|---|
| `upgrade_core.py` | `ptl_error_pkg` spec and body applied, 0 invalid objects |
| `check_demo_settings.js` (counts snapshot `t07` / compare: no difference) | 14 PASS, SUMMARY all PASS: unexpected database error -> friendly text with reference and one `ptl_error_log` row with that reference (removed); ORA-20xxx keeps its text; validation message unchanged; internal APEX error -> friendly text; master, portal, starter, DEMO-FIN, DEMO-INV: availability Available, debugging Not Allowed, handler `ptl_error_pkg.handle_error`; `debug=YES` on portal and DEMO-FIN writes no debug message and shows no developer toolbar; temporary users removed. First run: 5 FAIL of the test itself (it expected the dictionary text "No", APEX says "Not Allowed"); expected value corrected, then all PASS |
| suite R | see Run D7 (the full run covers T07) |

## Run D7 - suite R before the client lists (T08, 2026-12-05)
| Check | Result |
|---|---|
| `run_suite_r.sh demo-full --with-proof --with-lighthouse` (45 min) | every step GATE PASS (phase_01, phase_02, phase_03, phase_03b database tests, check_core, upgrade_proof, upgrade_core, smoke, access, starter, landing_fit, landing_axe, meta, login, login_error, identity, css_defaults, lighthouse, counts) **except `new_app`: FAIL** "a sync of the fresh copy changes nothing" - DEF-demo-01 |
| after the fix: `run_suite_r.sh demo-full2 --only "new_app sync_check starter check_core"` | SUITE R PASS |
| `check_app_shell.js` | 83 PASS, SUMMARY all PASS (shell, Coming soon, home cards on DEMO-FIN and DEMO-INV) |
| `check_demo_settings.js` | 14 PASS, SUMMARY all PASS |
| `test_load_client_lists.py --db` | 38 PASS, SUMMARY all PASS |
| Lighthouse (in the suite) | sign-in, landing, DEMO-FIN home; desktop and mobile: A11y 100, BP 100 |
| 0 ZZ users, no application in 1140-1169, allowed ids back to 1100-1103 and 1110-1139 | yes |

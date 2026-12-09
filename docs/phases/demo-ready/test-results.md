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

## Run D8 - load and generate (T10, 2026-12-06)
| Check | Result |
|---|---|
| loader change (D-135: icon and colour only for a new application): `upgrade_core.py` + `test_load_client_lists.py --db` (counts `t10a` equal) | 2 scripts applied, 0 invalid; 39 PASS incl. "an icon chosen after the first load is kept by a second load" |
| icons of the project lead | 24 of 24 classes exist in Font APEX 2.5.1 (browser check, negative control MISSING); after the load 24 of 24 match in `ptl_app` (19 rows changed, 5 already equal from the loader's guess) |
| backup before | `~/dcm-backups/20261205-235111`, 261 files, `sha256sum -c` OK |
| `load_client_lists.py --client dcm --check` / `--apply` | CHECK OK; APPLIED, 30 applications loaded |
| DEMO-FIN, DEMO-INV removed from APEX | 1110, 1112 removed; then only 1100, 1101, 1103 |
| `generate_client_apps.py --client dcm --first-id 1110` | 30 PASS (generated, validated by the import, imported 1110 to 1139) |
| `sync_apps.py --check` | exit 0, 32 applications in step with starter 1.0.0 |
| `deactivate_samples.sql` | 30 sample applications and 3 sample users inactive; active: 30 applications (all DCM), 6 users (5 DCM + DCM_ADMIN) |
| counts `load0` compare (only the loaded rows) | ptl_app +30, ptl_menu +156, ptl_role +5, ptl_role_app +68, ptl_user +5, ptl_user_role +5; every other table equal |
| backup after | first run `20261206-002203` exported only the fixed ids 1100, 1101, 1110, 1112 (renamed `.incomplete`); `backup_apex.sh` now exports every application of the allowed ranges; `~/dcm-backups/20261206-002820`, 1134 files, `sha256sum -c` OK, 33 applications |

## Run D9 - full regression and demo check (T11, 2026-12-06)
| Check | Result |
|---|---|
| `check_demo.js` in the demo state (5 demo users as temporary copies, labelled by access group; counts `t11` equal) | 47 PASS, SUMMARY all PASS: sign-in; the portal links exactly the granted applications (15, 10, 8, 5, 30); portal and application home axe 0; every granted application opens with h1 = name and one card per menu; every menu entry opens Coming soon with the menu name (78 + 53 + 42 + 27 + 156 = 356); a not granted application refused; Sign out ends the session; no JavaScript error; copies removed. First run stopped on ORA-01785 in the test's own query (ORDER BY of a one-column select), fixed |
| `run_suite_r.sh demo-c --with-lighthouse --keep-going` in the demo state | 14 steps FAIL: they need the sample dataset (sample users active, DEMO-FIN/INV, a free business id) - DEF-demo-02; check_core, upgrade_core, starter, login, sync_check, docs_links, counts PASS |
| sample fixture window (D-136): ids 1140-1149 allowed, DEMO-FIN 1140, DEMO-INV 1142, samples active, DCM applications inactive; `run_suite_r.sh demo-c2 --with-lighthouse --keep-going` | 3 steps FAIL (phase_01 seed counts include client rows; check_access needs a permitted user for every imported application; test_new_app fixed ids) - test assumptions, DEF-demo-02; all other steps PASS incl. smoke, landing_fit, landing_axe, meta, login, login_error, identity, css_defaults, lighthouse (A11y 100, BP 100), sync_check; `check_app_shell.js` all PASS |
| after the test fixes: `demo-c3` (phase_01_tests, check_core, access, new_app) and `demo-c4` (new_app) | phase_01, check_core, access PASS (240 PASS, 31 INFO for the DCM applications no temporary user may open; deep link tested on 2 applications); new_app first FAIL on the hard-coded name DEMO-FIN at 1110 (second fix: generic text), then PASS |
| window closed | samples inactive, 30 DCM applications active, 1140/1142 removed, allowed ids back to 1100-1103 and 1110-1139; counts `t11win`: every row count equal, hashes of ptl_app and ptl_user differ only in the audit columns of the two reversible toggles; 0 ZZ users |
| `check_demo.js` again on the restored state (counts `t11b` equal) | 47 PASS, SUMMARY all PASS |

## Run D10 - revised ready-made theme catalogue preparation (2026-12-07)
| Check | Result |
|---|---|
| palette JSON and contrast checker | JSON parses; all 18 Light/Dark variants and 26 tokens pass AA checks; Stormy Teal uses the requested #006d77, #83c5be and #edf6f9; the checker reports only the previously recorded Original Wireframe STATUS_ERROR adjustment |
| DCM catalogue and seed | DCM and Stormy Teal are the only client-specific theme rows; the DCM allow-list is DCM, ORIGINAL_WIREFRAME, STORMY_TEAL; generated SQL is insert-only |
| theme generator and focused tests | `build_theme_upgrade.py --check` PASS; 6 reusable-core and 2 DCM-specific theme tests PASS; 0004-0006 remained byte-for-byte unchanged when 0007 was generated; C-01, C-02, C-05, C-06, C-09, manifest and self-test PASS; docs links PASS |
| DEV state at this checkpoint | `THEME_SWITCHER=N`, company default DCM/LIGHT; 0004-0006 are applied and 0007 is the only pending upgrade; `upgrade_core.py --dry-run` PASS; fresh `stormy-redesign-before-0007` row-count/hash snapshot captured; no database or APEX import for this redesign at this checkpoint; the full backup at `~/dcm-backups/20261207-130832` remains the verified restore point; user browser test not yet run |

## Run D11 - apply theme availability and DCM data (2026-12-07)
| Check | Result |
|---|---|
| core upgrade | `upgrade_core.py --connection TIPLERP` applied only 0007; C-06 and C-07 PASS, 0 invalid objects; only the declared `PTL_CONFIG_PARAM` row and the expected `PTL_INSTALL_VERSION` row were added |
| DCM configuration and variant rows | company default remains DCM/LIGHT; allow-list is DCM, ORIGINAL_WIREFRAME, STORMY_TEAL; DCM and Stormy Teal each have Light/Dark variants with 26 tokens per variant |
| saved preference migration | the only preference changed from FOREST/LIGHT to DCM/LIGHT; mode preserved; no preference rows added or removed |
| counts/hash comparison | `stormy-redesign-after-0007` shows only the intended config hash change, one theme, two variants, 52 tokens, and the saved preference hash change; fresh post-seed snapshot `stormy-redesign-after-client-data` captured |
| demo safety | `THEME_SWITCHER=N`; no APEX imports in this step; verified backup at `~/dcm-backups/20261207-130832`; user browser test remains pending |

## Run D12 - five-user demo after theme data (2026-12-07)
| Check | Result |
|---|---|
| `check_demo.js` with `THEME_SWITCHER=N` | 47 PASS for all five access groups; 356 menu entries, portal and app-home axe 0, sign-in, permissions, Coming soon, sign-out and no JavaScript errors all pass |
| counts compare `stormy-redesign-after-client-data` | no difference; temporary users removed and demo data unchanged |
| rollout state | 1100/1101 and DCM apps 1110-1119 are already deployed; 1120-1139 remain; feature switch stays OFF |

## Run D13 - APEX SQLcl preflight for the next batch (2026-12-07)
| Check | Result |
|---|---|
| attempted sync of app 1120 | stopped before import: the default local SQLcl 25.4 has no APEXLang `validate` or `import` commands; `sync_apps.py` restored the current source folder |
| database safety | `theme-batch-02-before` comparison shows no difference; no application in 1120-1129 was imported; `THEME_SWITCHER=N` |
| corrected preflight | guarded `apex_import.sh --validate-only` with SQLcl 26.3.2 validates DCM-CMA successfully; no app imported; use this binary via `PTL_SQLCL` for the controlled retry |

## Run D14 - final ten-app rollout preflight and batch 1120-1129 check (2026-12-07)
| Check | Result |
|---|---|
| `check_demo.js` after apps 1120-1129 | PASS for all five demo access groups; 356 menu entries, sign-in, tiles, app/menu/Coming soon, sign-out, axe and JavaScript checks passed; temporary test copies removed |
| `theme-batch-02-before` comparison | Only `PTL_ACTIVITY_LOG` differs: 95 rows vs. 93 before, two preserved append-only import records; all other table counts and hashes match |
| final batch mapping | IDs 1130-1139 map to STORES, PRP, CLM, TRAIN, SHIFTLOG, PROD, QCLAB, ENERGY, DCS and CANTEEN; an earlier read-only selector omitted CLM and TRAIN, so they are included in the complete final batch |
| preflight | all ten selected apps report expected source drift; database confirms `THEME_SWITCHER=N` and zero `ZZ` users |
| safety and next step | `THEME_SWITCHER` remains OFF; fresh snapshot `theme-batch-03-before` captured. Next sync/import all ten mapped applications through guarded `sync_apps.py` with SQLcl 26.3.2, then repeat sync and demo checks |

## Run D15 - final DCM app sync/import (2026-12-07)
| Check | Result |
|---|---|
| guarded `sync_apps.py --apply --no-validate --import` with SQLcl 26.3.2 | PASS: IDs 1130-1139 (STORES, PRP, CLM, TRAIN, SHIFTLOG, PROD, QCLAB, ENERGY, DCS, CANTEEN) imported; each had six core-owned paths rewritten |
| targeted `sync_apps.py --check` | PASS for all ten applications; each is in step with starter 1.0.1 |
| row-count rule | Fresh snapshot `theme-batch-03-post-import-before-demo` captured before the five-user check |
| rollout safety | `THEME_SWITCHER` remains OFF; pre-theme rollback sources are available for the full batch |
| next | Verify all DCM apps are in sync, rerun the five-user demo check, then compare `theme-batch-03-before` |

## Run D16 - all-app compatibility and final demo check (2026-12-07)
| Check | Result |
|---|---|
| `sync_apps.py --check` | PASS for all 30 DCM applications; each is in step with starter 1.0.1 |
| `check_demo.js` with `THEME_SWITCHER=N` | SUMMARY all PASS for five access groups; 356 menu entries, sign-in, exact tiles, application/page/menu/Coming soon, refusal, sign-out, axe 0 and no JavaScript errors; temporary `ZZ` test users removed by the test |
| `theme-batch-03-post-import-before-demo` comparison | no differences; test cleanup complete |
| switch and user cleanup | `THEME_SWITCHER=N`; zero `ZZ` users |
| temporary APEX copies | verified aliases: 1190 `PTL-MASTER1190`, 1191 `PTL-PORTAL1191`, 1193 `PTL-STARTER1193`; counts snapshot `theme-test-copies-before-remove` captured before cleanup |
| test-copy removal | removed only the three alias-checked copies through `wwv_flow_imp.remove_application`; verified none remain. Counts comparison reports only APEX applications 36 to 33, as expected; invalid objects 0 |
| import guard and final cleanup | validation-guard tests PASS; allowlist contains only 1100-1103 and 1110-1139; no 1190-series test copies, no ZZ users and no invalid objects |
| next | Enable `THEME_SWITCHER` for the final automated demo check, then wait for the project lead's live browser test |

## Run D17 - final demo check with theme switcher enabled (2026-12-07)
| Check | Result |
|---|---|
| feature switch | `THEME_SWITCHER=Y` after exact-one-row guarded update; company default remains DCM/LIGHT |
| row-count rule | snapshot `theme-final-demo-on-before` captured before the five-user test |
| `check_demo.js` with switch ON | PASS for all five demo access groups and 356 menu entries; sign-in, tiles, app/menu/Coming soon and sign-out passed |
| post-test count comparison | Not run; the project lead asked that the assistant stop testing and perform no further tests |
| current DEV/source relationship | DEV still runs the prior three-choice catalogue with `THEME_SWITCHER=Y`; D-142's 13-choice source expansion has not been applied to DEV |

## Run D18 - D-142 palette source expansion (2026-12-07)
| Check | Result |
|---|---|
| verified backup | `20261207-155110`; checksum manifest passed for 1,193 files; includes 33 APEX exports, restore guide and row-count snapshot |
| theme data and allow-list deployment | Insert-only DCM theme seed and exact-prior-list migration committed in one SQLcl transaction; one configuration row updated |
| read-only post-deployment confirmation | DEV `WKSP_TIPLERP`; 13 allowed codes; `THEME_SWITCHER=Y`; 19 total theme rows (six generic themes remain hidden), 38 variants and 988 token rows |
| APEX imports and assistant functional/browser tests | None; no application files changed or imported, and testing remains with the project lead |
| rollback | Restore the prior `DCM,ORIGINAL_WIREFRAME,STORMY_TEAL` allow-list to hide the added choices; turn `THEME_SWITCHER` off if the switcher itself fails. Keep inserted reference rows. |
| next | Project lead performs browser checks for the expanded catalogue and reports any issue; no assistant testing is scheduled |

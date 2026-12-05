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

# Phase 03c - Review checklist (session fixes, authentication spikes, starter application)

For the project lead (T23). Prepared by Claude Code (author of the code) on 2026-12-05 from Runs P0 to P18 in `test-results.md`.
Legend: **OK** = evidence found; **DOUBTFUL** = evidence found but you should decide (section 2).

## 1. Checklist
| # | Item | Self-check | Evidence |
|---|---|---|---|
| 1 | C2 / D9 closed: a second sign-in in one browser gets a new session id and no state of the earlier user; the old id shows the sign-in page | OK | D-115, D-116; Run P2b (old build FAIL, fix PASS), P11, P18 (`check_access.js`); browser check in T23 step 2 |
| 2 | DEF-03c-02 closed: sign-out ends the session on the server in every application; old cookie and old id show the sign-in page | OK | D-125; Run P5b (6 FAIL on the old build, all PASS with the fix); smoke checks the server too |
| 3 | D8 decided and applied: `ptl-has-app-access` once per page view; revocation refused at the next page | OK | D-119, D-123; Runs P3, P6 (+0.04 ms per FIN page) |
| 4 | Spikes AU-S1 to AU-S3 recorded; external provider part BLOCKED and moved to 03e | OK | D-120 to D-122, D-126; Runs P4 to P4c, P6; `test-identities-result.md` |
| 5 | Starter `PTL-STARTER` (base + 3): subscribed to the master, granted to nobody, no `ptl_app` row, security headers, axe 0, CSP clean | OK | D-128; Run P8, P18 (`check_starter.js` 23) |
| 6 | Core ownership written once: `starter-manifest.json`; rewrite keeps every client item (fingerprint) | OK | D-128; spikes ST-S1 to ST-S3 (Run P7) |
| 7 | `new_app.py`: refuses wrong ids and aliases, new salt per copy, never overwrites a folder, `--register` insert only | OK | Run P9 (25 PASS) |
| 8 | `sync_apps.py` and C-04: drift found and repaired, client pages untouched; default C-04 stays strict | OK | D-129; Run P10 (19 PASS, C-04 on exports) |
| 9 | DEMO-FIN and DEMO-INV are starter copies; users see no change except the security headers | OK | Run P11 (placeholder pages byte-identical, C-04 only core paths, suite R) |
| 10 | Upgrade rules: runner re-applies code after a rollback; client data unchanged; upgrade proof | OK | D-117; Run P18 (`upgrade_proof.sh` 16, C-07, C-03, counts) |
| 11 | Quality: no inline code, CSP without `unsafe-inline`, axe 0, Lighthouse A11y 100 / BP 100 / SEO 63; core clean (C-09); no application id literal in core | OK | Run P18 |
| 12 | Regression suite R and counts | OK | Run P18: all PASS; counts only the expected differences |
| 13 | Documents: README (as built, exit criteria, open items), developer guide 10 to 12, install guides, samples README, decisions D-115 to D-129, work log | OK | T21; docs links PASS, rename dry run 0 |
| 14 | No secrets in git | OK | Run P18: 1 hit reviewed (a test description) |
| 15 | Scope change D-127 recorded: T15 to T20 MOVED to Phase 05; new order 03c, 04, 05, 06, 03d, 03e, 07, 08 | OK | `tasks.md`, `docs/01-phase-plan.md`, CLAUDE.md |
| 16 | Browser check in real Chrome (four users, demo apps, session switch, sign-out, console) | open | moved into the final combined browser test with the demo: `docs/phases/demo-ready/final-browser-checklist.md` (D-130) |

Reviewer: ____________  Date: ____________  Decision (PASS / PASS WITH CONDITIONS / RETURN): ____________

## 2. Doubts for the project lead (decided 2026-12-05, D-130)
| # | Doubt | Proposal | Decision |
|---|---|---|---|
| D1 | DEMO-FIN and DEMO-INV now send the security headers (CSP, permissions policy, COOP, X-Robots-Tag) like the portal; before 03c only the portal did. | Accept: every business application must pass the CSP rule (CLAUDE.md section 7); smoke, axe and Lighthouse PASS with them | ACCEPTED |
| D2 | A client can not add its own CSS or JS files at application level in a starter copy: the `css` and `javaScript` blocks of `application.apx` are core-owned and a sync rewrites them. | Accept for now; client files go on the client's own pages (page-level file URLs). If a client needs application-level files, add a client-owned extra block in a later starter version | ACCEPTED |
| D3 | The demos keep their Phase 03 home pages, which hold a small static HTML text (client pages, not core). | Accept; Phase 07 replaces the demo pages | ACCEPTED |
| D4 | Residual of D-116 (a session left without its cookie after Back to `login?session=0`, until the idle timeout) stays for Phase 08. | Keep in Phase 08 | ACCEPTED **as condition C-03c-1** (security residual): fixed or accepted again in Phase 08 |
| D5 | The external identity part of the authentication spikes is BLOCKED (identities LATER); 03e needs one stop for them first. | Plan the identities stop at the start of 03e | ACCEPTED |
| D6 | DEF-03c-03: two Phase 03b database tests had not followed D-117 and failed unnoticed from DEF-03c-01 until T14. | Accept the fix | ACCEPTED; follow-up done: suite R only through `run_suite_r.sh`, which fails and stops on any FAIL line (defects.md) |

## 3. Conditions
| Id | Condition | Owner phase |
|---|---|---|
| C-03c-1 | Session residual D-116 (D4): a session left without its cookie until the idle timeout is fixed or accepted again | Phase 08 |

Reviewer, date and decision are signed by the project lead after the final combined browser test (`docs/phases/demo-ready/final-browser-checklist.md`).

# Module v1 - capture DEV, repair themes, 13 DCM applications, 7 themes, Admin Console

| Item | Value |
|---|---|
| Status | In progress since 2026-12-09 |
| Branch | `module-v1` (from `demo-ready` HEAD 2ba9340); never pushed or merged by Claude Code |
| Safe point | tag `before-module-v1` (HEAD before this phase) and backup `~/dcm-backups/20261209-102455` (DDL, data of every `ptl_` table, APEXlang export of all 33 workspace applications, the other agent's uncommitted files) |
| Task list | `tasks.md` (STEP 0 to STEP 6, run continuously, one local commit per step) |
| Rules | DEV is also the demo system: after every step that changes the database or an application, the demo check runs (`tools/test/check_demo.js`); a step that breaks it and cannot be fixed is undone. Decisions taken without the project lead are marked **PROPOSED (autonomous)** in `docs/decision-log.md` |

## Steps
| Step | Goal |
|---|---|
| 0 | Full verified backup, tag `before-module-v1` |
| 1 | Export every application from DEV, compare with the repository, bring the project lead's manual App Builder changes into the source |
| 2 | Audit and repair the other agent's work since tag `demo-ready` (`audit-other-agent.md`) |
| 3 | Keep 13 DCM applications, remove the other 17 cleanly; new access for the five demo users |
| 4 | Exactly 7 themes x Light/Dark with full Universal Theme coverage, switcher, coverage page and automated check |
| 5 | Admin Console `PTL-ADMIN` (ERP admin only) |
| 6 | Full regression, docs, tag `module-v1-ready`, `final-browser-checklist.md` |

Results per step are added below by the steps.

# Phase 00 - Environment setup

| Item | Value |
|---|---|
| Status | Closed - all tests ENV-01 to ENV-06 passed |
| Started | 2026-12-02 |
| Closed | 2026-12-02 |
| Requirements | none (enables all later phases) |

## 1. Objective
Give every developer a working connection to the DCM ERP database and the tools to build APEX applications as code
from VS Code, with the repository, standards and documentation in place.

## 2. Entry criteria
- Client approval of the wireframe (received 2026-12-02).
- Workspace, schema and wallet provided by the client (received 2026-12-02).

## 3. Scope
In scope: workspace and schema check, VS Code and SQL Developer extension, wallet connection, repository layout,
CLAUDE.md, documentation set, APEXlang skills. Out of scope: any application or table.

## 4. What was built
| Item | Location |
|---|---|
| Repository layout | see README.md |
| Agent instructions | CLAUDE.md |
| Documentation set | docs/00 to 05, decision-log.md, work-log.md, phases/_template |
| Coding standard | docs/standards/oracle-plsql-apex-coding-standards.pdf, docs/03-coding-standards.md |
| Wireframe (specification) | docs/reference/wireframe-dcm-erp-landing.html |

## 5. How it was built
- Workspace TIPLERP, schema WKSP_TIPLERP, APEX 26.1.5 on Autonomous Database ap-mumbai-1 (created by the client).
- Connection steps and the password problem found on the first attempt are in docs/04-environment-setup.md.

## 6. How to reproduce
Follow docs/04-environment-setup.md sections 1 to 5.

## 7. Testing
See test-plan.md (ENV-01 to ENV-06).

## 8. Exit criteria
- [x] APEX version confirmed (26.1.5)
- [x] VS Code connection as WKSP_TIPLERP passes Test (ENV-02, ENV-03, Run 3)
- [x] Database version recorded in decision-log.md (D-013, supersedes D-012)
- [x] APEXlang skills installed (ENV-05, Run 3)
- [x] Test APEXlang application generated, imported and deleted (ENV-06, Run 3; application 133 removed, method in docs/04-environment-setup.md section 7)
- [x] Repository pushed to the team Git server (https://github.com/nayan-dabhi-tipl/TIPLEERP, commits 06cabbf and f94fb41 on main)

## 9. Known limits and follow-ups
- Schema password for WKSP_TIPLERP must be set by the client administrator, or a proxy grant given.

# DCM ERP Portal

A single landing page for the DCM Shriram Oracle APEX applications. After login each user sees only the
applications they are allowed to use, the pages they worked on last, and a clean menu for one application at a time.

## Start here

| Document | What it tells you |
|---|---|
| [docs/00-project-overview.md](docs/00-project-overview.md) | Purpose, scope, people, environment |
| [docs/01-phase-plan.md](docs/01-phase-plan.md) | All phases, their deliverables, test gates and status |
| [docs/02-architecture.md](docs/02-architecture.md) | How the portal and the business applications fit together; data model |
| [docs/03-coding-standards.md](docs/03-coding-standards.md) | Rules every SQL, PL/SQL and APEX object follows |
| [docs/04-environment-setup.md](docs/04-environment-setup.md) | How to connect VS Code / SQL Developer to the database |
| [docs/05-functional-spec.md](docs/05-functional-spec.md) | Every feature of the approved wireframe, with ids (FR-xx) |
| [docs/decision-log.md](docs/decision-log.md) | Why things are built the way they are |
| [docs/work-log.md](docs/work-log.md) | Dated record of all work done |
| [docs/phases/](docs/phases/) | One folder per phase: README, test plan, test results |
| [CLAUDE.md](CLAUDE.md) | Instructions for AI coding agents working in this repository |

## Current status

| Phase | Name | Status |
|---|---|---|
| 00 | Environment setup | In progress |
| 01 | Database foundation | Built, waiting for install and tests |
| 02 - 08 | See the phase plan | Not started |

## Quick install of the database layer (phase 01)

Connect as `WKSP_TIPLERP` with SQLcl or SQL Developer, then:

```sql
cd core/database/install
@install_phase_01.sql
cd ../tests
@phase_01_tests.sql
```

Every test line must show `PASS`. Record the output in `docs/phases/phase-01-database/test-results.md`.

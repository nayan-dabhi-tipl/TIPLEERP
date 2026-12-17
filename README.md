# ERP Portal (a Tavish Infotech product)

A single landing page for a client's Oracle APEX business applications. After login each user sees only the applications they are allowed to use, the pages they worked on last, and a clean menu for one application at a time. DCM Shriram, with about 30 applications, is the first client. The core is installed and configured for a client; it is never edited per client.

> **Mapping note (Phase 03b, D-072):** the project was first called "DCM ERP Portal" and its objects used the prefix `dcm_`. The core now uses `ptl_`; DCM's own objects keep `dcm_`. History documents keep the old names.

## Start here

| Document | What it tells you |
|---|---|
| [docs/guides/install-guide.md](docs/guides/install-guide.md) | Install the core, parameters, checks, backup and restore |
| [docs/guides/developer-guide.md](docs/guides/developer-guide.md) | Ownership rules, repository layout, upgrade runner, checks C-01 to C-09 |
| [docs/00-project-overview.md](docs/00-project-overview.md) | Purpose, scope, people, environment |
| [docs/01-phase-plan.md](docs/01-phase-plan.md) | All phases, their deliverables, test gates and status |
| [docs/02-architecture.md](docs/02-architecture.md) | How the portal and the business applications fit together; data model |
| [docs/03-coding-standards.md](docs/03-coding-standards.md) | Rules every SQL, PL/SQL and APEX object follows |
| [docs/04-environment-setup.md](docs/04-environment-setup.md) | How to connect VS Code / SQL Developer to the database |
| [docs/05-functional-spec.md](docs/05-functional-spec.md) | Every feature of the approved wireframe, with ids (FR-xx) |
| [docs/decision-log.md](docs/decision-log.md) | Why things are built the way they are |
| [docs/work-log.md](docs/work-log.md) | Dated record of all work done |
| [docs/phases/](docs/phases/) | One folder per phase: README, tasks, test plan, test results |
| [CLAUDE.md](CLAUDE.md) | Instructions for AI coding agents working in this repository |

## Repository layout
`core/` (the product), `samples/demo/` (demo data and applications), `clients/<code>/` (a client's data, brand and applications), `tools/` (project tools), `docs/`.

## Updating the business applications
After a core change: `python3 core/tools/sync_apps.py --apply --import`. The tool **updates, it never installs**: an application
that is not installed yet is not imported (`NOT INSTALLED`, only its folder is updated) unless `--install-missing` is given, also
with `--repo-only`. Sample applications (alias prefix `SAMPLE_APP_ALIAS_PREFIX`, default `DEMO-`) are skipped unless
`--include-samples` is given. Details: `python3 core/tools/sync_apps.py --help` and the
[developer guide](docs/guides/developer-guide.md), section 12.

## Open-source parts
Theme suggestions from a logo use Google's Material Color Utilities (Apache-2.0), bundled in one static file; the fonts are Inter and Montserrat (OFL). Versions and licences: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Current status
Phases 00 to 03 are built. Phase 03b (productization: module rename, core / samples / clients split, upgrade runner, checks C-01 to C-09) is in progress; the other phases follow the [phase plan](docs/01-phase-plan.md).

## Quick install of the database core
From `core/database/install`, connected to the portal schema in SQLcl:

```sql
@install_core.sql WKSP_TIPLERP TIPLERP - - <admin user> TIPLERP
```

All steps, in order, with the checks after them: [Install Guide](docs/guides/install-guide.md).

# Work log

One entry per working session. Newest at the bottom. Say what was done, by whom, and which files changed.

## 2026-12-02 - Wireframe and approval (pre-phase)

- Built the clickable HTML wireframe of the portal: login with four sample users, landing page (application strip,
  hover menus, Quick access), application shell with menu customize dialog (Top, Left, Right; icon and label,
  label only, icon only), theme customizer with presets, logo upload, responsive layout with report cards.
- Colours taken from www.dcmshriram.com: charcoal `#1c1f24`, brand blue `#0090c9`, text `#383838`, grey `#d9d9d9`.
- Client approved the wireframe. Saved as `docs/reference/wireframe-dcm-erp-landing.html`.

## 2026-12-02 - Phase 00 environment setup (in progress)

- Workspace TIPLERP and schema WKSP_TIPLERP created on Autonomous Database (ap-mumbai-1). APEX version 26.1.5.
- VS Code cloud wallet connection failed with "username or password is incorrect"; cause and fixes recorded in
  `docs/04-environment-setup.md` section 3.1.
- Connected through SQL Developer desktop and APEX SQL Workshop.
- `v$instance` not accessible to the schema (ORA-00942); database version check changed to `v$version`.

## 2026-12-02 - Phase 01 database foundation (built)

- Created repository layout, `CLAUDE.md`, `.gitignore`, README and documents 00 to 05, decision log, work log.
- Created 15 table bundles in `database/ddl/tables/`.
- Created packages `dcm_log_pkg`, `dcm_config_pkg`, `dcm_portal_pkg` in `database/packages/`.
- Created seed data from the wireframe in `database/data/` (30 apps, 280 menus, 26 theme tokens, 11 parameters,
  5 categories, 3 positions, 3 styles, 4 roles, 65 role grants, 4 users).
- Created `database/install/install_phase_01.sql`, `uninstall_phase_01.sql` and `database/tests/phase_01_tests.sql`.
- Next: install in WKSP_TIPLERP, run tests, record results in `docs/phases/phase-01-database/test-results.md`.

## 2026-12-02 - Environment check

- Connected to TIPLERP through the SQLcl MCP server. `apex_release.version_no` = 26.1.5; current schema = WKSP_TIPLERP.
- Confirmed database version 19.33.0.1.0 (19c Enterprise Edition) and recorded it as D-013 in `docs/decision-log.md`.
- Files: `docs/decision-log.md`, `docs/work-log.md`.

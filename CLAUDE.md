# CLAUDE.md - DCM ERP Portal

Instructions for any AI coding agent (Claude Code, Codex or other) working in this repository.
Read this file, `docs/01-phase-plan.md` and the README of the current phase before changing anything.

## 1. Project in one paragraph

DCM Shriram has about 30 Oracle APEX business applications. Each user may open only some of them.
This project builds a portal: after login the user lands on one page that shows only their applications,
their recent pages and the menus of each application. Opening a menu takes the user into that application,
which then shows only its own menu, in the position and style the user chose. The approved HTML wireframe in
`docs/reference/wireframe-dcm-erp-landing.html` is the functional specification. The APEX build must match it
feature for feature. `docs/05-functional-spec.md` lists every feature with an id (FR-xx).

## 2. Environment

| Item | Value |
|---|---|
| Oracle APEX | 26.1.5 (APEXlang supported) |
| Database | Oracle Autonomous Database, region ap-mumbai-1, connected with a cloud wallet |
| Workspace | TIPLERP |
| Schema | WKSP_TIPLERP |
| Module key | `dcm` (prefix of every database object) |
| Oracle database version | 19c Enterprise Edition 19.33.0.1.0 (D-013). No 21c/23ai syntax. |
| Git remote | https://github.com/nayan-dabhi-tipl/TIPLEERP (private). Commit and push only when the developer asks. |

Never write syntax newer than the confirmed database version.

## 3. Language rule

Everything in this repository and in the APEX applications is in English: documents, code comments,
commit messages, object comments, page names, labels, help text, messages and test records.
The developer may talk to you in Hindi or Hinglish. You still write every artefact in English.

## 4. How the work is organised

- Work happens phase by phase. `docs/01-phase-plan.md` is the master plan.
- Each phase has a folder `docs/phases/phase-NN-<name>/` with:
  - `README.md` - objectives, scope (FR ids), what was built and how, how to install or reproduce it.
  - `test-plan.md` - test cases with ids, steps and expected results.
  - `test-results.md` - actual results, date, tester, defects.
- A phase is closed only when every test in its test plan has passed and its README is complete.
  The next phase starts only after that.
- Every piece of work is recorded in `docs/work-log.md` (date, phase, what changed, files).
- Every design decision is recorded in `docs/decision-log.md` (id, decision, reason, alternatives).
- New phase folders are created from `docs/phases/_template/`.

## 5. Coding standards (mandatory)

The full standard is `docs/standards/oracle-plsql-apex-coding-standards.pdf`, summarised in
`docs/03-coding-standards.md`. Code that breaks it is rejected in review. The four core rules:

1. Every table has a named primary key on a sequence-backed `id`, a named unique key on its business identifier,
   and an index on every foreign key.
2. Surrogate `id` values never appear in business logic. Use business keys and codes held in `co_` constants.
3. No hardcoded values in logic. Values that can change live in `dcm_config_param` and are read through
   `dcm_config_pkg`.
4. Names follow the conventions with no exceptions (lowercase, underscores, no quoted identifiers).

Also: business logic only in packages; APEX processes call a package API; no `select *`; explicit insert column
lists; ANSI joins; `coalesce` not `nvl`; named exceptions; unexpected errors logged with `dcm_log_pkg.log_error`
and re-raised; never `when others then null`; no `dbms_output` in production code; no commits in packages
(the caller controls the transaction); 3-space indent, lowercase, at most 120 characters per line.

### Exemption list

| Table | Exempt from | Reason |
|---|---|---|
| `dcm_activity_log` | business unique key, audit columns | append-only log, written once, never edited |
| `dcm_error_log` | business unique key, audit columns | append-only log written by `dcm_log_pkg` |

## 6. Repository layout

```
database/
  ddl/tables/      one file per table: sequence, table, constraints, indexes, comments, audit trigger
  ddl/views/       one file per view
  ddl/indexes/     only indexes added after a table was first created (same for sequences/, triggers/)
  ddl/constraints/ only constraints added after a table was first created, one file per constraint
  ddl/changes/     changes to a table that is already closed (new columns, changed defaults), one script per change
  packages/        .pks spec and .pkb body, one file each
  data/            re-runnable seed scripts (merge on business key)
  install/         install_phase_NN.sql scripts that run the above in order
  tests/           phase_NN_tests.sql automated checks
apex/              APEXlang source of every application (one folder per application)
assets/css, js/    static files uploaded to the workspace or application
docs/              plan, architecture, spec, standards, logs and one folder per phase
```

File names are lowercase and equal to the object name.

## 7. APEX conventions

- Applications are built and changed as APEXlang source in `apex/`, validated, then imported with SQLcl or the
  SQL Developer extension. No manual change in App Builder without exporting it back to `apex/` the same day.
- Application alias: upper case `DCM-<APP_CODE>`, for example `DCM-FIN` (APEXlang requires an upper-case alias, D-017).
  The master application is `DCM-MASTER` and the portal is `DCM-PORTAL`. The source folder under `apex/` is lower case
  (`apex/dcm-fin/`). Page aliases are upper case too, for example `HOME` (D-018). Links use aliases and page aliases,
  never application ids or page numbers.
- Every business application subscribes to the master application for authentication, authorization,
  Page 0, theme style and shared files.
- Page processes, validations and Ajax callbacks call `dcm_portal_pkg` or another package. No business SQL in pages.
- Icons use Font APEX classes (`fa-...`) stored in the data, not hardcoded in pages.
- **Page build rules (D-046, all phases):**
  - No HTML copied into Static Content regions. Use native APEX components first (Cards, Template Components, Lists,
    Universal Theme templates and template options); where nothing native fits, build a reusable Template Component plug-in.
  - No inline CSS or JS in pages: no `<style>`, no `<script>` with code, no `style=""` attribute, no inline event handler
    (`onclick=` and similar), no page-level CSS or JavaScript code. All CSS and JS live in versioned, minified static files
    linked by URL (source in `assets/`, minified file committed too).
  - Security-audit ready: Content-Security-Policy without `unsafe-inline`, authorization and session state protection on every
    page, all output escaped, no sensitive data in URLs, secure HTTP headers.
  - No external CDN and no Google Fonts: fonts are self-hosted static files (Montserrat, Inter).
  - Lighthouse targets: Accessibility 100, Best Practices 100, SEO 100, Performance as high as APEX allows; WCAG 2.1 AA
    (keyboard, focus, labels, contrast, ARIA). Record the scores in the phase test results.

## 8. Security

- Never commit the wallet, passwords, connection strings with passwords, or `.env` files. See `.gitignore`.
- Never paste production data or credentials into any AI tool.
- Sample users in `database/data/dcm_user_data.sql` are for development only.

## 9. Before you finish any task

1. Code compiles and follows section 5.
2. Tests for the change exist and pass, or the test plan says how to test it manually.
3. `docs/work-log.md` has a new entry; the phase README and test results are updated.
4. Any decision you made is in `docs/decision-log.md`.

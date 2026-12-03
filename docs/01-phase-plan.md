# 01 - Phase plan

The project moves one phase at a time. Each phase has entry criteria, deliverables, a test gate and exit criteria.
A phase closes only when its test plan has fully passed and its documents are complete; then the next phase starts.

## Phase map

```mermaid
flowchart LR
   P0[00 Environment setup] --> P1[01 Database foundation]
   P1 --> P2[02 Master app: login, access, Page 0]
   P2 --> P3[03 Portal landing page]
   P3 --> P4[04 Application menu shell]
   P4 --> P5[05 Theme and branding admin]
   P5 --> P6[06 Responsive and report cards]
   P6 --> P7[07 Roll-out of 30 application shells]
   P7 --> P8[08 UAT, hardening, deployment, handover]
```

## Status board

| Phase | Name | Requirements | Status | Closed on |
|---|---|---|---|---|
| 00 | Environment setup | - | Closed | 2026-12-02 |
| 01 | Database foundation | data and API for FR-02 to FR-31 | Closed | 2026-12-02 |
| 02 | Master application | FR-01, FR-03, FR-04, FR-25 | Closed | 2026-12-03 |
| 03 | Portal landing page | FR-05, FR-07 to FR-17 | In progress (built and imported 2026-12-03: `DCM-PORTAL` 1101; 98 database checks PASS, Lighthouse A11y 100 / BP 100 / SEO 63 by decision; waiting for the browser tests of the project lead) | |
| 04 | Application menu shell | FR-17 to FR-23 | Not started | |
| 05 | Theme and branding administration | FR-04, FR-06, FR-26 to FR-31 | Not started | |
| 06 | Responsive layout and report cards | FR-32 to FR-36 | Not started | |
| 07 | Roll-out of the 30 application shells | FR-24, all FR inside each app | Not started | |
| 08 | UAT, hardening, deployment, handover | all | Not started | |

Update this table whenever a phase changes status.

## Phase details

### Phase 00 - Environment setup
- **Goal:** everyone can connect, build and deploy from VS Code.
- **Deliverables:** workspace and schema; VS Code with the Oracle SQL Developer extension; wallet connection as
  `WKSP_TIPLERP`; Git repository with this layout; `CLAUDE.md`; APEXlang skills installed; confirmed database version.
- **Exit criteria:** connection test passes from VS Code; a test APEXlang application can be generated, imported
  and deleted; database version recorded in the decision log.

### Phase 01 - Database foundation
- **Goal:** all tables, packages and seed data the portal needs, built to the coding standard.
- **Deliverables:** 15 table bundles, `dcm_log_pkg`, `dcm_config_pkg`, `dcm_portal_pkg`, seed data from the
  wireframe, install and uninstall scripts, automated tests `phase_01_tests.sql`.
- **Entry criteria:** phase 00 connection works.
- **Exit criteria:** install runs without errors; tests DB-01 to DB-22 pass; review checklist of the standard passed.

### Phase 02 - Master application
- **Goal:** the shared base every application subscribes to.
- **Deliverables:** application `DCM-MASTER` (APEXlang) with: authentication scheme with workspace session sharing;
  authorization scheme calling `dcm_portal_pkg.has_app_access`; application items for app code and user layout;
  Page 0 with header (logo, company name, app switcher, search, customize and user menu placeholders) and a
  process calling `log_page_visit`; theme style loading `get_theme_css`; static files `dcm-theme.css`;
  subscription instructions.
- **Exit criteria:** two test applications subscribed to the master: login once, move between them without a
  second login, a non-granted user is refused, page visits are logged, header shows the logo from the database.

### Phase 03 - Portal landing page
- **Goal:** application `DCM-PORTAL` that matches the wireframe landing page.
- **Deliverables:** landing page with greeting, application strip, menu panel with hover, Quick access, global search,
  user menu; Ajax callbacks returning the package json; `portal.css`, `portal.js`.
- **Exit criteria:** every FR in scope behaves as in the wireframe for the four sample users; no inline CSS or JS and no CSP violation;
  Lighthouse targets of `docs/phases/phase-03-portal/README.md` section 9 met or accepted by the project lead. Plan: `docs/phases/phase-03-portal/README.md`.

### Phase 04 - Application menu shell
- **Goal:** inside any application the menu follows the user's choice.
- **Deliverables:** customize dialog page in the master application; rendering of Top, Left, Right and Icon-only
  layouts on Universal Theme; app switcher; breadcrumb; All apps link; `menu-layout.css`, `menu-layout.js`.
  **The header inside an application** carries the portal-level items that the portal header already has and the
  application shell does not have yet (noted on 2026-12-03 after Phase 03): app switcher, All apps link to the portal,
  the application's own menu, breadcrumb, global menu search (the shared process `DCM_MENU_SEARCH` of the master is
  ready for it) and the user menu (name, designation, unit, Reset menu preferences, Sign out). The header is the shared
  component of D-057.
- **Exit criteria:** all 3 positions x 3 styles work in both test applications; first-visit dialog appears once; the
  header items above work inside both test applications.

### Phase 05 - Theme and branding administration
- **Goal:** the client changes colours and logo without a developer.
- **Deliverables:** theme customizer drawer (portal) restricted to `ERP_ADMIN`; presets; contrast check;
  logo upload; company name settings; Copy CSS.
- **Exit criteria:** a saved theme and logo appear for every user in every application after reload.

### Phase 06 - Responsive layout and report cards
- **Goal:** every page works on a 360 px phone.
- **Deliverables:** `report-cards.css` for Interactive and Classic Reports; phone header, search and menu behaviour.
- **Exit criteria:** test pages at 360, 400, 768 and 1280 px show no sideways page scroll; reports show as cards
  below 640 px.

### Phase 07 - Roll-out of the 30 application shells
- **Goal:** all business applications exist with the shared shell.
- **Deliverables:** a generator that creates one APEXlang application per row of `dcm_app` from the template
  (alias, name, Dashboard page, one placeholder page per `dcm_menu` row); import of all 30; final client list of
  applications, menus, roles and users loaded in place of the sample data.
- **Exit criteria:** each application opens from the portal, shows only its menus and respects access.

### Phase 08 - UAT, hardening, deployment, handover
- **Goal:** the client accepts the portal.
- **Deliverables:** UAT script and sign-off, security review (authorization on every page, session state protection),
  performance check of the landing page, deployment runbook for TEST and PROD, purge scheduler job, user guide,
  administrator guide.
- **Exit criteria:** client sign-off.
- **Security hardening checklist (carried from Phase 03):** (a) turn application debugging off (or restrict it to developers) for TEST and PROD in all
  applications: today `debug=YES` in a URL switches on debug mode for any signed-in user (DEF-03-09, deferred to this phase); (b) check that
  only `ERP_ADMIN` or developers can view debug output; (c) repeat the CSP / console check on the final build.
- **Open items carried from earlier phases:** (1) the client grant `grant execute on sys.dbms_crypto to wksp_tiplerp;` was requested on
  2026-12-03 (D-045); when it is received, replace the SHA-512 chain hash (option A) by PBKDF2 (option B, D-030) and rehash users at their next
  login. This must be done **before TEST and PROD**.

## How every phase is documented

Create `docs/phases/phase-NN-<name>/` from `docs/phases/_template/` and keep three files up to date:

1. `README.md` - what was built, how, where the files are, how to install or reproduce it, known limits.
2. `test-plan.md` - every test with id, steps and expected result, written before testing starts.
3. `test-results.md` - every run: date, tester, environment, result per test, defects and their fixes.

Also add an entry to `docs/work-log.md` for each working session and to `docs/decision-log.md` for each decision.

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

## Order of the remaining phases (D-127, 2026-12-05)
**03c -> 04 -> 05 -> 06 -> 03d -> 03e -> 07 -> 08.** Phase 05 (Admin Console) also takes the feature switches, the hooks and check
C-08 that were planned for 03c (tasks T15 to T20 of the 03c task list, marked MOVED). The map above shows the original numbering.

## Status board

| Phase | Name | Requirements | Status | Closed on |
|---|---|---|---|---|
| 00 | Environment setup | - | Closed | 2026-12-02 |
| 01 | Database foundation | data and API for FR-02 to FR-31 | Closed | 2026-12-02 |
| 02 | Master application | FR-01, FR-03, FR-04, FR-25 | Closed | 2026-12-03 |
| 03 | Portal landing page | FR-05, FR-07 to FR-17 | Closed | 2026-12-03 |
| 03b | Productization foundation (prefix `ptl`, core / client split, ownership and upgrade rules, versioning) | D-071 to D-092 | **CLOSED 2026-12-04, PASS WITH CONDITIONS** (T01 to T47 done; conditions C1 and C2 below) (task list `tasks.md`, T01 to T47, run by `/next-step`) | |
| CR-01 | Landing page fits one 1366x768 laptop screen (change request, `docs/change-requests.md`) | CR-01, D-100 | **Closed 2026-12-04, review PASS** (`docs/phases/cr-01-one-screen-landing/`, T01 to T12 done, D-112) | |
| 03c | Extensibility: starter application, hooks, feature switches | D-089 to D-091 | **In progress, T01 to T21 done 2026-12-05; review T22 and T23 next** (scope reduced by D-127: starter, `new_app.py`, `sync_apps.py`, demo copies; switches, hooks and C-08 moved to Phase 05); also decides doubt D8 of 03b (authorization results cached per session, reset at sign-in, versus evaluated on every request); **carries condition C2 of 03b: fix or mitigate the session fixation risk (a new sign-in keeps the APEX session id, DEF-03b-01 / D9); evaluate APEX 26.1 options**; STOP-USER task T01 (free test identities, `docs/phases/phase-03c-extensibility/`) can be done any time | |
| 04 | Application menu shell | FR-17 to FR-23 | **On hold** until 03c is done (draft plan exists); next after 03c (D-127) | |
| 03d | Client configuration services: load, export/import, menu sync, change log | D-081, D-079 | Planned (after 06, D-127); **carries condition C1 of 03b: a guard in `core/tools/restore_client_data.py` (refuse when a client table holds a non-seed row) before it may run on TEST or PROD** | |
| 03e | Pluggable authentication (own table, LDAP, Entra, Google, OIDC, SAML, header, database accounts) | D-088 | Planned (after 03d, D-127) | |
| 05 | Admin Console (replaces "Theme and branding administration", proposed) | FR-04, FR-06, FR-26 to FR-31 and the console modules | **Built ahead in module-v1 STEP 5 (2026-12-09, `docs/phases/module-v1/`, D-148 to D-152, all PROPOSED (autonomous))**: `PTL-ADMIN` with branding, themes and customizer, applications, menus and sync, categories, roles, users, parameters, feature switches, hooks and C-08, change log; open: hook points not yet called by the core flows, NOTIFICATIONS reserved | |
| module-v1 | Capture DEV, repair themes, 13 DCM applications, 7 themes, Admin Console (project lead's brief) | D-144 to D-152 | **Done 2026-12-09, tag `module-v1-ready`**, branch `module-v1` waits for the project lead's browser check (`docs/phases/module-v1/final-browser-checklist.md`) and merge | |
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
- **Deliverables:** 15 table bundles, `ptl_log_pkg`, `ptl_config_pkg`, `ptl_portal_pkg`, seed data from the
  wireframe, install and uninstall scripts, automated tests `phase_01_tests.sql`.
- **Entry criteria:** phase 00 connection works.
- **Exit criteria:** install runs without errors; tests DB-01 to DB-22 pass; review checklist of the standard passed.

### Phase 02 - Master application
- **Goal:** the shared base every application subscribes to.
- **Deliverables:** application `PTL-MASTER` (APEXlang) with: authentication scheme with workspace session sharing;
  authorization scheme calling `ptl_portal_pkg.has_app_access`; application items for app code and user layout;
  Page 0 with header (logo, company name, app switcher, search, customize and user menu placeholders) and a
  process calling `log_page_visit`; theme style loading `get_theme_css`; static files `ptl-theme.css`;
  subscription instructions.
- **Exit criteria:** two test applications subscribed to the master: login once, move between them without a
  second login, a non-granted user is refused, page visits are logged, header shows the logo from the database.

### Phase 03 - Portal landing page
- **Goal:** application `PTL-PORTAL` that matches the wireframe landing page.
- **Deliverables:** landing page with greeting, application strip, menu panel with hover, Quick access, global search,
  user menu; Ajax callbacks returning the package json; `portal.css`, `portal.js`.
- **Exit criteria:** every FR in scope behaves as in the wireframe for the four sample users; no inline CSS or JS and no CSP violation;
  Lighthouse targets of `docs/phases/phase-03-portal/README.md` section 9 met or accepted by the project lead. Plan: `docs/phases/phase-03-portal/README.md`.

### Phase 03b - Productization foundation - approved 2026-12-03 (D-093)
- **Runner:** tasks `T01` to `T47` in `docs/phases/phase-03b-productization/tasks.md` (45 AUTO, 2 STOP-USER: T08 move the repository, T47 browser pass and review). `/next-step` runs them, `/phase-status` shows the state (D-103). Safety first: branch, tag `before-productization`, backup in `~/ptl-backups/`, repository moved out of OneDrive (D-101), dry-run rename report, full regression last.
- **Context:** the module is a Tavish Infotech (TIPL) product; DCM Shriram is the first client; for every new client only configuration and the client's business applications change (D-071, D-087). One schema (`WKSP_TIPLERP`).
- **Goal:** a neutral, upgradeable core that never touches client data, proven by automated checks.
- **Deliverables:** safety steps (git tag, backup, repository moved out of OneDrive to `~/projects/`, dry-run rename report); rename `dcm` to `ptl` (D-072, D-074); repository split `core/`, `samples/`, `clients/<code>/` (D-075); removal of the hardcoding of the audit (company name, ids, texts, colours, tests); identity seam `ptl_session_pkg` (no direct `APP_USER` reads); `ptl_install_version`, baseline and numbered upgrade scripts, `install_core`, `upgrade_core`, `uninstall_core` with parameters (workspace, schema, id base, base URL, administrator); ownership registry and automated checks C-01 to C-07 and C-09 including the **client data snapshot comparison** of every upgrade; Developer Guide skeleton; proposed CLAUDE.md rule changes (applied after approval).
- **Exit criteria:** core installs from zero with no client data and shows no DCM text; an upgrade with client data present leaves every client configuration and data table unchanged (counts and hashes); full regression passes after rename and split. Plan: `docs/phases/phase-03b-productization/README.md`.

### Change request CR-01 - landing page fits one screen
- Small step (about 1 day) **after 03b and before 03c / Phase 04**. Decided (D-100): on a 1366x768 laptop screen (viewport about 650 px) and on 1920x1080 the landing page has no page scroll, the top band is compact, Quick access and Menus scroll in their own area, phone layout unchanged. Measurements and the causing regions (Quick access 690 to 719 px with history, top band 303 px, Menus minimum height 460 px) are in `docs/change-requests.md`.

### Phase 03c - Extensibility (draft)
- **Goal:** the client can have its own rules and applications without editing core.
- **Deliverables:** core **starter application** `PTL-STARTER` (id base + 3), `new_app.py` (copy with new id, alias, name; register) and `sync_apps.py` (keeps client applications in step with core upgrades, core-owned parts only); DEMO-FIN and DEMO-INV rebuilt as copies; **extension hooks** (`POST_AUTH`, `BEFORE_MENU_BUILD`, `AFTER_PAGE_VISIT`, `GREETING_DATA`; registry, allow-listed client prefixes, errors logged, never break the core flow); **feature switches** (Quick access, Recent pages, Most used, Global search, Notifications, Theme customizer, Menu customize dialog, hooks); authentication spikes AU-S1 to AU-S3 so the starter's authentication shape is fixed once.
- **Exit criteria:** a business application created from the starter logs in, is kept in sync by `sync_apps.py` without a client page changing.
- **Scope change (D-127, 2026-12-05):** the extension hooks, the feature switches and check C-08 (03c tasks T15 to T20) move to Phase 05, where the Admin Console switches them. 03c keeps the spikes, the session fixes, the starter, `new_app.py`, `sync_apps.py` and the demo copies.

### Phase 04 - Application menu shell
- **On hold (2026-12-03):** starts after Phase 03b, CR-01 and Phase 03c; it then builds into the starter application. Feature switches and the `BEFORE_MENU_BUILD` hook come later with Phase 05 (D-127); Phase 04 builds the shell so that they can be added there without a change of the shell's structure. This text and `docs/phases/phase-04-app-menu-shell/` (kept unchanged for now) are revised then (prefix `ptl`, core application layout).
- **Goal:** inside any application the menu follows the user's choice.
- **Deliverables:** customize dialog page in the master application; rendering of Top, Left, Right and Icon-only
  layouts on Universal Theme; app switcher; breadcrumb; All apps link; `menu-layout.css`, `menu-layout.js`.
  **The header inside an application** carries the portal-level items that the portal header already has and the
  application shell does not have yet (noted on 2026-12-03 after Phase 03): app switcher, All apps link to the portal,
  the application's own menu, breadcrumb, global menu search (the shared process `PTL_MENU_SEARCH` of the master is
  ready for it) and the user menu (name, designation, unit, Reset menu preferences, Sign out). The header is the shared
  component of D-057.
- **CR-02 (2026-12-04):** the user menu of the in-app header **reserves the entry "Theme and mode"** (hidden or disabled, no logic, no data); Phase 05 fills it.
- **CR-03 (2026-12-04, D-118):** deep linking after sign-in, safely (a page of the same application only, only when the user is authorized for it; otherwise home). Phase 03c keeps landing on home.
- **Exit criteria:** all 3 positions x 3 styles work in both test applications; first-visit dialog appears once; the
  header items above work inside both test applications; the reserved "Theme and mode" entry is present and does nothing; a deep link opens the asked page only when it is allowed (CR-03).

### Phase 03d - Client configuration services (draft)
- **Deliverables:** client data template (Excel saved as CSV, no passwords), staging tables and `ptl_load_pkg` (validate all-or-nothing, then apply by business key); `ptl_config_xfer_pkg` for **export and import of one client's configuration** (CONFIG transfer without secrets and hashes, BACKUP/RESTORE with hashes; dry run; merge, no delete) and wrappers `export_client.sh` / `import_client.sh`; **menu sync from the APEX dictionary** package (preview new / changed / removed, approve, never delete, manual edits locked); `ptl_change_log` (who, when, old and new value, source); `onboard_app.py` and the onboarding guide.
- **Exit criteria:** a second sample client loads from files only; export from one set and import into a clean set reproduces counts and hashes; menu sync tests pass.
- **Condition C1 from Phase 03b (review 2026-12-04):** add a guard to `core/tools/restore_client_data.py` (refuse `--replace` when any client table holds a row that is not a seed row, or the schema is not freshly installed); until then the tool must not be run on TEST or PROD. Test: planted non-seed row makes the tool refuse and change nothing.

### Phase 03e - Pluggable authentication (draft)
- **Goal:** whatever login the client uses, an `ERP_ADMIN` selects it from a setting and it works without code changes. Methods: own user table (today), LDAP / Active Directory, Microsoft Entra ID, Google, generic OpenID Connect / OAuth2, SAML, HTTP header variable, database accounts.
- **Design (D-088):** login only answers "who is this"; the identity is matched to a `ptl_user` row (username, e-mail or external id); roles and access come from `ptl_` tables; per-method settings for matching, just-in-time creation (off, default role, pending approval) and group-to-role mapping; secrets only in APEX Web Credentials; emergency local administrator always works; mixed mode on one sign-in page; sign-in page and Admin Console adapt to the active methods. Spikes AU-S1 to AU-S10 with fallbacks are in `docs/phases/phase-03b-productization/README.md` section 7.
- **Exit criteria:** every method that can be tested by TIPL passes its tests; the methods that can only be proven at the client have a go-live checklist in the Install Guide. About 21 to 23 days.

### Phase 05 - Theme and branding administration
- **Added by D-127 (2026-12-05):** the feature switches (`ptl_feature`, `ptl_feature_pkg`, defaults all on except `NOTIFICATIONS`, including `THEME_SWITCHER`, enforced in markup and on the server), the extension hooks (`ptl_hook_point`, `ptl_hook`, `ptl_hook_pkg`, the four hook points wired) and check C-08; the plan is the text of tasks T15 to T20 in `docs/phases/phase-03c-extensibility/tasks.md`; the Admin Console screens switch them.
- **Goal:** the client changes colours and logo without a developer.
- **Deliverables:** theme customizer drawer (portal) restricted to `ERP_ADMIN`; presets; contrast check;
  logo upload; company name settings; Copy CSS.
- **CR-02 (2026-12-04):** also builds the ready-made themes with Light and Dark mode and the user switcher (see the Admin Console module 11 below, which replaces this text if approved).
- **DCM demo revision (D-142):** for this client demo only, the picker keeps DCM and Original Wireframe and adds the 11 client-owned palettes supplied by the project lead (13 choices total); the generic core reference catalogue remains unchanged. This source expansion does not include the Phase 05 customizer or Admin Console.
- **Exit criteria:** a saved theme and logo appear for every user in every application after reload; each of the 16 shipped variants passes the contrast check and axe, and a user's choice of theme and mode applies at once and after the next sign-in.

> **DRAFT PROPOSAL - proposed, not approved (2026-12-03, revised the same day).** The project lead asked for configuration to be manageable from screens (D-071).
> The proposal below would **replace** the Phase 05 text above; the theme customizer becomes one module of the Admin Console. Placement is decided: its own core
> application (D-073). The scope itself is still a proposal until the project lead approves it.
>
> **Phase 05 (proposed) - Admin Console**
> - **Goal:** an `ERP_ADMIN` configures the portal, authentication and applications from screens, with no code or SQL; anything that is not a screen has a guide.
> - **Placement (decided, D-073):** its own core application `PTL-ADMIN` (id = base + 2), created from the starter, using the Phase 04 shell, shown in the portal as a tile granted only to `ERP_ADMIN`.
> - **Security:** one authorization scheme (role `ERP_ADMIN`, one constant) on the application and every page; session state protection; every change through a package API and written to the change log; nothing deleted that history needs (inactive instead); confirmation for risky actions; the last administrator and the emergency administrator cannot be removed.
> - **Modules:**
>   1. Dashboard: counts, invalid objects, latest errors, latest changes, core version from `ptl_install_version`.
>   2. **Application onboarding wizard:** register the application, check starter sync and subscriptions from the APEX dictionary, sync menus, grant roles, open as a test.
>   3. Applications: create, edit, activate, icon and colour, home page alias.
>   4. Menu sync and edit: preview new / changed / removed, apply approved rows, edit name, category, icon, order, active; manual edits locked from the sync.
>   5. Categories; roles; role access matrix (role x application).
>   6. Users: create, profile, roles, activate, lock and unlock, reset password (forced change), CSV import, e-mail and external id, pending approvals. Passwords are never shown or exported.
>   7. **Authentication settings per method** (own table, LDAP, Entra, Google, generic OpenID Connect, SAML, header, database accounts): enable, order and label; matching rule; **just-in-time user creation** (off, default role, pending approval); **group to role mapping**; **emergency administrator** accounts and the always-visible emergency link; connection settings and Web Credentials (screen if spike AU-S2 allows, else the setup checklist); the console and the sign-in page adapt to the active methods (password screens only when the own table is active).
>   8. **Hooks registry:** register a client procedure for a hook point, validate name and signature, test call, enable, failure counter and auto-disable, change log.
>   9. **Feature switches:** Quick access, Recent pages, Most used, Global search, Notifications, Theme customizer, Theme switcher (CR-02), Menu customize dialog, hooks; description of what disappears.
>   10. Configuration parameters: grouped, typed validation, description, restore default.
>   11. Theme and brand: 26 tokens with picker, presets, contrast check (FR-26 to FR-31), logo upload, company and short name, Copy CSS, reset to default. **CR-02 (2026-12-04, D-113): ready-made themes with Light and Dark mode:** 8 shipped themes x 2 variants = 16 (DCM, Original wireframe, Slate, Ocean, Forest, Royal, Sunset, High contrast; core reference data), data model (theme, variant, 26 tokens), administrator settings (company default theme and mode, list of themes users may pick), user switcher in the header user menu of the portal and the in-app header (Light / Dark / System, saved in `ptl_user_pref`, applied without reload, no flash, CSP clean), a theme copied and edited by the client is client configuration and never overwritten by an upgrade, contrast check of all 16 variants (WCAG AA), automatic white logo plate in Dark mode, axe 0 and Lighthouse A11y 100 in every theme, feature switch `THEME_SWITCHER`. The "Original wireframe" theme is derived from the ten tokens given by the project lead (`docs/change-requests.md` CR-02); Forest is based on the Agri green preset.
>   12. **Configuration export and import** (CONFIG transfer and BACKUP/RESTORE, dry run, merge, no delete) for DEV to TEST to PROD.
>   13. **Change log and audit:** every change (who, when, table, key, column, old and new value, source), activity log and error log, read only, filters, export.
> - **Exit criteria (proposed):** each module works from a screen for `ERP_ADMIN` and is refused for every other user; every change appears in the change log; a second client can be configured end to end (brand, authentication, applications, menus, roles, users, switches, hooks) with no SQL; Lighthouse Accessibility 100 and Best Practices 100 on the console pages; Admin Guide written.

### Phase 06 - Responsive layout and report cards
- **Goal:** every page works on a 360 px phone.
- **Deliverables:** `report-cards.css` for Interactive and Classic Reports; phone header, search and menu behaviour.
- **Exit criteria:** test pages at 360, 400, 768 and 1280 px show no sideways page scroll; reports show as cards
  below 640 px.

### Phase 07 - Roll-out of the 30 application shells
- **Goal:** all business applications exist with the shared shell.
- **Deliverables:** a generator that creates one APEXlang application per row of `ptl_app` from the template
  (alias, name, Dashboard page, one placeholder page per `ptl_menu` row); import of all 30; final client list of
  applications, menus, roles and users loaded in place of the sample data.
- **Exit criteria:** each application opens from the portal, shows only its menus and respects access.

### Phase 08 - UAT, hardening, deployment, handover
- **Goal:** the client accepts the portal.
- **Deliverables:** UAT script and sign-off, security review (authorization on every page, session state protection),
  performance check of the landing page, deployment runbook for TEST and PROD, purge scheduler job, user guide,
  administrator guide.
- **Exit criteria:** client sign-off.
- **Product delivery items (D-071, D-087 to D-091):** (a) **one-command post-install smoke test** (`core/tools/smoke_test.sh`: objects valid, version recorded, sign-in as the administrator, portal and admin console open, checks C-01 to C-09, theme css and logo reachable); (b) **optional PL/SQL wrapping** of the core packages before handing the core to a client (decision per client; source stays in git; wrapped packages must pass the same smoke test); (c) **Install Guide** (parameters, ADB prerequisites, network ACL and wallet requests, go-live test per authentication method), **Developer Guide** (install the core, set up a new client, onboard an application, menu sync, starter application and `sync_apps.py`, hooks with the fixed signature, feature switches, configuration export/import, upgrades and the checks, add a configuration parameter, and the rule **"never edit core per client"**), **Admin Guide** (every Admin Console module for `ERP_ADMIN`), **Troubleshooting** (login, subscriptions, sync drift, hooks auto-disabled, authentication per method). The Developer Guide skeleton starts in Phase 03b and grows with each phase; all guides are accepted in this phase.
- **Security hardening checklist (carried from Phase 03):** (a) turn application debugging off (or restrict it to developers) for TEST and PROD in all
  applications: today `debug=YES` in a URL switches on debug mode for any signed-in user (DEF-03-09, deferred to this phase; debugging switched off in every application by demo-ready T07, D-134 - Phase 08 re-checks it); (b) check that
  only `ERP_ADMIN` or developers can view debug output; (c) repeat the CSP / console check on the final build.
- **Open items carried from earlier phases:** (1) the client grant `grant execute on sys.dbms_crypto to wksp_tiplerp;` was requested on
  2026-12-03 (D-045); when it is received, replace the SHA-512 chain hash (option A) by PBKDF2 (option B, D-030) and rehash users at their next
  login. This must be done **before TEST and PROD**. **Done in DEV by Phase 10A (D-182);** TEST and PROD still need the grant.

## How every phase is documented

Create `docs/phases/phase-NN-<name>/` from `docs/phases/_template/` and keep three files up to date:

1. `README.md` - what was built, how, where the files are, how to install or reproduce it, known limits.
2. `test-plan.md` - every test with id, steps and expected result, written before testing starts.
3. `test-results.md` - every run: date, tester, environment, result per test, defects and their fixes.

Also add an entry to `docs/work-log.md` for each working session and to `docs/decision-log.md` for each decision.

# Phase 03b - Productization (core / client separation)

| Item | Value |
|---|---|
| Status | **APPROVED, not started** (all questions answered 2026-12-03; the project lead's decision is final, D-093 and D-103). The build is the task list `tasks.md`, run by `/next-step`. Phase 04 is **on hold**; its draft stays as it is and is revised after 03c. |
| Started | not started |
| Closed | - |
| Requirement | D-071 (reusable product) and D-072 to D-092 (decisions of 2026-12-03); product of Tavish Infotech (TIPL), DCM Shriram is the first client; one schema (WKSP_TIPLERP) |
| Related | D-003 (module key `dcm`), D-011 (sample data), D-022 (fixed application ids), D-029 (subscription), D-035 (change scripts), D-046/D-063 (build rules), `docs/01-phase-plan.md` (Phase 05 and Phase 08 drafts) |

## 1. Requirement and objective
The portal becomes a **reusable product**. Installing it for DCM or for a new client must change only the client's business applications and the
client's data. The **core module** (master application, portal, login, access control, header, application menu shell, theme, admin console,
tables, packages, static files, install scripts) is ready as it is. Developers change configuration **from screens** (an Admin Console for
`ERP_ADMIN` only) without code or SQL; whatever is not a screen is described in written guides.

The module is a **Tavish Infotech (TIPL) product** designed by the project lead; DCM Shriram is the first client. For every new client we only configure the
module and build that client's business applications; **the module code does not change per client.** The work is split in phases (section 13):
03b foundation (prefix `ptl`, core/client split, ownership and upgrade rules with automated proof, versioning), 03c extensibility (starter
application, hooks, feature switches), 03d client configuration services (load, export/import, menu sync, change log) and 03e pluggable
authentication. The Admin Console is the revised Phase 05 (section 11 and `docs/01-phase-plan.md`).

Order of phases: **03b, CR-01, 03c, 04, 03d, 03e, 05, 06, 07, 08** (D-092).

## 2. Impact analysis: renaming the module key `dcm`

### 2.1 What uses `dcm` today (counted 2026-12-03)
Database (read-only queries on WKSP_TIPLERP) and repository (`grep`, case-insensitive; screenshots and `.git` excluded).

**Database objects.** Every object we own is named `dcm_*` (the only other table is the SQLcl tool's `DBTOOLS$MCP_LOG`, not ours).
| Type | Count | Named `dcm_` | Note |
|---|---|---|---|
| Tables | 15 | 15 | `dcm_activity_log`, `dcm_app`, `dcm_brand_asset`, `dcm_config_param`, `dcm_error_log`, `dcm_menu`, `dcm_menu_category`, `dcm_menu_display`, `dcm_menu_position`, `dcm_role`, `dcm_role_app`, `dcm_theme_token`, `dcm_user`, `dcm_user_pref`, `dcm_user_role` |
| Sequences | 15 | 15 | one per table (the 16th in the dictionary is system) |
| Triggers | 13 | 13 | audit triggers |
| Constraints (P, U, R, C) | 60 | 60 | named, including `dcm_ck_app_apex_app_alias`, `dcm_ck_app_home_page_alias`, `dcm_ck_menu_apex_page_alias` (D-019) |
| Indexes | 40 | 40 | named `dcm_*`; 6 more are system LOB/PK indexes that follow their tables |
| Packages (spec + body) | 5 | 5 | `dcm_auth_pkg`, `dcm_config_pkg`, `dcm_log_pkg`, `dcm_portal_pkg`, `dcm_portal_ui_pkg` |
| Views | 4 | 4 | `dcm_user_app_v`, `dcm_user_menu_v`, `dcm_recent_page_v`, `dcm_most_used_app_v` |
| Scheduler jobs | 0 | 0 | none yet (purge job is Phase 08) |

**Repository, occurrences of "dcm" (about 5,700 in total).** database 2,236; apex 1,082; assets 877; docs 1,463; tools 23. 63 files and folders have `dcm` in their name.
By kind (overlapping counts): `dcm_` identifiers 2,821 (of these `dcm_*_pkg` calls 578); `dcm-` names (css classes, APEX identifiers, static files) 2,090; css variables `--dcm-*` 522
(26 theme tokens); `DCM_` upper case (application items, application processes, substitution, constants) 254; `DCM-` aliases 296; the text "DCM Shriram" 33 and "DCM ERP" 16.

| Place | Examples | Rename needed |
|---|---|---|
| Tables, sequences, triggers, constraints, indexes, views | see above | yes (object names, and the file names in `database/ddl/**`) |
| Packages and the `co_module_name` constants | `dcm_portal_pkg`, `co_module_name := 'dcm_portal_ui_pkg'` (also written to `dcm_error_log`) | yes |
| Seed and install scripts, tests | `database/data/dcm_*_data.sql` (15 files), `install_phase_01..03`, `phase_0x_*tests.sql` | yes (names and content) |
| APEX application aliases | `DCM-MASTER`, `DCM-PORTAL`, `DCM-FIN`, `DCM-INV` (D-017) | core apps yes; business apps are client data (see 4) |
| APEX shared components of the master (subscribed, 12 names, about 30 references in 18 files) | `dcm-user-login`, `dcm-has-app-access`, `dcm-is-active-user`, `dcm-header-html`, `dcm-theme-css`, `dcm-brand-logo`, `dcm-record-page-visit`, `dcm-force-password-change`, `dcm-menu-search`, `dcm-app-colour-css`, `DCM_HEADER_HTML`, `APP_CODE` | yes, and every subscriber reference `@/1100/dcm-...` changes |
| APEX application items, processes, authorization and authentication schemes | `DCM_THEME_CSS`, `DCM_BRAND_LOGO`, `DCM_MENU_SEARCH`, `DCM_APP_COLOUR_CSS`, `DCM_RECORD_PAGE_VISIT`, `DCM_FORCE_PASSWORD_CHANGE` | yes (names in APEX and in the `f?p=...APPLICATION_PROCESS=` links of the css file urls) |
| Static file names | `dcm-login.1.2.3.min.css`, `dcm-theme.css` (also copied into each application) | yes (and the version) |
| CSS classes and variables | `--dcm-hd`, `--dcm-surf` ... (26 tokens), classes `dcm-portal`, `dcm-r-hdr`, `dcm-app-FIN`, `dcm-lg-form` | yes (CSS, JS, package markup) |
| JavaScript names | namespace `dcmPortal`, `dcm-` ids (`dcm-search`, `dcm-srch`, `dcm-sres`, `dcm-hav`, `dcm-ump`, `dcm-sbtn`, `dcm-bell`) | yes |
| Config keys | `PORTAL_APP_ALIAS` value `DCM-PORTAL`; no parameter code carries the prefix | value only |
| Docs | 1,463 hits: living docs (CLAUDE.md, 01-phase-plan, 02-architecture, 03-coding-standards, 05-functional-spec, phase READMEs) and history (work-log, decision-log, test results) | update living docs; **leave history untouched** and add a mapping note (Q64) |
| Wireframe reference | `docs/reference/wireframe-dcm-erp-landing.html` | **no**: it is the approved specification (a client document) |

**Must not be renamed blindly:** the client name "DCM Shriram" and "DCM ERP" (brand data, move to client data), the sample user `DCM_ADMIN` and similar sample data (replaced by neutral demo data), anything in history documents, the wireframe, third-party licence text.

### 2.2 Effort and risk
| Item | Estimate |
|---|---|
| Scripted rename of the repository (rules in 2.4, dry-run report, diff review) | 0.5 to 1 day |
| Clean database reinstall from the renamed scripts, tests renamed | 0.5 day |
| Re-export / re-import of the four applications with new aliases and new subscription names, static files rebuilt (version bump) | 0.5 day |
| Full regression (102 database checks, Phase 03 group A: 21 tests) and a short browser pass by the project lead | 1 day |
| Update of living documents, CLAUDE.md, coding standards note | 0.5 day |
| **Total rename** | **about 3 to 3.5 working days** |

Risk: **medium** (mechanical and testable, but wide: about 5,700 hits, three languages (SQL, APEXlang, CSS/JS), and APEX subscription references). Main risks: a false match changes text that must stay (client name, history); a missed identifier makes a package invalid; a forgotten subscription name leaves an application out of sync; an APEX import without `-id` creates a stray application (happened once in Phase 03). The risk is low in one respect: this is a DEV database with sample data only (0 preference rows, 39 activity rows, 2 error rows, 4 sample users), so a clean reinstall costs nothing real.

### 2.3 The safest way
**Recommended: scripted text rename in the repository, then a clean reinstall; no `alter ... rename` on the live objects.** Reasons: (a) the scripts in git are the single truth and must be proven to install from zero anyway (that is what a product needs); (b) renaming 15 tables, 15 sequences, 13 triggers, 40 indexes and 60 constraints in place is as many statements as writing them and leaves the old names in comments and dependent objects; (c) data in DEV is sample data that the seed scripts recreate; passwords are set again with `set_initial_passwords.sql`.

Order:
1. **Baseline.** Run all test scripts and write the numbers down (24 + 48 + 26 = 98 database checks; Phase 03 group A). Export what must survive (activity and error rows if wanted, the four users' roles) and tag git `before-productization`.
2. **Tool.** `tools/rename_module.py` with an ordered rule list (2.4) and a **dry-run report**: count per rule and per file, and a list of every line it would change that contains `dcm` and is not covered by a rule (must be empty, or each line is in an allow-list: client name, history, wireframe).
3. **Rename in a branch**, files and folders (`git mv`) and content, in one commit; review the diff by rule.
4. **Remove the old objects:** `uninstall_phase_01.sql` (renamed run on the old names first), remove the four applications (`apex_application_install.remove_application`), so nothing of the old names stays.
   **Done 2026-12-03 (T20), as built:** the migration ran in place instead of a clean reinstall (T15 install next to the old objects, T17 data copy with hash proof, T18 re-import over the same application ids), then `tools/dev/drop_prefix.sql dcm` dropped the 52 old objects (4 views, 5 packages, 13 triggers, 15 tables, 15 sequences); the four applications were replaced by import, not removed. Nothing named `dcm` is left in the schema.
5. **Install from the renamed scripts**, in the existing order: `install_phase_01`, `02_db`, `03_db`, then seed, then initial passwords.
6. **Import the applications** in order master, portal's dependencies, shells, portal, always with `-id` (master first, D-029): `1100`, `1110`, `1112`, `1101` (ids still fixed until step 9 of section 14).
7. **Regression:** the three database scripts, the Phase 03 group A tests (headless Chrome), a dictionary check of subscriptions (`subscription_needs_refresh`), `grep` proving no `dcm` is left outside the allow-list, and a short browser run by the project lead (sign in as the four users, landing, FIN, INV).
8. Only then restructure (section 11.3) and remove the hardcoding (section 3), each with its own regression.

### 2.4 Rename rules (ordered, longest first)
| From | To (with `ptl`) | Applies to |
|---|---|---|
| `dcm_` | `ptl_` | SQL identifiers, file names, JS/CSS identifiers written with underscore |
| `DCM_` | `PTL_` | APEX application items, processes, constants, tokens written in upper case |
| `DCM-MASTER`, `DCM-PORTAL` | `PTL-MASTER`, `PTL-PORTAL` | core application aliases |
| `DCM-<APP_CODE>` (business apps) | **not renamed by rule**: the alias of a business application is client data (Q57); sample apps become `DEMO-FIN`, `DEMO-INV` | `dcm_app.apex_app_alias`, APEX sources of the two test shells |
| `--dcm-` | `--ptl-` | 26 css custom properties |
| `dcm-` | `ptl-` | css classes, static file names, APEX identifiers (`dcm-user-login` ...), html ids |
| `dcmPortal` | `ptlPortal` | JS namespace |
| `DCM Shriram`, `DCM ERP`, `DCM` as short name | **not by rule**: moved to client data (brand rows) and replaced by a neutral default text in core | seed data, meta descriptions |

**Dry-run result (task T13, 2026-12-03, `rename-dry-run.md`).** 4,464 replacements in 159 files and 62 file or folder renames; **0 uncovered lines** after adding the word-form rules R2b and R3c to R3g (`DCM-<` placeholders, `DCM\_` in LIKE patterns, `'DCM%'`, component names such as "DCM Master", "DCM object(s)") and an allow-list with a reason for every entry (client name and sample user, prefix-aware tools, brand short name until the seed split and hardcoding tasks, two living documents corrected by hand in T44). Today's total is 6,493 hits of "dcm" in the repository (about 5,700 on the day of the count, plus the new work-log and task text); 2,222 are in paths the tool never touches (history, wireframe, `CLAUDE.md`, `.claude`, `tools/hooks`, the tool and its fixture) and 576 are in this phase's own documents (`phase-03b*` is matched by the exclusion `phase-0[0-3]*`).

Because the three-letter options keep the same length, line lengths (120 limit), column alignment and the 128-byte identifier limit are unchanged.

### 2.5 Three neutral prefix options (**decided: `ptl`, D-072**)
| Option | Prefix | For | Against |
|---|---|---|---|
| A (recommended) | `ptl` | "portal", the name of the module; unique in the workspace (no object starts with `ptl_`, `erp_` or `hub_`; checked); three letters like `dcm` | reads `ptl_portal_pkg` (portal twice) |
| B | `erp` | self-explanatory; already used in the role `ERP_ADMIN` and the repository name | a client's own ERP objects may already use `erp_`, which would collide in a shared schema |
| C | `hub` | neutral, short, platform feeling ("ERP Hub"), collision risk low | does not say what the module is |

## 3. Hardcoding audit
Method: `grep` of `database/`, `apex/`, `assets/` and `tools/` for company name, colours, host names, workspace and schema names, application ids, user names, role names and texts; queries on the config, role, user and theme tables.
Status: **OK** = already comes from data or is not tied to the client; **Partly** = the mechanism exists but the core also carries the DCM value; **Hardcoded** = fixed in code or in an application source.

| # | Item | Where found | Should come from | Status |
|---|---|---|---|---|
| H-01 | Company name and short name | `COMPANY_NAME` / `COMPANY_SHORT_NAME` in `dcm_config_param`; seed value `DCM Shriram` / `DCM` in the **core** seed `dcm_config_param_data.sql` (line 186) | Brand data of the client (config table, client load); core ships a neutral default ("Your company") | **Partly** |
| H-02 | Meta descriptions "Sign in to the DCM ERP portal" and "DCM ERP portal: your applications ..." | `p09999-login.apx` of master, portal, FIN, INV and `p00001-home.apx` of the portal (5 files) | Substitution of `COMPANY_NAME` (application item set by the master computation) | **Hardcoded** | **CLOSED 2026-12-03 (T24):** application item `PTL_COMPANY_NAME` and computation `ptl-company-name` in the master (subscribed by portal, DEMO-FIN, DEMO-INV); the five pages use `&PTL_COMPANY_NAME!ATTR.`; checked by `tools/test/check_meta.js` (clear text from the data, hostile text escaped, parameter row restored exactly).
| H-03 | Sign-in brand panel: subtitle `ERP Portal` (page source), headline "All your applications, one sign-in.", text paragraph | page 9999 of the portal; `co_txt_login_head`, `co_txt_login_text` in `dcm_portal_ui_pkg` | Config parameters (`LOGIN_HEADLINE`, `LOGIN_TEXT`, `PORTAL_TITLE`) with neutral defaults | **CLOSED 2026-12-03 (T25):** parameters `PORTAL_TITLE`, `LOGIN_HEADLINE`, `LOGIN_TEXT` in the core seed (neutral defaults equal to the former texts); `ptl_portal_ui_pkg.get_login_brand_html` reads them through `ptl_config_pkg`; the portal sign-in page passes `PORTAL_TITLE`; DB tests PO-05n and PO-05o, browser check `tools/test/check_login.js` |
| H-04 | Theme colours (26 tokens) | `dcm_theme_token` (**OK**: data, served by `DCM_THEME_CSS`); the seed `dcm_theme_token_data.sql` and the one-off `..._phase_03_data.sql` carry the DCM website colours and the D-049 values | Core seed = neutral default theme; DCM theme = client data | **Partly** |
| H-05 | Fallback colours inside the static css | `dcm-theme.css` (hex values such as `#1c1f24`, `#0090c9`), `portal.css` `var(..., fallback)`; a comment example in `dcm_portal_pkg.pks` | Same neutral default as the core seed (generated from it by the build script) | **CLOSED 2026-12-03 (T26):** `core/tools/gen_theme_defaults.py` (run by `build-assets.sh`) writes the default theme from the core seed into the three css sources as `@layer ptl-default { :root { ... } }` (a layered rule always loses to the unlayered theme css of the database); every other colour literal is gone (`var(--ptl-x)` without fallback, `black` for the mix); static files 1.3.1 |
| H-06 | Logo | `dcm_brand_asset` (**OK**), served by `DCM_BRAND_LOGO`; DEV scripts `dev_set_test_logo.sql`, `dev_remove_test_logo.sql` | Brand data; DEV scripts go to `tools/dev/` | **OK** |
| H-07 | Base URL and host | none in code: links are `apex_page.get_url` (relative), CSP uses `'self'`; the host appears only in docs and run sheets | Not needed in code; if an absolute link is ever needed (mail, export): `PORTAL_BASE_URL` parameter | **OK** |
| H-08 | Workspace and schema names | `TIPLERP` / `WKSP_TIPLERP` only in script comments and docs; code uses the current schema; no `set_workspace('TIPLERP')` in any script | Install parameters (`workspace`, schema is the connected user) and a prompt in the install script | **OK** (comments to generalise) |
| H-09 | Application ids 1100, 1101, 1110, 1112 | master id is written in every subscription reference (`@/1100/...`, about 30 places in 18 files, D-022); `p_app_id => 1110` in `phase_03_db_tests.sql`; ids passed with `-id` at import (docs); the reserved range rule 1110 to 1139 | Install parameter (master id, default 1100; portal = +1; admin console = +2; business range from +10); sources rendered from templates with the id as token; tests read the id from the dictionary by alias | **Hardcoded** | **CLOSED 2026-12-03 (T27):** `core/tools/render_apex.py` (base 1100 = sources byte for byte; other bases replace the 35 master references), `core/tools/install_apex.sh`, the database test finds the application id by alias, the test tools read aliases (`tools/test/lib/apps.js`); `core/docs/install-guide.md` skeleton.
| H-10 | Application aliases `DCM-MASTER`, `DCM-PORTAL`, `DCM-FIN`, `DCM-INV` | APEX sources; `PORTAL_APP_ALIAS` = `DCM-PORTAL` (**OK**, config); `dcm_app.apex_app_alias` (**OK**, data) | Core aliases fixed by the prefix (`PTL-MASTER`, `PTL-PORTAL`, `PTL-ADMIN`); business aliases are client data | **Partly** |
| H-11 | User names `RAHUL`, `PRIYA`, `AMIT`, `DCM_ADMIN` | only in `dcm_user_data.sql`, `dcm_user_role_data.sql`, tests, docs, run sheets; **no code uses them** | Core installs one administrator (parameter `admin_user`, password typed in SQLcl); the four sample users move to the demo dataset | **Partly** (no code dependency) | **CLOSED 2026-12-03 (T28):** `ptl_portal_pkg.ensure_admin` creates the first administrator only when none exists (parameter `admin_user` of `install_core.sql`), `core/database/install/set_admin_password.sql` sets the password (typed by the person who installs).
| H-12 | Role names `ERP_ADMIN`, `FINANCE_CONTROLLER`, `PLANT_HEAD`, `STORE_OFFICER` | `dcm_role_data.sql`; **no code or authorization scheme uses `ERP_ADMIN` yet** (the admin console, Phase 05, will) | `ERP_ADMIN` is a core role created by the core seed and named in one constant (`co_role_admin`) used by one authorization scheme; the other three are demo/client roles | **Partly** | **CLOSED 2026-12-03 (T28):** constant `ptl_portal_pkg.co_role_admin`, `is_admin`, master authorization scheme `ptl-is-erp-admin`; no other literal in packages or APEX sources.
| H-13 | Users, roles, role-app grants, 30 applications, 280 menus, 5 categories | seed scripts built from the wireframe (D-011) | Applications, menus, roles, grants and users are client data; the wireframe set becomes the **demo dataset** used by the core tests; categories are a core default set that a client can edit | **Partly** |
| H-14 | UI text in packages: greeting ("Good morning, "), "Reset menu preferences", "Sign out", search placeholder "Search any menu across your applications", panel hint "Hover another application above ...", relative times | constants and literals in `dcm_portal_ui_pkg` (accepted as doubt D1 in Phase 03) | Neutral English text stays in the core (no client wording in it); a text table / translation is **out of scope** unless asked (Q61) | **OK** for client-neutrality |
| H-15 | Fonts Montserrat and Inter | static files and `@font-face` in css (D-061) | Core default; a client font would be a new theme token and a static file in client data (not planned now) | **Hardcoded** (low) |
| H-16 | Security headers (`noindex`, CSP `'self'`, COOP) | `security.httpResponseHeaders` in every application source (D-058, D-062) | Core default per application; a client that wants indexing changes the header text in the application; documented in the Developer Guide | **OK** (documented) |
| H-17 | Date and number formats, currency icon (`fa-inr`), time zone | application format masks `DS`; `fa-inr` is data (`dcm_app.icon_class`) | Format masks are application attributes; icons are data; documented | **OK** |
| H-18 | Test scripts that restore literal names (`DCM Shriram`, `Purchase`, `Balance Sheet`, `Corporate Office`, `New Delhi`) | `phase_03_xss_setup.sql`, `phase_03_xss_cleanup.sql`, `phase_03_db_tests.sql` | Setup stores the current value and cleanup restores that value (no literal) | **Hardcoded** (tests) | **CLOSED 2026-12-03 (T29):** `phase_03_xss_setup.sql` saves the values and audit columns of the four rows in `zz_xss_backup`, `phase_03_xss_cleanup.sql` restores them exactly and drops the table; no data literal is left in the scripts; the other literals of the tests were removed in T23 and T28.
| H-19 | Repository and remote names (`TIPLEERP`), file `CLAUDE.md` text "DCM ERP Portal", module key `dcm` | CLAUDE.md, docs | Product name and prefix as decided (Q53, Q56) | **Hardcoded** (docs) |
| H-20 | Sample placeholder pages of FIN and INV (26) and `tools/placeholder_menus.tsv` | `apex/dcm-fin`, `apex/dcm-inv`, `tools/` | Demo applications; the generator reads `ptl_menu` instead of a tsv | **Partly** |

Headline: **the packages are already clean** (no company name, host, colour, user or application id in logic; parameters through `dcm_config_pkg`). The DCM tie is in **seed data, application sources (ids, aliases, meta texts, login texts), static css fallbacks and tests**.

## 4. Decisions taken on 2026-12-03 (project lead and manager) and what they close
Product context: the module is a **Tavish Infotech (TIPL) product** designed by the project lead; DCM Shriram is the **first client**. For every new client we only configure the module and build that client's business applications; **the module code itself does not change per client.** We stay in **one database schema (WKSP_TIPLERP)**; no two-schema design is planned (an earlier idea of a second schema is discarded; Q66 is only a later item for install-from-zero tests).

| Question | Answer | Decision |
|---|---|---|
| Q53 prefix | `ptl` | D-072 |
| Q59 Admin Console | its own core application `PTL-ADMIN` (id = base + 2) | D-073 |
| Q54 rename method | scripted rename and clean reinstall | D-074 |
| Q55 repository | one repository, `core/`, `samples/`, `clients/<code>/`, core tagged | D-075 |
| Q56 product name | working name "ERP Portal", default company name "Your company" | D-076 |
| Q57 application aliases | client-chosen; test apps `DEMO-FIN`, `DEMO-INV`; DCM apps `DCM-<CODE>` under `clients/dcm` | D-077 |
| Q58 application id base | install parameter, default 1100 | D-078 |
| Q60 menu sync scope | same-workspace dictionary, propose then approve, never delete, CSV fallback | D-079 |
| Q61 UI texts | neutral English constants; only the three branded texts become parameters | D-080 |
| Q62 client data load | Excel template as CSV, staging, one validate and apply package | D-081 |
| Q63 order | 03b before Phase 04 | D-082 (replaced by D-092 for the full order) |
| Q64 history documents | keep old `dcm` names in history, add a mapping note | D-083 |
| Q65 client data files | real client files outside git, templates and demo committed | D-084 |
| Q67 first administrator | install parameter `admin_user`, password typed in SQLcl, changed at first login | D-085 |
| Q66 second workspace or schema | **later item**, only for install-from-zero tests; not needed for 03b | D-086 |

New requirements of the same date: ownership and upgrade rules (D-087), pluggable authentication (D-088), extension hooks (D-089), starter application (D-090), feature switches (D-091), phase split and order (D-092). CR-01 is recorded in `docs/change-requests.md`.

## 5. Ownership and upgrade design (requirement 1)

### 5.1 Ownership rules
| Id | Rule |
|---|---|
| O-1 | **Every core object starts with `ptl_`** (tables, sequences, triggers, constraints, indexes, views, packages, types, jobs, `PTL-` application aliases, `PTL_` application items and processes, `ptl-` static files and css classes). Client business objects use the **client's own prefix** (for DCM: `dcm_`). |
| O-2 | Core install and upgrade scripts may **only create, alter or replace `ptl_` objects**. They never read or write client business objects. |
| O-3 | **Core packages never reference client objects** (no table, view or package of another prefix). Client code may call the documented public API of core packages. The only core-to-client call is a **hook** (section 8), by name from configuration, never in compiled code. |
| O-4 | A client never edits core. A change a client needs is made as a hook, a configuration value, a feature switch, a theme token or a core release for all clients. |
| O-5 | The same rules apply to APEX: core applications (`PTL-MASTER`, `PTL-PORTAL`, `PTL-ADMIN`, `PTL-STARTER`) are replaced by a core release; client applications are never imported by a core release (they take core changes through the starter sync, section 9). |
| O-6 | A core release never contains a client's configuration (no client name, colour, logo, user, application, menu, role, hook or authentication setting). Defaults shipped by the core are neutral. |

### 5.2 Core tables: what is core code/reference and what is client configuration
Classes: **R** = core reference (rows defined by the core release), **K** = client configuration or client data (rows owned by the client installation), **L** = K that is an append-only log, **C** = core control table.
`K` and `L` tables are **never dropped, truncated, recreated or overwritten by an upgrade**. Upgrades may only add columns, indexes, constraints that existing rows satisfy, and rows that are missing (merge on the business key, never update an existing row).

| Table (after rename) | Class | Rows are | Upgrade may |
|---|---|---|---|
| `ptl_menu_position`, `ptl_menu_display` | R | core codes (TOP, LEFT, RIGHT; ICON_LABEL, LABEL, ICON) | insert missing codes; correct core-owned text columns in a numbered script |
| `ptl_hook_point` (new) | R | the fixed hook points and their signature description | insert missing, correct core-owned text |
| `ptl_auth_method_type` (new) | R | the supported method types (LOCAL, LDAP, OIDC, SAML, HEADER, DBACCT) | insert missing |
| `ptl_install_version` (new) | C | one row per applied script with module version, checksum, date, user, result | insert only; never edited |
| `ptl_app` | K | the client's applications | add columns/indexes only |
| `ptl_menu` (gets `source`, lock flags) | K | the client's menus | add columns/indexes only |
| `ptl_menu_category` | K | default set seeded when missing; the client edits | insert missing codes only |
| `ptl_role` | K | `ERP_ADMIN` is seeded when missing; others are the client's | insert missing only |
| `ptl_role_app` | K | role access | add columns only |
| `ptl_user` | K | users, hashes, lock state, e-mail, authentication source | add columns only |
| `ptl_user_role` | K | user roles (with `source` MANUAL / GROUP) | add columns only |
| `ptl_user_pref` | K | menu layout choices | add columns only |
| `ptl_config_param` | K | parameters: default rows inserted when missing; **the value is never overwritten**; core-owned columns (description, data type, default) may be corrected by a numbered script that lists the columns | insert missing; update only the listed core-owned columns |
| `ptl_theme_token` | K | 26+ tokens: same rule; `token_value` is client-owned, `default_value` and label are core-owned | as above |
| `ptl_brand_asset` | K | logo and brand files | add columns only |
| `ptl_auth_method`, `ptl_auth_setting`, `ptl_user_identity`, `ptl_group_role_map` (new) | K | authentication settings (no secrets), external ids, group mapping | insert missing methods; add columns |
| `ptl_feature` (new) | K | feature switches: rows inserted when missing with the core default | insert missing; value never overwritten |
| `ptl_hook` (new) | K | the client's registered hooks | add columns only |
| `ptl_activity_log` | L | page visits | add columns/indexes only |
| `ptl_error_log` | L | errors | add columns/indexes only |
| `ptl_change_log` (new) | L | who changed what (section 4.7 of the first plan, now 11.4) | add columns/indexes only |
| `ptl_load_*` (new) | transient | staging for client loads | may be recreated (never holds the only copy of anything) |
`ptl_table_owner.csv` in `core/database/` lists every table with its class and its core-owned columns; **a table that is not listed fails check C-05**, so a new table cannot be forgotten.

Core code that **may be replaced on every upgrade**: packages and package bodies, views, triggers, static files (css, js, fonts), the core APEX applications.

**As built (T34, 2026-12-04).** `ptl_install_version` exists (`core/database/ddl/tables/ptl_install_version.sql`, class C: named primary key, unique key on script + checksum, checks on kind, status and duration, every column commented, no audit columns; the trigger `ptl_install_version_bud` refuses update and delete). `core/database/ptl_table_owner.csv` lists the 16 existing tables (R 2, C 1, K 11, L 2) and 9 planned ones with their class and core-owned columns. Check **C-05** is `core/tools/check_registry.sh`: every `ptl_` table of the schema must be in the registry, every `active` row must have a table, a `planned` row must not have one yet (mark it active when the table is built), classes are R, K, L, C or T, no duplicate. A new table without a registry row fails the check; the check ran green on the schema and red for a planted `ptl_zz_unlisted`, a stale row, a planned row whose table exists, a bad class and a duplicate.

### 5.3 Versioning, install and upgrade
- **`ptl_install_version`** (class C): `id`, `module_version`, `script_name`, `script_checksum` (hash of the file), `kind` (INSTALL, UPGRADE, SEED), `status` (OK, FAILED), `applied_at`, `applied_by`, `duration_ms`, `notes`. A script is applied once per version; a second run of the same checksum is skipped.
- **One path for fresh install and upgrade:** `core/database/baseline/` holds the first release (1.0.0, created from today's tables after the rename); `core/database/upgrade/` holds numbered scripts `NNNN_<what>.sql` (for example `0002_add_feature_table.sql`). **Fresh install = baseline + every upgrade script in order**, run by the same runner as an upgrade, so the two paths cannot drift. Check C-06 compares the dictionary after a fresh install with the dictionary after baseline-then-upgrade.
- **Runner** `core/database/install/install_core.sql` (fresh) and `upgrade_core.sql` (existing): reads the version table, takes the **pre-upgrade snapshot** (5.5), runs the scripts above the current version, records every script, takes the **post-upgrade snapshot**, runs the checks, prints PASS or FAIL. No `whenever sqlerror exit` (D-014); a final block raises an error when anything is invalid or a check fails.
- **Allowed in an upgrade script (lint check C-06):** `create table` (new `ptl_` tables), `alter table ptl_... add`, `create index`, `create sequence`, `create or replace` of packages, views, triggers, `merge ... when not matched then insert` for default rows, `comment on`. **Not allowed:** `drop`, `truncate`, `delete`, `rename`, `alter ... modify` that narrows a column, `update` of a K table (except the listed core-owned columns), `create or replace table`, any statement on an object that is not `ptl_`.
- **Default rows** are inserted only when missing, matched on the business key (the merge pattern of D-010 and D-015 without the update branch for K tables).
- **Uninstall** (`uninstall_core.sql`) is for development only: it asks for a typed confirmation, refuses when K tables hold rows unless `force` is given, and is never part of an upgrade.

**As built (T35).** `core/database/baseline/manifest.txt` (59 scripts: 16 tables, 3 constraints, 1 change script, 10 package files, 14 triggers, 4 views, 2 UI package files, 9 seeds; classes `once` and `code`), `core/database/upgrade/` (numbered scripts, none yet), `core/database/VERSION` (1.0.0) and the runner `core/tools/upgrade_core.sh` (`upgrade_core.py`): checksum of every script against `ptl_install_version`, `once` scripts refused when edited after they were applied, pending scripts run one by one and recorded (OK, or FAILED with the first error; a repeated failure of the same script is not recorded twice), invalid-object check, and for an upgrade of an existing install an interim client data snapshot before and after (replaced by check C-07 in T39). `--status`, `--dry-run` and the one-time `--adopt-baseline` (records the 59 baseline scripts of an install made before the runner, runs nothing) complete it; `check_manifest.py` keeps the manifest and the script folders in step. The unique key of `ptl_install_version` is (script, checksum, status) so that a failure can be recorded and the script later applied successfully without changing a row. **Known limit:** going back to the text of an older checksum counts as applied, so change code forward (a new numbered script or a new text), never by reverting a file after a newer version was applied. The install scripts (`install_core.sql` and the three `install_phase_0x`) still exist as the SQL*Plus path; T36 makes `install_core.sql` call the runner.

### 5.4 Client configuration lives outside the core release
In the database (managed from the Admin Console) and in `clients/<code>/` (parameter file, load sheets, brand, hooks code). Design of export and import is section 6.

### 5.5 Automated checks (all run by `core/tools/check_core.sh` and inside the upgrade runner)
| Id | Check | FAIL when |
|---|---|---|
| C-01 | **Static scan** of `core/database/**` (install, upgrade, packages, views) | a DDL or DML statement names an object that does not start with `ptl_` (allow-list: `dual`, `sys`, `apex_*`, `dbms_*`, `utl_*`, `owa_*`, `htp`), or a forbidden statement from 5.3 is found, or a K or L table is the target of `drop`, `truncate`, `delete`, `create or replace table` |
| C-02 | **Dependency check** in the database: `user_dependencies` of every `ptl_` object | a `ptl_` object depends on a schema object whose name does not start with `ptl_` (excluding SYS, APEX and PUBLIC objects) |
| C-03 | **Foreign objects untouched:** snapshot of all non-`ptl_` objects (name, type, `created`, `last_ddl_time`, status, and for tables the row count) before and after an install or upgrade | any difference |
| C-04 | **Application check:** export of the client applications before and after a core upgrade | a page, a component or a static file of a client application differs (only the core-owned parts listed in the starter manifest may change, section 9) |
| C-05 | **Ownership registry** `ptl_table_owner.csv` against the dictionary | a `ptl_` table is missing from the registry or has no class |
| C-06 | **Upgrade script lint and idempotence:** each script is run twice | the second run changes anything (rows, `row_version`, dictionary) or the script uses a forbidden statement; fresh-install dictionary differs from baseline-plus-upgrade |
| C-07 | **Client data regression** (the proof): before an upgrade, for every K and L table: row count and a hash per table over the columns of the manifest (an ordered column list per table, so new columns do not change the hash); after the upgrade the same; compared | any count or hash differs (a touched `row_version` or `updated_at` counts as a difference) |
| C-08 | **Hook allow-list:** every enabled `ptl_hook` row names an existing procedure with the exact signature and with an allowed client prefix | any row fails |
| C-09 | **Core is clean:** `tools/check_core_clean.sh` (the hardcoding checks of section 3) | a client name, hex colour outside the default theme, host, application id or user name appears in `core/` |

Note on hashing (verified on the DEV database): `standard_hash` does **not accept a BLOB** (ORA-00902), and `dbms_crypto` is not executable for the schema (D-030). The snapshot therefore hashes scalar columns with `ora_hash`/`standard_hash` and a BLOB (the logo) by its length plus `ora_hash` over fixed-size `dbms_lob.substr` chunks.

**As built (T30): check C-09 "the core is clean".** `core/tools/check_core_clean.sh` (Python: `check_core_clean.py`, exceptions in `core_clean_allowlist.txt`, one reason per entry) scans the text files of `core/` for the client words (`dcm`, `shriram`), sample user names, hex colours (except the neutral default theme seed and the generated css default block), web addresses, application ids 1100 to 1139 (except the master references `@/1100/`) and `WKSP_`; exit 1 with file, line and rule. Planted violations in temporary copies of `core/` under `~/.cache/ptl-test/` are all detected.

**As built (T37): checks C-01 and C-06.** `core/tools/sqlscan.py` reads a SQL script statement by statement (comments and strings blanked, SQL*Plus commands and PL/SQL blocks recognised). **C-01** (`check_c01_static.py`, 33 files of ddl, packages, data, install, upgrade) flags an object name that is not `ptl_` (allowed: `dual`, dictionary views `user_*` / `all_*`, `apex_*`, `dbms_*`, `utl_*`, `owa_*`, `htp*`, local variables and common table expressions) and, in script files, `drop`, `truncate`, `delete` or `create or replace table` on a table of class K or L; exceptions only in `c01_allowlist.txt` (empty). **C-06** (`check_c06_lint.py`) lints `core/database/upgrade/*.sql`: only the allowed statements of 5.3, no anonymous block or `alter table ... modify` without a reviewed `-- c06-allow:` annotation, an `update` or a merge update only on columns listed in `core_owned_columns` of the registry, no update of a control table, a `-- module_version:` header. The runner (`upgrade_core.sh`) lints every pending numbered script before it runs anything and refuses the run on a violation (`--skip-lint` exists for the tests of the checks only). Fixtures and self-test: `core/tools/test/fixtures/` (10 files) and `core/tools/test/selftest_c01_c06.py`. The old `uninstall_phase_01.sql` (drops of client tables) was removed; `uninstall_core.sql` is the one uninstall script and is excluded from C-01 by name.

**As built (T38): checks C-02 and C-03.** **C-02** (`core/database/tests/check_c02_dependencies.sql`, wrapper `core/tools/check_c02.sh`): every `ptl_` object may depend only on `ptl_` objects of its own schema, `SYS`, `PUBLIC` (public synonyms) and `APEX_nnnnnn`; today 161 dependencies, 0 violations. **C-03** (`core/database/tests/check_c03_foreign_objects.sql`, wrapper `core/tools/check_c03.sh snapshot|compare [label]`, snapshot in `~/.cache/ptl-test/foreign[-label].snap`): name, type, created, last DDL time, status and, for tables, the row count of every object that is not `ptl_`; not listed are system-generated names (`SYS_...`, `ISEQ$$_...`) and the SQLcl tool table `DBTOOLS$MCP_LOG`. Today the schema has no foreign object, so both checks were proven with probes (`dcm_zz_client_probe` table, `dcm_zz_client_pkg` package, planted view `ptl_zz_bad_v`).

**As built (T39): check C-07, the client data snapshot.** `core/database/tests/snapshot_client_data.sql` prints, for each of the 13 K and L tables, the row count and one hash (sum of `ora_hash` over an explicit column manifest in the script, so a later column does not change the hash; audit columns included; timestamps in UTC with fixed formats; a BLOB as its length plus the hashes of 2000-byte chunks); columns that the manifest does not list are reported as `UNCOVERED`. `core/tools/check_c07.sh snapshot|compare [label] [--file F]` stores and compares snapshots in the scratch folder (counts and hashes only, never data) and exits 1 naming every table that differs. Check C-05 verifies that the table list of the script equals the registry's K and L tables. The runner `upgrade_core.sh` uses this snapshot before and after an upgrade of an existing install (a removed or changed row fails; added default rows are noted).

**As built (T40): check C-04, client applications untouched.** `core/tools/check_c04_apps.sh snapshot|compare [label] [--apps "id id"] [--allow GLOB]` exports every client application (every application whose alias does not start with `PTL-`, today DEMO-FIN 1110 and DEMO-INV 1112) with `apex export -exptype APEXLANG` (SQLcl 26.x) into a temporary folder and stores one SHA-256 per file (84 files: pages, shared components, static files) in the scratch folder; `compare` exports again and lists every changed, new or removed file by kind, exit 1. Two exports of an unchanged application are byte-identical (the APEXlang export holds no generated timestamp), so nothing needs normalising. Core-owned parts that a core change may change in a client application go into `core/tools/c04_allowlist.txt` (empty today). Note: re-importing the master sets the "needs refresh" flag of the subscribers' components (not part of the exported source), so after a master import the subscribers are re-imported (shells, then portal) as in every earlier task.

**As built (T41): the upgrade proof.** `core/tools/upgrade_proof.sh` (`upgrade_proof.py`) runs with data in every client table (a temporary user with a preference row, a 1 KB test logo, a client probe table `acme_zz_client_probe`): the probe upgrade `core/database/tests/upgrade_probe/0001_zz_probe.sql` (test only, never shipped) is applied by the runner and C-07 (old rows unchanged, the declared table may have one more row) and C-03 report no difference; a planted upgrade that updates a parameter value is refused by C-06 and runs only with the test flag `--skip-lint`, then the runner and C-07 FAIL naming `ptl_config_param`; the cleanup (also `--cleanup` after an interrupted proof) restores every touched row exactly and the counts and the C-07 hashes equal the start. Decision D-107: row-level hashes in the C-07 snapshot and the header declaration `-- adds-rows: <table>` for upgrades that add default rows (C-06 enforces it).

### 5.6 Migration of today's objects (the one-time destructive step)
The rename of `dcm_` to `ptl_` is a **one-time clean reinstall** (D-074) because today's data is DEV sample data (4 users, 0 preference rows, activity and error log rows of tests). It happens **before release 1.0.0**; from 1.0.0 on the rules of 5.1 to 5.5 apply and no upgrade is destructive. Order: git tag and backup, dry-run report, rename in the repository, remove the old objects and the four applications, install the renamed baseline, reseed demo data and the DCM brand, set the initial passwords, re-import the applications with `-id`, regression (section 14). DCM's data is not lost in any real sense: it is the wireframe sample (D-011); the real client lists arrive later and are loaded by the client data load.

## 6. Export and import of one client's configuration (requirement 1.4)
Two modes, one package `ptl_config_xfer_pkg` and one command line wrapper (`tools/export_client.sh`, `tools/import_client.sh`), later the Admin Console screen:

| | **CONFIG transfer** (TEST to PROD, new environment) | **BACKUP / RESTORE** (disaster, before risky work) |
|---|---|---|
| Content | brand (name, logo, plate), theme tokens, parameters, feature switches, categories, applications, menus, roles, role access, users (profile and roles, **no password hash**), hook registry, authentication settings (**no secrets**) | every K and L table complete, including password hashes, preferences, activity and change logs, logo file |
| Format | folder or zip of CSV sheets (the load sheets) plus `manifest.json` (core version, client code, schema version, counts, checksums) | SQLcl `unload` files per table plus the same manifest; stored encrypted by the client (it holds hashes) |
| Keys | business keys only; surrogate ids never exported | ids are rebuilt on restore; foreign keys resolved by business key |
| Import | **DRY RUN** report first (new / changed / unchanged / refused rows), then APPLY; default is merge (insert and update by business key, **no delete**); an explicit "replace this section" option exists, shows a preview and first takes a backup | restore into an empty or reset set of K tables only; refuses when K tables hold rows unless `force` |
| Safety | refuses a manifest from a newer core version; refuses a client code that does not match; every row change writes `ptl_change_log` with source `IMPORT`; never touches passwords, secrets or logs | the same checks as C-07 compare counts after restore |
| Secrets | **never exported**: Web Credentials, LDAP bind passwords and client secrets are re-entered per environment | not included (they live in the APEX workspace) |
The client's export is committed under `clients/<code>/` (except real user files, Q65). The core release folder never contains one.

## 7. Pluggable authentication (requirement 2)

### 7.1 What APEX 26.1 offers (read from the APEXlang 26.1 inventory and the dictionary of this workspace, 2026-12-03)
| Fact | Source |
|---|---|
| Authentication scheme types in an application: Custom, Database Accounts, HTTP Header Variable, LDAP Directory, **Social Sign-In** (Google, Facebook, generic OAuth2, **OpenID Connect by discovery URL**), **SAML Sign-In**, Oracle APEX Accounts, Oracle Application Server SSO, No Authentication, Open Door | inventory `app/authentication` and its variants |
| **SAML Sign-In is a native scheme type**: IdP issuer, single sign-on URL, signing certificate, optional signing credential (a Web Credential) and single logout URL, either per application or taken from the instance | inventory `saml-sign-in` |
| Several schemes can exist in an application, **only one is current** | inventory text of `authentication` |
| Each scheme has `switchInSession`, `preAuthenticationProcedureName` and `postAuthenticationProcedureName`, session sharing (`workspaceSharing`), a `subscription.master`, a logout redirect | inventory `authentication`; dictionary view `apex_application_auth` (columns `SWITCH_IN_SESSION`, `IS_SUBSCRIBED`, `SUBSCRIPTION_NEEDS_REFRESH`, `PRE_/POST_AUTHENTICATION_PROCESS`, 15 `ATTRIBUTE_nn` for scheme settings) |
| Connection settings (client id, discovery URL, scopes, issuer, certificate, LDAP host) are **attributes of the scheme**; secrets are **Web Credentials** (`apex_workspace_credentials` view exists) | inventory `social-sign-in`, `saml-sign-in` |
| The package procedures of `apex_authentication`, `apex_custom_auth`, `apex_credential`, `apex_ldap` and `apex_application_admin` **cannot be listed by the schema** (`all_arguments` shows nothing), so exact API names are confirmed in the spikes from the APEX API reference | dictionary query, 2026-12-03 |
Not verified yet and therefore spikes: how a non-current scheme is started from our sign-in page, whether scheme attributes can be changed at runtime, whether groups or claims can be read after login, outbound network rules of the Autonomous Database.

### 7.2 Principle: login answers "who is this", the module decides what they see
- Whatever the method, the identity (username, e-mail, external id, groups) is **matched to a `ptl_user` row**. Roles and application access always come from `ptl_` tables (`ptl_user_role`, `ptl_role_app`).
- **Identity seam (needs doing in 03b):** today `APP_USER` equals `dcm_user.user_name`, and the code reads it in 40 places in 25 files (views with `sys_context('APEX$SESSION','APP_USER')`, packages, processes, authorization schemes). With external methods `APP_USER` is an e-mail or a subject id. So the core gets **one function `ptl_session_pkg.get_user_name`** that returns the matched `ptl_user.user_name` (stored in the session by the post-authentication procedure in application item `PTL_USER_NAME`, protected), and every place stops reading `APP_USER` directly. If spike AU-S3 shows that the post-authentication procedure can set `APP_USER` itself, the function simply returns `APP_USER` and nothing else changes.
- **Matching rule** per method, tried in the configured order, first unique match wins: `USERNAME` (equals `ptl_user.user_name`), `EMAIL` (equals `ptl_user.email`, case-insensitive), `EXTERNAL_ID` (row in `ptl_user_identity` for the method and subject). Two matches = refused and logged ("ambiguous").
- **No match:** per-method setting `JIT_MODE`: `OFF` (refuse: "Your account is not set up for this portal"), `DEFAULT_ROLE` (create the user active with a default role and the claims' name and e-mail), `PENDING` (create the user **inactive, flagged pending approval**; the Admin Console lists them; the user sees "waiting for approval").
- **Group mapping** (optional): rows in `ptl_group_role_map` (method, external group, role). On login the mapped roles are added to `ptl_user_role` with `source = GROUP`. Setting `GROUP_SYNC`: `ADD_ONLY` or `SYNC` (also removes `GROUP` roles whose group is gone; never touches `MANUAL` roles and never removes `ERP_ADMIN` from an emergency administrator).
- **Secrets** (client id and secret, LDAP bind password, signing credential) are **APEX Web Credentials** (or another secure APEX store), referenced by static id in `ptl_auth_setting`; **never** in `ptl_` tables, never in the repository, never exported (section 6).
- **Emergency local administrator:** `ptl_user.is_emergency_admin = 'Y'` (at least one, created by `install_core`, D-085). Such a user can **always** sign in with the own-table method, also when the local method is disabled and the identity provider is down. The sign-in page always carries a small "Administrator sign-in" link (setting `SHOW_EMERGENCY_LINK`, default Y). Local login still has the lock and the password policy.
- **Mixed mode:** several methods enabled at once; the sign-in page shows the own-table form and/or one button per enabled provider.
- **Admin Console and sign-in page adapt to the active methods:** own-table active = password reset, lock/unlock, password policy visible; only external methods = password screens hidden; external id, JIT mode, pending approvals and group mapping shown. The sign-in page renders only what is enabled (our form, provider buttons or both), from `ptl_auth_method` through `ptl_auth_pkg.get_login_options_json`.
- **After every successful login (any method)** the post-authentication procedure `ptl_auth_pkg.post_authentication` runs: resolve the identity, JIT or refusal, group roles, `must_change_password` (own-table only), hook `POST_AUTH`, activity record.

**As built (T31): the identity seam.** `ptl_session_pkg.get_user_name` is the one function that returns the signed-in portal user: the value of the application item `PTL_USER_NAME`, which the master computation `ptl-user-name` (point "after authentication", subscribed by every application) sets once per session from `ptl_session_pkg.resolve_login_user(APP_USER)`; when the item is empty or missing, the identity of the session (`sys_context('APEX$SESSION','APP_USER')`); `e_no_session_user` (-20301) when there is no APEX session or the public user `NOBODY`. `resolve_login_user` is where the mapping of other identities (e-mail, external id, group claims) is added in Phase 03e without a change in any caller. From T32 on no business code reads `APP_USER` directly; the one allowed read is the computation that feeds the seam.

### 7.3 Methods
| Method | APEX scheme type | Native in 26.1? | Settings (non-secret, in `ptl_auth_setting`) | Secret | Groups | Test ourselves? |
|---|---|---|---|---|---|---|
| a) Own user table (today) | Custom (`dcm-user-login` becomes `ptl-user-login`) | yes | password policy, lock (existing parameters) | none (hashes in `ptl_user`) | n/a | **yes**, fully |
| b) LDAP / Active Directory | LDAP Directory | yes (scheme) | host, port, SSL, base DN, user DN pattern, group attribute | bind password in Web Credential (if used) | memberOf read after login (spike AU-S7) | **only partly**: needs a reachable LDAP server; real AD only at the client |
| c) Microsoft Entra ID (Office 365) | Social Sign-In, OpenID Connect provider with the tenant's discovery URL | yes | tenant id or discovery URL, scopes, username attribute (`email` / `preferred_username` / `oid`) | client secret in Web Credential | `groups` claim (overage over 200 groups needs a graph call; spike) | **yes**: a free Entra tenant or the Microsoft 365 Developer Program sandbox (availability is not guaranteed) |
| d) Google | Social Sign-In, provider Google | yes | scopes, allowed e-mail domain or hosted-domain claim | client secret in Web Credential | none (domain allow-list instead) | **yes**: a Google Cloud OAuth client in testing mode with test users |
| e) Generic OpenID Connect / OAuth2 (Okta, Keycloak, Auth0 ...) | Social Sign-In, OpenID Connect (discovery) or Generic OAuth2 (explicit endpoints) | yes | discovery URL or authorization, token and user-info endpoints, scopes, claim names | client secret in Web Credential | custom claim (spike AU-S5) | **yes**: Keycloak on a small public VM, or a free Okta or Auth0 developer tenant (the database must reach it, so it has to be public) |
| f) SAML | SAML Sign-In | **yes, native** | IdP issuer, SSO URL, signing certificate (public), username attribute, SLO URL | signing credential (optional) | attribute read after login (spike AU-S6) | **partly**: a test IdP (Keycloak SAML client, a free Okta developer tenant, samltest.id) proves the flow; the client's own IdP metadata and attribute names only at the client |
| g) HTTP header variable | HTTP Header Variable | yes | header name, action when empty, verify each request or after login, SSO logout URL | none | header with groups (spike AU-S8) | **partly**: a header can be simulated, but the trust boundary (a gateway the browser cannot bypass) is only provable at the client |
| h) Database accounts | Database Accounts | yes | none | database password is the secret | none | **yes** with a temporary database user, if the platform allows it (spike AU-S9); low priority |

### 7.4 How the active method is chosen (design to prove by spikes)
**Design D1 (recommended to spike first):** the **current** scheme of every application is one custom scheme `ptl-user-login` (own-table logic, post-authentication procedure of 7.2). Every other method is a scheme **defined once in `PTL-MASTER` with `switchInSession` on and subscribed** by the applications. The sign-in page lists the enabled methods from `ptl_auth_method`; a provider button starts that scheme (APEX's authentication switching by scheme name, to be proven in AU-S1). Enabling, disabling, ordering and labelling a method is a row in `ptl_auth_method`, so **no APEX change and no import** is needed to switch. All schemes use workspace session sharing, so a user signs in once for every application.
The weak point is that **provider connection settings are properties of the APEX scheme**, not rows in our tables. Fallbacks, in order: **F1** a supported API changes scheme attributes at runtime (AU-S2), so the Admin Console edits them; **F2** the Admin Console shows an "Authentication setup" checklist and a **one-time setup script** that the developer runs (settings are entered once at install or when the client changes provider; enable/disable, matching, JIT and groups stay on screens); **F3** (last resort, not recommended) our own OpenID Connect client in PL/SQL with `apex_web_service` and `apex_jwt`, fully data-driven but security-critical code we would own.

### 7.5 Tables (new, all `ptl_`, class K unless noted)
`ptl_auth_method` (method code, type, enabled, display order, button label, icon, is primary), `ptl_auth_setting` (method, setting code, value; non-secret; includes `MATCH_ORDER`, `JIT_MODE`, `JIT_DEFAULT_ROLE`, `GROUP_SYNC`, `GROUP_CLAIM`, `CREDENTIAL_STATIC_ID`, `SHOW_EMERGENCY_LINK`), `ptl_user_identity` (user, method, external id, e-mail seen, last login), `ptl_group_role_map` (method, external group, role). `ptl_user` gets `email` (exists), `auth_source` (LOCAL, EXTERNAL, ANY) and `is_emergency_admin`; `ptl_user_role` gets `source`.

### 7.6 Spikes for authentication (done at the start of its phase; AU-S1 to AU-S3 also decide the shape of the starter application, so they run inside 03c)
| Id | Question | Pass rule | Fallback |
|---|---|---|---|
| AU-S1 | Can the sign-in page start a **non-current** scheme (`switchInSession`) and come back to the requested page, for two schemes in one application, with session sharing across two applications? | enabled scheme X is started from a button; after login the user lands on the deep link; FIN and INV open without a second login | D1 fails: make the active scheme the current one per application by an API (AU-S2) or one scheme per sign-in page |
| AU-S2 | Can scheme attributes (OIDC discovery URL, client id, scope, issuer, SSO URL, certificate, LDAP host) be **changed at runtime** by the workspace schema through a supported API? Can a Web Credential be created or updated write-only (secret never readable back)? | one value changed and used at the next login with no import; secret not readable | F2 (setup script and checklist) |
| AU-S3 | Can the post-authentication procedure set `APP_USER` to the matched `ptl_user.user_name`? Else, does `PTL_USER_NAME` work as the seam (all views and packages read it)? | a user signing in with an e-mail sees exactly the data of the matched user | the `ptl_session_pkg` seam (planned anyway) |
| AU-S4 | Entra and Google through Social Sign-In on ADB: sign-in, claims available (e-mail, name, subject), redirect URL (`.../ords/apex_authentication.callback`) registered at the provider | login works from the public ADB endpoint, claims readable in post-authentication | generic OIDC route (AU-S5) for Entra; none for Google |
| AU-S5 | Generic OIDC with a custom **groups claim**: can the claim be read after login? | group list available to `post_authentication` | read the user-info endpoint with `apex_web_service` and the access token, or accept no group mapping for that provider |
| AU-S6 | SAML Sign-In: sign-in against a test IdP, username and **attributes** (groups) readable after login, signed requests, single logout | login works; attribute list readable | SAML through an identity broker (Keycloak or the client's IdP offering OIDC), or the header method behind a SAML proxy |
| AU-S7 | LDAP from ADB: is the host reachable (ports, private endpoint, TLS certificate, network ACL by the ADMIN user), do user bind and `memberOf` reading work? | bind succeeds against a test LDAP, group list read | LDAP through an identity broker (Keycloak federation, ADFS) or a client-side gateway; documented as a client network task |
| AU-S8 | Header method: can the header name be read, and **can a browser forge it**? | with the gateway the header is trusted; without the gateway the request cannot reach ORDS or is refused | method offered only behind a gateway, with the trust conditions written in the Install Guide |
| AU-S9 | Database accounts on ADB for a workspace schema user | works with a temporary database user | not offered on ADB; documented |
| AU-S10 | Sign-in page without inline code under the CSP with several buttons; return to `next` page; logout of external sessions (single logout where the scheme supports it) | no CSP violation, deep link works, logout ends the APEX session | document that IdP session may stay open |

### 7.7 Network and platform needs on Autonomous Database (to confirm with the client's DBA, written in the Install Guide)
Outbound HTTPS to a public identity provider is expected to work on the public endpoint (proven in AU-S4). LDAP and an internal IdP need the database to reach the client network: a **private endpoint** with VPN or FastConnect, an **outbound network ACL** granted by the ADMIN user (`dbms_network_acl_admin`, the workspace schema cannot do it), and a **certificate wallet** for LDAPS or an IdP with a private certificate authority. A redirect URL registered at the provider needs a **stable HTTPS host**. These are requests to the instance administrator, not code.

### 7.8 Which methods can be tested where
- **By TIPL ourselves (free):** own table, Google, Entra (free tenant or sandbox), generic OIDC (Keycloak or Okta/Auth0 developer account), SAML against a test IdP, database accounts, header (simulated).
- **Only fully at the client:** the client's AD/LDAP (network, certificates, group names), the client's SAML IdP metadata and attribute names, the header method behind the client's gateway, the client's Entra groups claim size, and conditional-access policies.
The Install Guide has a "go-live test per method" checklist the client runs once.

### 7.9 Does authentication fit in 03b?
**No: it is its own phase (03e).** It is larger than the whole separation step (about 20 to 23 days, section 13), depends on the starter application and the Admin Console screens, and carries real technical unknowns (spikes). What **must** be done earlier, in 03b and 03c, is only the shape that makes it possible without rework: the identity seam `ptl_session_pkg` (03b), the `ptl_user` additions and one named current scheme `ptl-user-login` with a post-authentication procedure (03b/03c), and spikes AU-S1 to AU-S3 before the starter application is frozen (03c). The full design above is the plan of 03e.

## 8. Extension hooks (requirement 3)
- **Fixed hook points** (rows of the core reference table `ptl_hook_point`): `POST_AUTH` (after login, after identity matching), `BEFORE_MENU_BUILD` (before the menu of a user is built for the portal and the shell), `AFTER_PAGE_VISIT` (after the page visit is logged), `GREETING_DATA` (extra figures on the landing page greeting). New points are added by a core release only.
- **Registry** `ptl_hook` (class K): hook point, procedure name (`<client package>.<procedure>`), sequence, enabled, `on_error` (see Q69), failure counter, last error. Edited in the Admin Console (hooks registry); the console validates the name when saving.
- **Fixed signature** (the same for every point; all JSON, so a new field never breaks a client hook):
  `procedure <name>(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob, p_result_json out clob)`.
  Context and result by point: `POST_AUTH` context = user, method, groups; result `{"allow":true|false,"message":"..."}`. `BEFORE_MENU_BUILD` context = user, application, menu codes; result `{"hideMenus":[...],"hideCategories":[...]}` (**a hook can only hide**; the core re-checks every code against the user's access, so a hook can never grant). `AFTER_PAGE_VISIT` context = user, application, page alias; result ignored. `GREETING_DATA` context = user; result `{"stats":[{"label":"...","value":"..."}]}`, escaped by the core, at most a configured number of items.
- **Rules:** the name must match the allow-list of **client prefixes** (parameter `CLIENT_PREFIXES`, for DCM `dcm_`; `ptl_` is never allowed), pass `dbms_assert` checks (`qualified_sql_name`), exist in the dictionary of the current schema and have the exact signature (checked at save and again at call time); called with `execute immediate` and bind variables only (no string built from user input); a `savepoint` before each call and a rollback to it on error; **any error is logged** with `ptl_log_pkg.log_error` and **never breaks the core flow**; the core never commits for the hook; a hook that fails a set number of times in a row is switched off automatically and shown in the Admin Console; a master switch `HOOKS_ENABLED` (a feature switch) turns all hooks off; elapsed time is measured and a slow hook is logged. Documented in the Developer Guide with the rule "never edit core per client; use a hook".
- **Dependency direction:** a client hook may call public core APIs; the core calls the hook only by name from configuration (check C-02 stays clean).
- Class: the hook points are R, the registry is K (never overwritten by an upgrade).

## 9. Starter application template (requirement 4)
- **`PTL-STARTER`** (id = base + 3) is a core application, imported by `install_apex`, **not registered in `ptl_app` and not granted to anyone**, already subscribed to the master for: authentication scheme(s), authorization scheme `ptl-has-app-access`, the application item and computation for the header, the application processes (theme css, brand logo, colour css, page visit, forced password change, menu search, the Phase 04 menu preference callbacks), `APP_CODE` setting; **Page 0** with the shell region (filled in Phase 04, Phase 04 builds into the starter), the sign-in page, the change-password page, a placeholder Dashboard `HOME`, the security headers, the css and js file lists with the core versions, the static files (fonts, css, js), page-visit logging.
- **Ownership inside a client application made from it:** *core-owned* = the application attributes listed in `starter-manifest.json` (authentication, authorization, css and js file urls, security headers, subscriptions), Page 0, pages `LOGIN` and `CHANGE_PASSWORD`, the core static files; *client-owned* = name, alias, id, `APP_CODE` value, every other page, the client's own components and files.
- **Creating a business application:** `core/tools/new_app.py --code FIN --name "Finance & Accounts" --alias DCM-FIN --id 1110 --client dcm [--import] [--register]` copies the starter source to `clients/dcm/apex/dcm-fin/`, sets id, alias, name, `APP_CODE` and a **new random checksum salt**, validates, optionally imports with `-id`, and registers the application in `ptl_app` (insert only if missing). Ids come from the client's range (D-078).
- **Keeping client applications in sync on a core upgrade:** `core/tools/sync_apps.py --check` compares each client application with the starter manifest and the dictionary (`subscription_needs_refresh`, the static file versions) and reports drift; `--apply` rewrites **only the core-owned parts**, rebuilds the copied static files, validates and (optionally) imports; client pages are never touched (check C-04). The version is recorded in an application setting `PTL_STARTER_VERSION` set at copy time.
- **DEMO-FIN and DEMO-INV** are rebuilt as copies of the starter (`samples/demo/apex/`), with their generated placeholder pages as client-owned pages.
- **Spikes:** ST-S1 (can `sync_apps.py` rewrite only the core-owned properties of `application.apx` and the core pages, validate and import, with a client page untouched, hash-checked); ST-S2 (a copy with a new id and alias imports without a stray application and with subscriptions to the master id); ST-S3 (static files cannot be subscribed, so copies per application are refreshed from `assets/dist` by the sync, found in Phase 03). Fallback if block-level rewriting is not possible: split core-owned content into separate page and file units and rewrite whole files only.

## 10. Feature switches (requirement 5)
`ptl_feature` (class K; row inserted when missing with the core default; value never overwritten; `feature_code`, name, description, `is_enabled`, `default_enabled`, `depends_on`). Read through `ptl_feature_pkg.is_enabled(code)` (cached with the configuration cache). **Code stays the same; the switch decides.**

| Feature code | Off means | Also enforced on the server |
|---|---|---|
| `QUICK_ACCESS` | the Quick access region is not rendered; the layout gives the Menus region the full width | live-refresh script does not start |
| `RECENT_PAGES` | Recent pages and Continue card hidden | - |
| `MOST_USED` | Most used applications hidden | - |
| `GLOBAL_SEARCH` | search box and button not rendered; no search data attributes | `DCM_MENU_SEARCH` (`PTL_MENU_SEARCH`) callback returns nothing |
| `NOTIFICATIONS` | bell button not rendered | - |
| `THEME_CUSTOMIZER` | button and menu entry hidden (Phase 05) | theme pages of the console unaffected (administration stays) |
| `MENU_CUSTOMIZE_DIALOG` | Customize menu button and first-visit dialog hidden; the default layout is used | save-preference callback refuses |
| `HOOKS_ENABLED` | no hook is called | - |
Default values for a new client: all on except `NOTIFICATIONS` (the button has no behaviour yet, D-055; Q73). Screen in the Admin Console (a switch per feature with a short description of what disappears). Tests per switch: HTML has no trace of the region, the server endpoint refuses, no console error, axe 0 violations, layout correct.

## 11. Admin Console scope (additions; the full proposal is in `docs/01-phase-plan.md`, Phase 05, still "proposed, not approved")
Placement is decided: its own core application `PTL-ADMIN` (D-073). New modules since the first plan: **Authentication** (per method: enable, order, label, matching rule, JIT mode and default role, pending approvals, group mapping, emergency administrators; provider connection settings and Web Credentials by AU-S2 or the setup checklist; adapts to the active methods), **Hooks registry** (register, validate, test call, enable, see failures), **Feature switches**, **Application onboarding wizard** (register application, check starter sync and subscriptions, sync menus, grant roles), **Configuration export and import** (CONFIG and BACKUP modes, dry run), **Change log** viewer; the earlier modules stay (dashboard, applications, menus with sync, categories, roles and access, users, parameters, theme and brand, audit).

### 11.1 Menu sync from the APEX dictionary (unchanged from the first plan)
Source `apex_application_pages`, `apex_application_lists`, `apex_application_list_entries`, `apex_application_page_groups` (readable by the workspace schema; FIN has 19 pages, 18 with an alias). Rules as parameters and a mapping table `ptl_category_map`: only pages with an alias; skip page 0, sign-in, change-password, modal and non-modal dialog pages and excluded build options; category from the navigation list parent, else the page group, else a default; menu code from the alias; icon from the list entry. Preview shows new, changed and no-longer-present rows; the administrator approves; removed pages make the menu **inactive**, never deleted; hand-edited fields are locked from the sync (`source` and lock flags on `ptl_menu`).

### 11.2 Client data load and "onboard an application" (unchanged from the first plan, now using the sections above)
Excel template with eight sheets saved as CSV, staging `ptl_load_*`, validate then apply (all-or-nothing), merge on business keys, no passwords, change log source `LOAD`. Onboarding steps: prepare the application (new = copy of the starter, existing = checklist and `onboard_app.py`), register, sync menus, grant roles, check.

### 11.3 Core and client layout
```
core/
  database/  baseline/ upgrade/ ddl/ packages/ data/(core seed only) install/ tests/ ptl_table_owner.csv
  apex/      ptl-master/ ptl-portal/ ptl-starter/ (ptl-admin/ in Phase 05)   <- id tokens rendered by install_apex
  assets/    css/ js/ fonts/ dist/
  tools/     build-assets.sh new_app.py sync_apps.py onboard_app.py check_core.sh check_core_clean.sh rename_module.py ...
  docs/      product docs: architecture, standards, Install Guide, Developer Guide, Admin Guide, Troubleshooting
samples/demo/   demo dataset, DEMO-FIN and DEMO-INV (copies of the starter)
clients/dcm/    client.parameters, data/ (load sheets), brand/, hooks/ (client packages), apex/ (DCM business apps, Phase 07), export/
docs/           project docs (phase plan, decision log, work log, change requests, phase folders)
```
`install_core.sql` parameters: workspace, schema (checked against the connected user), `app_id_base` (default 1100), `base_url` (recorded only), `admin_user`, optional company name. `install_apex` renders id tokens in the core application sources, validates and imports in order with `-id`.

**As built (T22 and T23, 2026-12-03).** `core/database/data/` holds only the neutral core seed (categories, positions, displays, 22 parameters with the neutral company name `Your company` and short name `ERP`, the neutral default theme of 26 tokens checked by `core/tools/check_contrast.py`, the logo slot and the role `ERP_ADMIN`); every merge is insert only. `samples/demo/` holds `install_demo.sql` and `data/` (30 applications, 280 menus, three sample roles, 65 role grants, four sample users with their roles) and `set_initial_passwords.sql`. `clients/dcm/` holds `install_client.sql` and `data/` (brand parameters and the DCM theme colours, applied only while a row still holds the core default) and `migration/` (the one-time dcm to ptl scripts). `core/database/install/install_core.sql` runs the structure scripts (`install_phase_01`, `02_db`, `03_db`, now without data) and the core seed. Proof: the three install scripts run twice on the live system change no row (counts, hashes and `row_version`); on empty copies the core seed followed by the DCM files reproduces the live 26 tokens and 22 parameters exactly.

**As built (T36).** `core/database/install/install_core.sql <schema> [workspace] [app_id_base] [base_url] [admin_user] [runner_connection]` (write `-` for a parameter you do not give; SQLcl rejects empty arguments): refuses unless the connected user equals `schema` (ORA-20961), `app_id_base` is 1 to 5 digits (ORA-20962) and the schema is given (ORA-20960); runs the runner (`host python3 ../../tools/upgrade_core.py --expect-user <schema>`: baseline manifest and numbered upgrades, each script once); checks that the version table is filled, no script failed in this run and no `ptl_` object is invalid; calls `ensure_admin` for `admin_user`; stores `base_url` in `PORTAL_BASE_URL` only while it is `NOT_SET` (the parameter comes from the first numbered upgrade script `upgrade/0001_add_portal_base_url.sql`, release 1.0.1). Run it from its own folder. `core/database/install/uninstall_core.sql <confirm> [force] [dry_run]`: refuses without `YES` (ORA-20970), refuses when a client table (every `ptl_` table except the core tables R and C, which check C-05 compares with the registry) holds rows unless `force` is `YES` (ORA-20971), `dry_run YES` only lists; drops only `ptl_` objects. The three `install_phase_0x.sql` scripts are marked SUPERSEDED and are removed in T44.

### 11.4 Change log
`ptl_change_log` (class L, exempt from the business key like the other logs, D-009): who, when, table, key, column, old and new value, source (`CONSOLE`, `LOAD`, `IMPORT`, `SYNC`, `SQL`), filled by the package APIs and triggers on K tables; the Admin Console shows it (audit).

## 12. CLAUDE.md rule changes (**applied 2026-12-03**, D-093; text kept here as the record)
1. **Section 1 and 2:** the project is the **TIPL product "ERP Portal"** (working name) with DCM Shriram as first client; module key for the core is `ptl`; the client prefix is configuration (`CLIENT_PREFIXES`), not a code constant.
2. **New section "Core versus client ownership":** (a) every core object starts with `ptl_`; client objects use the client prefix; (b) core install and upgrade scripts only create, alter or replace `ptl_` objects and never read or write client objects; (c) core packages never reference client objects (a hook is the only bridge, by name from configuration); (d) never edit core for one client: use configuration, a feature switch, a theme token or a hook, or change the core for everyone; (e) core folders contain no client name, colour, host, application id or user name.
3. **New section "Upgrade rules":** tables that hold client configuration or client data are never dropped, truncated, recreated or overwritten by an upgrade; upgrades are numbered, idempotent scripts with additive or safe changes only (add column, add index, create or replace code); default rows are inserted only when missing by business key; every script is recorded in `ptl_install_version`; an upgrade is accepted only when checks C-01 to C-09 pass, including the client data snapshot comparison.
4. **Section 4 (how work is organised):** add Phase 03b to 03e and the change-request register `docs/change-requests.md`; every change request gets an id and an owner decision.
5. **Section 5 (coding standards):** module key text now `ptl`; the exemption list uses `ptl_activity_log`, `ptl_error_log` and `ptl_change_log`; add the dynamic call rule (hooks only: `dbms_assert`, bind variables, allow-list, savepoint).
6. **Section 6 (repository layout):** replace by the layout of 11.3; file names stay lower case and equal to the object name.
7. **Section 7 (APEX conventions):** aliases `PTL-<NAME>` for core applications; client application aliases are client choice; **no hard-coded application ids**: ids come from the install parameter and the sources use tokens; business applications are copies of `PTL-STARTER` kept in sync by `sync_apps.py`.
8. **Section 8 (security):** authentication answers only "who"; roles and access come from `ptl_` tables; secrets only in APEX Web Credentials; no password, secret or real client user file in git; the emergency administrator must keep working.
9. **Section 9 (before you finish):** add "checks C-01 to C-09 pass" and "guide updated when a step is not a screen".
10. **Working location:** the repository lives under `~/projects/`, **not in OneDrive** (paths with a space and OneDrive sync can break Git and SQLcl).

## 13. Recommended phase split and revised effort
Working days (one developer with Claude Code), estimates, to be re-checked after the spikes.

| Phase | Scope | Effort |
|---|---|---|
| **03b Productization foundation** | safety steps (tag, backup, move out of OneDrive); rename tool and dry run; rename `dcm` to `ptl`; clean reinstall and re-import; repository split into `core/`, `samples/`, `clients/`; hardcoding items H-02, H-03, H-05, H-09, H-11, H-12, H-18; **identity seam** `ptl_session_pkg`; `ptl_install_version`, baseline and upgrade runner, install and uninstall scripts with parameters; ownership registry and checks C-01 to C-07, C-09; upgrade regression proof; Developer Guide skeleton; full regression | **13 days** (rename and reinstall 4, split and hardcoding 3, seam 1, versioning and runner 2, checks and upgrade proof 2, regression and review 1) |
| **CR-01** landing page height | small step after 03b (section in `docs/change-requests.md`) | **1 day** (after the project lead confirms the assumption; the measurements are done) |
| **03c Extensibility** | starter application `PTL-STARTER`, `new_app.py`, `sync_apps.py` (check C-04), DEMO apps as copies; hooks (tables, package, registry, check C-08); feature switches; authentication spikes AU-S1 to AU-S3 to fix the shape of the starter | **9 days** |
| **04 Application menu shell** | as the Phase 04 draft, revised afterwards (builds into the starter, uses feature switches and hooks) | unchanged estimate, revised after 03c |
| **03d Client configuration services** | client data template and staging, `ptl_load_pkg`, `ptl_config_xfer_pkg` (CONFIG and BACKUP), menu sync package and `ptl_menu` columns, `ptl_change_log`, `onboard_app.py`, guide chapters | **9 days** |
| **03e Pluggable authentication** | tables of 7.5, spikes AU-S4 to AU-S10, matching, JIT, group mapping, emergency administrator, post-authentication procedure, adaptive sign-in page, methods a to h, tests, client-only checklists | **21 to 23 days** (spikes 3, core 5, sign-in page 1.5, OIDC 3, SAML 2.5, LDAP 2.5, header 1, database accounts 0.5, tests and guide 3) |
| **05 Admin Console** | the console of 11 (own application `PTL-ADMIN`), theme customizer as a module | revised: the earlier Phase 05 estimate **plus about 8 days** for authentication, hooks, switches, onboarding wizard, export/import and change log screens |
| 06, 07, 08 | as planned; Phase 08 adds the smoke test, optional PL/SQL wrapping and the guides (see `docs/01-phase-plan.md`) | unchanged |
Order: **03b, CR-01, 03c, 04, 03d, 03e, 05, 06, 07, 08.** Before Phase 04 resumes: about 23 days (03b + CR-01 + 03c). The long pole is 03e; Q68 asks whether to start its spikes earlier.

## 14. Build plan of Phase 03b (the steps; safety steps first; **the executable version is `tasks.md`, T01 to T47**)
| Step | Work | Check |
|---|---|---|
| 0 | Answers to Q68 to Q76 recorded as decisions; this plan corrected | decision log |
| 1 | **Safety point:** working tree clean; **git tag `before-productization`** (and a `git bundle` or zip copy); baseline of all tests (24 + 48 + 26 database checks, Phase 03 group A) with the numbers written down; export of what must survive (users and roles of the four sample users) | tag exists, numbers recorded |
| 2 | **Move the repository out of OneDrive** to `~/projects/<name>` (clone from the tag or `git mv` of the folder; the OneDrive copy is archived read-only and not used), reopen the IDE there; check Git, SQLcl scripts, `tools/build-assets.sh` and the headless test scripts from the new path (no spaces in the path) | `git status` clean, one test script and one build run |
| 3 | `tools/rename_module.py` with the rule table (2.4) and prefix `ptl`; **dry-run report** (count per rule and file, list of uncovered `dcm` lines, allow-list) | report: 0 uncovered lines; project lead reads it |
| 4 | Rename in a branch (files and content), one commit per rule group, diff reviewed | PB-01 |
| 5 | Remove old objects and the four applications; install the renamed baseline (`baseline` + upgrade runner); seed demo data; DCM brand; initial passwords | PB-02, PB-03 |
| 6 | Re-import applications in order with `-id` (master, shells, portal); dictionary check | PB-05 |
| 7 | **Full regression** (database scripts, Phase 03 group A, project lead's short browser pass) | PB-04, PB-06, PB-07 |
| 8 | Restructure into `core/`, `samples/`, `clients/`; adjust scripts and paths; core seed split from demo and DCM data | PB-03 again |
| 9 | Hardcoding removal (H-02, H-03, H-05, H-09, H-11, H-12, H-18); id tokens and `install_apex`; `check_core_clean.sh` | PB-08 |
| 10 | Identity seam `ptl_session_pkg`; replace the 40 `APP_USER` reads; test with the own-table method | PB-19 |
| 11 | `ptl_install_version`, runner, `install_core`, `upgrade_core`, `uninstall_core`; ownership registry; checks C-01 to C-07, C-09 | PB-09, PB-15, PB-20 to PB-24 |
| 12 | **Upgrade proof:** create a dummy upgrade script (adds a column and a default row), run `upgrade_core` with client data present, compare snapshots | PB-25 |
| 13 | Developer Guide skeleton (install, upgrade, new client, onboarding outline, the rule "never edit core per client"); living documents and CLAUDE.md updated as approved (Q68) | PB-16 |
| 14 | Quality check (axe, CSP, Lighthouse spot) and review checklist | PB-17, PB-18 |

## 15. Tests and regression list (draft)
Kept from the first plan: PB-01 to PB-10 (rename report and grep, object inventory, install from zero, database regression, import and subscriptions, portal regression, browser pass, core is clean, core only, client load), PB-11 (onboard an application), PB-12 (menu sync), PB-13 (change log), PB-14 (second client simulation), PB-15 (uninstall), PB-16 (guide dry run), PB-17 (quality), PB-18 (review). **New:**

| Id | Group | Test | Expected |
|---|---|---|---|
| PB-19 | A | Identity seam | no direct `APP_USER` read in core code (grep); the four sample users see the same data as before the seam | **Result 2026-12-04 (T31 to T33): PASS** - `grep -rniI APP_USER core/database` only the seam; `grep ':APP_USER'` in the APEX sources empty (seven display-only `&APP_USER.` kept: four user-menu list labels, three welcome texts of the master and the two sample applications); the four sample users see the same data (smoke 55 PASS, DB scripts 24 + 48 + 26 + 19); wrong password and unknown user show the one message on all four sign-in pages (`check_login_error.js`).
| PB-20 | A | Check C-01 | a planted script with `drop table ptl_user` or `insert into dcm_x` is detected; the real scripts pass | **Result 2026-12-04 (T37): PASS** - real scripts pass C-01 (33 files); a planted `drop table ptl_app`, `insert into` a foreign table, `delete`, `truncate` and `create or replace table` each FAIL with file and line (`selftest_c01_c06.py`).
| PB-21 | A | Check C-02 and C-03 | a planted client package referenced from a core package is detected; a core upgrade leaves a foreign object (a `dcm_` test table) unchanged | **Result 2026-12-04 (T38): PASS** - C-02 passes on the real schema (also with client probes present); a planted `ptl_` view over a client table FAILS naming the view and the table; C-03 shows no change after a core install run, FAILS when the probe table is altered and when a foreign object appears or disappears.
| PB-22 | A | Check C-05 | a new `ptl_` table without a registry row fails |
| PB-23 | A | Check C-06 | each upgrade script runs twice without change; fresh install dictionary equals baseline plus upgrades | **Lint part 2026-12-04 (T37): PASS** - the real upgrade script passes C-06; planted `drop`, foreign insert, update of a parameter value, narrowing `alter table ... modify`, anonymous block, rename, grant and `host` each FAIL with file and line, and the runner refuses such a script before it runs. The dictionary comparison (fresh install versus baseline plus upgrades) follows in T42.
| PB-24 | A | Version table | every applied script is recorded once with checksum, user and date; an edited, already applied script is refused |
| PB-25 | A | **Upgrade regression (C-07)** | with data in every K and L table (including a logo and a preference) an upgrade leaves counts and hashes of all K and L tables identical; a planted `update` in a script makes the test FAIL | **Snapshot part 2026-12-04 (T39): PASS** - two snapshots in a row are identical; a script that updates one `ptl_config_param` row inside one session and rolls back is reported as `PTL_CONFIG_PARAM` by the compare; the BLOB hash differs for content that differs in one byte (trigger disabled for that test only) and the logo was restored exactly. The upgrade proof with real client data in every table follows in T41. **Upgrade proof 2026-12-04 (T41): PASS** - 16 of 16 checks of `upgrade_proof.sh` (see test-results.md Run B1x).
| PB-26 | A | Client apps untouched (C-04) | a core upgrade with sync changes no client page or component | **Result 2026-12-04 (T40, check part): PASS** - re-importing the master leaves all 84 files of DEMO-FIN and DEMO-INV equal; a planted change of one page (title of page 101) is reported as `CHANGED page demo-fin/pages/p00101-journal-voucher.apx`; after re-importing the real shell the compare passes again. The sync part (`sync_apps.py`) is Phase 03c.
| PB-27 | A | Export and import | CONFIG export of the demo client, import into a cleaned set: dry run lists everything as new, apply loads it, a second apply changes nothing; BACKUP restore reproduces counts and hashes |
| PB-28 | A | Starter and sync | `new_app.py` creates an application that imports and logs in; `sync_apps.py --check` finds drift after a starter change and `--apply` fixes it without touching client pages (03c) |
| PB-29 | A | Hooks | hook with a bad prefix refused at save; a hook that raises an error is logged and the login and menu still work; a hook can hide but never add a menu; auto-disable after repeated failure (03c) |
| PB-30 | A / B | Feature switches | each of the 8 switches off: absent in HTML, server endpoint refuses, no console error, axe 0 violations, layout correct (03c) |
| PB-31 | A / B | Authentication per method | the matrix of 7.8: own table, Google, Entra, generic OIDC, SAML, header, database accounts, LDAP (as far as testable), mixed mode, emergency administrator with the provider down, JIT modes, group mapping, ambiguous match refused (03e) |

## 16. Risks
| Id | Risk | Mitigation |
|---|---|---|
| R-1 | Wide mechanical rename misses or damages something | dry-run report, allow-list, reviewed diff, tag, full regression (section 14) |
| R-2 | Repository inside OneDrive and a path with a space corrupts Git or breaks SQLcl scripts during the mass rename | step 2 moves it to `~/projects/` before the rename; OneDrive copy archived |
| R-3 | The scheme switch (D1) does not work or provider settings cannot be set at runtime | spikes AU-S1, AU-S2 early (in 03c), fallbacks F1 to F3; Q70 |
| R-4 | Identity seam touches 40 places; a miss leaks another user's data | grep test PB-19, authorization tests, the four-user regression |
| R-5 | The "upgrade never touches client data" claim is not proven | checks C-03, C-04, C-07 run on every upgrade; dummy-upgrade test PB-25 |
| R-6 | LOB and large-table hashing is slow or incomplete | hash by chunks and by manifest; only K and L tables; measured in PB-25 |
| R-7 | ADB network limits block LDAP or internal IdPs | documented client task (7.7); identity broker fallback |
| R-8 | Hooks are a security hole (dynamic call of client code) | allow-list of prefixes, `dbms_assert`, signature check, savepoint, bind variables, ERP_ADMIN-only registry, change log |
| R-9 | Scope: 03b to 03e is about 50 days before the Admin Console, Phase 04 and the shell wait | order and Q68; a client-visible Phase 04 can run after 03c |
| R-10 | Starter sync cannot rewrite only core-owned parts of `application.apx` | spike ST-S1, fallback: file-level ownership |
| R-11 | Secrets handling in the Admin Console (Web Credentials) is not possible with the schema's privileges | spike AU-S2; F2 setup script run by the developer |
| R-12 | One schema holds the core and the client objects (prefix is the only separation) | checks C-01 to C-03 make the rule enforceable; documented limit |
| R-13 | CR-01 changes the approved wireframe | recorded as CR-01 with the owner's assumption; confirmation before any CSS change |

## 17. Questions Q68 to Q76 (**all answered 2026-12-03**)
Answers: Q68 accepted (D-093, D-092 final, CLAUDE.md rules applied); Q69 accepted (D-094); Q70 accepted (D-095); Q71 accepted (D-096, STOP-USER task in Phase 03c); Q72 accepted (D-097); Q73 accepted (D-098); Q74 accepted (D-099); Q75 decided, CR-01 target is the 1366x768 laptop screen (D-100); Q76 accepted (D-101). New rules: row counts before and after tests (D-102) and the continuous runner (D-103). The table below keeps the questions as asked.

| Id | Question | Recommendation |
|---|---|---|
| Q68 | Accept the phase split and order **03b, CR-01, 03c, 04, 03d, 03e, 05** (section 13) and the proposed CLAUDE.md rule changes (section 12)? | **Yes**; start the authentication spikes AU-S1 to AU-S3 inside 03c |
| Q69 | Hook errors: a failing hook is always ignored (fail-open), or may a `POST_AUTH` hook be marked "deny on error" for security checks? | **Fail-open by default**; optional per-hook `DENY_ON_ERROR` for `POST_AUTH` only, off by default, documented as a risk |
| Q70 | If AU-S2 shows scheme attributes cannot be changed at runtime, accept that **provider connection settings** (client id, discovery URL, IdP metadata) are entered once by a setup script run by the developer, while enabling, matching, JIT, groups and the emergency administrator stay on screens? | **Yes** (fallback F2) |
| Q71 | Who sets up the free test identities for 03e (Microsoft 365 developer sandbox or free Entra tenant, Google Cloud OAuth client, Keycloak or Okta/Auth0 developer tenant) and a public test host, with no client data? | **The project lead creates them in TIPL's own accounts** before 03e; Claude Code needs only the client ids and a way to read the results; secrets never in files |
| Q72 | Offer database accounts (method h) at all on Autonomous Database? | **Supported only if AU-S9 passes**, lowest priority |
| Q73 | Default feature switches for a new client: all on except `NOTIFICATIONS`? | **Yes** |
| Q74 | Hook prefix allow-list: a configurable **list** of client prefixes (`CLIENT_PREFIXES`) rather than a single one? | **List** |
| Q75 | **CR-01 confirmation:** does "one screen" mean the 1366x768 **screen** (browser viewport about 1366x650) or a 768 px **viewport**? May Quick access show fewer rows (parameter `RECENT_PAGE_COUNT` 7 to 4) or scroll in its own area? See `docs/change-requests.md` | Ask the manager; recommended design in the CR (compact top band, Quick access and Menus scroll inside their own area) |
| Q76 | Name and place of the repository after the move: `~/projects/ptl-erp-portal`; GitHub remote name unchanged for now? | **Yes** |

## 18. Exit criteria
- [x] Questions Q68 to Q76 answered and recorded as decisions (D-093 to D-101)
- [x] Safety steps done: tag (done T02), backup (done T04 to T07), repository outside OneDrive (T08), dry-run report accepted
- [x] Rename done, 0 uncovered `dcm` lines, regression passed (PB-01 to PB-07)
- [x] Repository split into `core/`, `samples/`, `clients/`; hardcoding items closed (PB-08, C-09)
- [x] Identity seam in place (PB-19)
- [x] `ptl_install_version`, runner, `install_core`, `upgrade_core`, `uninstall_core` work (PB-03, PB-15, PB-23, PB-24)
- [x] Checks C-01 to C-07 and C-09 implemented and passing; the **upgrade regression test passes and fails when it should** (PB-20 to PB-25)
- [ ] Developer Guide skeleton followed successfully by the project lead (PB-16); CLAUDE.md updated as approved; review checklist PASS (PB-18)
(Hooks, starter, feature switches (03c), client configuration services (03d) and authentication (03e) have their own exit criteria in their phase READMEs, written from sections 6 to 11 when each phase starts.)

**As built (T46, 2026-12-04):** exit criteria above are met by machine tests (Run B3); open for the project lead: the Developer Guide read-through (PB-16), `review-checklist.md` (PB-18) and the browser pass (T47). `core/tools/check_core.sh` runs the checks C-01 to C-09 (C-08 follows with 03d).

## 19. Known limits (planned)
- The screens (Admin Console) are Phase 05; 03b to 03e deliver packages, scripts, templates, tools and guides.
- English only; no translation tables.
- One client per schema (one schema in total, WKSP_TIPLERP); separation is by prefix and enforced by checks, not by database privileges.
- Applications in other workspaces are onboarded by CSV, not by dictionary sync.
- Some authentication methods can only be fully verified at the client (7.8).

### 5.x Install-from-zero rehearsal (T42, PB-03, PB-15)
Uninstall, install core + demo + client and restore of the client data from a backup were rehearsed on the real schema: `python3 core/tools/restore_client_data.py <backup folder> --replace` (see test-results.md T42). Business data equal, 0 invalid, smoke suite 55 PASS.

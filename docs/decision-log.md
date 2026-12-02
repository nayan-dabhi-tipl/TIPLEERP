# Decision log

Every design decision with its reason. Newest at the bottom. Never delete an entry; supersede it with a new one.

| Id | Date | Decision | Reason | Alternatives considered |
|---|---|---|---|---|
| D-001 | 2026-12-02 | The approved HTML wireframe is the functional specification; APEX must match it feature for feature. | Client approved the wireframe. | Rewriting requirements as prose only. |
| D-002 | 2026-12-02 | Build with APEXlang in VS Code; database objects as SQL/PL/SQL files run with SQLcl. | APEX 26.1.5 supports APEXlang; code in Git is reviewable and repeatable. APEXlang covers applications, not tables or packages. | Building in App Builder by hand. |
| D-003 | 2026-12-02 | Module key `dcm` for every database object. | Coding standard requires a module key; `dcm` names the client. | `ptl` (portal), `erp`. |
| D-004 | 2026-12-02 | Access through roles: user > role > application. | 30 applications and many users; roles avoid one row per user per app. | Direct user-to-app grants. |
| D-005 | 2026-12-02 | Links use application and page aliases, not ids. | Ids can differ between environments; rule 2 of the standard. | Application ids in `dcm_app`. |
| D-006 | 2026-12-02 | Theme colours are rows in `dcm_theme_token` exposed as `--dcm-*` CSS variables. | Client must change every colour without a deployment (rule 3). | APEX Theme Roller styles per application. |
| D-007 | 2026-12-02 | Logo stored as a BLOB in `dcm_brand_asset`; company name and short name in `dcm_config_param`. | Logo must be dynamic and the same on every page of every application. | Static application file per application. |
| D-008 | 2026-12-02 | `dcm_user_pref` row with null `app_id` means "all applications"; a per-app row overrides it. | Matches the wireframe's "Use this setting for all my applications". | Copying the choice into one row per application. |
| D-009 | 2026-12-02 | `dcm_activity_log` and `dcm_error_log` are exempt from business keys and audit columns. | Append-only logs, written once. | Adding artificial keys. |
| D-010 | 2026-12-02 | Seed scripts merge on the business key and never overwrite values an administrator can change (config values, theme colours, logo plate). | Re-running seed data must not undo the client's settings. | Plain inserts. |
| D-011 | 2026-12-02 | Sample data (30 apps, 280 menus, 4 roles, 4 users) comes from the wireframe until the client sends the real lists. | Lets phases 02 to 06 be built and tested now. | Waiting for client data. |
| D-012 | 2026-12-02 | Target database version: to be confirmed with `select banner_full from v$version;`. Until then only 19c-compatible syntax is used (no boolean columns, no `if not exists`). | Standard section 7.1. | - |
| D-013 | 2026-12-02 | Target database version confirmed as Oracle Database 19c Enterprise Edition, version 19.33.0.1.0 (APEX 26.1.5, schema WKSP_TIPLERP). Supersedes D-012: 19c-compatible syntax only (no boolean columns, no `if not exists`). | Confirmed with `select banner_full from v$version;` through SQLcl on connection TIPLERP. | - |

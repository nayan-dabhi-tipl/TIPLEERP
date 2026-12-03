# 02 - Architecture

## Applications

```mermaid
flowchart TB
   subgraph WS[APEX workspace TIPLERP / schema WKSP_TIPLERP]
      M[DCM-MASTER<br/>template, not used by end users]
      P[DCM-PORTAL<br/>landing page]
      A1[DCM-FIN]
      A2[DCM-PUR]
      A3[... 28 more]
      DB[(dcm_* tables<br/>dcm_portal_pkg)]
   end
   M -. subscription: auth, authorization, Page 0, theme, files .-> P
   M -. subscription .-> A1
   M -. subscription .-> A2
   M -. subscription .-> A3
   P --> DB
   A1 --> DB
   A2 --> DB
```

- **DCM-MASTER** holds everything shared: authentication scheme, authorization scheme, application items,
  Page 0 header and processes, theme style, static files and the customize dialog. Every other application
  subscribes to these components, so a change is made once and pushed to all.
- **DCM-PORTAL** is the landing page users see after login.
- **DCM-<APP_CODE>** is one application per business area (30 in total). Aliases are upper case (D-017).
- All applications share one login through workspace session sharing, so moving between them needs no new login.
- Links between applications use the application alias and page alias (`f?p=DCM-FIN:journal-voucher:&SESSION.`),
  never application ids, because ids can differ between environments.

## Request flows

### Landing page load (revised 2026-12-03, D-047, D-048)
1. User signs in (to `DCM-PORTAL`, or to an application and is then sent to the portal sign-in once PS-5b proves it).
2. The page is rendered **on the server** with APEX components. Regions read four views (`dcm_user_app_v`, `dcm_user_menu_v`, `dcm_recent_page_v`,
   `dcm_most_used_app_v`), each a `json_table` projection of `get_user_apps_json`, `get_recent_pages_json` or `get_most_used_apps_json`
   for `sys_context('APEX$SESSION','APP_USER')`. The greeting uses `get_user_profile_json`; the branding comes from `get_branding_json` through the header computation.
   Menu and application links are real links built from the application alias and page alias.
3. `portal.js` (static, minified, versioned) only adds interaction: tile hover/focus/tap switches the menu panel, arrow buttons and keys scroll the strip,
   the filter box hides menus, the header search fetches the menu index once through the Ajax callback `DCM_MENU_SEARCH` (the same JSON as `get_user_apps_json`).
   Hover only switches HTML already in the page, so there is no server call per hover.
4. No inline CSS or JavaScript is written by us; the page runs under a Content-Security-Policy without `unsafe-inline` (build rules, D-046).

### Opening a menu
1. The link goes to the target application and page alias.
2. The application's authorization scheme calls `has_app_access(:APP_USER, <app code>)`. No access: error page.
3. Page 0 calls `get_menu_pref_json`. If `isSet = N`, the customize dialog opens; the choice is saved with
   `save_menu_pref`.
4. Page 0 calls `log_page_visit` so the page appears in Recent pages.
5. The menu renders in the chosen position and style.

### Theme and logo
- Every application links the theme css served by the application process `DCM_THEME_CSS` (`get_theme_css`, `no-cache`, D-028); no `<style>` block is written
  (D-046). Universal Theme and the shared CSS read these `--dcm-*` variables, so a saved colour changes every application at the next page load.
- The header logo is served from `dcm_brand_asset` through an application process; when no logo exists the short
  name badge is shown.

## Data model

```mermaid
erDiagram
   dcm_app ||--o{ dcm_menu : has
   dcm_menu_category ||--o{ dcm_menu : groups
   dcm_role ||--o{ dcm_role_app : grants
   dcm_app ||--o{ dcm_role_app : "granted by"
   dcm_user ||--o{ dcm_user_role : holds
   dcm_role ||--o{ dcm_user_role : "held by"
   dcm_user ||--o{ dcm_user_pref : chooses
   dcm_app |o--o{ dcm_user_pref : "for (null = all apps)"
   dcm_menu_position ||--o{ dcm_user_pref : position
   dcm_menu_display ||--o{ dcm_user_pref : style
   dcm_user ||--o{ dcm_activity_log : opens
   dcm_app ||--o{ dcm_activity_log : in
   dcm_menu |o--o{ dcm_activity_log : via
```

Stand-alone tables: `dcm_config_param` (parameters), `dcm_theme_token` (colours), `dcm_brand_asset` (logo),
`dcm_error_log` (errors).

| Table | Business key | Purpose |
|---|---|---|
| dcm_config_param | param_code | Changeable values read through `dcm_config_pkg` |
| dcm_brand_asset | asset_code | Logo file and plate option |
| dcm_theme_token | token_code, css_variable | 26 theme colours with defaults |
| dcm_menu_category | category_code | Masters, Transactions, Approvals, Reports, Setup |
| dcm_menu_position | position_code | TOP, LEFT, RIGHT |
| dcm_menu_display | display_code | ICON_LABEL, LABEL, ICON |
| dcm_app | app_code, apex_app_alias | Applications on the portal |
| dcm_menu | app + menu_code | Menus of each application |
| dcm_role | role_code | Access roles |
| dcm_role_app | role + app | Applications per role |
| dcm_user | user_name | Portal users (APEX login name) |
| dcm_user_role | user + role | Roles per user |
| dcm_user_pref | user + app (null = all) | Menu layout choice |
| dcm_activity_log | - (log) | Page visits |
| dcm_error_log | - (log) | Unexpected errors |

## Packages

| Package | Responsibility |
|---|---|
| dcm_log_pkg | `log_error` writes to `dcm_error_log` in an autonomous transaction (approved logging case). |
| dcm_config_pkg | `get_number`, `get_text`, `get_date`, `set_value`, `refresh_cache`; raises `e_config_param_missing`. |
| dcm_portal_pkg | Access check, landing page json, menu preference, activity, theme and branding API. |

Error numbers: `dcm_config_pkg` uses -20101 to -20102, `dcm_portal_pkg` uses -20201 to -20206. Each has a named
exception in the package specification.

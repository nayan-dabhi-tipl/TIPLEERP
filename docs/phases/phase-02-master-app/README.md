# Phase 02 - Master application

| Item | Value |
|---|---|
| Status | **Closed** - all 42 tests PASS (Runs 1 to 6), review PASS (`review-checklist.md`) |
| Started | 2026-12-02 |
| Closed | 2026-12-03 |
| Requirements | FR-01, FR-03, FR-04, FR-25 (see docs/05-functional-spec.md) |

## 1. Objective
Build application `DCM-MASTER`, the shared base that every other DCM application subscribes to. It holds the custom
authentication scheme (login against our own `dcm_user` table) with workspace session sharing, the authorization scheme
that calls `dcm_portal_pkg.has_app_access`, the shared header (logo or short-name badge, company name), the theme CSS from
the database and the page-visit logging. Prove it with two small shell applications, `DCM-FIN` and `DCM-INV`, and the four
sample users. Application ids: `DCM-MASTER` 1100, `DCM-FIN` 1110, `DCM-INV` **1112** (D-039: ids follow the display order of `dcm_app`; 1111 is kept for `DCM-PUR`).

This document is the plan. The decisions of 2026-12-02 are in section 9 and in `docs/decision-log.md` (D-020 to D-035).

## 2. Entry criteria
- Phase 00 closed (connection, APEXlang skills, import method in `docs/04-environment-setup.md` section 7). Done 2026-12-02.
- Phase 01 closed (tables, `dcm_portal_pkg`, seed data, upper-case aliases D-017, D-018, D-019). Done 2026-12-02.
- Workspace TIPLERP has no application yet (0 applications after spike S1 cleanup).

## 3. Scope
In scope: `DCM-MASTER` (id 1100); shells `DCM-FIN` (1110) and `DCM-INV` (1112, D-039); custom login against `dcm_user` with the
forced password change at first login (D-032: `change_password` and one change-password page in the application template); a
database addendum (section 4.4); tests MA-01 onward.
Out of scope: the landing page `DCM-PORTAL` (phase 03), customize dialog and menu rendering (phase 04), theme customizer
and logo upload page (phase 05), the admin user screen with unlock and reset (phase 05), the other
28 application shells (phase 07), single sign-on.

## 4. Design

### 4.1 How the requirements are met

| FR | What the user sees | Mechanism in DCM-MASTER |
|---|---|---|
| FR-01 | One login opens every application the user may use. | Custom authentication scheme `dcm-user-login` calling `dcm_auth_pkg.authenticate`, session sharing type "Workspace Sharing", subscribed by every application. Links between applications use `apex_page.get_url` with application and page aliases, which carries the session. |
| FR-03 | A not granted application is refused, also by typing its URL. | Authorization scheme (PL/SQL function returning boolean) applied to the whole application except the public login page; true only when `dcm_portal_pkg.has_app_access` returns `Y`. Evaluated once per session (D-024). |
| FR-04 | Logo and company name at the left of the header on every page; a short-name badge when no logo is uploaded. | Application computation fills one application item with the header html built by the package; the application logo shows that item. An application process serves the logo file. |
| FR-25 | Every opened page is recorded. | A process on Page 0 calls the safe visit procedure of `dcm_portal_pkg` on every page view; a failure never blocks the page (D-026). |
| (theme, base of FR-26) | Colours come from the database. | An application process serves `dcm_portal_pkg.get_theme_css` with `no-cache` (D-028); every application loads it as a css file. |

### 4.2 Components of DCM-MASTER

| Item | Component | Design | Rule behind it |
|---|---|---|---|
| Application | `app DCM-MASTER`, id **1100** (D-022), folder `apex/dcm-master/` | Template from the apex skill (example-0, release 26.1), new random checksum salt (generated once, D-041). Not used by end users. Alias upper case (D-017). | CLAUDE.md section 7 |
| Authentication | `authentication dcm-user-login`, type `custom` | `source.plsqlCode` defines the wrapper function `dcm_authenticate`, named in `settings.authFunctionName`: it returns `dcm_auth_pkg.authenticate(p_username, p_password)` and sets the custom status text "Invalid username or password." on failure (D-041). `sessionSharing.type: workspaceSharing`. Details in section 4.3. | D-020, FR-01 |
| Application setting | `appSetting APP_CODE` | Master value empty; every application sets its own value (`FIN`, `INV`, ...), kept on upgrade (`onUpgradeKeepValue`). Read in code with `apex_app_setting.get_value('APP_CODE')`. | No hardcoded codes in logic |
| Authorization | `authorization dcm-has-app-access`, type `plSqlFunctionBody` | `return dcm_portal_pkg.has_app_access(p_user_name => :APP_USER, p_app_code => apex_app_setting.get_value('APP_CODE')) = 'Y';` `evaluationType: perSession`. Error text "You are not allowed to use this application." A user without an active `dcm_user` row or without a granting role gets `N` (closed by default). | FR-03, D-024 |
| Application item | `appItem DCM_HEADER_HTML` | Holds the header html. | |
| Application computation | `appComputation` for `DCM_HEADER_HTML`, point `beforeHeader` | Function body calls `dcm_portal_pkg.get_header_html` (new, section 4.4). | FR-04, D-027 |
| Application logo | `logo.type: custom`, `customHtml: &DCM_HEADER_HTML!RAW.` in each application | The html is built and escaped in the package. An application attribute, not subscribable: part of the application template. | FR-04 |
| Application process | `appProcess DCM_BRAND_LOGO`, `executeCode`, point `ajaxCallback` | Calls `dcm_portal_pkg.serve_brand_asset` (new) which writes the BLOB with its mime type. The header html links to it with `apex_page.get_url(p_request => 'APPLICATION_PROCESS=DCM_BRAND_LOGO')`. | FR-04 |
| Application process | `appProcess DCM_THEME_CSS`, `executeCode`, point `ajaxCallback` | Writes `dcm_portal_pkg.get_theme_css` as `text/css` with `Cache-Control: no-cache`. | D-006, D-028 |
| CSS files | `app css.fileUrls` | Url of the theme css process, then `dcm-theme.css` (static rules using the `--dcm-*` variables, from `assets/css/`). | FR-26 base |
| Page 0 | `page 0` Global Page | Empty in phase 02. The APEXlang compiler does not accept a process inside Page 0 (D-040), so the two processes below are application processes. The header placeholders for app switcher, search, customize and user menu come in phases 03 and 04. | D-040 |
| Page visit process | `appProcess DCM_RECORD_PAGE_VISIT`, point `afterHeader`, subscribed | Reads page alias and title of the current page from `apex_application_pages` (title with substitutions replaced, spike S5 solved this way), then calls `dcm_portal_pkg.record_page_visit(p_user_name => :APP_USER, p_app_code => apex_app_setting.get_value('APP_CODE'), ...)`. Condition: authenticated, not page 9998 and `APP_CODE` not empty (D-044, so the master logs nothing). A failure is logged and never raised. Not run on the login page; Ajax requests do not render a page. | FR-25, D-026, D-040 |
| Forced password change | `appProcess DCM_FORCE_PASSWORD_CHANGE`, point `beforeHeader`, subscribed | When `dcm_auth_pkg.needs_password_change(:APP_USER)` is `Y` and the page is not 9998 or 9999, redirects to page alias `CHANGE_PASSWORD`. | D-032, D-040 |
| Login page | Page 9999 (alias `LOGIN`) in each application | Standard login page without the remember-username option; it calls `apex_authentication.login`, which calls the custom scheme. | |
| Change-password page | Page 9998 (alias `CHANGE_PASSWORD`) in each application | Shows the rules (`dcm_auth_pkg.get_password_rules_text`), three password items (current, new, confirm; request-only session state), a validation that new and confirm are equal, a process calling `dcm_auth_pkg.change_password` that shows the package message inline on a rule error, and a branch to `HOME`. | D-032, D-036 |
| Theme | Universal Theme `universal-theme` | Same theme in every application; style comes from the database css. | D-006 |

### 4.3 Custom login against dcm_user (D-020)

**Built in part 1 (2026-12-02):** change script `database/ddl/changes/phase_02_dcm_user_login.sql`, parameters in
`database/data/dcm_config_param_phase_02_data.sql`, package `dcm_auth_pkg` (spec and body) and the password script
`database/install/set_initial_passwords.sql`. Build details and two additions (`needs_password_change`, `is_active_user` in both packages) are
in D-038.

**Behaviour.** The user types a user name and password on page 9999. The scheme calls `dcm_auth_pkg.authenticate`. There is
no APEX workspace account for end users. Users are created and changed only in `dcm_user`. Workspace session sharing keeps
one login for all applications (the scheme is subscribed from `DCM-MASTER`).

**Schema change.** A new change script (not an edit of the closed phase 01 bundle), proposed file
`database/ddl/changes/phase_02_dcm_user_login.sql` (folder `ddl/changes/` is listed in CLAUDE.md section 6, D-035), run once
after the table exists. New columns of `dcm_user`:

| Column | Type | Meaning |
|---|---|---|
| `password_hash` | `varchar2(256 char)`, null | Hex of the derived key. Never the password. Null means "no password set": the user cannot log in. |
| `password_salt` | `varchar2(64 char)`, null | Hex of the per-user random salt. |
| `password_scheme` | `varchar2(30 char)`, null | Name of the algorithm that made the hash, so it can be upgraded later (see 4.3.1). |
| `password_rounds` | `number(9)`, null | Number of iterations used for this hash. |
| `password_changed_at` | `timestamp with local time zone`, null | When the password was last set. |
| `failed_login_count` | `number(3)`, default 0, not null | Failed attempts since the last success. |
| `is_locked` | `varchar2(1 char)`, default `'N'`, not null | `Y` after `MAX_FAILED_LOGINS` failures. Cleared by an administrator or automatically after `LOGIN_LOCK_MINUTES` (D-034). |
| `locked_at` | `timestamp with local time zone`, null | When the lock was set; used for the automatic unlock (D-034). |
| `must_change_password` | `varchar2(1 char)`, default `'N'`, not null | `Y` after `set_password` (script or administrator); the user must set an own password before anything else (D-032). |

Constraints (named per the standard): `dcm_ck_user_is_locked` and `dcm_ck_user_must_change_password` (`Y`/`N`), `dcm_ck_user_failed_login_count` (`>= 0`),
`dcm_ck_user_password_set` (the five password columns are all null or all not null). A comment on every column. The audit
trigger and `row_version` are unchanged; every failed or successful login that changes the counters also raises
`row_version` (accepted).

**Parameters** (new rows in `dcm_config_param`, in a new seed file for phase 02; proposed values):

| Code | Type | Proposed value | Used by |
|---|---|---|---|
| `MAX_FAILED_LOGINS` | NUMBER | 5 | lock after N failures |
| `LOGIN_LOCK_MINUTES` | NUMBER | 30 (D-034) | automatic unlock |
| `PASSWORD_MIN_LENGTH` | NUMBER | 10 (D-033) | `set_password`, `change_password` |
| `PASSWORD_REQUIRE_LETTER` | VARCHAR2 | `Y` (D-033) | same |
| `PASSWORD_REQUIRE_DIGIT` | VARCHAR2 | `Y` (D-033) | same |
| `PASSWORD_HASH_ROUNDS` | NUMBER | about 20 000, final value after measuring on the real package (D-030) | hashing |
| `CONFIG_CACHE_SECONDS` | NUMBER | 60 (D-025) | `dcm_config_pkg` |

**New package `dcm_auth_pkg`**

| Routine | Behaviour |
|---|---|
| `authenticate(p_username, p_password) return boolean` | For the APEX custom scheme. Trims and upper-cases the user name. Returns `false`, always the same way and after the same amount of hashing work, for: unknown user, inactive user, locked user, no password set, wrong password. A lock older than `LOGIN_LOCK_MINUTES` is released first (D-034). Wrong password: failed count +1 (autonomous transaction, D-031); when it reaches `MAX_FAILED_LOGINS` the user is locked and `locked_at` is set. Correct password: failed count back to 0, returns `true`. The application shows the one message "Invalid username or password." for every `false` (D-033). Never writes the password anywhere (not in the error log, not in the context column). |
| `set_password(p_username, p_new_password)` | Administrator reset. Checks the password rules (D-033), makes a new salt and hash, sets `password_changed_at`, `must_change_password` = `Y`, `failed_login_count` = 0 and `is_locked` = `N`. Called from the password script below and, later, from an admin page protected by an `ERP_ADMIN` authorization scheme (phase 05). |
| `change_password(p_username, p_old_password, p_new_password)` | The user changes the own password (forced at first login, D-032). Checks the old password (a wrong one counts as a failed attempt), the rules of D-033 and that the new password differs from the old one; sets a new salt and hash and `must_change_password` = `N`. |
| `unlock_user(p_username)` | Sets `is_locked` to `N`, `failed_login_count` to 0 and `locked_at` to null without changing the password. |
| `dcm_portal_pkg.is_active_user(p_user_name) return varchar2` | `Y` for an active `dcm_user` (D-023); used by `DCM-PORTAL`. |

The failed-login counter and the lock are updated in a small private autonomous transaction (approved, D-031: the second
approved case after logging, D-016), so a failed attempt is never rolled back with the failed request. Spike S2 showed the
difference in the database (section 5.2, step B): after a rollback the plain counter was back at 0 and the autonomous one stayed at 1.
Design caution (not observed in S2, the spike package avoided it by using two tables): an autonomous update of a row that the
calling transaction has already updated waits for that transaction and ends in a deadlock error. In `dcm_auth_pkg` the calling
transaction must not update the `dcm_user` row before the autonomous call.

**Password script for the project lead** (proposed file `database/install/set_initial_passwords.sql`, written when the phase
is built). You run it yourself in SQLcl as `WKSP_TIPLERP`. It asks for the password of RAHUL, PRIYA, AMIT and DCM_ADMIN with
`accept ... hide`, calls `dcm_auth_pkg.set_password` for each, and `undefine`s the variables. Passwords are never passed to
Claude Code, never written to a file, never committed. The text of the PL/SQL call contains the password while it runs, so it
can be visible in the shared SQL area of the database for a short time. That is accepted for DEV (D-032). It is also the reason
for the forced change: `set_password` sets `must_change_password` = `Y` in every environment, so the typed password is only
valid until the user's first login.

#### 4.3.1 Hashing: what is available to WKSP_TIPLERP on 19c (checked 2026-12-02)

| Check in DEV | Result |
|---|---|
| `STANDARD_HASH(x, 'SHA512')` (also SHA256, SHA384) | Works, no grant. |
| 20 000 chained SHA-512 rounds in a PL/SQL loop | 552 ms. |
| `DBMS_CRYPTO` (hash, HMAC, random bytes) | **No EXECUTE** for the schema: `PLS-00201`. The public synonym exists. |
| `APEX_UTIL.GET_HASH(values, true)` | Works but the same input gives the same output: one workspace-wide salt, not per user. Rejected. |
| `DBMS_RANDOM` | Executable, but not a cryptographic random source. |
| PBKDF2 / bcrypt / scrypt / Argon2 | Not available as ready functions. |

| Option | How | Needs ADMIN? | Strength |
|---|---|---|---|
| **A** | Per-user salt (unique, from `sys_guid` mixed with `dbms_random`) + chained SHA-512 with `STANDARD_HASH`, `PASSWORD_HASH_ROUNDS` times (about 20 000 gives 0.5 s per check). | **No** | Good against rainbow tables and against one-salt-for-all; weaker than a standard key derivation because it is a hash chain and the salt is not from a cryptographic generator (it only has to be unique). |
| **B (later, D-030)** | PBKDF2-HMAC-SHA512 (RFC 8018) written in PL/SQL on `DBMS_CRYPTO.MAC` (HMAC-SHA512) and a 16-byte salt from `DBMS_CRYPTO.RANDOMBYTES` (cryptographic random). | **Yes, one statement:** as ADMIN run `grant execute on sys.dbms_crypto to wksp_tiplerp;` | The strongest option on 19c: a standard construction and a real random salt. Iterations are chosen by measuring; PL/SQL is slower than SQL, so pick the count for about 0.3 to 0.5 s per login. To confirm after the grant with `desc dbms_crypto`: `MAC` with `HMAC_SH512` and `RANDOMBYTES`; 19c has no ready `PBKDF2` function to my knowledge. |

**Decision (D-030): start with option A.** `password_scheme` and `password_rounds` are stored per user. The project lead asks the
client for `grant execute on sys.dbms_crypto to wksp_tiplerp;`; option B is introduced before TEST and PROD, and users are
rehashed to B at their next successful login (the scheme name tells which algorithm made the stored hash). Both options use the
same generic failure path. In PL/SQL `STANDARD_HASH` can only be called through `select standard_hash(...) into ... from dual`
(found in S2: a direct call does not compile, PLS-00201).

**Security properties to test (MA-25 to MA-42):** no plain-text password in any column, error log, activity log or package
source; a different salt and hash for two users with the same password; same failure answer for unknown, inactive, locked and
wrong-password cases; lock after N failures; administrator reset clears the lock.

### 4.4 Database addendum (new code, tested in this phase)
New objects are new files. DBA-03, DBA-04, DBA-07 and DBA-08 add code to the closed phase 01 packages `dcm_portal_pkg` and
`dcm_config_pkg`; each such change is recorded in the work log and followed by a full run of `database/tests/phase_01_tests.sql`
(test MA-24). The `dcm_user` table is changed only by the new change script (DBA-05), never by editing its phase 01 bundle.

| Id | Change | Why |
|---|---|---|
| DBA-01 | `dcm_portal_pkg.serve_brand_asset(p_asset_code)`: sets mime type and length and writes the BLOB (`wpg_docload`). | No function reads `dcm_brand_asset.content`. |
| DBA-02 | `dcm_portal_pkg.get_header_html(p_logo_url)`: logo `img` when a file exists, else the short-name badge, then the company name; every value escaped with `apex_escape` (D-027). | One tested place builds the html. |
| DBA-03 | `log_page_visit` finds the menu code itself when `p_menu_code` is null (page alias against `dcm_menu.apex_page_alias` of the application). | Page 0 does not know menu codes; Recent pages needs the menu link (FR-13). |
| DBA-04 | `dcm_config_pkg` reloads its cache when older than `CONFIG_CACHE_SECONDS` (D-025). | Risk R1. |
| DBA-05 | Change script for the `dcm_user` login columns and constraints (section 4.3). | D-020 |
| DBA-06 | Package `dcm_auth_pkg` (section 4.3) and a seed file for the new parameters (section 4.3). | D-020, D-025, D-033, D-034 |
| DBA-07 | `dcm_portal_pkg.is_active_user`. | D-023 |
| DBA-08 | `dcm_portal_pkg.record_page_visit`: calls `log_page_visit`, logs a failure with `dcm_log_pkg` and does not re-raise (the one allowed exception, D-026). | FR-25, D-026 |
| DBA-09 | Change-password page in the application template (page 9998) and the check that sends a user with `must_change_password` = `Y` to it before any other page (D-032). **Built in part 2** (page 9998 and `DCM_FORCE_PASSWORD_CHANGE`). | D-032 |
| DBA-10 | Added during the build: `dcm_portal_pkg.serve_theme_css`, public constant `dcm_portal_pkg.co_asset_header_logo`, `dcm_auth_pkg.get_password_rules_text`, `dcm_auth_pkg.needs_password_change` (D-038, D-041). | D-041 |

### 4.5 How other applications subscribe (proven by S1, D-029)
1. Each application is generated from the same template: its own `APP_CODE` value, Page 0, login page, application logo and
   css urls, deployment file. Application ids are fixed (D-022); `apex import -id <id>` sets the id.
2. These shared components are declared in each application with `subscription { master: @/1100/<identifier> }`:
   authentication scheme, authorization scheme, application setting, application item, application computation,
   application processes.
3. The master is imported first. A change in `DCM-MASTER` reaches a subscriber by regenerating the subscriber's source with the
   master's new values and importing it again. `subscription_needs_refresh` in the APEX dictionary shows which
   subscribers are out of date (the `APP_CODE` setting always shows "needs refresh" because every application has its own
   value, so it is left out of that check).

### 4.6 What APEXlang 26.1 supports (inventory `apexlang-26-1-inventory`, plus spike S1)

| Item | Supported? | Manual step if not |
|---|---|---|
| Custom authentication scheme | **Yes (S2).** `type: custom` with `settings.authFunctionName: <package>.<function>` validates and imports; APEX calls that function at login (function with parameters `p_username`, `p_password` returning boolean). | |
| Workspace session sharing | **Configuration proven, end-to-end not yet (S2).** `sessionSharing.type: workspaceSharing` is stored as the cookie name `&WORKSPACE_COOKIE.` for the master and for a subscriber of its scheme, and as no shared cookie for an application with no sharing. One login across two applications in a browser is test MA-03 and MA-42. | |
| Authorization scheme calling a function | Yes: type `plSqlFunctionBody` (PL/SQL function returning boolean), also `existsSqlQuery`, role and item types. (An earlier version of this plan said no PL/SQL type exists; that was wrong.) | |
| Application assigns an authorization scheme to all pages | Yes: `app authorization.scheme`. | |
| Application setting kept on upgrade | Yes (`appSetting`, nested in `app`). | |
| Application item, computation, process | Yes (`appItem`, `appComputation`, `appProcess` with `executeCode`; points include `beforeHeader`, `afterHeader`, `ajaxCallback`). | |
| Page 0 with regions and processes | **Regions: not tested. Processes: no** - the compiler reports `COMPONENT_NOT_FOUND` for a `process` inside `page 0` (D-040). Use an application process at point `beforeHeader` or `afterHeader`. | Application processes (subscribable). |
| Custom html logo, css file urls | Yes (`logo.type: custom`, `customHtml`; `css.fileUrls`). Rendering is tested in S3. | |
| **Subscription to another application in the workspace** | **Yes (S1).** Written `subscription { master: @/<app id>/<identifier> }`. Verified for authentication, authorization, application setting, application item, application computation and application process. | |
| Refresh after a change in the master | Yes, by regenerating and importing the subscriber (S1). A documented API call is not available; the internal `wwv_flow_shared_component_api.refresh` exists but is not used (D-029). | |
| Page 0 and application attributes (logo, css urls, authentication and authorization assignment, navigation) | **Not subscribable.** | Part of the application template; changes mean regenerating each application (phase 07 generator). |
| Static files | The `file` component has no subscription. | Put `dcm-theme.css` in the workspace static files by hand once, or serve it only through the theme css process. |
| Workspace users | Not needed any more for end users (D-020). | Developers keep their own workspace accounts for App Builder. |

### 4.7 Risks

| Id | Risk | Mitigation |
|---|---|---|
| R1 | `dcm_config_pkg` caches without expiry per database session; pooled ORDS connections can show an old company name or colours. | DBA-04, D-025; test MA-18. |
| R2 | The subscription reference contains the master application id. | Fixed ids (D-022); a check in the generator that `DCM-MASTER` is 1100. |
| R3 | Session sharing with a custom scheme is proven only as configuration (shared workspace cookie), not in a browser. | Tests MA-03 and MA-42. |
| R4 | The failed-login counter could be rolled back with the failed request. | Autonomous transaction, approved (D-031); proven in the database in S2. |
| R5 | Option A is weaker than option B until the client grants `execute on sys.dbms_crypto`. | D-030: B before TEST and PROD; scheme and rounds stored per user. |
| R6 | Initial passwords typed in SQLcl are visible in the SQL text for a short time. | Accepted for DEV; `must_change_password` in every environment (D-032). |
| R7 | **CLOSED 2026-12-02 (D-042, Run 3).** Was: **Finding F1 (section 5.2):** after one failed login APEX did not call the authentication function again for that user name in that application, for more than 8 minutes, in a test without a browser. If this also happens in a browser, a user who mistypes once could not log in to that application. | Test MA-41 in a browser as the first check of the build step (question Q17); adjust the lock design if it is real. Result: it is APEX login throttling (a wait of 4 seconds after a failed login), not a defect; the lock design stays. |

## 5. Work plan and spikes

| Step | Work | Result |
|---|---|---|
| 0 | Answers recorded (D-020 to D-029). | Done 2026-12-02 |
| 1a | **Spike S1: subscription between applications.** | **Done, see 5.1** |
| 1b | **Spike S2:** custom scheme calling a function; two applications sharing one login; failed-login counter survives. | **Done, see 5.2** |
| 1c | Spike S3: application logo with custom html fed by an application item. | Built (`logo.type: custom`, `&DCM_HEADER_HTML!RAW.`); the dictionary shows it; how it renders is browser tests MA-15 to MA-17 |
| 1d | Spike S5: page alias and title available inside a page process. | Solved by reading `apex_application_pages` (see 4.2); the code parses; the run is browser test MA-11 |
| 2 | Open questions Q11 to Q16 answered (D-030 to D-035); the client grant for option B is requested later. | Done 2026-12-02 |
| 3 | Database addendum DBA-01 to DBA-08 with tests (`database/tests/phase_02_db_tests.sql`); DBA-09 (page 9998) belongs to step 4. | **Done 2026-12-02, Run 1: all PASS** (test-results.md) |
| 4 | Build `apex/dcm-master/` (1100), `apex/dcm-fin/` (1110), `apex/dcm-inv/` (1112) including the login and change-password pages; validate; import. | **Done 2026-12-02** (validation successful, three imports successful, test results Run 2) |
| 5 | The project lead runs `database/install/set_initial_passwords.sql` for the four sample users; each changes the password at the first login (D-032). | Script written, not run (the project lead runs it) |
| 6 | Run test-plan.md, record the run, fix defects, re-run. | Browser tests open (list in section 7); database and deployment checks done |
| 7 | Update README, work-log, status board; close the phase. | Open |

### 5.1 Spike S1 result (2026-12-02): can an application subscribe to shared components of DCM-MASTER through APEXlang?

**Answer: yes.** Two throw-away applications were generated with `apex generate`: a master (id 9101, alias `DCM-S1-MASTER`) and
a subscriber (id 9102, alias `DCM-S1-SUB`). The ids 9101 and 9102 are outside the reserved range 1100 to 1139. Both were deleted
afterwards (`apex_application_install.remove_application`, 0 applications left; scratch sources removed).

Method: the master declares one component of each type; the subscriber declares the same components with
`subscription { master: @/9101/<identifier> }`. Steps and results:
1. `apex validate` on the master: *Validation successful.* (custom authentication with `sessionSharing.type: workspaceSharing` included).
2. `apex import -id 9101`: *Import successful.*
3. `apex validate` and `apex import -id 9102` on the subscriber: both successful.
4. Dictionary check (`apex_application_*` views, columns `IS_SUBSCRIBED`, `SUBSCRIBED_FROM`, `SUBSCRIPTION_NEEDS_REFRESH`):

| Component | App 9101 (master) | App 9102 (subscriber) | `SUBSCRIBED_FROM` |
|---|---|---|---|
| Authentication scheme (custom, workspace sharing) | not subscribed | **subscribed**, needs refresh Yes (evaluation attributes differed) | (not exposed) |
| Authorization scheme (`plSqlFunctionBody`) | not subscribed | **subscribed**, needs refresh Yes at first | (not exposed) |
| Application setting `APP_CODE` | not subscribed | **subscribed**, needs refresh Yes (value `SUB` against `MASTER`, by design) | `9101. APP_CODE` |
| Application item | not subscribed | **subscribed**, needs refresh No | `9101. DCM_HEADER_HTML` |
| Application computation | not subscribed | **subscribed**, needs refresh No | `9101. DCM_HEADER_HTML` |
| Application process | not subscribed | **subscribed**, needs refresh No | `9101. S1 Theme CSS` |

5. **Change test.** The refusal text of the master authorization scheme was changed to "... v2" and the master re-imported: the
   subscriber stayed subscribed, kept the old text and showed `needs refresh = Yes`. The subscriber source was then regenerated
   with the master's values (text v2, same evaluation type) and imported again: text v2 and `needs refresh = No`.
6. **Round trip.** `apex export -applicationid 9102 -exptype APEXLANG` writes all six `subscription { master: @/9101/... }`
   references back, so "export to `apex/` the same day" (CLAUDE.md section 7) keeps the subscriptions.

Other findings: `apex generate` writes `"id": 990000` into `deployments/default.json`; `apex import -id` overrides it (so the
fixed ids of D-022 are set at import). The reference of an application item uses its upper-case name. The master was imported
before the subscriber; the opposite order was not tested.

**Not proven by S1** (moved to S2 and S3): that the custom function is called at login, that two applications really share one
session, that a failed-login counter survives, and how the logo html renders. Also not tested: deleting a master that has
subscribers, and deploying subscriptions to TEST or PROD (the id of the master must be the same there).

### 5.2 Spike S2 result (2026-12-02): custom login function, shared login session, failed-login counter

**Answer: (1) yes, (3) yes in the database, (2) only as configuration; and one open finding (F1) that needs a browser.**
Method: three throw-away applications (ids 9201, 9202, 9203, outside the reserved range) and temporary database objects
`dcm_s2_user`, `dcm_s2_counter`, `dcm_s2_log` and package `dcm_s2_auth_pkg` (not the final `dcm_auth_pkg`). The test users
`S2TEST` to `S2TEST12` lived only in `dcm_s2_user`; their random passwords were generated and used inside the test blocks and were
never printed or written. Everything was removed afterwards (0 applications, 0 S2 objects; `dcm_user` still has its 4 rows; 89 of
89 DCM objects valid; scratch sources deleted).

| App | Role |
|---|---|
| 9201 `DCM-S2-A` | Defines authentication scheme `dcm-s2-login`: `type: custom`, `settings.authFunctionName: dcm_s2_auth_pkg.authenticate`, `sessionSharing.type: workspaceSharing`. |
| 9202 `DCM-S2-B` | Subscribes to that scheme (`subscription { master: @/9201/dcm-s2-login }`), same settings. |
| 9203 `DCM-S2-C` | Own copy of the scheme with no session sharing (control). |

The spike function logs every call (autonomous transaction, with `v('APP_ID')`), checks a salted SHA-512 hash and counts failures
twice: in a normal update (`failed_plain`) and in an autonomous update on another table (`failed_auto`).

**(1) Is the custom authentication function really called? Yes.**
- `apex validate` and `apex import` accepted the scheme; the APEXlang export of the subscriber returns `authFunctionName` and
  `sessionSharing` unchanged.
- A wrong password through `apex_authentication.login` in a session of 9201 wrote a log row `app=9201 ... FALSE`; `apex_authentication.login`
  returned normally (no exception) and `APP_USER` stayed `nobody`.
- A correct password in a fresh session wrote `app=9201 ... TRUE`, `APP_USER` became the test user and
  `apex_authentication.is_authenticated` was `Y`.
- APEX's own access log (`apex_workspace_access_log`, method "S2 Login") shows `AUTH_SUCCESS` for the correct login and
  `AUTH_UNKNOWN_USER` with the text "Invalid Login Credentials" for the failed ones. That default text is not our
  "Invalid username or password." (D-033); how to set our text on the login page is checked in the build step (test MA-36).

**(2) Do two applications share one login session? Proven as configuration, not yet in a browser.**
- `apex_application_auth.cookie_name` is `&WORKSPACE_COOKIE.` for 9201 and for the subscriber 9202, and empty for 9203. The shared
  workspace cookie is what makes a browser send the same session to both applications.
- A session created in 9201 could be attached to 9202 with the same session id; a wrong session id was refused
  (`ORA-20987: APEX - Your session has ended.`).
- That attach also worked for 9203 (no sharing), so the attach API does not tell the two kinds apart. The end-to-end proof is
  the browser test MA-03 and MA-42.

**(3) Does the failed-login counter survive a failed login? Yes, with an autonomous transaction.**
- Direct call of the function with a wrong password, then `rollback`: `failed_plain` 1 then 0 (lost); `failed_auto` 1 then 1
  (kept); the autonomous log row was kept too.
- Through `apex_authentication.login` the plain counter also survived a `rollback`, because that API already commits; so this
  test cannot show what an HTTP request does with a failed login. The autonomous update is safe in both cases (D-031).

**Finding F1 (CLOSED in Run 3, D-042: APEX login throttling): a retry after a failed login is not processed.**
- After one wrong password for a user name in application 9201, later logins for the same user name in 9201 did not call the
  function and did not authenticate: in a new session, with the package state reset, with the lower-case or space-padded name,
  and 16 retries every 30 seconds up to 480 seconds. APEX's access log shows only the first attempt.
- The same user name with the correct password worked at once in the other applications (9202 and 9203). The spike function itself is fine
  (called directly with the correct password it returned `TRUE`). A user name that never failed logged in normally.
- So APEX keeps something per application and user name after a failed login. It may be APEX login throttling, or an effect of
  testing without a browser; this test could not tell. It matters because real users mistype. It must be tested in a browser first
  thing in the build step (test MA-41, question Q17). If it is real, the lock design (D-034, `MAX_FAILED_LOGINS`) must be checked
  against it so that APEX and `dcm_auth_pkg` do not fight each other.

**Other findings.**
- `STANDARD_HASH` is a SQL function: in PL/SQL it must be used as `select standard_hash(...) into ... from dual`; a direct call does
  not compile (PLS-00201). Recorded in D-030.
- The spike body first failed to compile because a private function was called inside the `values` list of an insert (the same
  mistake as DEF-01-01, PLS-00231). In `dcm_auth_pkg` such values are computed into variables first.
- `apex_session.create_session(... p_username => 'NOBODY')` followed by `apex_authentication.login` is a usable way to test
  a login scheme from SQLcl; for a real retry sequence use separate requests and a browser.

## 6. How to install or reproduce
**Part 1 - database (built, 2026-12-02).** In SQLcl as `WKSP_TIPLERP`, from `database/install/`, after `install_phase_01.sql`:
1. `@install_phase_02_db.sql` - adds the login columns to `dcm_user` (only once; a re-run skips this), recompiles the four packages,
   merges the 7 new parameters, and stops with an error if any DCM object is invalid.
2. `@../tests/phase_02_db_tests.sql` and `@../tests/phase_01_tests.sql` - every line must show PASS.
3. `@set_initial_passwords.sql` - the project lead types the four first passwords at hidden prompts (not run by the agent).

**Part 2 - APEX applications (built, 2026-12-02).** In SQLcl connected as `WKSP_TIPLERP` (the SQLcl command `apex` follows section 7 of
`docs/04-environment-setup.md`), in this order, because the shells subscribe to the master:
1. `apex validate -input "<repo>/apex/dcm-master"`, then `dcm-fin`, then `dcm-inv`: each must print `Validation successful.`
2. `apex import -input "<repo>/apex/dcm-master" -id 1100`
3. `apex import -input "<repo>/apex/dcm-fin" -id 1110`
4. `apex import -input "<repo>/apex/dcm-inv" -id 1112`
5. Check: `select application_id, alias from apex_applications;` shows 1100, 1110, 1112; the shells show `is_subscribed` = Yes and
   `subscription_needs_refresh` = No in `apex_application_auth`, `apex_application_authorization`, `apex_application_items`,
   `apex_application_computations` and `apex_application_processes` (only `APP_CODE` needs refresh, by design).

Notes: (a) an import fails with `ORA-20987 API call prohibited` when the SQLcl session still holds an APEX session made with
`apex_session.create_session`; run `apex_session.detach` and `dbms_session.reset_package` first. (b) After a change in `DCM-MASTER`,
edit the shell sources in the same way (they carry their own copy, D-029) and import the master first. (c) Static file
`dcm-theme.css` is a copy in each application, source `assets/css/dcm-theme.css`. (d) URLs: `<host>/ords/r/tiplerp/<alias in lower case>/<page alias in lower case>`,
for example `/ords/r/tiplerp/dcm-fin/login`.
(e) DEV helpers for the logo tests: `database/install/dev_set_test_logo.sql` and `dev_remove_test_logo.sql`.

Rest of this section:Rest of this section: It will follow `docs/04-environment-setup.md` section 7 (generate, validate, import)
and list the manual steps from section 4.6.

## 7. Testing
The browser run sheet (users, URLs, expected results, in the order MA-41, session sharing, access, header and logo, page visit, forced change) is at the end of `test-plan.md`.

`test-plan.md` has tests MA-01 to MA-42, including the login tests MA-25 to MA-42. Latest runs (test-results.md): Run 1 (database, 70 of 70 PASS) and Run 2 (applications: 72 database checks PASS, import and deployment checks PASS) and Run 3 (first browser session), Run 4 (MA-01, MA-12, MA-22), Run 5 (second browser session: MA-05, MA-07 to MA-10, MA-14, MA-18 to MA-20, MA-36, MA-40 part 2, all PASS) and Run 6 (Q21 fix, closing regression 48 of 48 and 24 of 24). **42 of 42 tests PASS.** S1 and S2 are recorded in 5.1 and 5.2.

## 8. Exit criteria
- [x] Decisions on the open questions recorded (D-020 to D-029)
- [x] Spike S1 done and the design corrected
- [x] Spike S2 done and the design corrected (finding F1 still to be checked in a browser, test MA-41)
- [x] Spikes S3 and S5 done and the design corrected (built; rendering checked by MA-15 to MA-17, page alias and title by MA-11, Run 3)
- [x] Questions Q11 to Q16 answered (D-030 to D-035)
- [x] Client grant `execute on sys.dbms_crypto` requested (request sent 2026-12-03); not a blocker of this phase, the follow-up (grant received, option B before TEST and PROD) is an open item of Phase 08 (D-045)
- [x] Database addendum (DBA-01 to DBA-08, login columns, `dcm_auth_pkg`) installed and its tests pass (Run 1, 2026-12-02)
- [x] `apex/dcm-master/`, `apex/dcm-fin/`, `apex/dcm-inv/` validated and imported with ids 1100, 1110, 1112 (Run 2, 2026-12-02)
- [x] The project lead has set the passwords of the four sample users (2026-12-02)
- [x] Every test MA-01 onward passed (42 of 42, Run 6 of 2026-12-03)
- [x] README complete (install steps, manual steps, known limits) - reviewed and confirmed by the project lead 2026-12-03
- [x] Review checklist `review-checklist.md` signed by the reviewer (Nayan Dabhi, 2026-12-03, Accept)
- [x] Q21 fix (page visit skipped when `APP_CODE` is empty) built, imported and checked (D-044, Run 6)

## 9. Decisions and open questions

### Decisions of 2026-12-02 (project lead: Nayan Dabhi)

| Question | Decision | Recorded as |
|---|---|---|
| Q1 and Q9 (changed) | Login against our own `dcm_user` table with a custom scheme in `DCM-MASTER`; password hash only; lock after N failures; first passwords set by the project lead with a hidden-prompt SQLcl script; workspace session sharing kept. | D-020 |
| Q2 | If subscription fails, the generator copies the shared components into each application (not needed: S1 passed). | D-021, D-029 |
| Q3 | Fixed ids: 1100 `DCM-MASTER`, 1101 `DCM-PORTAL`, 1110 to 1139 business applications; links use aliases only. | D-022 |
| Q4 | `DCM-PORTAL` requires only an active `dcm_user` (`is_active_user`). | D-023 |
| Q5 | Authorization evaluated once per session. | D-024 |
| Q6 | `CONFIG_CACHE_SECONDS`, default 60. | D-025 |
| Q7 | If `log_page_visit` fails the page still opens; the error goes to `dcm_error_log`. | D-026 |
| Q8 | Header html built in the package, every value escaped with `apex_escape`. | D-027 |
| Q10 | Theme css served with `no-cache`. | D-028 |
| Q11 | Hashing option A (per-user salt, chained SHA-512 with `STANDARD_HASH`) first; `password_scheme` and `password_rounds` per user; option B (PBKDF2-HMAC-SHA512, client grant on `sys.dbms_crypto`) before TEST and PROD. | D-030 |
| Q12 | The failed-login counter may use an autonomous transaction (second approved case after D-016). | D-031 |
| Q13 | Accepted for DEV; in every environment a password set by script or administrator must be changed at first login (`must_change_password`). | D-032 |
| Q14 | Minimum length 10, at least one letter and one digit; one message "Invalid username or password." for every failure; rules in `dcm_config_param`. | D-033 |
| Q15 | Administrator unlock and automatic unlock after `LOGIN_LOCK_MINUTES` (default 30). | D-034 |
| Q16 | `database/ddl/changes/` for changes to closed tables; listed in CLAUDE.md section 6. | D-035 |

### Open questions for the project lead
Q17 and Q18 were answered on 2026-12-02 (below). Q19 and Q20 (observations of Run 3) were answered on 2026-12-02. Q21 (OBS-02-03, found in Run 4) was answered on 2026-12-03 (yes, D-044).


| Id | Question | Recommendation |
|---|---|---|
| Q17 | Finding F1: test in a browser (MA-41). | **Answered 2026-12-02: yes, MA-41 is the first browser test of the build (D-037); done, PASS, F1 closed (D-042).** The throttle parameters `LOGIN_THROTTLE_DELAY` and `LOGIN_THROTTLE_METHODS` cannot be read by WKSP_TIPLERP (`PLS-00201`), so the cause stays for MA-41. |
| Q19 | **OBS-02-01.** Typing the Home URL (no `session=`) while a password change is pending goes to the LOGIN page. Change it? | **Answered 2026-12-02: no change; Rejoin Sessions stays off; MA-40 second part reworded (D-043).** |
| Q20 | **OBS-02-02.** The login message is followed by APEX's throttle sentence. Accept? | **Answered 2026-12-02: accepted (D-043).** |
| Q21 | **OBS-02-03.** A page view in `DCM-MASTER` (empty `APP_CODE`) writes an error row to `dcm_error_log` through the visit process. Change it? | **Answered 2026-12-03: yes (D-044).** Condition extended in the master and both shells, re-imported in order, checked in Run 6. The two existing error rows stay as evidence. |
| Q18 | Forced password change (D-032): build `change_password` and the change-password page in this phase? | **Answered 2026-12-02: yes, both are part of phase 02 (D-036).** `change_password` is built and tested; page 9998 follows with the applications. |

## 10. Known limits and follow-ups
- Database part 1 and the three applications are built and every test of the plan has passed (Run 6).
- Carried to Phase 08 (D-045): the client grant `execute on sys.dbms_crypto` (requested 2026-12-03) and hashing option B before TEST and PROD. The browser re-check of the Q21 fix was skipped by the project lead; the database simulation of Run 6 is the evidence.
- The scratch files of spike S2 under `database/install/tmp/` were removed from git and the folder is ignored (D-045).
- Finding F1 (login retry) is closed: it is APEX login throttling (MA-41 PASS, Run 3, D-042). The throttle text "Please wait N seconds to sign in again." is added by APEX after our message (OBS-02-02, accepted, Q20, D-043).
- OBS-02-01: a Home URL typed without `session=` while a password change is pending shows the login page (Rejoin Sessions is disabled); access stays blocked. Accepted, no change (Q19, D-043).
- The page 0 header placeholders (app switcher, search, customize, user menu) are not built; they belong to phases 03 and 04.
- MA-03 asks for a link from one application to another; the shell home pages have none (app switcher comes in phase 04), so the test types the URL (list in section 7).
- `serve_brand_asset` and the html of `get_header_html` are tested in the database only; the browser view is MA-15 to MA-17.
- The failed-login update is autonomous, so `authenticate` and `change_password` must not be called in a transaction that already changed the same `dcm_user` row (ORA-00060); noted in the package spec (D-038).
- `dcm_activity_log.page_alias` is a runtime value and is not constrained to upper case; the link built from it is not case sensitive.
- The sample passwords are never stored in the repository; the test plan uses the passwords the tester types.

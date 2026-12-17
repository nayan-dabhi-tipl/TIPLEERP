# Phase 03c - Extensibility (session fixes, authentication spikes, starter application)

| Item | Value |
|---|---|
| Status | **IN PROGRESS** since 2026-12-04 (task list written; branch `phase-03c` from `main` after the CR-01 merge; approved order D-093) |
| Requirements | D-089 (hooks), D-090 (starter application), D-091 (feature switches), spikes AU-S1 to AU-S3 of D-088 |
| Scope change | **D-127 (2026-12-05):** hooks (D-089), feature switches (D-091) and check C-08 (tasks T15 to T20) moved to Phase 05; 03c keeps the spikes, session fixes, the starter, `new_app.py`, `sync_apps.py` and the demo copies (T10 to T14, T21 to T23). Next phases: 04, 05, 06, 03d, 03e, 07, 08 |
| Plan | `docs/phases/phase-03b-productization/README.md` sections 8, 9, 10, 7.6 |

Scope and design are in the Phase 03b README. The task list is `tasks.md` (T01 to T23, written 2026-12-04). The project lead is stopped only twice: **T08** (one batch: the free test identities of `test-identities.md` for 03c and 03e, the browser check of the session fix, the D8 and spike decisions) and **T23** (final browser check and review).

## Carried over from Phase 03b (review conditions, 2026-12-04; tasks T02, T03, T04, T08)
- **C2 (D9): session fixation.** DEF-03b-01 showed that signing in again keeps the same APEX session id. Evaluate the options of APEX 26.1 (new session at sign-in, rotation of the session id, session state clearing) and fix it, or move it to the security phase (Phase 08) with the project lead's decision. Test: extend `tools/test/check_access.js` (the switch-user checks) so that the session id changes at sign-in. Also decide doubt D8 there (authorization results per session or per request).

## Session fixation (T02 spike, condition C2 / D9; decision D-115)

**Reproduction** (`tools/test/probe_session.js`, portal, temporary users A and B, a marker collection planted in A's session, Run P1):

| Step | back (DEF-03b-01) | direct (sign-in page opened while signed in) | stale (form opened before A signed in, submitted after) |
|---|---|---|---|
| Session id at the first sign-in (public to A) | unchanged | unchanged | unchanged |
| Session cookie value at each sign-in | changes | changes | changes |
| Session id at B's sign-in | **unchanged** | **unchanged** | **unchanged** |
| `APP_USER`, `PTL_USER_NAME` after B's sign-in | B (correct since DEF-03b-01) | B | B |
| A's marker collection in B's session | **present** | **present** | **present** |
| A's old id, same browser | **B's page** | **B's page** | **B's page** |
| A's old id, new browser | sign-in page | sign-in page | sign-in page |

APEX 26.1 keeps the session id at every sign-in and only issues a new session cookie value; the cookie (HttpOnly, secure, SameSite=Lax) is what protects a session id that someone else knows. What is wrong is the second user in the same browser: B continues A's session with all of A's state.

**Options tried on DEV (probes on the portal sign-in page and a `zz` package, all removed):**

| Option | Works | Side effects |
|---|---|---|
| (a) built-in attribute for a new session id at sign-in | **no**: none in APEX 26.1 (APEXlang inventory: only `rejoinSessions`, `sessionSharing`, `switchInSession`, pre/post-authentication procedures) | - |
| (b1) sign-in page, Before Header: `apex_authentication.logout` when the session is signed in | **no**: the response is HTTP 404 | - |
| (b2) sign-in page, Before Header: when the session is signed in, `apex_session.delete_session` and redirect to the sign-in page without a session (a new public session) | **yes** for back and direct: B signs in once, new id, no state of A, A's id shows the sign-in page | not for a stale form (the submit does not pass Before Header): B continued A's session |
| (c) at submit, before the login process: `apex_session.create_session` (public) and delete the old session | **partly**: new id, no state of A, but the login does not complete in the session created in the same request; B lands on the sign-in page and signs in again | one extra sign-in |
| (b2) + submit guard (the same procedure as a page process before the login process) | **yes** in all three cases: back and direct as (b2); stale: A's session ended, B gets a fresh sign-in page and signs in again | stale form only: one extra sign-in (rare: two tabs, two users) |
| (d) rejoin sessions disabled | already set in all four applications (`rejoinSessions: false`); keeps an old id from being joined without its cookie | - |

Side effects of (b2) + guard, measured on the probe build: `check_identity` 4 (shared session portal to FIN), `check_login` 9, `check_login_error` 9, smoke 56 of 56 (sign-in, FIN and INV pages in the shared session, sign out ends the session, no CSP event); counts equal. A deep link is unchanged: the guard acts only when the session is already signed in, never at the first sign-in. No inline code (page processes call a package; CSP clean).

**Chosen (D-115):** (b2) + submit guard on the sign-in page of every application (master, portal, starter and business applications), implemented once in a core package and built in T03. The first sign-in keeps APEX's behaviour (same id, new cookie value); this is recorded as an accepted residual for the security phase (Phase 08).

**As built (T03, 2026-12-04; Run P2b):** `ptl_session_pkg.end_signed_in_session` (function: deletes a signed-in session and returns
the URL of a fresh sign-in page; null in a public session) and on the sign-in page of master, portal, DEMO-FIN and DEMO-INV the
processes `End Signed-in Session` (Before Header, 5) and `End Signed-in Session at Submit` (before the login process, 10), which
commit and redirect. The commit is needed: `apex_session.delete_session` is transactional and the redirect rolls back what is not
committed (found in the first attempt, DEF-03c-01). Residual D-116: a session reached only through `login?session=0` is left
without its cookie until the idle timeout. Deep linking stays disabled (CR-03, Phase 04).

**Sign-out (T08a, 2026-12-05; DEF-03c-02, decision D-125; Run P5b).** Found in T05: after sign-out the session stayed on the
server and the old cookie with the old session id still opened the portal. Cause: `apex_authentication.logout` (`&LOGOUT_URL.`)
replaces the browser's cookie but does not delete the session (workspace session sharing). Fix: every Sign Out entry (the
navigation bar list of every application and the portal header menu) opens the application's own sign-in page in the current
session (`page: LOGIN`, `ptl_session_pkg.get_sign_out_url`); the guard above deletes the session, commits and redirects. Tests:
`check_access.js` part 5 for the portal and every business application (sign-out page, session row gone, old cookie plus old
id shows the sign-in page in every application): 6 FAIL on the old build, all PASS with the fix; the smoke check "sign out
ends the session" now also checks the server.

## Review items (for the review checklist of T22)
- **C2 / D9 session fixation:** closed by D-115 (T03); residual D-116 accepted by the project lead; browser check by the project
  lead in T23 (deferred from T08 by D-123: sign in as one user, Back, sign in as another: the second user sees only their own
  data and a new session id).
- **DEF-03c-02 sign-out:** fixed by D-125 (T08a, PROPOSED overnight); browser check in T23 (after sign-out the old address shows
  the sign-in page).


## Authorization caching (T04 measurement, doubt D8; decision D-119, accepted in T08 by D-123)
Tool: `tools/test/measure_authz.js` (temporary copy of DCM_ADMIN; 5 warm-up views, then 50 views each of the portal home and the
FIN page `chart-of-accounts`; server time of the page renders of that session from `apex_workspace_activity_log.elapsed_time`).
The probe set "Once per Page View" on `ptl-has-app-access` and `ptl-is-active-user` in the master and in the subscribed copies
(portal, DEMO-FIN, DEMO-INV: each source holds its own copy of a subscribed scheme), was imported, measured and removed.

| Mode | Portal home median / p95 | FIN page median / p95 | Role taken away during the session, next FIN page |
|---|---|---|---|
| Once per session (today, reset at sign-in D-109) | 592.8 / 602.8 ms | 27.54 / 29.67 ms | **allowed** (until the next sign-in) |
| Once per page view (probe) | 595.8 / 615.8 ms | 27.58 / 29.74 ms | **refused** at once |
| Difference | +3.0 ms (within the spread of a 590 ms page) | +0.04 ms | - |

Cost of one evaluation inside the database (5000 calls, no parallel query, as under APEX): `has_app_access` 0.042 ms,
`is_active_user` 0.010 ms; each evaluation is one SQL query (plus the `APP_CODE` setting read for `has_app_access`).
Side finding: under the SQLcl connection (service HIGH of the Autonomous Database) the same query runs in parallel and costs about
13 ms per call; APEX runs through ORDS without parallel query, which the page times confirm. Scripts and jobs that call these
functions in a loop should use the LOW service (or `alter session disable parallel query`).

**Recommendation (rule of T04: below 5 ms per view):** evaluate `ptl-has-app-access` **once per page view**, so that a revoked
application access takes effect at the next page; keep `ptl-is-active-user` and `ptl-is-erp-admin` once per session with the reset
at sign-in (D-109). The change itself is one attribute in the master and its subscribed copies; it is made only after the project
lead confirms D-119 in T08.

## Spikes

### AU-S1 - start a non-current scheme from the sign-in page (T05, Run P4; decision D-120, accepted by D-123)
Probe (removed): scheme `PTL ZZ Switch Probe` in `PTL-MASTER` (custom, workspace session sharing, `switchInSession: true`,
authentication function and post-authentication procedure in a `zz` package that accepts only temporary `ZZS1_*` users with their
real password and writes a log row), subscribed in `PTL-PORTAL`, and a button on the portal sign-in page.

| Point | Result |
|---|---|
| The button starts the non-current scheme | **PASS**: the probe's authentication function and post-authentication procedure ran in the session; a normal sign-in (control) left no log row. Working form: a button with "Redirect to Page in this Application", page `LOGIN`, request `APEX_AUTHENTICATION=<scheme name>`. Not working: a `f?p=` URL (HTTP 404 under friendly URLs) and a relative URL (resolved to `/ords/login`) |
| After the sign-in the user lands on the requested deep link | **same as the current scheme**: the application's home; deep linking is disabled in every application (CR-03, Phase 04) |
| FIN and INV open without a second sign-in (session sharing) | **PASS** |
| Logout ends the session | browser: **PASS** (sign-in page). Server: **FAIL for every scheme, also the current one**: after the portal's sign-out (`apex_authentication.logout`) the session row stays with the user, and the old cookie with the old session id still opens the portal (DEF-03c-02). Not a property of the switch |
| No CSP event | **PASS** |

**Result:** design D1 holds: one current scheme `ptl-user-login`; every other sign-in method is a scheme in `PTL-MASTER` with `switchInSession`, subscribed by the applications and started from a sign-in button by a redirect to `LOGIN` with the request `APEX_AUTHENTICATION=<scheme name>`. The external provider part follows in T09. The logout defect is fixed independently of the scheme (DEF-03c-02, decision of the project lead in T08).

### AU-S2 - scheme settings at runtime and write-only Web Credentials (T06, Run P4b; decision D-121, accepted by D-123)
**API search (APEX 26.1.5, `describe` of the packages the schema can execute):**
- No supported call changes the **attributes** of an authentication scheme (discovery URL, client id, scope, issuer, SSO URL,
  certificate). `APEX_APPLICATION_ADMIN` has `SET_AUTHENTICATION_SCHEME(p_application_id, p_name)` and
  `GET_AUTHENTICATION_SCHEME`: it makes another existing scheme the **current** one of an application (useful for fallback F1 of
  AU-S1), but does not change attributes. `APEX_APP_SETTING.SET_VALUE` changes application settings, not scheme attributes.
- Substitutions in scheme attributes: the APEX 26.1 inventory says nothing about `&ITEM.` in the Social Sign-In or SAML
  attributes; whether a discovery URL or client id given as `&ITEM.` is resolved can only be shown by starting such a scheme
  against a provider, which is the "used at the next sign-in" part of T09.

**Write-only Web Credential (probe `ZZ_PROBE_CRED`, OAuth2 client credentials, client id and a fake secret, removed):**

| Way to read | Result |
|---|---|
| `APEX_WORKSPACE_CREDENTIALS` (all 22 columns) | neither the secret nor the client id appears; the view has no column for them |
| `APEX_CREDENTIAL.GET_CREDENTIAL_DETAILS` (its record type has `client_id` and `client_secret` fields) | refused: ORA-20987 "Credential is not allowed to be used for this URL endpoint", also after an allowed URL was set |
| `APEX_CREDENTIAL.SET_ALLOWED_URLS` | needs `p_client_secret`; a **wrong** value was accepted, so the call does not check the secret but takes it again: a schema user can **overwrite** a secret (availability), not read it |

**Result:** secrets are write-only (PASS). Runtime change of provider settings without an import: not available through an API
(FAIL unless T09 shows that `&ITEM.` substitution works). Proposed: fallback F2 (D-095) for the provider settings (a setup
script run once by the developer), revisited after T09; secrets only in Web Credentials entered by the project lead; the setup
guide warns that changing allowed URLs replaces the secret.

### AU-S3 - the login name mapped to the portal user (T07, Run P4c; decision D-122, accepted by D-123)
Probe (removed): the current scheme `ptl-user-login` of the master and its three subscribed copies pointed to a `zz` package:
the authentication function matched the login to a `ptl_user` row (user name first, otherwise the e-mail of exactly one user)
and checked the password with `ptl_auth_pkg.authenticate`; the post-authentication procedure called
`apex_custom_auth.set_user(p_user => <matched user name>)` when a switch row said so. Temporary user with a test e-mail.

| Case | APP_USER / PTL_USER_NAME | Tiles (30 expected) | Greeting | FIN page, INV | Page visit under the user | Error log |
|---|---|---|---|---|---|---|
| user name (control) | user name / user name | 30 | the user's name | open, open | yes | no new row |
| **e-mail, post-authentication with `set_user`** | **user name / user name** | **30** | **the user's name** | **open, open** | **yes** | **no new row** |
| e-mail, seam only (no `set_user`) | the e-mail / the e-mail | - | - | refused at sign-in | - | no new row |

**Result: PASS.** The post-authentication step sets `APP_USER` to `ptl_user.user_name` with `apex_custom_auth.set_user`; after it,
every part of the portal and the business applications (tiles, menus, authorization, page visits, logs, shared session) works on
the matched user. The seam alone does not map an e-mail today (`resolve_login_user` only changes the case). Notes for Phase 03e:
`ptl_user.email` has no unique key (a case-insensitive unique key is needed before e-mail matching), and `resolve_login_user` gets
the same mapping as a second line. Today the e-mail as login is refused cleanly; `check_identity.js` proves it and is turned
around in 03e.

### External provider part (T09, Run P6) - BLOCKED, moved to Phase 03e
The project lead answered the test identities LATER in T08 (D-123), so no OIDC provider and no Web Credential `PTL_TEST_OIDC`
exist. AU-S1 with an OIDC scheme, AU-S2 "a changed setting is used at the next sign-in" (including whether `&ITEM.` substitution
in scheme attributes is resolved at sign-in) and AU-S3 with a real e-mail identity are **BLOCKED** and repeated in Phase 03e
(with AU-S4, AU-S5 and AU-S10). The results of T05 to T07 stand: D1 holds (D-120), secrets are write-only and provider settings
follow fallback F2 (D-121), the identity step uses `set_user` in post-authentication (D-122).

### D8 applied (T09, D-123)
`ptl-has-app-access` is evaluated **once per page view** in `PTL-MASTER` and in the subscribed copies of DEMO-FIN and DEMO-INV
(APEXlang `evaluationType: perPageView`; dictionary `caching` = "Once per page view"); `ptl-is-active-user` and `ptl-is-erp-admin`
stay once per session with the reset at sign-in (D-109). The starter (T11) carries the same setting through its subscription.

### Starter authentication shape (T09, decision D-126)
| Part | Shape |
|---|---|
| Current scheme | `ptl-user-login` (own table, workspace session sharing), owned by `PTL-MASTER`, subscribed by the starter and every business application; the starter has no scheme of its own |
| Other sign-in methods (Phase 03e) | schemes in `PTL-MASTER` with switch in session, subscribed by every application and started from a sign-in button (D-120); a starter copy gets them by the subscription refresh of `sync_apps.py` |
| Identity step | post-authentication procedure of each scheme calls a core procedure that maps the identity to one `ptl_user` row and calls `apex_custom_auth.set_user` (D-122); the own-table scheme needs none (the login is the user name); the seam `ptl_session_pkg` stays the only reader |
| Where settings live | provider connection settings: setup script (fallback F2, D-095, D-121); secrets: APEX Web Credentials only (D-088); enabling, order, matching, JIT and group mapping: `ptl_` tables and Admin Console screens (Phase 05) |
| Authorization | `ptl-has-app-access` once per page view, `ptl-is-active-user` once per session (D-123), subscribed from the master |
| Sign-in and sign-out | page `LOGIN` with the two guard processes of D-115; every Sign Out opens `LOGIN` in the current session (D-125) |

## Starter (T10 design and spikes ST-S1 to ST-S3; decision D-128)
**Manifest** `core/apex/ptl-starter/starter-manifest.json` (starter version 1.0.0) says what the core owns inside a business
application; `core/tools/starter_lib.py` reads and rewrites it (used by `new_app.py` and `sync_apps.py`):

| Part | Core-owned | Client-owned |
|---|---|---|
| `application.apx` (blocks inside `app <ALIAS> (`) | logo, navigation, navigation menu and bar settings, user interface, format masks, authentication, authorization, css and js file URLs, `security` (HTTP headers: CSP, permissions policy, COOP, X-Robots-Tag), runtime, `APP_CODE` (subscription; the value stays the client's), `PTL_STARTER_VERSION` | alias, name, `APP_NAME`, the value of `APP_CODE`, the checksum salt (`sessionStateProtection`), any block the starter does not have |
| Whole files | Page 0, `CHANGE_PASSWORD` (9998), `LOGIN` (9999, title `&APP_NAME. - Log In`, so the page is the same in every copy), app items, computations, processes, authentications, authorizations, component settings, the theme | every other page (the starter's `HOME` is a placeholder) |
| Shared files, per named component | list `navigation-bar`, build option `commented-out`, lov `boolean`, breadcrumb `breadcrumb`, page group `administration`, the core static file entries | every other component, for example list `navigation-menu` and build option `ptl-placeholder` of the placeholder pages |
| Static files (cannot be subscribed) | `icons/app-icon-*.png`, `ptl-theme.css`, `ptl-login.<version>.min.css`, the two fonts; copied from the starter, an older version of a versioned file is removed | every other file |

The core components are an **explicit list**, not "every name that starts with `ptl`": a client application may carry `ptl`
components that core tools generated for it (the build option `ptl-placeholder`). The starter is the single reference for the
copied static files; `core/tools/build-assets.sh` refreshes it like the other applications (T11).

**Spikes (Run P7, probes in `build/apex`, removed):** a probe starter was made from DEMO-FIN (client pages removed, alias
`PTL-STARTER`, the portal's `security` block, `PTL_STARTER_VERSION`, the sign-in title from `&APP_NAME.`).
- **ST-S1 PASS:** a copy of DEMO-FIN with planted core drift (old css version, changed Page 0) and planted client changes (a page
  name, a navigation-menu entry) was rewritten: every core file and core block equals the starter, the client fingerprint (24
  items: pages, client components, client values) is unchanged, a second rewrite changes nothing. A rewritten copy without the
  planted client change validated and was imported as 1110: smoke 56 PASS with CSP now on DEMO-FIN; C-04 listed exactly
  `application.apx` and `pages/p09999-login.apx` (both core-owned); DEMO-FIN was imported again from the repository afterwards
  and C-04 compared equal.
- **ST-S2 PASS:** the probe starter imported as 1103 with alias `PTL-STARTER`: no stray application (applications 1100, 1101, 1103,
  1110, 1112), authentication scheme, authorization scheme and the three application items subscribed to 1100 with no refresh
  needed, `ptl-has-app-access` once per page view, no `ptl_app` row. The probe stays imported at 1103 until T11 imports the
  real starter over it (no application is deleted without the project lead).
- **ST-S3 PASS:** an old `ptl-login.1.3.0.min.css` and a stale `ptl-theme.css` were replaced by the starter's files and the
  static file list shows the current version only; a client file and its entry stayed.
No fallback is needed: block-level rewriting works.

**As built (T11, Run P8):** `core/apex/ptl-starter/` (alias `PTL-STARTER`, id base + 3, starter version 1.0.0): made from the
shape of DEMO-FIN without its client pages, with the portal's `security` block, `PTL_STARTER_VERSION`, `APP_CODE` `STARTER`
(no `ptl_app` row, so `ptl-has-app-access` refuses everyone), the sign-in title `&APP_NAME. - Log In`, a plain-text placeholder
`HOME`, the core static files, the guard processes of D-115 and the sign-out of D-125. `install_apex.sh` imports it after the
master; `build-assets.sh` refreshes its static files. Test `tools/test/check_starter.js`.

## As built (T21, 2026-12-05)
| Area | Delivered | Decisions | Tests |
|---|---|---|---|
| C2 / D9 session fixation | guard on the sign-in page of every application (`ptl_session_pkg.end_signed_in_session`, two processes) | D-115, D-116 | `check_access.js` switch, stale form, every earlier id (Run P2b) |
| DEF-03c-02 sign-out | every Sign Out opens `LOGIN` in the current session (`page: LOGIN`, `ptl_session_pkg.get_sign_out_url`), the guard deletes the session | D-125 | `check_access.js` part 5, smoke (Run P5b) |
| D8 authorization caching | `ptl-has-app-access` once per page view; the others per session with the reset at sign-in | D-119, D-123 | `measure_authz.js --revoke` (Runs P3, P6) |
| Spikes AU-S1 to AU-S3 | D1 holds; secrets write-only, provider settings by setup script (F2); identity step with `set_user`; external part BLOCKED, moved to 03e | D-120 to D-122, D-126 | Runs P4 to P4c, P6 |
| Starter | `core/apex/ptl-starter/` (PTL-STARTER, base + 3, version 1.0.0), `starter-manifest.json`, `core/tools/starter_lib.py`; imported by `install_apex.sh`, refreshed by `build-assets.sh` | D-128 | `check_starter.js` (Runs P7, P8) |
| new_app.py | business application from the starter: checks, new salt, `ptl-app.json`, validation, `--import`, `--register` (insert only) | D-128 | `core/tools/test/test_new_app.py` (Run P9) |
| sync_apps.py and C-04 | `--check`, `--apply`, `--c04-globs`; client fingerprint guard; default C-04 allow-list stays empty | D-129 | `core/tools/test/test_sync_apps.py`, C-04 on exports (Run P10) |
| Demo applications | DEMO-FIN and DEMO-INV rebuilt as starter copies; they now send the security headers | D-128 | suite R (Run P11) |
| Upgrade runner | code re-applied after a rollback, `ROLLED_BACK` rows, deployment order (DEF-03c-01) | D-117 | `check_upgrade_core.sh` 14, `check_upgrade_classify.py`; 03b IV tests updated (DEF-03c-03) |

Moved out of 03c by D-127: feature switches, hooks and check C-08 (tasks T15 to T20) to Phase 05.

## Exit criteria
| Criterion | State |
|---|---|
| C2 closed: a second sign-in gets a new session id and no state of the earlier user | automated PASS (Run P2b, P11); browser check by the project lead in T23 |
| Sign-out ends the session on the server in every application | automated PASS (Run P5b, P11); browser check in T23 |
| D8 decided and applied | PASS (D-123, Run P6) |
| Spikes AU-S1 to AU-S3 recorded (PASS, fallback or BLOCKED) | PASS (Runs P4 to P6) |
| A business application made from the starter signs in and is kept in sync by `sync_apps.py` without a client page changing | PASS (DEMO-FIN and DEMO-INV, Runs P9 to P11) |
| Every test of the test plan passed; suite R | PASS (Run P18, 2026-12-05) |
| README complete; review checklist | PASS (T21; `review-checklist.md`, T22) |
| Review and browser check by the project lead, merge | T23 |

## Open items for later phases
- **Phase 04** (next, D-127): the application menu shell is built into the starter (Page 0 shell region) and reaches DEMO-FIN and
  DEMO-INV with `sync_apps.py --apply`; deep linking after sign-in (CR-03, D-118); the reserved "Theme and mode" entry (CR-02).
- **Phase 05:** feature switches including `THEME_SWITCHER`, hooks with their four points, check C-08 (03c tasks T15 to T20, kept
  there as the plan), the Admin Console screens that switch them; the screens for authentication settings (F2 setup script for the
  provider connection settings, D-121).
- **Phase 03d:** condition C1 (guard of `restore_client_data.py`), client configuration services.
- **Phase 03e:** the external provider part of AU-S1 to AU-S3 (BLOCKED in 03c), AU-S4 to AU-S10, the test identities (one stop);
  a unique e-mail key on `ptl_user` before e-mail matching (D-122); the provider's own sign-out on top of D-125 (AU-S10).
- **Phase 08:** the residual of D-116 (a session left without its cookie after Back to `login?session=0` until the idle timeout).
- Known: the demo home pages keep their Phase 03 static HTML content (client pages, not core).

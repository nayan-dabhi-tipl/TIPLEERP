# Phase 03c - Extensibility (starter application, hooks, feature switches)

| Item | Value |
|---|---|
| Status | **IN PROGRESS** since 2026-12-04 (task list written; branch `phase-03c` from `main` after the CR-01 merge; approved order D-093) |
| Requirements | D-089 (hooks), D-090 (starter application), D-091 (feature switches), spikes AU-S1 to AU-S3 of D-088 |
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

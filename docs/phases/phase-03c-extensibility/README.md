# Phase 03c - Extensibility (starter application, hooks, feature switches)

| Item | Value |
|---|---|
| Status | **IN PROGRESS** since 2026-12-04 (task list written; branch `phase-03c` from `main` after the CR-01 merge; approved order D-093) |
| Requirements | D-089 (hooks), D-090 (starter application), D-091 (feature switches), spikes AU-S1 to AU-S3 of D-088 |
| Plan | `docs/phases/phase-03b-productization/README.md` sections 8, 9, 10, 7.6 |

Scope and design are in the Phase 03b README. The task list is `tasks.md` (T01 to T23, written 2026-12-04). The project lead is stopped only twice: **T08** (one batch: the free test identities of `test-identities.md` for 03c and 03e, the browser check of the session fix, the D8 and spike decisions) and **T23** (final browser check and review).

## Carried over from Phase 03b (review conditions, 2026-12-04; tasks T02, T03, T04, T08)
- **C2 (D9): session fixation.** DEF-03b-01 showed that signing in again keeps the same APEX session id. Evaluate the options of APEX 26.1 (new session at sign-in, rotation of the session id, session state clearing) and fix it, or move it to the security phase (Phase 08) with the project lead's decision. Test: extend `tools/test/check_access.js` (the switch-user checks) so that the session id changes at sign-in. Also decide doubt D8 there (authorization results per session or per request).

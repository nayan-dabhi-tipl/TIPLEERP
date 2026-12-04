# Phase 03c - Extensibility (starter application, hooks, feature switches)

| Item | Value |
|---|---|
| Status | **PLANNED** (approved order D-093; starts after Phase 03b and CR-01) |
| Requirements | D-089 (hooks), D-090 (starter application), D-091 (feature switches), spikes AU-S1 to AU-S3 of D-088 |
| Plan | `docs/phases/phase-03b-productization/README.md` sections 8, 9, 10, 7.6 |

Scope and design are in the Phase 03b README. The full task list `tasks.md` of this phase is written when Phase 03b closes (the first `/next-step` of this phase does that).
Only the task that needs the project lead early is written now, so that it can be done in parallel with Phase 03b: **T01, create the free test identities** (`test-identities.md`).

## Carried over from Phase 03b (review conditions, 2026-12-04)
- **C2 (D9): session fixation.** DEF-03b-01 showed that signing in again keeps the same APEX session id. Evaluate the options of APEX 26.1 (new session at sign-in, rotation of the session id, session state clearing) and fix it, or move it to the security phase (Phase 08) with the project lead's decision. Test: extend `tools/test/check_access.js` (the switch-user checks) so that the session id changes at sign-in. Also decide doubt D8 there (authorization results per session or per request).

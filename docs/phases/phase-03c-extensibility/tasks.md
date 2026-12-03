# Phase 03c - Task list (first task only; the rest is written when Phase 03b closes)

Rules, status values and the runner are the same as in `docs/phases/phase-03b-productization/tasks.md`.

## Tasks

### T01 - Create the free test identities for the authentication spikes (the project lead)
- **Type:** STOP-USER
- **Status:** PENDING
- **Goal:** TIPL-owned test identity providers exist, with fake users and no client data, so that spikes AU-S4 to AU-S9 and Phase 03e can be tested (D-096). Can be done at any time before the authentication spikes; it does not block Phase 03b.
- **Touches:** nothing in the repository; the project lead's accounts. The list of non-secret values is written to `docs/phases/phase-03c-extensibility/test-identities-result.md` by Claude Code from the answers (never secrets).
- **Do:**
  - **Print the instructions of `test-identities.md` (all sections) with the result template and STOP.** Summary of what must exist: (1) a Microsoft Entra tenant with an app registration and 2 test users, (2) a Google Cloud OAuth client with 2 test users, (3) a generic OpenID Connect provider (Okta, Auth0 or Keycloak) with an application, a groups claim and 2 users, (4) a SAML test application at the same provider, (5) optional: an LDAP test server reachable from the Autonomous Database (usually blocked; then LDAP is tested only through a broker), (6) one throw-away database account for the database-accounts method, (7) the APEX Web Credentials that hold the client secrets, entered by the project lead himself.
- **Test / pass rule:** the project lead returns the filled result template (non-secret values only); each provider's discovery URL or metadata URL answers in a browser; Claude Code records them in `test-identities-result.md` and marks missing items BLOCKED (the corresponding spike then uses its fallback).
- **Undo:** nothing to undo; accounts can be deleted by the project lead.
- **Docs:** `test-identities-result.md`, work log.

# Phase 03c - Morning checklist for the project lead (overnight run of 2026-12-05)

## Summary
- **Run:** 03:47 to 11:30 IST. Work stopped after T09 by the 09:30 time rule. Between about 04:40 and 11:05 nothing ran (the T09 test batch started only at 11:05); the cause is not known (the session was idle, no error). So only three tasks were done instead of the planned run into T10 and beyond.
- **Done (one local commit each, nothing pushed):** T08 (your answers recorded, task T08a added), **T08a** (DEF-03c-02 fixed: sign-out now ends the server session), **T09** (external spike part BLOCKED and moved to 03e, D8 applied, starter shape written).
- **Failed:** none. **Blocked tasks:** none. (The external provider part of T09 is BLOCKED by your answer "LATER"; it is recorded and moved to Phase 03e, it is not a failed task.)
- **Next task:** T10 (starter design and spikes ST-S1 to ST-S3). Type `/next-step`.
- **Half done:** nothing in the repository. Planning note for T10 only (not committed): core ownership can be decided per named top-level component (`ptl`/`PTL` prefix, D-087) plus a few named Universal Theme items. The sign-in page title can use `&APP_NAME.` so the page is identical in every copy. Then `LOGIN`, `CHANGE_PASSWORD` and Page 0 become whole core-owned files.
- **Database state:** 0 `ZZ` users, 0 `zz` objects, 0 invalid objects; counts equal around every test (only 2 runner rows in `ptl_install_version` from the T08a package); no test process left running.

## PROPOSED (overnight) decisions to review - all ACCEPTED by the project lead on 2026-12-05 (morning review)
| Id | Decision | Task |
|---|---|---|
| D-124 | DEF-03c-02 fix placed as T08a, directly after T08 (alternative T21a) | T08 |
| D-125 | Sign-out goes through the sign-in page guard: every Sign Out opens `LOGIN` in the current session and the guard of D-115 deletes the session (`&LOGOUT_URL.` / `apex_authentication.logout` is no longer used: it left the session on the server) | T08a |
| D-126 | Starter authentication shape: no scheme of its own, subscribes to the master's schemes; identity step in post-authentication; provider settings F2; has-app-access once per page view | T09 |

## Browser checks for the project lead (do them with T23; checks 1 and 2 not done yet, 2026-12-05 morning)
1. **Session fix (T08 B, deferred by D-123):** Chrome Incognito; sign in as RAHUL, open a FIN page; Back to the sign-in page; sign in as PRIYA: the session number in the address bar is different, the page shows PRIYA's tiles and history only; paste the old address (RAHUL's session number): the sign-in page appears; FIN opens or is refused exactly as PRIYA's roles allow. F12 console clean.
2. **Sign-out (T08a, DEF-03c-02):** signed in as RAHUL, open a FIN page, copy the address; Sign Out (user menu): the sign-in page appears; paste the copied address: the sign-in page appears again (not the FIN page). Same from the portal's user menu.
3. **D8 (T09):** SKIPPED by the project lead (2026-12-05 morning review; covered by `measure_authz.js --revoke`). Was optional: While RAHUL is signed in to FIN, remove his FIN role in SQLcl. The next FIN page is refused straight away, with no new sign-in. Put the role back afterwards.

## Steps skipped (permission or not allowed without asking)
None.

## Half done
None in the repository (see Summary).

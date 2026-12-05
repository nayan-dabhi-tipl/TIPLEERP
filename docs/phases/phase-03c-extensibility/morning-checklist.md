# Phase 03c - Morning checklist for the project lead (overnight run of 2026-12-05)

## Summary
_Written at the end of the overnight run._

## PROPOSED (overnight) decisions to review
| Id | Decision | Task |
|---|---|---|
| D-124 | DEF-03c-02 fix placed as T08a, directly after T08 (alternative T21a) | T08 |
| D-126 | Starter authentication shape: no scheme of its own, subscribes to the master's schemes; identity step in post-authentication; settings F2; has-app-access per page view | T09 |
| D-125 | Sign-out goes through the sign-in page guard: every Sign Out opens `LOGIN` in the current session, the guard deletes the session (`&LOGOUT_URL.` no longer used) | T08a |

## Browser checks for the project lead (do them with T23)
1. **Session fix (T08 B, deferred by D-123):** Chrome Incognito; sign in as RAHUL, open a FIN page; Back to the sign-in page; sign in as PRIYA: the session number in the address bar is different, the page shows PRIYA's tiles and history only; paste the old address (RAHUL's session number): the sign-in page appears; FIN opens or is refused exactly as PRIYA's roles allow. F12 console clean.
2. **Sign-out (T08a, DEF-03c-02):** signed in as RAHUL, open a FIN page, copy the address; Sign Out (user menu): the sign-in page appears; paste the copied address: the sign-in page appears again (not the FIN page). Same from the portal's user menu.

## Steps skipped (permission or not allowed without asking)
_None so far._

## Half done
_None so far._

# Demo ready - Defects

Written by `/next-step` when a task fails twice (cause and proposed fix), or when a problem outside a task's scope is found.

| Id | Task | Found | Cause | Proposed fix | Status |
|---|---|---|---|---|---|
| DEF-demo-01 | T08 (from T02) | 2026-12-05, full suite R step `new_app` | T02 added the core list `ptl-app-menu` after the client list `navigation-menu` in the starter's `lists.apx`; a sync writes core components first, so a sync of a fresh copy reordered the file ("a sync of the fresh copy changes nothing" FAIL). The shorter suite runs of T02 to T06 did not include the `new_app` step, so it was found only by the full run. DEMO-FIN/INV were not affected (already in the synced order). | Store the starter's `lists.apx` in the normalised order (core components first), as for `static-files.apx` in 03c T11; re-import the starter; rerun `new_app`, `sync_check`, `starter`, `check_core`. Lesson: a change of a starter core component runs the `new_app` step too. | FIXED (Run D7) |

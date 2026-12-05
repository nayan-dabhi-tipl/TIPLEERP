# Demo ready - client demo in 2 days (Phase 04 lite, coming soon, client lists, demo settings)

| Item | Value |
|---|---|
| Status | **IN PROGRESS** since 2026-12-05 (D-130) |
| Goal | A client demo: every demo user signs in to the portal, sees exactly their applications, opens each one in a common in-app shell, sees the application's menu and a "Coming soon" page for every screen that is not built yet |
| Branch | `demo-ready` (made from `phase-03c`); `main` receives 03c and the demo in one merge after the project lead's final browser test |
| Task list | `tasks.md` (T01 to T14; the same runner rules as every phase); stops: **T09** (the client lists) and **T14** (final combined browser test and merge) |
| Scope | Phase 04 lite (header, All apps, user menu with sign-out, the application's own menu on the left, breadcrumb, skip link, one h1), Coming soon page, standard menu set and app home cards, loader of the client lists (`apps.csv`, `users.csv`), dry run with the 30 sample applications, demo settings (debugging off, no developer toolbar, friendly error page) |
| Not in scope | the customize dialog and the Top / Left / Right switch (full Phase 04 after the demo), feature switches and hooks (Phase 05, D-127), the real business screens |

Design notes and results are added by the tasks (sections "Shell", "Coming soon", "Loader", "Dry run", "Demo settings").

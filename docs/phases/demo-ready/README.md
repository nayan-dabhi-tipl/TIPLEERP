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

## Shell (T02, decision D-131) - "Phase 04 lite"
| Part | How |
|---|---|
| Header | logo area `&PTL_APP_HEADER_HTML!RAW.`: the company brand of `ptl_portal_pkg.get_header_html` (logo or badge and name from the database) and the application name of `ptl_app` (`ptl_shell_pkg.get_app_header_html`, escaped); master computation, subscribed |
| All apps | navigation bar entry, URL `&PTL_PORTAL_URL.` = `ptl_shell_pkg.get_portal_url` (portal home in the current session) |
| User menu | navigation bar entry with Sign Out (`page: LOGIN`, D-125) |
| Left menu | dynamic list `ptl-app-menu` of the master (subscribed) on the view `ptl_app_menu_list_v`: Home, the categories, the menu entries the user may see; side navigation, expanded on a desktop (template options without `#DEFAULT#`, which holds "collapsed by default"), collapsed behind its button on a phone |
| Breadcrumb | Page 0 region in the breadcrumb bar: `ptl_shell_pkg.render_breadcrumb`, Home (portal) > Application (home) > Page, Universal Theme breadcrumb classes, no heading |
| One h1, skip link | the content region of a page is the only h1; the skip link of Universal Theme moves the focus to the title bar in front of the content (header and menu bypassed) |
| Phone | below 640 px the company name is hidden (badge and application name stay); below 480 px the navigation bar labels stay for screen readers (visually hidden) |
| Not yet | global search inside an application (the search of the portal works; the in-app search comes with Phase 04), the customize dialog and the Top / Left / Right switch |
Test: `tools/test/check_app_shell.js`; Lighthouse on an application page (A11y and BP judged; SEO recorded: meta tags exist only for public pages and the applications send noindex).

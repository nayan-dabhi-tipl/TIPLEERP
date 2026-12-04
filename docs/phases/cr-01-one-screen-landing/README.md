# CR-01 - Landing page fits one screen

| Item | Value |
|---|---|
| Status | **PLANNED, task list written 2026-12-04** (decision D-100 of 2026-12-03; starts after Phase 03b, before Phase 03c). Run by `/next-step` from the task list `tasks.md`; branch `cr-01` |
| Request | `docs/change-requests.md` CR-01: the manager finds that the portal landing page scrolls too much |
| Requirements touched | FR-09 (greeting and counts), FR-10 (applications strip), FR-12 (Menus panel), FR-13 and FR-14 (Quick access): layout only, no function changes |
| Decision | D-100: 1366x768 laptop (viewport about 650 px high) and 1920x1080 show the landing page with **no page scroll**; compact top band; Quick access and Menus scroll inside their own areas; phone and stacked layout (below 961 px wide) unchanged |
| Not changed | database tables, client data, business applications, sign-in pages, the data and text of any region, parameters (`RECENT_PAGE_COUNT` stays 7) |

## Objectives
1. No page scroll in fit mode (`min-width: 961px` and `min-height: 600px`) for every user type, with and without history (matrix of nine viewports including the real-laptop sizes 1366x620, 1536x730 and 1280x600, three users).
2. The two areas that can be longer than the screen scroll by themselves, with the keyboard and with the mouse wheel.
3. No quality regression: axe 0 violations, CSP clean, no console error, Lighthouse Accessibility 100, Best Practices 100, SEO 63 (only `is-crawlable`).
4. The layout falls back to the normal scrolling page at 200% zoom, narrow windows and phones (reflow, WCAG 1.4.10).

## Design
Written in task T02 (budget, grid, media query, scroll areas, markup attributes).

## As built
Written in task T10 with the measured numbers of Run C1.

## Exit criteria
- [ ] Overflow 0 at 1366x650, 1366x768, 1366x620, 1440x780, 1440x900, 1536x730, 1280x600 (or the rule decided in T02), 1920x950, 1920x1080 for RAHUL, PRIYA, AMIT with and without history (T07)
- [ ] 360, 400 and 768 px wide: numbers equal the baseline of Run C0; 1024x768: no page scroll (T07)
- [ ] axe 0, CSP clean, Lighthouse Accessibility 100 and Best Practices 100 (T08)
- [ ] Regression suite R PASS, counts equal (T09, T11)
- [ ] Documents updated (T10); review checklist ready (T11)
- [ ] The project lead's browser check in real Chrome and the review (T12)

## Files
`tasks.md` (the runner reads it), `defects.md`, `test-results.md` (runs C0 to C5), `review-checklist.md` (written in T11).

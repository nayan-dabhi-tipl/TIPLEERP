# 00 - Project overview

## Purpose

> **Mapping note (Phase 03b, D-072):** the module key was `dcm` and is now `ptl` (objects `dcm_*` became `ptl_*`, applications `DCM-MASTER` and `DCM-PORTAL` became `PTL-MASTER` and `PTL-PORTAL`, the demo applications became `DEMO-<CODE>`). The client's own objects keep the client prefix (`dcm_`). Older documents and the decision log keep the old names as history.


DCM Shriram runs about 30 Oracle APEX business applications (finance, purchase, stores, sugar, chlor-vinyl,
logistics and others). Users hold access to different sets of applications: 5, 10, 20 or all 30.
If every menu of every application were shown together, a user with 10 applications of 10 menus each would see
100 mixed menus and not know which belongs where.

The portal solves this:

1. After login, the user lands on one page that shows only the applications they may open.
2. Hovering an application shows its menus, grouped by category, on the same page.
3. Quick access shows the page they worked on last, their recent pages and their most used applications.
4. Opening a menu takes the user into that application, which shows only its own menus.
5. The first time a user enters an application, they choose where the menu sits (top, left or right) and how it
   looks (icon and label, label only, icon only). The choice is remembered.
6. An administrator can change every colour of the portal and upload the company logo, which then shows on every
   page of every application.
7. On phones every page fits the screen and reports turn into cards instead of wide tables.

## Specification

The client approved the clickable HTML wireframe kept in
[reference/wireframe-dcm-erp-landing.html](reference/wireframe-dcm-erp-landing.html).
The APEX build reproduces every feature of it. [05-functional-spec.md](05-functional-spec.md) lists them with ids.
The sample page content inside the wireframe (tables, forms, KPI tiles) only illustrates the shell; the real
business pages of each application are outside the portal scope unless the phase plan says otherwise.

## Scope

In scope: portal application, master (template) application, the shared menu and theme behaviour inside every
business application, access control, activity tracking, theme and branding administration, responsive layout,
creation of the 30 application shells, documentation and tests.

Out of scope until agreed separately: business screens and business data of each of the 30 applications,
data migration from older systems, integrations with external systems.

## Environment

| Item | Value |
|---|---|
| Oracle APEX | 26.1.5 |
| Database | Oracle Autonomous Database (ap-mumbai-1), cloud wallet connection, Oracle Database 19c Enterprise Edition 19.33.0.1.0 (D-013) |
| Workspace / schema | TIPLERP / WKSP_TIPLERP |
| Development tools | VS Code with Oracle SQL Developer extension (includes SQLcl), APEXlang, Oracle SQL Developer desktop |
| Source control | Git repository with the layout described in the README |

## Ways of working

- Phase by phase, as described in [01-phase-plan.md](01-phase-plan.md). A phase closes only when its tests pass.
- All artefacts in English.
- All code follows [03-coding-standards.md](03-coding-standards.md).
- Every change is recorded in [work-log.md](work-log.md); every decision in [decision-log.md](decision-log.md).

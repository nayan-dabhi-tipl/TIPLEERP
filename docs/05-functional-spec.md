# 05 - Functional specification

Source: the approved wireframe [reference/wireframe-dcm-erp-landing.html](reference/wireframe-dcm-erp-landing.html).
Every feature below exists in the wireframe and must behave the same way in Oracle APEX.
The **Phase** column says where it is built; the **Data / API** column names the database objects that support it.

## Access and login

> **Mapping note (Phase 03b, D-072):** the module key was `dcm` and is now `ptl` (objects `dcm_*` became `ptl_*`, applications `DCM-MASTER` and `DCM-PORTAL` became `PTL-MASTER` and `PTL-PORTAL`, the demo applications became `DEMO-<CODE>`). The client's own objects keep the client prefix (`dcm_`). Older documents and the decision log keep the old names as history.


| Id | Requirement | Phase | Data / API |
|---|---|---|---|
| FR-01 | One login opens every application the user is allowed to use, without logging in again. | 02 | APEX session sharing |
| FR-02 | A user sees only the applications granted to them through their roles. | 01, 03 | `ptl_user`, `ptl_role`, `ptl_role_app`, `get_user_apps_json` |
| FR-03 | Opening an application that is not granted (for example by typing its URL) is refused. | 02 | `has_app_access` in the authorization scheme |

## Header (every page of every application)

| Id | Requirement | Phase | Data / API |
|---|---|---|---|
| FR-04 | The client logo and company name show at the left of the header on every page. When no logo is uploaded, a text badge with the short name shows instead. Both come from the database. | 02, 05 | `ptl_brand_asset`, `COMPANY_NAME`, `COMPANY_SHORT_NAME`, `get_branding_json` |
| FR-05 | A search box finds any menu across all of the user's applications; results show menu, application and category; Enter opens the first result. | 03 | `get_user_apps_json` |
| FR-06 | A theme button opens the theme customizer (administrators only). | 05 | role `ERP_ADMIN` |
| FR-07 | A notifications button is present (behaviour to be defined). | 03 | - |
| FR-08 | The user menu shows name, designation and unit, and offers Theme customizer, Reset menu preferences and Sign out. | 03 | `get_user_profile_json`, `reset_menu_pref` |

## Landing page

| Id | Requirement | Phase | Data / API |
|---|---|---|---|
| FR-09 | Greeting by time of day with the user's first name, designation and unit; counts of applications, menus available and recent pages. *Layout in the fit mode: see "Layout note CR-01".* | 03 | `get_user_profile_json`, `get_user_apps_json`, `get_recent_pages_json` |
| FR-10 | "My applications" strip under the header: one tile per granted application (icon, name, menu count), horizontal scroll with snap, previous/next arrow buttons that disable at the ends, arrow keys work, "N of 30 applications assigned to you". *Layout in the fit mode: see "Layout note CR-01".* | 03 | `get_user_apps_json` |
| FR-11 | Hovering (desktop), focusing (keyboard) or tapping (touch) a tile shows that application's menus in the menu panel without leaving the page. The selected tile is highlighted. | 03 | client side, from the same json |
| FR-12 | Menu panel: application icon, name, description, number of menus and categories, a filter box for this application's menus, an "Open app" button, and the menus grouped by category with an icon each. Clicking a menu opens that page in the application. *Layout in the fit mode: see "Layout note CR-01".* | 03 | `ptl_menu`, `ptl_menu_category` |
| FR-13 | Quick access, "Continue where you left off": the last page opened, its application and category, how long ago, and a Resume button. *Layout in the fit mode: see "Layout note CR-01".* | 03 | `get_recent_pages_json` |
| FR-14 | Quick access, "Recent pages": the next recent pages with application and relative time; click to open. *Layout in the fit mode: see "Layout note CR-01".* | 03 | `get_recent_pages_json`, `RECENT_PAGE_COUNT` |
| FR-15 | Quick access, "Most used applications": top applications with visit count and a bar; click selects it in the strip. | 03 | `get_most_used_apps_json`, `MOST_USED_APP_COUNT`, `MOST_USED_DAYS` |
| FR-16 | On first load the menu panel shows the application of the last page opened, or the first application. | 03 | - |

## Inside an application

| Id | Requirement | Phase | Data / API |
|---|---|---|---|
| FR-17 | Opening a menu from the landing page, Quick access or search opens that page of that application. | 03, 04 | `apex_app_alias`, `apex_page_alias` |
| FR-18 | The first time a user enters an application they have no layout for, a dialog asks: menu position (Top, Left, Right, each with a small picture), item style (Icon + label, Label only, Icon only), a live preview, and "Use this setting for all my applications" (checked by default). Buttons: "Skip, use default (Top)" and "Apply and open". | 04 | `get_menu_pref_json`, `save_menu_pref` |
| FR-19 | A "Customize menu" button in the application header reopens the same dialog at any time. | 04 | `save_menu_pref` |
| FR-20 | The application menu shows only that application's menus: a Dashboard entry, then each category. Top: a bar with category dropdowns. Left or Right: a sidebar with category headings. Icon only: a 72 px rail with a tooltip per item; in the top bar dropdown items keep their labels. Label only: no icons. | 04 | `ptl_menu` |
| FR-21 | An application switcher in the header lists the user's other applications. | 04 | `get_user_apps_json` |
| FR-22 | An "All apps" button returns to the landing page with this application selected. | 04 | - |
| FR-23 | Breadcrumb: Home > Application > Category > Page. | 04 | `ptl_menu` |
| FR-24 | Every application has a Dashboard page as its home page. | 07 | `home_page_alias` |
| FR-25 | Every page a user opens is recorded for Recent pages and Most used. | 02 | `log_page_visit` |

## Theme and branding (administrators)

| Id | Requirement | Phase | Data / API |
|---|---|---|---|
| FR-26 | The theme customizer lists 26 colours in 7 groups (Header and logo, Buttons, Text and links, Backgrounds, Menu and icons, Continue card, Status colours). Each has a colour picker and a hex box; every change shows live. | 05 | `ptl_theme_token`, `get_theme_tokens_json`, `get_theme_css` |
| FR-27 | Presets: DCM Shriram website (default), DCM blue header, White header, Agri green, Corporate grey, Night. | 05 | preset values in the page |
| FR-28 | Each text colour shows its contrast ratio against its background and is flagged when below 4.5:1. | 05 | client side |
| FR-29 | Option to show every application icon in one colour. | 05 | `APP_ICON_SINGLE_COLOUR` |
| FR-30 | Buttons: Save theme (applies to all users), Cancel (undo unsaved changes), Reset to DCM default, Copy CSS. | 05 | `save_theme_tokens`, `reset_theme` |
| FR-31 | Logo and company: upload PNG, SVG, JPG or WebP up to the configured size, remove logo, company name, short name, "show logo on a white plate". | 05 | `save_brand_asset`, `LOGO_MAX_SIZE_KB`, `ptl_config_pkg.set_value` |

## Responsive behaviour

| Id | Requirement | Phase | Data / API |
|---|---|---|---|
| FR-32 | No page scrolls sideways at 360 px width. | 06 | - |
| FR-33 | Phone header: logo badge, compact buttons, search behind an icon that opens a full-width search bar; app switcher and user menu open full width. | 06 | - |
| FR-34 | Phone menus: the top bar is a swipeable strip whose dropdowns open full width; left/right menus become a collapsible "Menu" block; icon-only shows a wrapping row of icons. | 06 | - |
| FR-35 | Below 640 px every report turns into cards: first column as the card title, then label and value pairs; action buttons inside the card. | 06 | `report-cards.css` |
| FR-36 | KPI tiles show two per row on phones; filters take the full width. | 06 | - |

## Layout note CR-01 (2026-12-04)
Change request CR-01 (decision D-100, design D-111) changes the **layout** of the landing page for windows that are at least 961 px wide and 600 px high ("fit mode"); no function of FR-09 to FR-15 changes. The page does not scroll: the greeting with its counts is one row (FR-09), the applications strip is lower (FR-10), and Quick access (FR-13, FR-14) and the Menus panel (FR-12) scroll inside their own areas, which can be reached with the keyboard. Below 961 px wide or 600 px high the layout is the one of the approved wireframe (`reference/wireframe-dcm-erp-landing.html`), which stays the visual reference there. Details: `phases/cr-01-one-screen-landing/README.md`.

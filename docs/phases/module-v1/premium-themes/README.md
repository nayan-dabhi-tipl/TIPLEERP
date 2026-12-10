# Premium themes and design profiles (module-v2 PART B)

Written for: the TIPL developers and administrators who maintain the module, and for the project lead's review.

## 1. What was built

Two new core themes, **Advance** (`ADVANCE`) and **Liquid Glass** (`LIQUID_GLASS`), each in Light and Dark, built on a
reusable **design profile** mechanism. The seven existing themes (DCM, Original wireframe, Midnight Indigo, Mocha
Mousse, Crimson Charcoal, Navy Gold, Olive Sage) keep the profile CLASSIC and look exactly as before (proof in section 7).
Decisions: D-155 (design profile), D-156 (Advance), D-157 (Liquid Glass), all PROPOSED (autonomous).

## 2. The profile mechanism

| Layer | Object | What it holds |
|---|---|---|
| Profile | `ptl_design_profile` (class R, upgrade 0010) | code, name, surface (SOLID, GLASS), header (CLASSIC, FLOATING), navigation (ATTACHED, FLOATING), control shape (ROUNDED, CAPSULE), dialog (CLASSIC, WINDOW, SHEET), toast (CLASSIC, TOP_RIGHT, TOP_CENTER) |
| Theme | `ptl_theme.design_profile_code` (null = CLASSIC) | which profile a theme uses |
| Token catalogue | `ptl_design_token` (class R, 34 rows) | code, name, group, CSS variable `--ptl-d-*`, value type (COLOR, LENGTH, NUMBER, SHADOW, FILTER, GRADIENT, DURATION, EASING, FONT) |
| Token values | `ptl_theme_design_token` (class K) | one value per theme variant and token; check constraint refuses `;{}<>`, `url(`, `expression`, `@import`, comments, `javascript` |
| Validation | `ptl_theme_pkg.is_valid_design_value(type, value)` | per-type pattern; an invalid stored value is logged and left out of the style sheet |
| Style sheet | `ptl_theme_pkg` (process `PTL_THEME_CSS`) | each variant block also writes `--ptl-profile`, `--ptl-p-surface/header/nav/shape/dialog/toast` and the `--ptl-d-*` tokens |
| Boot | `ptl-theme-boot.<v>.min.js` in `<head>` (application `faviconHtml`) | copies the profile values to `data-ptl-profile`, `data-ptl-surface`, `data-ptl-header`, `data-ptl-nav`, `data-ptl-shape`, `data-ptl-dialog`, `data-ptl-toast` on `<html>` before the first paint; `window.ptlThemeBoot.syncProfile()` after a switch |
| Look | `ptl-design.<v>.min.css` | every rule is keyed on those attributes; CLASSIC has no rule |

A new profile is a new row in `ptl_design_profile`, its tokens in `ptl_theme_design_token` and (only for a new code
value such as a third dialog style) new rules in `ptl-design.css`. Themes, profiles and tokens are data; the generator
`core/tools/premium_themes.py sql` writes the merge rows of upgrade 0010 from `core/tools/premium_themes.json`.

### Surfaces covered

Sign-in, landing (floating header, search pill with the "/" hint, avatar ring, tiles, Continue card, popovers),
application shell (floating header and navigation, the Phase 04 application menu in every position and style, breadcrumb),
buttons (hot = accent gradient with glow in Advance, solid accent in Liquid Glass; primary, success, warning and danger
keep their colour), fields, switches, checkbox and radio, LOV and date picker, reports and grids (muted upper-case
headers, pill pagination), tabs (segmented control in CAPSULE), menus and popovers, dialogs (WINDOW buttons in Advance,
SHEET grabber in Liquid Glass), toasts (top right, top centre), the theme switcher dialog and the Admin Console.

### Blur budget and fallbacks

- Blur (`backdrop-filter`) only on the header, the navigation or application menu, the three landing panels, dialogs
  and popovers: at most 6 blurred layers on any page. Regions and cards are translucent without blur.
- No `backdrop-filter` support (`@supports not`): the glass variables fall back to the solid surface colours.
- `prefers-reduced-transparency: reduce`: solid surfaces, no blur.
- `prefers-reduced-motion: reduce`: no motion (duration 0, no lift, no press scale).
- Text contrast is computed on the worst glass position (section 6).

## 3. Design tokens with values

| Token | CSS variable | Type | Advance Dark | Advance Light | Liquid Glass Dark | Liquid Glass Light |
|---|---|---|---|---|---|---|
| SURFACE_GLASS | --ptl-d-glass | COLOR | rgba(28,30,36,0.55) | rgba(255,255,255,0.65) | rgba(40,44,56,0.35) | rgba(255,255,255,0.45) |
| SURFACE_NESTED | --ptl-d-glass2 | COLOR | rgba(255,255,255,0.04) | rgba(255,255,255,0.55) | rgba(255,255,255,0.06) | rgba(255,255,255,0.40) |
| SURFACE_BORDER | --ptl-d-edge | COLOR | rgba(255,255,255,0.08) | rgba(0,0,0,0.06) | rgba(255,255,255,0.14) | rgba(255,255,255,0.60) |
| SURFACE_HIGHLIGHT | --ptl-d-hi | COLOR | rgba(255,255,255,0.06) | rgba(255,255,255,0.80) | rgba(255,255,255,0.18) | rgba(255,255,255,0.90) |
| SPECULAR_TOP | --ptl-d-spec1 | COLOR | rgba(255,255,255,0.08) | rgba(0,0,0,0.06) | rgba(255,255,255,0.45) | rgba(255,255,255,0.90) |
| SPECULAR_BOTTOM | --ptl-d-spec2 | COLOR | rgba(255,255,255,0.08) | rgba(0,0,0,0.06) | rgba(255,255,255,0.05) | rgba(255,255,255,0.20) |
| BACKDROP_FILTER | --ptl-d-filter | FILTER | blur(24px) saturate(160%) | blur(24px) saturate(180%) | blur(20px) saturate(180%) brightness(1.05) | blur(20px) saturate(180%) |
| PAGE_BACKDROP | --ptl-d-backdrop | GRADIENT | radial-gradient(60% 52% at 88% 6%, rgba(255,69,58,0.2) 0%, rgba(255,69,58,0) 70%), radial-gradient(40% 36% at 72% 30%, rgba(255,159,10,0.07) 0%, rgba(255,159,10,0) 70%), radial-gradient(58% 56% at 6% 96%, rgba(10,132,255,0.16) 0%, rgba(10,132,255,0) 66%) | radial-gradient(60% 52% at 88% 6%, rgba(255,59,48,0.1) 0%, rgba(255,59,48,0) 70%), radial-gradient(40% 36% at 72% 30%, rgba(255,149,0,0.05) 0%, rgba(255,149,0,0) 70%), radial-gradient(58% 56% at 6% 96%, rgba(10,132,255,0.09) 0%, rgba(10,132,255,0) 66%) | radial-gradient(70% 62% at 12% 8%, rgba(10,26,58,0.95) 0%, rgba(10,26,58,0) 72%), radial-gradient(62% 58% at 92% 18%, rgba(42,26,74,0.9) 0%, rgba(42,26,74,0) 70%), radial-gradient(74% 62% at 68% 98%, rgba(10,58,58,0.85) 0%, rgba(10,58,58,0) 72%), radial-gradient(46% 40% at 40% 45%, rgba(10,132,255,0.1) 0%, rgba(10,132,255,0) 70%) | radial-gradient(60% 56% at 90% 10%, rgba(200,180,255,0.55) 0%, rgba(200,180,255,0) 70%), radial-gradient(62% 58% at 8% 92%, rgba(170,240,215,0.55) 0%, rgba(170,240,215,0) 70%), radial-gradient(50% 46% at 30% 20%, rgba(150,200,255,0.35) 0%, rgba(150,200,255,0) 70%) |
| GRAIN_OPACITY | --ptl-d-grain | NUMBER | 0.035 | 0.02 | 0 | 0 |
| SCRIM | --ptl-d-scrim | COLOR | rgba(5,6,8,0.45) | rgba(20,20,30,0.25) | rgba(5,10,20,0.35) | rgba(30,40,80,0.18) |
| SHADOW_PANEL | --ptl-d-sh1 | SHADOW | 0 20px 50px rgba(0,0,0,0.45) | 0 12px 40px rgba(0,0,0,0.08) | 0 16px 40px rgba(0,0,0,0.35) | 0 10px 30px rgba(30,40,80,0.12) |
| SHADOW_CARD | --ptl-d-sh2 | SHADOW | 0 10px 30px rgba(0,0,0,0.35) | 0 6px 20px rgba(0,0,0,0.06) | 0 8px 24px rgba(0,0,0,0.28) | 0 6px 18px rgba(30,40,80,0.10) |
| SHADOW_POPOVER | --ptl-d-sh3 | SHADOW | 0 24px 60px rgba(0,0,0,0.55) | 0 18px 50px rgba(0,0,0,0.14) | 0 20px 50px rgba(0,0,0,0.45) | 0 16px 44px rgba(30,40,80,0.18) |
| ACCENT_START | --ptl-d-acc1 | COLOR | #ec0d00 | #ed0d00 | #0072e5 | #0070eb |
| ACCENT_END | --ptl-d-acc2 | COLOR | #d70015 | #d70015 | #0072e5 | #0070eb |
| ACCENT_GLOW | --ptl-d-glow | SHADOW | 0 8px 24px rgba(255,59,48,0.35) | 0 6px 18px rgba(255,59,48,0.22) | 0 6px 20px rgba(10,132,255,0.35) | 0 6px 18px rgba(0,122,255,0.25) |
| ACCENT_TINT | --ptl-d-tint | COLOR | rgba(255,69,58,0.15) | rgba(255,59,48,0.10) | rgba(10,132,255,0.22) | rgba(0,122,255,0.12) |
| STATUS_INFO | --ptl-d-info | COLOR | #1489ff | #0063c7 | #3d9eff | #0059b2 |
| RADIUS_PANEL | --ptl-d-r1 | LENGTH | 22px | 22px | 26px | 26px |
| RADIUS_CARD | --ptl-d-r2 | LENGTH | 16px | 16px | 20px | 20px |
| RADIUS_CONTROL | --ptl-d-r3 | LENGTH | 12px | 12px | 999px | 999px |
| RADIUS_POPOVER | --ptl-d-r4 | LENGTH | 14px | 14px | 18px | 18px |
| RADIUS_CHIP | --ptl-d-r5 | LENGTH | 999px | 999px | 999px | 999px |
| RADIUS_BUTTON | --ptl-d-r6 | LENGTH | 12px | 12px | 999px | 999px |
| EDGE_INSET | --ptl-d-inset | LENGTH | 12px | 12px | 12px | 12px |
| SPACE_UNIT | --ptl-d-space | LENGTH | 8px | 8px | 8px | 8px |
| MOTION_FAST | --ptl-d-t1 | DURATION | 180ms | 180ms | 200ms | 200ms |
| MOTION_BASE | --ptl-d-t2 | DURATION | 250ms | 250ms | 280ms | 280ms |
| MOTION_EASE | --ptl-d-ease | EASING | cubic-bezier(0.32,0.72,0,1) | cubic-bezier(0.32,0.72,0,1) | cubic-bezier(0.34,1.36,0.64,1) | cubic-bezier(0.34,1.36,0.64,1) |
| HOVER_LIFT | --ptl-d-lift | LENGTH | -2px | -2px | -2px | -2px |
| PRESS_SCALE | --ptl-d-press | NUMBER | 1 | 1 | 0.98 | 0.98 |
| FONT_STACK | --ptl-d-font | FONT | -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", Inter, system-ui, sans-serif | -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", Inter, system-ui, sans-serif | -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", Inter, system-ui, sans-serif | -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", Inter, system-ui, sans-serif |
| HEADING_WEIGHT | --ptl-d-hw | NUMBER | 600 | 600 | 600 | 600 |
| HEADING_TRACKING | --ptl-d-ht | LENGTH | -0.02em | -0.02em | -0.02em | -0.02em |

The colour tokens of the two themes (header, buttons, text, links, status, ...) are the normal theme tokens of
`ptl_theme_variant_token` (26 per variant), shown and changed on the Admin Console theme page like every theme.

## 4. Files changed

| Area | Files |
|---|---|
| Database | `core/database/upgrade/0010_design_profiles.sql` (core 1.3.0), `packages/ptl_theme_pkg.pks/pkb`, `packages/ptl_admin_pkg.pks/pkb`, `ptl_table_owner.csv`, `baseline/manifest.txt` |
| Generator | `core/tools/premium_themes.json`, `core/tools/premium_themes.py` |
| Static files (assets 1.6.0) | `core/assets/css/ptl-design.css`, `core/assets/js/ptl-theme-boot.js`, `ptl-theme-switcher.js` (profile sync), `portal.js` ("/" shortcut), `core/tools/build-assets.sh` |
| Applications | master, portal, starter, Admin Console: css list + `ptl-design`, `advanced { faviconHtml }` with the boot script, static file entries; Admin Console page 21 region "Design (premium themes)" (`core/tools/build_admin_console.py`); starter manifest `core_blocks` + `advanced`, `core_static_files` + `ptl-design`, `ptl-theme-boot`; every business application synced |
| Client (DCM) | `clients/dcm/migration/themes_module_v2.sql` (theme allow-list + ADVANCE, LIQUID_GLASS) |
| Tests | `core/database/tests/module_v2_theme_tests.sql` (DP-01..DP-14), `tools/test/check_theme_coverage.js` (18 variants), `tools/test/shoot_premium.js`, `tools/test/compare_shots.py` |

## 5. How to change the accent in the customizer

1. Admin Console > **Themes**: copy `ADVANCE` (or `LIQUID_GLASS`) to a client theme, for example `ACME_ADVANCE`
   (a shipped core theme cannot be changed, error -20607; the copy keeps the design profile and all tokens).
2. Admin Console > **Theme customizer**: choose the copy and the mode (Light or Dark).
3. In **Theme tokens** change `LINK_ACTIVE`, `BUTTON_PRIMARY_BG`, `ICON` and `CHART_BAR` to the new accent.
4. In **Design (premium themes)** change `ACCENT_START` and `ACCENT_END` (the gradient of hot buttons and the current
   menu entry) and, if wanted, `ACCENT_TINT` and `ACCENT_GLOW`. Every value is checked by its type; a refused value names the
   token. Save. The change log records the old and the new value.
5. Repeat for the other mode, then add the copy to `THEME_ALLOWED_CODES` (Admin Console > Parameters) or make it the
   default (`DEFAULT_THEME_CODE`). Keep text on the accent at 4.5:1 (`core/tools/premium_themes.py report` shows the
   method).

## 6. Contrast results

The full report is `contrast-report.md` in this folder (generated by `python3 core/tools/premium_themes.py report`).
Every text pair reaches 4.5:1 and every non-text pair 3:1 on its **worst** position: glass over the brightest (dark mode)
or darkest (light mode) point of the background glow, nested glass where used. Where a colour of the specification did
not reach the ratio it was adjusted by the smallest step (first table of the report, "Specified" and "Adjusted").

## 7. Proof that the seven themes did not change

`node tools/test/shoot_premium.js --set classic` before and after, compared with `tools/test/compare_shots.py`
(greeting masked): 9 of 9 shots identical (DCM Light/Dark, Midnight Indigo Light: landing, application home, coverage
page). `check_theme_coverage.js` covers all 18 variants (9 themes x Light/Dark).

## 8. How to remove a premium theme

1. Take it out of `THEME_ALLOWED_CODES` (Admin Console > Parameters, or a client migration like
   `clients/dcm/migration/themes_module_v2.sql` in reverse). Users who had chosen it fall back to the default theme with
   their mode kept; nothing else changes.
2. To stop offering it everywhere, set the theme inactive in the Admin Console (Themes > Active = No). Core themes are
   never deleted by an upgrade (class R/K tables are not truncated); a client copy can be deactivated the same way.
3. The style rules stay in `ptl-design.css`; with no theme naming the profile they never apply.

## 9. Screenshots

In this folder: `advance-<mode>-<page>-<width>.png` and `liquid-<mode>-<page>-<width>.png` (1366x768 and 1920x1080;
sign-in, landing, application home, report, modal dialog, user menu open, Admin Console theme page), `phone-<theme>-dark-
landing-390.png` (one per theme) and `classic-dcm-*` (DCM unchanged).

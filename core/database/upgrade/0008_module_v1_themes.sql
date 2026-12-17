-- module_version: 1.1.0
-- adds-rows: ptl_theme, ptl_theme_variant, ptl_theme_variant_token
-- ====================================================================================================
-- 0008_module_v1_themes.sql - the shipped theme catalogue of module v1 (module-v1 STEP 4, D-147).
-- 1. Five generic themes derived from three seed colours each by core/tools/theme_tokens.py (seeds in
--    core/tools/theme_seeds.json; every contrast adjustment is listed in docs/phases/module-v1/test-results.md):
--    Midnight Indigo, Mocha Mousse, Crimson Charcoal, Navy & Gold, Olive Sage; Light and Dark, 26 tokens each.
--    Inserted only when missing (merge on the business key), never updating a row that exists.
-- 2. The six generic themes of upgrade 0004 that module v1 no longer ships are retired: is_active = 'N' on their CORE
--    rows only (core reference data, core-owned column; nothing is deleted, the rows stay as history). A user who chose
--    one falls back to the company default theme (ptl_theme_pkg).
-- 3. Original wireframe Light: the three status colours are used as text and now must reach 4.5:1 on cards and the page
--    (they were checked as 3:1 markers); corrected on the CORE rows only and only while they hold the old value.
-- Client themes (theme_origin_code CLIENT) are never read or written here.
-- ====================================================================================================
merge into ptl_theme t
using (select 'MIDNIGHT_INDIGO' as theme_code, 'Midnight Indigo' as theme_name, 20 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, 'CORE', 'Y', s.display_seq);

merge into ptl_theme t
using (select 'MOCHA_MOUSSE' as theme_code, 'Mocha Mousse' as theme_name, 30 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, 'CORE', 'Y', s.display_seq);

merge into ptl_theme t
using (select 'CRIMSON_CHARCOAL' as theme_code, 'Crimson Charcoal' as theme_name, 40 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, 'CORE', 'Y', s.display_seq);

merge into ptl_theme t
using (select 'NAVY_GOLD' as theme_code, 'Navy & Gold' as theme_name, 50 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, 'CORE', 'Y', s.display_seq);

merge into ptl_theme t
using (select 'OLIVE_SAGE' as theme_code, 'Olive Sage' as theme_name, 60 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, 'CORE', 'Y', s.display_seq);

merge into ptl_theme_variant t
using (select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#1e1b4b' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#17162d' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#17162d' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#4d4b6c' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#5053f0' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#ecedfd' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#eef2ff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f6f8ff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#cdd0e2' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#e2e5f4' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#17162d' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1c7e45' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#9c5e00' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#c43a27' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#090811' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#686bf1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#0d0c17' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#686bf1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#0d0c17' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#161523' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#e8eaf3' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#e8eaf3' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b1b6c9' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#8486f4' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#272748' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0d0c17' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#161523' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#1d1c2c' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#36344b' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#1f1e2f' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#161523' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#e8eaf3' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#6366f1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#686bf1' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#0d0c17' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual
   union all
   select 'MIDNIGHT_INDIGO' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#3b2a20' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#2b1f17' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#2b1f17' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#6c584b' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#8a6351' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f4efec' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f7f1ec' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#fbf7f5' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d9d1cb' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#ece5e0' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#2b1f17' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1c7e45' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#9c5e00' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#c43a27' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#110c09' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#17100d' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#17100d' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#231a15' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f3ede8' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f3ede8' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#c9bcb1' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#b59181' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#3c2d26' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#17100d' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#231a15' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#2c221c' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#4b3d34' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#2f241e' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#231a15' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f3ede8' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#a47864' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#17100d' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual
   union all
   select 'MOCHA_MOUSSE' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#1f2937' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#18202a' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#18202a' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#4b596c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f7e3e8' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#fff1f2' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#fff7f8' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#dbd1d4' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#f2e5e7' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#18202a' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1c7e45' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#a16100' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#c43a27' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#090c10' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#151b23' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f3e8e9' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f3e8e9' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#c9b1b2' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#f06486' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#3c2432' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0d1117' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#151b23' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#1c222c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#343e4b' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#1e252f' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#151b23' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f3e8e9' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#cc1340' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#cc1340' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#be123c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual
   union all
   select 'CRIMSON_CHARCOAL' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#0f172a' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#161c2d' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#161c2d' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#4b556c' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#936503' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f9f1e1' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f8fafc' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#fbfcfd' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d3d6da' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#eaecef' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#161c2d' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#c58704' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#c58704' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1d8247' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#a66400' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#c43a27' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#080b11' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#0c1017' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#0c1017' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#151923' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#e8edf3' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#e8edf3' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b1bdc9' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#362d1d' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0c1017' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#151923' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#1c212c' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#343b4b' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#1e232f' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#151923' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#e8edf3' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#ca8a04' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#0c1017' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual
   union all
   select 'NAVY_GOLD' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#2f3a23' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#222919' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#222919' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#5d6c4b' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#5f7134' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#edf0e7' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f4f7ee' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f9fbf6' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d4d9ce' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#e8ece2' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#222919' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1c7e45' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#a16100' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#c43a27' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#0d100a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#71863d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#12160d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#71863d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#12160d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#1c2315' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#eff3e8' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#eff3e8' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#c1c9b1' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#8fa94d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#2f391e' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#12160d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#1c2315' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#242c1c' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#404b34' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#272f1e' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#1c2315' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#eff3e8' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#6b7f3a' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#71863d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#12160d' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual
   union all
   select 'OLIVE_SAGE' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual
) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

update ptl_theme t
   set t.is_active = 'N'
 where t.theme_origin_code = 'CORE'
   and t.is_active = 'Y'
   and t.theme_code in ('SLATE', 'OCEAN', 'FOREST', 'ROYAL', 'SUNSET', 'HIGH_CONTRAST');

update ptl_theme_variant_token t
   set t.token_value = case t.token_code
                          when 'STATUS_SUCCESS' then '#1c7e45'
                          when 'STATUS_WARNING' then '#9e5f00'
                          when 'STATUS_ERROR' then '#bf4330'
                       end
 where t.theme_code = 'ORIGINAL_WIREFRAME'
   and t.mode_code = 'LIGHT'
   and ((t.token_code = 'STATUS_SUCCESS' and t.token_value = '#1f8a4c')
        or (t.token_code = 'STATUS_WARNING' and t.token_value = '#b86e00')
        or (t.token_code = 'STATUS_ERROR' and t.token_value = '#cd4b36'))
   and t.theme_code in (select c.theme_code from ptl_theme c where c.theme_origin_code = 'CORE');

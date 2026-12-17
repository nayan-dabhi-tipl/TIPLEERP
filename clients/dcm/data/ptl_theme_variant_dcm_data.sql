-- ====================================================================================================
-- client data : the DCM company theme (ptl_theme, ptl_theme_variant, ptl_theme_variant_token), Light and Dark.
-- module-v1 STEP 4 (D-147): the only client theme of DCM; the six shipped core themes come from the core upgrade 0008.
-- Light status colours corrected for 4.5:1 as text (SUCCESS #1f8a4c -> #1c7e45, WARNING #b86e00 -> #9e5f00;
-- core/tools/theme_tokens.py check). Insert only: an existing client value is never changed here (a configured system is
-- corrected by migration/themes_module_v1.sql). The caller commits.
-- ====================================================================================================

merge into ptl_theme t
using (select 'DCM' as theme_code, 'DCM' as theme_name, 'CLIENT' as theme_origin_code, 5 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme_variant t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#111418' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#007bb0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#4cc3e0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#111418' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#1c2228' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f1f3f5' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f1f3f5' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b6bec7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#4cc3e0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#153746' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#111418' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#1c2228' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#242a31' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#3b434c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#242a31' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#1c2228' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f1f3f5' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#4cc3e0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#4cc3e0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#4cc3e0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#111418' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#1c1f24' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#007bb0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#007bb0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#383838' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#383838' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#676b71' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#00749f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#e3f3fa' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f4f5f6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f7f8f9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d9d9d9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#f0f2f4' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#383838' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#0090c9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#0090c9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#007bb0' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1c7e45' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#9e5f00' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#c93a26' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

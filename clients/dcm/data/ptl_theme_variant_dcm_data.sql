-- Generic theme reference rows. Insert only; existing client values are not changed.

merge into ptl_theme t
using (select 'DCM' as theme_code, 'DCM' as theme_name, 'CLIENT' as theme_origin_code, 5 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'STORMY_TEAL' as theme_code, 'Stormy Teal' as theme_name, 'CLIENT' as theme_origin_code, 15 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'IVORY_EMBER' as theme_code, 'Ivory Ember' as theme_name, 'CLIENT' as theme_origin_code, 20 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'POP_SPECTRUM' as theme_code, 'Pop Spectrum' as theme_name, 'CLIENT' as theme_origin_code, 25 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'PEACH_INDIGO' as theme_code, 'Peach Indigo' as theme_name, 'CLIENT' as theme_origin_code, 30 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'DESERT_SLATE' as theme_code, 'Desert Slate' as theme_name, 'CLIENT' as theme_origin_code, 35 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'CORAL_CURRENT' as theme_code, 'Coral Current' as theme_name, 'CLIENT' as theme_origin_code, 40 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'PACIFIC_EMBER' as theme_code, 'Pacific Ember' as theme_name, 'CLIENT' as theme_origin_code, 45 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'INDIGO_AMBER' as theme_code, 'Indigo Amber' as theme_name, 'CLIENT' as theme_origin_code, 50 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'Bubblegum Aqua' as theme_name, 'CLIENT' as theme_origin_code, 55 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'DUSK_APRICOT' as theme_code, 'Dusk Apricot' as theme_name, 'CLIENT' as theme_origin_code, 60 as display_seq from dual) s
   on (t.theme_code = s.theme_code)
 when not matched then
   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)
   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);

merge into ptl_theme t
using (select 'PARCHMENT_CORAL' as theme_code, 'Parchment Coral' as theme_name, 'CLIENT' as theme_origin_code, 65 as display_seq from dual) s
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
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#1f8a4c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DCM' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#b86e00' as token_value from dual) s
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

merge into ptl_theme_variant t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#0c292c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#f7ffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#10282b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#10282b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#1b3033' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#e9f4f3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#e9f4f3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#aec4c3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#24484a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#101c1e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#182a2d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#203639' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#3b575a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#203639' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#182a2d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#e9f4f3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#10282b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5cca82' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffca69' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8a80' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#006d77' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#17393b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#83c5be' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#17393b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1d383b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1d3134' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#4c6366' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#006d77' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#d5ecea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#edf6f9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f4fafb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#c6d9db' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#e3f0f2' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1d3134' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#006d77' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#006d77' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#006d77' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'STORMY_TEAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#17191a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#212220' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#f6f7eb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#532d26' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#090a0a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#212220' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#372723' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#61625d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#372723' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#212220' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#f6f7eb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#393e41' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#f7f8ee' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#b13c2a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f4dcce' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f6f7eb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#f7f8ee' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f5eadd' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d0d2c9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#f5eadd' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#f7f8ee' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#e94f37' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#909089' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#393e41' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'IVORY_EMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#660d38' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#21b0fe' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#21b0fe' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#3e1a14' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#fed700' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#37404e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#290516' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#3e1a14' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#3b2a2e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#78530e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#3b2a2e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#3e1a14' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#21b0fe' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#fed700' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#21b0fe' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#fe218b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#21b0fe' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#21b0fe' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#fffcea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#1570a2' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#dbefea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#fffbe6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#fffcea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#edf5e8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#ffcfd4' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#edf5e8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#fffcea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#1d9adf' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#ab9100' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#fe218b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'POP_SPECTRUM' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#181a24' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#e07a5f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#e07a5f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#212124' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#f4f1de' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#513733' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0a0a0f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#212124' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#362b2a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#605f5c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#362b2a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#212124' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#e07a5f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#f4f1de' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#e07a5f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#3d405b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#e07a5f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#e07a5f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#f6f3e3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#96513f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f1deca' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f4f1de' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#f6f3e3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f2e7d4' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#cfcec4' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#f2e7d4' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#f6f3e3' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#d17259' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#8e8d82' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#3d405b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PEACH_INDIGO' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#202c31' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#232524' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#e8dab2' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#52372c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0d1114' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#232524' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#372d27' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#5e5b4f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#372d27' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#232524' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#e8dab2' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#4f6d7a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#fdfcf8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#a45131' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f8e4da' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#fdfbf7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#fdfcf8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#faf0e9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#dadfde' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#faf0e9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#fdfcf8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#dd6e42' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#9c9278' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#4f6d7a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DESERT_SLATE' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#1c2a3a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#ef767a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#ef767a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#112226' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#49beaa' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#48373b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0b1117' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#112226' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#292b2f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#22514e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#292b2f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#112226' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#ef767a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#49beaa' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#ef767a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#456990' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#ef767a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#ef767a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#f0f9f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#9f4e51' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#ede3e2' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#edf8f6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#f0f9f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#edeeec' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#cbdbe2' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#edeeec' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#f0f9f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#de6d71' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#3d9e8e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#456990' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'CORAL_CURRENT' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#121a23' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#1e170d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#f18f01' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#183434' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#070a0e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#1e170d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#1b241e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#5d3b09' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#1b241e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#1e170d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#f18f01' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#2e4057' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#fef6ea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#036d84' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#d6e3dc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#fef4e6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#fef6ea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#eaece1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d4d0c9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#eaece1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#fef6ea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#048ba8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#d07b01' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#2e4057' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PACIFIC_EMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#181538' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#221a14' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#f7b801' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#37324a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0a0816' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#221a14' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#2b242c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#62490e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#2b242c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#221a14' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#f7b801' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#3d348b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#fef9ea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#5b5db8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#e8e4e7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#fef8e6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#fef9ea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f3eee7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#d7d1d4' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#f3eee7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#fef9ea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#7678ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#b98901' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#3d348b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'INDIGO_AMBER' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#662a30' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#b1ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#b1ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#3e282a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#c8d2d8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#fffcf9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#5b595a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#291113' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#3e282a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#4b3e3f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#786868' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#4b3e3f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#3e282a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#b1ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#fffcf9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#b1ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#ff6978' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#b1ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#b1ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#fffcfa' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#5a7876' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#f3faf6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#fffcf9' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#fffcfa' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#f9fbf8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#ffdfdf' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#f9fbf8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#fffcfa' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#739a97' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#949391' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#ff6978' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'BUBBLEGUM_AQUA' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#1d223c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#f9c784' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#f9c784' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#22242d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b8c4cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#e7e7e7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#584d43' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#0c0e18' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#22242d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#3a3637' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#5d5e65' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#3a3637' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#22242d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#f9c784' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#e7e7e7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#f9c784' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#485696' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#f9c784' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#f9c784' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#ebebeb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#7a6141' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#eae2d7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#e7e7e7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#ebebeb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#e8e4df' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#c7cad7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#e8e4df' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#ebebeb' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#a28256' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#878787' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#485696' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'DUSK_APRICOT' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'WHITE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'HEADER_BG' as token_code, '#653021' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'HEADER_TEXT' as token_code, '#ffffff' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_BG' as token_code, '#66d7d1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#66d7d1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#3c2923' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'TEXT_MAIN' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'TEXT_SECONDARY' as token_code, '#b9c5cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'LINK_ACTIVE' as token_code, '#f2efea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'SELECTED_BG' as token_code, '#46544e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'PAGE_BG' as token_code, '#28130d' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'CARD_BG' as token_code, '#3c2923' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'SOFT_PANEL_BG' as token_code, '#413c36' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'BORDER' as token_code, '#73645f' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'TABLE_HEADER_BG' as token_code, '#413c36' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'MENU_BG' as token_code, '#3c2923' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'MENU_TEXT' as token_code, '#f4f6f7' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'ICON' as token_code, '#66d7d1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'CHART_BAR' as token_code, '#f2efea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#66d7d1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'STATUS_SUCCESS' as token_code, '#5ad28c' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'STATUS_WARNING' as token_code, '#ffc857' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'DARK' as mode_code, 'STATUS_ERROR' as token_code, '#ff8175' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'NONE' as logo_plate_code from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)
 when not matched then
   insert (theme_code, mode_code, logo_plate_code)
   values (s.theme_code, s.mode_code, s.logo_plate_code);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'HEADER_BG' as token_code, '#fc7753' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'HEADER_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_BG' as token_code, '#66d7d1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'LOGO_BADGE_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_BG' as token_code, '#66d7d1' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_PRIMARY_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_BG' as token_code, '#f4f2ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'BUTTON_SECONDARY_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'TEXT_MAIN' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'TEXT_SECONDARY' as token_code, '#52616b' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'LINK_ACTIVE' as token_code, '#36726e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'SELECTED_BG' as token_code, '#dcebe6' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'PAGE_BG' as token_code, '#f2efea' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'CARD_BG' as token_code, '#f4f2ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'SOFT_PANEL_BG' as token_code, '#e7ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'BORDER' as token_code, '#f4d7cc' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'TABLE_HEADER_BG' as token_code, '#e7ede8' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'MENU_BG' as token_code, '#f4f2ed' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'MENU_TEXT' as token_code, '#1c2328' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'ICON' as token_code, '#489894' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'CHART_BAR' as token_code, '#8d8c89' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_BG' as token_code, '#fc7753' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'CONTINUE_CARD_TEXT' as token_code, '#000000' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_SUCCESS' as token_code, '#16794a' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_WARNING' as token_code, '#875900' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

merge into ptl_theme_variant_token t
using (select 'PARCHMENT_CORAL' as theme_code, 'LIGHT' as mode_code, 'STATUS_ERROR' as token_code, '#b3261e' as token_value from dual) s
   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
 when not matched then
   insert (theme_code, mode_code, token_code, token_value)
   values (s.theme_code, s.mode_code, s.token_code, s.token_value);

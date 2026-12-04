-- ====================================================================================================
-- client data : DCM Shriram theme (ptl_theme_token). Colours of the DCM Shriram website, with the AA corrections of
-- D-049 (primary blue #007bb0, link #00749f, secondary text #676b71) and D-066.
-- Re-runnable and safe on a configured system: a token is changed only while its default value is still the neutral
-- core default (a fresh install); the current value follows the default only when it was never customised. On a
-- system that already holds these colours no row matches, so nothing changes and row_version stays.
-- The caller commits.
-- ====================================================================================================
merge into ptl_theme_token t
using (
   select
          'HEADER_BG' as token_code,
          '#1c1f24' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'HEADER_TEXT' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'LOGO_BADGE_BG' as token_code,
          '#007bb0' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'LOGO_BADGE_TEXT' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'BUTTON_PRIMARY_BG' as token_code,
          '#007bb0' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'BUTTON_PRIMARY_TEXT' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'BUTTON_SECONDARY_BG' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'BUTTON_SECONDARY_TEXT' as token_code,
          '#383838' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'TEXT_MAIN' as token_code,
          '#383838' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'TEXT_SECONDARY' as token_code,
          '#676b71' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'LINK_ACTIVE' as token_code,
          '#00749f' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'SELECTED_BG' as token_code,
          '#e3f3fa' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'PAGE_BG' as token_code,
          '#f4f5f6' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'CARD_BG' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'SOFT_PANEL_BG' as token_code,
          '#f7f8f9' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'BORDER' as token_code,
          '#d9d9d9' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'TABLE_HEADER_BG' as token_code,
          '#f0f2f4' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'MENU_BG' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'MENU_TEXT' as token_code,
          '#383838' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'ICON' as token_code,
          '#0090c9' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'CHART_BAR' as token_code,
          '#0090c9' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'CONTINUE_CARD_BG' as token_code,
          '#007bb0' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'CONTINUE_CARD_TEXT' as token_code,
          '#ffffff' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'STATUS_SUCCESS' as token_code,
          '#1f8a4c' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'STATUS_WARNING' as token_code,
          '#b86e00' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

merge into ptl_theme_token t
using (
   select
          'STATUS_ERROR' as token_code,
          '#c93a26' as token_value
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_value = case when t.token_value = t.default_value then s.token_value else t.token_value end,
          t.default_value = s.token_value
    where t.default_value <> s.token_value;

commit;

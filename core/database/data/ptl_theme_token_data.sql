-- ====================================================================================================
-- data : ptl_theme_token
-- Theme colours from the DCM Shriram website.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into ptl_theme_token t
using (
   select
          'HEADER_BG' as token_code,
          'Header background' as token_name,
          'Header & logo' as token_group,
          '--ptl-hd' as css_variable,
          '#1c1f24' as token_value,
          '#1c1f24' as default_value,
          10 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'HEADER_TEXT' as token_code,
          'Header text & icons' as token_name,
          'Header & logo' as token_group,
          '--ptl-hdink' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          20 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'LOGO_BADGE_BG' as token_code,
          'Logo badge' as token_name,
          'Header & logo' as token_group,
          '--ptl-mark' as css_variable,
          '#007bb0' as token_value,
          '#007bb0' as default_value,
          30 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'LOGO_BADGE_TEXT' as token_code,
          'Logo badge text' as token_name,
          'Header & logo' as token_group,
          '--ptl-markink' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          40 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'BUTTON_PRIMARY_BG' as token_code,
          'Primary button' as token_name,
          'Buttons' as token_group,
          '--ptl-btn' as css_variable,
          '#007bb0' as token_value,
          '#007bb0' as default_value,
          50 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'BUTTON_PRIMARY_TEXT' as token_code,
          'Primary button text' as token_name,
          'Buttons' as token_group,
          '--ptl-btnink' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          60 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'BUTTON_SECONDARY_BG' as token_code,
          'Secondary button' as token_name,
          'Buttons' as token_group,
          '--ptl-btn2' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          70 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'BUTTON_SECONDARY_TEXT' as token_code,
          'Secondary button text' as token_name,
          'Buttons' as token_group,
          '--ptl-btn2ink' as css_variable,
          '#383838' as token_value,
          '#383838' as default_value,
          80 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'TEXT_MAIN' as token_code,
          'Main text' as token_name,
          'Text & links' as token_group,
          '--ptl-ink' as css_variable,
          '#383838' as token_value,
          '#383838' as default_value,
          90 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'TEXT_SECONDARY' as token_code,
          'Secondary text' as token_name,
          'Text & links' as token_group,
          '--ptl-mute' as css_variable,
          '#676b71' as token_value,
          '#676b71' as default_value,
          100 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'LINK_ACTIVE' as token_code,
          'Links & active items' as token_name,
          'Text & links' as token_group,
          '--ptl-acc' as css_variable,
          '#00749f' as token_value,
          '#00749f' as default_value,
          110 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'SELECTED_BG' as token_code,
          'Selected item background' as token_name,
          'Text & links' as token_group,
          '--ptl-accbg' as css_variable,
          '#e3f3fa' as token_value,
          '#e3f3fa' as default_value,
          120 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'PAGE_BG' as token_code,
          'Page background' as token_name,
          'Backgrounds' as token_group,
          '--ptl-bg' as css_variable,
          '#f4f5f6' as token_value,
          '#f4f5f6' as default_value,
          130 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'CARD_BG' as token_code,
          'Cards & panels' as token_name,
          'Backgrounds' as token_group,
          '--ptl-surf' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          140 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'SOFT_PANEL_BG' as token_code,
          'Soft panels & hover' as token_name,
          'Backgrounds' as token_group,
          '--ptl-surf2' as css_variable,
          '#f7f8f9' as token_value,
          '#f7f8f9' as default_value,
          150 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'BORDER' as token_code,
          'Borders & dividers' as token_name,
          'Backgrounds' as token_group,
          '--ptl-line' as css_variable,
          '#d9d9d9' as token_value,
          '#d9d9d9' as default_value,
          160 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'TABLE_HEADER_BG' as token_code,
          'Table header' as token_name,
          'Backgrounds' as token_group,
          '--ptl-th' as css_variable,
          '#f0f2f4' as token_value,
          '#f0f2f4' as default_value,
          170 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'MENU_BG' as token_code,
          'Menu bar / sidebar' as token_name,
          'Menu & icons' as token_group,
          '--ptl-side' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          180 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'MENU_TEXT' as token_code,
          'Menu text' as token_name,
          'Menu & icons' as token_group,
          '--ptl-navink' as css_variable,
          '#383838' as token_value,
          '#383838' as default_value,
          190 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'ICON' as token_code,
          'Menu & app icons' as token_name,
          'Menu & icons' as token_group,
          '--ptl-icon' as css_variable,
          '#0090c9' as token_value,
          '#0090c9' as default_value,
          200 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'CHART_BAR' as token_code,
          'Charts & progress bars' as token_name,
          'Menu & icons' as token_group,
          '--ptl-bar' as css_variable,
          '#0090c9' as token_value,
          '#0090c9' as default_value,
          210 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'CONTINUE_CARD_BG' as token_code,
          'Card background' as token_name,
          'Continue card' as token_group,
          '--ptl-hero' as css_variable,
          '#007bb0' as token_value,
          '#007bb0' as default_value,
          220 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'CONTINUE_CARD_TEXT' as token_code,
          'Card text' as token_name,
          'Continue card' as token_group,
          '--ptl-heroink' as css_variable,
          '#ffffff' as token_value,
          '#ffffff' as default_value,
          230 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'STATUS_SUCCESS' as token_code,
          'Approved / success' as token_name,
          'Status colours' as token_group,
          '--ptl-ok' as css_variable,
          '#1f8a4c' as token_value,
          '#1f8a4c' as default_value,
          240 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'STATUS_WARNING' as token_code,
          'Pending / warning' as token_name,
          'Status colours' as token_group,
          '--ptl-warn' as css_variable,
          '#b86e00' as token_value,
          '#b86e00' as default_value,
          250 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

merge into ptl_theme_token t
using (
   select
          'STATUS_ERROR' as token_code,
          'Rejected / error' as token_name,
          'Status colours' as token_group,
          '--ptl-bad' as css_variable,
          '#c93a26' as token_value,
          '#c93a26' as default_value,
          260 as display_seq
     from dual
) s
   on (t.token_code = s.token_code)
 when matched then
   update
      set t.token_name = s.token_name,
          t.token_group = s.token_group,
          t.css_variable = s.css_variable,
          t.default_value = s.default_value,
          t.display_seq = s.display_seq
    where decode(t.token_name, s.token_name, 0, 1) = 1
       or decode(t.token_group, s.token_group, 0, 1) = 1
       or decode(t.css_variable, s.css_variable, 0, 1) = 1
       or decode(t.default_value, s.default_value, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      token_code,
      token_name,
      token_group,
      css_variable,
      token_value,
      default_value,
      display_seq
   ) values (
      s.token_code,
      s.token_name,
      s.token_group,
      s.css_variable,
      s.token_value,
      s.default_value,
      s.display_seq
   );

commit;

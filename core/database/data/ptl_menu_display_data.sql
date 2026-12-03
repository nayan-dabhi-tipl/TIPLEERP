-- ====================================================================================================
-- data : ptl_menu_display
-- Menu item styles offered in the customize dialog.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into ptl_menu_display t
using (
   select
          'ICON_LABEL' as display_code,
          'Icon + label' as display_name,
          10 as display_seq
     from dual
) s
   on (t.display_code = s.display_code)
 when matched then
   update
      set t.display_name = s.display_name,
          t.display_seq = s.display_seq
    where decode(t.display_name, s.display_name, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      display_code,
      display_name,
      display_seq
   ) values (
      s.display_code,
      s.display_name,
      s.display_seq
   );

merge into ptl_menu_display t
using (
   select
          'LABEL' as display_code,
          'Label only' as display_name,
          20 as display_seq
     from dual
) s
   on (t.display_code = s.display_code)
 when matched then
   update
      set t.display_name = s.display_name,
          t.display_seq = s.display_seq
    where decode(t.display_name, s.display_name, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      display_code,
      display_name,
      display_seq
   ) values (
      s.display_code,
      s.display_name,
      s.display_seq
   );

merge into ptl_menu_display t
using (
   select
          'ICON' as display_code,
          'Icon only' as display_name,
          30 as display_seq
     from dual
) s
   on (t.display_code = s.display_code)
 when matched then
   update
      set t.display_name = s.display_name,
          t.display_seq = s.display_seq
    where decode(t.display_name, s.display_name, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      display_code,
      display_name,
      display_seq
   ) values (
      s.display_code,
      s.display_name,
      s.display_seq
   );

commit;

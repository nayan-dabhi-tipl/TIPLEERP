-- ====================================================================================================
-- data : ptl_menu_display
-- Menu item styles offered in the customize dialog.
-- Re-runnable: merge on the business key, insert only. A row that exists is never updated (D-010, D-087).
-- Ids are never written or compared.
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

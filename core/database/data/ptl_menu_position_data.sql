-- ====================================================================================================
-- data : ptl_menu_position
-- Menu positions offered in the customize dialog.
-- Re-runnable: merge on the business key, insert only. A row that exists is never updated (D-010, D-087).
-- Ids are never written or compared.
-- ====================================================================================================
merge into ptl_menu_position t
using (
   select
          'TOP' as position_code,
          'Top' as position_name,
          10 as display_seq
     from dual
) s
   on (t.position_code = s.position_code)
 when not matched then
   insert (
      position_code,
      position_name,
      display_seq
   ) values (
      s.position_code,
      s.position_name,
      s.display_seq
   );

merge into ptl_menu_position t
using (
   select
          'LEFT' as position_code,
          'Left' as position_name,
          20 as display_seq
     from dual
) s
   on (t.position_code = s.position_code)
 when not matched then
   insert (
      position_code,
      position_name,
      display_seq
   ) values (
      s.position_code,
      s.position_name,
      s.display_seq
   );

merge into ptl_menu_position t
using (
   select
          'RIGHT' as position_code,
          'Right' as position_name,
          30 as display_seq
     from dual
) s
   on (t.position_code = s.position_code)
 when not matched then
   insert (
      position_code,
      position_name,
      display_seq
   ) values (
      s.position_code,
      s.position_name,
      s.display_seq
   );

commit;

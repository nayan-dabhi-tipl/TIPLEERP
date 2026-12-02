-- ====================================================================================================
-- data : dcm_menu_position
-- Menu positions offered in the customize dialog.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- ====================================================================================================
merge into dcm_menu_position t
using (
   select
          'TOP' as position_code,
          'Top' as position_name,
          10 as display_seq
     from dual
) s
   on (t.position_code = s.position_code)
 when matched then
   update
      set t.position_name = s.position_name,
          t.display_seq = s.display_seq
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

merge into dcm_menu_position t
using (
   select
          'LEFT' as position_code,
          'Left' as position_name,
          20 as display_seq
     from dual
) s
   on (t.position_code = s.position_code)
 when matched then
   update
      set t.position_name = s.position_name,
          t.display_seq = s.display_seq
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

merge into dcm_menu_position t
using (
   select
          'RIGHT' as position_code,
          'Right' as position_name,
          30 as display_seq
     from dual
) s
   on (t.position_code = s.position_code)
 when matched then
   update
      set t.position_name = s.position_name,
          t.display_seq = s.display_seq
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

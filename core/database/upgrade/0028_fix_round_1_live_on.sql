-- module_version: 1.16.1
-- ====================================================================================================
-- 0028_fix_round_1_live_on.sql - fix round 1 (release v1.0.1, D-185), TP1-19 again: the repair of "Live since" in 0027 looked
-- for a live_on at or after the time of the Enable in the change log, but the Enable writes live_on a few microseconds
-- BEFORE its change log row, so 0027 found nothing (the runner reported "PTL_APP unchanged although changes were
-- declared"). Same repair with a window of 5 seconds on both sides. 0027 is applied and is not edited.
-- ====================================================================================================

-- c06-allow: block TP1-19 (fix round 1, D-185): live_on / live_by written by the Enable defect go back to empty; each
-- repaired application gets a change log row (source UPGRADE). At most the rows listed in c07_expected.txt.
begin
   for r in (
      select a.app_code, a.live_on
        from ptl_app a
       where a.live_on is not null
         and exists (select null
                       from ptl_change_log c
                      where c.table_name = 'ptl_app'
                        and c.business_key = a.app_code
                        and c.column_name = 'status_code'
                        and c.old_value = 'DISABLED'
                        and c.new_value = 'LIVE'
                        and a.live_on between c.changed_at - interval '5' second and c.changed_at + interval '5' second)
         and not exists (select null
                           from ptl_change_log g
                          where g.table_name = 'ptl_app'
                            and g.business_key = a.app_code
                            and g.column_name = 'status_code'
                            and g.old_value = 'SETUP'
                            and g.new_value = 'LIVE')
   ) loop
      update ptl_app a
         set a.live_on = null,
             a.live_by = null
       where a.app_code = r.app_code;
      ptl_change_pkg.log_change(
         p_table_name   => 'ptl_app',
         p_business_key => r.app_code,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'live_on',
         p_old_value    => to_char(r.live_on, 'YYYY-MM-DD HH24:MI:SS TZR'),
         p_new_value    => null,
         p_source_code  => 'UPGRADE'
      );
   end loop;
end;
/

commit;

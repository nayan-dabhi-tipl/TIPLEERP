-- module_version: 1.16.1
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0027_fix_round_1.sql - fix round 1 (release v1.0.1, D-185): defects of test pass 1 (docs/status/test-report-2026-12-17.md).
-- 1. DISPLAY_TIME_ZONE in ptl_env_config (TP1-08): the time zone of every time on every page; inserted only when missing.
-- 2. ptl_signin_log.result_code may be THROTTLED (TP1-07): an attempt that APEX's own login throttle refused before the
--    portal check ran. The check constraint is replaced by a wider one (no row changes).
-- 3. Repair of "Live since" (TP1-19): until this release Enable after Disable set ptl_app.live_on (and live_by) when it was
--    empty, at the moment of the Enable. A value that was written that way is put back to empty, and the repair is
--    written to the change log. It is found in the change log alone: a live_on within 5 seconds after a status change
--    DISABLED -> LIVE, for an application that never had a Go live (status change SETUP -> LIVE). Nothing else changes.
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. display time zone (only when missing)
merge into ptl_env_config t
using (
   select 'DISPLAY_TIME_ZONE' as config_key, 'Asia/Kolkata' as config_value, 'TEXT' as value_type,
          'Time zone in which every page shows times: a region name of the database (for example Europe/London) or '
          || 'an offset such as +05:30. The times are stored with their zone; only the display changes.' as description
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, s.value_type, 'ENVIRONMENT', 'DEFAULT', 'Y', s.description);

-- ---------------------------------------------------------------- 2. result THROTTLED of the sign-in log
-- c06-allow: block TP1-07 (fix round 1, D-185): the check constraint of the append-only sign-in log is replaced by one that
-- also allows THROTTLED; it only widens the list of values, no row is changed. Runs again safely (the new list is kept).
declare
   l_condition varchar2(4000 char);
begin
   select c.search_condition_vc
     into l_condition
     from user_constraints c
    where c.table_name = 'PTL_SIGNIN_LOG'
      and c.constraint_name = 'PTL_CK_SIGNIN_LOG_RESULT';
   if instr(l_condition, '''THROTTLED''') = 0 then
      execute immediate 'alter table ptl_signin_log drop constraint ptl_ck_signin_log_result';
      execute immediate
         'alter table ptl_signin_log add constraint ptl_ck_signin_log_result check ('
         || 'result_code in (''OK'', ''EXPIRED'', ''WRONG_PASSWORD'', ''LOCKED'', ''UNKNOWN_USER'', ''DEMO_BLOCKED'', '
         || '''INACTIVE'', ''NO_PASSWORD'', ''RULE_DENIED'', ''THROTTLED''))';
   end if;
end;
/

-- ---------------------------------------------------------------- 3. repair of Live since (TP1-19)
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
                        and a.live_on between c.changed_at and c.changed_at + interval '5' second)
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

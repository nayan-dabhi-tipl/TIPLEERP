-- fix_round_1_test_users.sql - deactivates three leftover test users of the DCM data (fix round 1, TP1-20, D-185).
-- Test pass 1 found three users made by hand during demos and tests that were never removed:
--    ZZTEST@GMAIL.COM (created 2026-12-14 by DEMO_ADMIN), ZZDEMO@GMAIL.COM (2026-12-14 by DEMO_ADMIN),
--    ZZPULL@GMAIL.COM (2026-12-16 by DCM_ADMIN).
-- They are deactivated, not deleted: other rows (sign-in log, change log, activity) may name them. Their access rows
-- (user roles and direct application access) are removed; on 2026-12-17 none of the three had any.
-- Every change writes a change-log row with source DATA_FIX. One transaction: commit at the end, rollback on any error.
-- Re-runnable: a user that is already inactive and has no access rows is reported and skipped.
-- Client data script: it lives under clients/dcm/ and is never part of a core install or upgrade (CLAUDE.md 5.1).
-- Run as WKSP_TIPLERP from this folder with stdin closed:  sql -S -name TIPLERP @fix_round_1_test_users.sql < /dev/null
set serveroutput on size unlimited
whenever sqlerror exit failure rollback
declare
   type t_names is table of ptl_user.user_name%type;
   co_names     constant t_names := t_names('ZZTEST@GMAIL.COM', 'ZZDEMO@GMAIL.COM', 'ZZPULL@GMAIL.COM');
   co_source    constant ptl_change_log.source_code%type := 'DATA_FIX';
   co_table     constant varchar2(30 char) := 'ptl_user';
   co_inactive  constant ptl_user.is_active%type := 'N';
   l_user_id    ptl_user.id%type;
   l_active     ptl_user.is_active%type;
   l_roles      pls_integer;
   l_access     pls_integer;
begin
   for i in 1 .. co_names.count loop
      begin
         select u.id, u.is_active
           into l_user_id, l_active
           from ptl_user u
          where u.user_name = co_names(i);
      exception
         when no_data_found then
            l_user_id := null;
      end;
      if l_user_id is null then
         dbms_output.put_line('not found, skipped: ' || co_names(i));
      else
         delete from ptl_user_role r where r.user_id = l_user_id;
         l_roles := sql%rowcount;
         delete from ptl_app_user au where au.user_id = l_user_id;
         l_access := sql%rowcount;
         if l_roles + l_access > 0 then
            ptl_change_pkg.log_change(
               p_table_name   => co_table,
               p_business_key => co_names(i),
               p_action_code  => ptl_change_pkg.co_action_update,
               p_column_name  => 'access',
               p_old_value    => l_roles || ' role(s), ' || l_access || ' application access row(s)',
               p_new_value    => 'none (test user removed from use, TP1-20)',
               p_source_code  => co_source
            );
         end if;
         if l_active <> co_inactive then
            update ptl_user u
               set u.is_active = co_inactive
             where u.id = l_user_id;
            ptl_change_pkg.log_change(
               p_table_name   => co_table,
               p_business_key => co_names(i),
               p_action_code  => ptl_change_pkg.co_action_update,
               p_column_name  => 'is_active',
               p_old_value    => l_active,
               p_new_value    => co_inactive,
               p_source_code  => co_source
            );
         end if;
         dbms_output.put_line(co_names(i) || ': active ' || l_active || ' -> ' || co_inactive || ', roles removed '
            || l_roles || ', application access removed ' || l_access);
      end if;
   end loop;
   commit;
end;
/
exit

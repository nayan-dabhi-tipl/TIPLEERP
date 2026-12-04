-- ====================================================================================================
-- phase_03_xss_cleanup.sql  (DEV ONLY, browser test PO-47)
-- Restores the 4 values changed by phase_03_xss_setup.sql from the table zz_xss_backup: the value AND the audit columns
-- (row_version, updated_by, updated_at), so that the rows are exactly as before. Then drops zz_xss_backup.
-- Run as the portal schema in SQLcl, from this folder, stdin closed:  @phase_03_xss_cleanup.sql
-- Safety: every row is restored only if it still holds the test string; otherwise nothing is changed and the backup
-- table stays. The audit triggers of the four tables are disabled only for the restore and enabled again, also after an
-- error. No value is written in this script.
-- ====================================================================================================
set serveroutput on size unlimited
set define off
set feedback off
declare
   l_xss_1 constant varchar2(100 char) := '<img src=x onerror=alert(1)>';
   l_xss_2 constant varchar2(100 char) := '"><script>alert(1)</script>';
   l_xss_3 constant varchar2(100 char) := 'a&b "q" ''x''';
   l_xss_4 constant varchar2(100 char) := '<img src=x onerror=alert(1)>';

   l_exists pls_integer;
   l_failed boolean := false;
   l_error  varchar2(1000 char);
   l_rows   pls_integer := 0;
   l_cur    sys_refcursor;
   l_tbl    varchar2(30 char);
   l_key    varchar2(200 char);
   l_value  varchar2(4000 char);
   l_rv     number;
   l_by     varchar2(255 char);
   l_at     timestamp with local time zone;

   procedure set_triggers(p_state in varchar2) is
   begin
      for t in (select trigger_name
                  from user_triggers
                 where trigger_name in ('PTL_APP_BIU', 'PTL_MENU_BIU', 'PTL_USER_BIU', 'PTL_CONFIG_PARAM_BIU'))
      loop
         execute immediate 'alter trigger ' || dbms_assert.simple_sql_name(t.trigger_name) || ' ' || p_state;
      end loop;
   end set_triggers;

   procedure check_one(
      p_what in varchar2,
      p_rows in pls_integer
   ) is
   begin
      if p_rows <> 1 then
         raise_application_error(-20999, 'phase_03_xss_cleanup: ' || p_what || ' does not hold the test string. '
                                         || 'Nothing changed.');
      end if;
      l_rows := l_rows + 1;
   end check_one;
begin
   select count(*) into l_exists from user_tables where table_name = 'ZZ_XSS_BACKUP';
   if l_exists = 0 then
      raise_application_error(-20998, 'phase_03_xss_cleanup: zz_xss_backup does not exist, nothing to restore.');
   end if;
   set_triggers('disable');
   begin
      open l_cur for 'select tbl, row_key, orig_value, orig_row_version, orig_updated_by, orig_updated_at '
                     || 'from zz_xss_backup order by tbl';
      loop
         fetch l_cur into l_tbl, l_key, l_value, l_rv, l_by, l_at;
         exit when l_cur%notfound;
         case l_tbl
            when 'PTL_APP' then
               update ptl_app a
                  set a.app_name = l_value, a.row_version = l_rv, a.updated_by = l_by, a.updated_at = l_at
                where a.app_code = l_key and a.app_name = l_xss_1;
            when 'PTL_MENU' then
               update ptl_menu m
                  set m.menu_name = l_value, m.row_version = l_rv, m.updated_by = l_by, m.updated_at = l_at
                where m.menu_code = substr(l_key, instr(l_key, '/') + 1)
                  and m.app_id = (select a.id from ptl_app a where a.app_code = substr(l_key, 1, instr(l_key, '/') - 1))
                  and m.menu_name = l_xss_2;
            when 'PTL_USER' then
               update ptl_user u
                  set u.unit_name = l_value, u.row_version = l_rv, u.updated_by = l_by, u.updated_at = l_at
                where u.user_name = l_key and u.unit_name = l_xss_3;
            when 'PTL_CONFIG_PARAM' then
               update ptl_config_param cp
                  set cp.param_value = l_value, cp.row_version = l_rv, cp.updated_by = l_by, cp.updated_at = l_at
                where cp.param_code = l_key and cp.param_value = l_xss_4;
            else
               raise_application_error(-20997, 'phase_03_xss_cleanup: unknown table in the backup: ' || l_tbl);
         end case;
         check_one(l_tbl || ' ' || l_key, sql%rowcount);
      end loop;
      close l_cur;
      commit;
   exception
      when others then
         rollback;
         l_failed := true;
         l_error := sqlerrm;
   end;
   set_triggers('enable');
   if l_failed then
      raise_application_error(-20996, 'phase_03_xss_cleanup failed, nothing changed, backup kept: ' || l_error);
   end if;
   ptl_config_pkg.refresh_cache;
   execute immediate 'drop table zz_xss_backup purge';
   dbms_output.put_line('phase_03_xss_cleanup: done, ' || l_rows || ' rows restored exactly, zz_xss_backup dropped.');
end;
/

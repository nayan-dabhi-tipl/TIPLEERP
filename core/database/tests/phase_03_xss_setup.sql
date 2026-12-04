-- ====================================================================================================
-- phase_03_xss_setup.sql  (DEV ONLY, browser test PO-47)
-- Puts test strings with html and quotes into 4 display values: the name of the application PUR, the name of the menu
-- BALANCE_SHEET of the application FIN, the unit of the user RAHUL and the company name.
-- Run as the portal schema in SQLcl, from this folder, stdin closed:  @phase_03_xss_setup.sql
-- Before it changes anything it saves the current values AND the audit columns (row_version, updated_by,
-- updated_at) of the four rows in the table zz_xss_backup; phase_03_xss_cleanup.sql restores them exactly and drops
-- the table. No value is written in this script, so it works on any data. Run the cleanup when the PO-47 step is
-- finished.
-- Safety: it refuses to run when zz_xss_backup exists (the setup is already applied) or when a row is missing. It
-- changes 4 rows and commits once at the end.
-- ====================================================================================================
set serveroutput on size unlimited
set define off
set feedback off
declare
   l_xss_1 constant varchar2(100 char) := '<img src=x onerror=alert(1)>';
   l_xss_2 constant varchar2(100 char) := '"><script>alert(1)</script>';
   l_xss_3 constant varchar2(100 char) := 'a&b "q" ''x''';
   l_xss_4 constant varchar2(100 char) := '<img src=x onerror=alert(1)>';

   l_exists  pls_integer;
   l_created boolean := false;
   l_value   varchar2(4000 char);
   l_rv     number;
   l_by     varchar2(255 char);
   l_at     timestamp with local time zone;

   procedure save_row(
      p_table in varchar2,
      p_key   in varchar2,
      p_col   in varchar2
   ) is
   begin
      execute immediate 'insert into zz_xss_backup (tbl, row_key, col, orig_value, orig_row_version, orig_updated_by, '
                        || 'orig_updated_at) values (:1, :2, :3, :4, :5, :6, :7)'
         using p_table, p_key, p_col, l_value, l_rv, l_by, l_at;
   end save_row;
begin
   select count(*) into l_exists from user_tables where table_name = 'ZZ_XSS_BACKUP';
   if l_exists > 0 then
      raise_application_error(-20998, 'phase_03_xss_setup: zz_xss_backup exists, the setup is already applied. '
                                      || 'Run phase_03_xss_cleanup.sql first.');
   end if;
   execute immediate 'create table zz_xss_backup (tbl varchar2(30 char) not null, row_key varchar2(200 char) not null, '
                     || 'col varchar2(30 char) not null, orig_value varchar2(4000 char), orig_row_version number, '
                     || 'orig_updated_by varchar2(255 char), orig_updated_at timestamp with local time zone, '
                     || 'constraint zz_xss_backup_pk primary key (tbl, row_key, col))';
   l_created := true;

   -- application name (tile, panel, search)
   select a.app_name, a.row_version, a.updated_by, a.updated_at into l_value, l_rv, l_by, l_at
     from ptl_app a where a.app_code = 'PUR';
   save_row('PTL_APP', 'PUR', 'APP_NAME');
   update ptl_app set app_name = l_xss_1 where app_code = 'PUR';

   -- menu name (panel, search, recent pages)
   select m.menu_name, m.row_version, m.updated_by, m.updated_at into l_value, l_rv, l_by, l_at
     from ptl_menu m
    where m.menu_code = 'BALANCE_SHEET'
      and m.app_id = (select a.id from ptl_app a where a.app_code = 'FIN');
   save_row('PTL_MENU', 'FIN/BALANCE_SHEET', 'MENU_NAME');
   update ptl_menu m set m.menu_name = l_xss_2
    where m.menu_code = 'BALANCE_SHEET'
      and m.app_id = (select a.id from ptl_app a where a.app_code = 'FIN');

   -- unit of a user (header user menu, greeting line)
   select u.unit_name, u.row_version, u.updated_by, u.updated_at into l_value, l_rv, l_by, l_at
     from ptl_user u where u.user_name = 'RAHUL';
   save_row('PTL_USER', 'RAHUL', 'UNIT_NAME');
   update ptl_user set unit_name = l_xss_3 where user_name = 'RAHUL';

   -- company name (header brand text), through the package so that the cache is refreshed
   select cp.param_value, cp.row_version, cp.updated_by, cp.updated_at into l_value, l_rv, l_by, l_at
     from ptl_config_param cp where cp.param_code = 'COMPANY_NAME';
   save_row('PTL_CONFIG_PARAM', 'COMPANY_NAME', 'PARAM_VALUE');
   ptl_config_pkg.set_value('COMPANY_NAME', l_xss_4);

   commit;
   dbms_output.put_line('phase_03_xss_setup: done, 4 rows changed, originals saved in zz_xss_backup.');
   dbms_output.put_line('Reload the portal page.');
exception
   when others then
      rollback;
      -- a setup that failed after it created the backup table leaves no table behind; a table that was already there
      -- (a refused second run) is never touched: it holds the originals of the first run
      if l_created then
         begin
            execute immediate 'drop table zz_xss_backup purge';
         exception
            when others then
               null;
         end;
      end if;
      raise;
end;
/

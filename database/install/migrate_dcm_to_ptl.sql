-- ====================================================================================================
-- migrate_dcm_to_ptl.sql - ONE-TIME data migration of the old dcm_ tables to the new ptl_ tables (Phase 03b T17).
-- Run as the workspace schema (WKSP_TIPLERP) after the ptl_ objects are installed (install_phase_01, 02_db, 03_db):
--    sql -S -name TIPLERP @migrate_dcm_to_ptl.sql [FORCE]      (run it with stdin closed: < /dev/null)
-- What it does, in one transaction for the data: disables the ptl_ audit triggers (so created_by, created_at,
-- updated_*, row_version are kept), deletes the seed rows of the ptl_ tables (children first), copies every dcm_ row
-- with an explicit column list (parents first, ids kept), resets every ptl_ sequence above the maximum id, enables the
-- triggers again (also after an error) and commits. The dcm_ tables are only read.
-- Mapped values (the only differences from the source): ptl_app.apex_app_alias (DCM-<CODE> becomes DEMO-<CODE>,
-- DCM-PORTAL becomes PTL-PORTAL, DCM-MASTER becomes PTL-MASTER), ptl_config_param PORTAL_APP_ALIAS = PTL-PORTAL,
-- ptl_theme_token.css_variable (--dcm- becomes --ptl-).
-- Safe to run twice: it refuses when ptl_user already holds a user with a password hash (the data was migrated or
-- passwords were set) unless the argument FORCE is given. The seed users have no password hash.
-- ====================================================================================================
set serveroutput on size unlimited
set define on
set verify off
set feedback off
column 1 new_value 1
select '' as "1" from dual where 1 = 0;
define p_force = '&1'

declare
   co_force constant varchar2(10 char) := upper('&p_force');
   l_hashed pls_integer;
   l_failed boolean := false;

   procedure set_triggers(p_state in varchar2) is
   begin
      for t in (select trigger_name
                  from user_triggers
                 where trigger_name like 'PTL\_%\_BIU' escape '\') loop
         execute immediate 'alter trigger ' || dbms_assert.simple_sql_name(t.trigger_name) || ' ' || p_state;
      end loop;
   end set_triggers;

   procedure reset_sequence(
      p_table in varchar2,
      p_seq   in varchar2
   ) is
      l_next number;
   begin
      execute immediate 'select coalesce(max(id), 0) + 1 from ' || dbms_assert.sql_object_name(p_table) into l_next;
      execute immediate 'alter sequence ' || dbms_assert.sql_object_name(p_seq) || ' restart start with ' || l_next;
   end reset_sequence;
begin
   select count(*) into l_hashed from ptl_user u where u.password_hash is not null;
   if l_hashed > 0 and coalesce(co_force, '-') <> 'FORCE' then
      raise_application_error(-20910, 'migrate_dcm_to_ptl refused: ptl_user already has ' || l_hashed
         || ' user(s) with a password hash. Run again with the argument FORCE to replace the ptl_ data.');
   end if;

   -- Autonomous Database may run DML in parallel; a second insert into the same table would raise ORA-12839
   execute immediate 'alter session disable parallel dml';
   set_triggers('disable');
   begin
      delete from ptl_activity_log;
      delete from ptl_user_pref;
      delete from ptl_user_role;
      delete from ptl_role_app;
      delete from ptl_menu;
      delete from ptl_user;
      delete from ptl_role;
      delete from ptl_app;
      delete from ptl_menu_category;
      delete from ptl_menu_display;
      delete from ptl_menu_position;
      delete from ptl_theme_token;
      delete from ptl_config_param;
      delete from ptl_brand_asset;
      delete from ptl_error_log;

      insert into ptl_menu_category (
         id, category_code, category_name, icon_class, display_seq, created_by, created_at, updated_by, updated_at,
         row_version
      )
      select
         s.id, s.category_code, s.category_name, s.icon_class, s.display_seq, s.created_by, s.created_at, s.updated_by,
         s.updated_at, s.row_version
        from dcm_menu_category s;
      dbms_output.put_line('ptl_menu_category: ' || sql%rowcount || ' row(s)');

      insert into ptl_menu_display (
         id, display_code, display_name, display_seq, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.display_code, s.display_name, s.display_seq, s.created_by, s.created_at, s.updated_by, s.updated_at,
         s.row_version
        from dcm_menu_display s;
      dbms_output.put_line('ptl_menu_display: ' || sql%rowcount || ' row(s)');

      insert into ptl_menu_position (
         id, position_code, position_name, display_seq, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.position_code, s.position_name, s.display_seq, s.created_by, s.created_at, s.updated_by, s.updated_at,
         s.row_version
        from dcm_menu_position s;
      dbms_output.put_line('ptl_menu_position: ' || sql%rowcount || ' row(s)');

      insert into ptl_config_param (
         id, param_code, param_value, data_type, description, created_by, created_at, updated_by, updated_at,
         row_version
      )
      select
         s.id, s.param_code, case when s.param_code = 'PORTAL_APP_ALIAS' then 'PTL-PORTAL' else s.param_value end,
         s.data_type, s.description, s.created_by, s.created_at, s.updated_by, s.updated_at, s.row_version
        from dcm_config_param s;
      dbms_output.put_line('ptl_config_param: ' || sql%rowcount || ' row(s)');

      insert into ptl_theme_token (
         id, token_code, token_name, token_group, css_variable, token_value, default_value, display_seq, created_by,
         created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.token_code, s.token_name, s.token_group, replace(s.css_variable, '--dcm-', '--ptl-'), s.token_value,
         s.default_value, s.display_seq, s.created_by, s.created_at, s.updated_by, s.updated_at, s.row_version
        from dcm_theme_token s;
      dbms_output.put_line('ptl_theme_token: ' || sql%rowcount || ' row(s)');

      insert into ptl_brand_asset (
         id, asset_code, asset_name, file_name, mime_type, content, show_on_plate, created_by, created_at, updated_by,
         updated_at, row_version
      )
      select
         s.id, s.asset_code, s.asset_name, s.file_name, s.mime_type, s.content, s.show_on_plate, s.created_by,
         s.created_at, s.updated_by, s.updated_at, s.row_version
        from dcm_brand_asset s;
      dbms_output.put_line('ptl_brand_asset: ' || sql%rowcount || ' row(s)');

      insert into ptl_error_log (
         id, module_name, error_message, error_backtrace, context_info, logged_by, logged_at
      )
      select
         s.id, s.module_name, s.error_message, s.error_backtrace, s.context_info, s.logged_by, s.logged_at
        from dcm_error_log s;
      dbms_output.put_line('ptl_error_log: ' || sql%rowcount || ' row(s)');

      insert into ptl_app (
         id, app_code, app_name, description, apex_app_alias, home_page_alias, icon_class, color_hex, display_seq,
         is_active, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.app_code, s.app_name, s.description,
         case when s.apex_app_alias = 'DCM-PORTAL' then 'PTL-PORTAL'
                    when s.apex_app_alias = 'DCM-MASTER' then 'PTL-MASTER'
                    else 'DEMO-' || substr(s.apex_app_alias, 5) end,
         s.home_page_alias, s.icon_class, s.color_hex, s.display_seq, s.is_active, s.created_by, s.created_at,
         s.updated_by, s.updated_at, s.row_version
        from dcm_app s;
      dbms_output.put_line('ptl_app: ' || sql%rowcount || ' row(s)');

      insert into ptl_role (
         id, role_code, role_name, description, is_active, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.role_code, s.role_name, s.description, s.is_active, s.created_by, s.created_at, s.updated_by,
         s.updated_at, s.row_version
        from dcm_role s;
      dbms_output.put_line('ptl_role: ' || sql%rowcount || ' row(s)');

      insert into ptl_user (
         id, user_name, full_name, email, designation, unit_name, is_active, created_by, created_at, updated_by,
         updated_at, row_version, password_hash, password_salt, password_scheme, password_rounds, password_changed_at,
         failed_login_count, is_locked, locked_at, must_change_password
      )
      select
         s.id, s.user_name, s.full_name, s.email, s.designation, s.unit_name, s.is_active, s.created_by, s.created_at,
         s.updated_by, s.updated_at, s.row_version, s.password_hash, s.password_salt, s.password_scheme,
         s.password_rounds, s.password_changed_at, s.failed_login_count, s.is_locked, s.locked_at,
         s.must_change_password
        from dcm_user s;
      dbms_output.put_line('ptl_user: ' || sql%rowcount || ' row(s)');

      insert into ptl_menu (
         id, app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class, display_seq, is_active,
         created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.app_id, s.menu_code, s.menu_name, s.category_code, s.apex_page_alias, s.icon_class, s.display_seq,
         s.is_active, s.created_by, s.created_at, s.updated_by, s.updated_at, s.row_version
        from dcm_menu s;
      dbms_output.put_line('ptl_menu: ' || sql%rowcount || ' row(s)');

      insert into ptl_role_app (
         id, role_id, app_id, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.role_id, s.app_id, s.created_by, s.created_at, s.updated_by, s.updated_at, s.row_version
        from dcm_role_app s;
      dbms_output.put_line('ptl_role_app: ' || sql%rowcount || ' row(s)');

      insert into ptl_user_role (
         id, user_id, role_id, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.user_id, s.role_id, s.created_by, s.created_at, s.updated_by, s.updated_at, s.row_version
        from dcm_user_role s;
      dbms_output.put_line('ptl_user_role: ' || sql%rowcount || ' row(s)');

      insert into ptl_user_pref (
         id, user_id, app_id, position_code, display_code, created_by, created_at, updated_by, updated_at, row_version
      )
      select
         s.id, s.user_id, s.app_id, s.position_code, s.display_code, s.created_by, s.created_at, s.updated_by,
         s.updated_at, s.row_version
        from dcm_user_pref s;
      dbms_output.put_line('ptl_user_pref: ' || sql%rowcount || ' row(s)');

      insert into ptl_activity_log (
         id, user_id, app_id, menu_id, page_alias, page_title, visited_at
      )
      select
         s.id, s.user_id, s.app_id, s.menu_id, s.page_alias, s.page_title, s.visited_at
        from dcm_activity_log s;
      dbms_output.put_line('ptl_activity_log: ' || sql%rowcount || ' row(s)');
      commit;
   exception
      when others then
         rollback;
         l_failed := true;
         dbms_output.put_line('migrate_dcm_to_ptl failed: ' || sqlerrm);
   end;
   set_triggers('enable');
   if l_failed then
      raise_application_error(-20911, 'migrate_dcm_to_ptl failed and was rolled back; see the line above');
   end if;

   for r in (select t.table_name, s.sequence_name
               from user_tables t
               join user_sequences s on s.sequence_name = t.table_name || '_SEQ'
              where t.table_name like 'PTL\_%' escape '\') loop
      reset_sequence(r.table_name, r.sequence_name);
   end loop;
   dbms_output.put_line('migrate_dcm_to_ptl finished');
end;
/
exit

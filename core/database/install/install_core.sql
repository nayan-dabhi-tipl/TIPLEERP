-- ====================================================================================================
-- install_core.sql - installs the core of the ERP portal into the current schema: structure (tables, constraints,
-- views, packages) and the NEUTRAL core seed (lookups, default parameters, default theme, the administrator role).
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed (the scripts have no exit):
--    sql -S -name <connection> @install_core.sql [<admin_user>] < /dev/null
-- The optional argument admin_user names the first administrator: when no user holds the role ERP_ADMIN
-- yet, that user is created (no password, must change it) and gets the role. The password is set afterwards
-- with set_admin_password.sql.
-- Re-runnable: structure scripts skip what exists, every seed merge only inserts missing rows and never updates a value
-- (D-010, D-087), so a system that holds client data is not changed. The core contains no client name, colour or user.
-- Demo data: samples/demo/install_demo.sql. A client's data: clients/<code>/install_client.sql.
-- ====================================================================================================
set define off
set verify off
set feedback on
set define on
column 1 new_value 1
select '' as "1" from dual where 1 = 0;
define p_admin_user = '&1'
set define off

prompt ##### structure #####
@@install_phase_01.sql
@@install_phase_02_db.sql
@@install_phase_03_db.sql

set define off
prompt ##### core seed (insert only) #####
prompt ptl_role (administrator)
@@../data/ptl_role_data.sql
prompt ptl_menu_category
@@../data/ptl_menu_category_data.sql
prompt ptl_menu_position
@@../data/ptl_menu_position_data.sql
prompt ptl_menu_display
@@../data/ptl_menu_display_data.sql
prompt ptl_config_param
@@../data/ptl_config_param_data.sql
@@../data/ptl_config_param_phase_02_data.sql
@@../data/ptl_config_param_phase_03_data.sql
prompt ptl_theme_token (neutral default theme)
@@../data/ptl_theme_token_data.sql
prompt ptl_brand_asset (logo slot)
@@../data/ptl_brand_asset_data.sql
commit;

prompt first administrator
set serveroutput on size unlimited
set define on
declare
   co_admin_user constant varchar2(255 char) := '&p_admin_user';
   l_created     varchar2(1 char);
begin
   if co_admin_user is not null then
      l_created := ptl_portal_pkg.ensure_admin(p_user_name => co_admin_user);
      dbms_output.put_line('ensure_admin(' || co_admin_user || '): '
         || case l_created
               when 'Y' then 'administrator created'
               else 'an administrator already exists, nothing changed'
            end);
      commit;
   end if;
end;
/
set define off

declare
   l_invalid pls_integer;
begin
   select count(*)
     into l_invalid
     from user_objects uo
    where uo.object_name like 'PTL\_%' escape '\'
      and uo.status <> 'VALID';
   if l_invalid > 0 then
      raise_application_error(-20940, 'install_core failed: ' || l_invalid || ' invalid PTL object(s)');
   end if;
end;
/
prompt ===== install_core finished =====

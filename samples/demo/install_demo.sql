-- ====================================================================================================
-- install_demo.sql - loads the DEMO data on top of an installed core: 30 sample applications, 280 menus, three sample
-- roles, the role grants and four sample users with their roles (no passwords: set_initial_passwords.sql in the core
-- install folder sets them in DEV). Run after core/database/install/install_core.sql, from this folder, stdin closed:
--    sql -S -name <connection> @install_demo.sql < /dev/null
-- Re-runnable and insert only: rows that exist are not changed.
-- ====================================================================================================
set define off
set verify off
set feedback on
-- Phase 10A (D-182): refused when ENV_TYPE is PROD
whenever sqlerror exit failure rollback
begin
   ptl_env_pkg.assert_not_prod(p_what => 'install_demo.sql');
end;
/
whenever sqlerror continue none

prompt ptl_role (sample roles)
@@data/ptl_role_data.sql
prompt ptl_app
@@data/ptl_app_data.sql
prompt ptl_menu
@@data/ptl_menu_data.sql
prompt ptl_role_app
@@data/ptl_role_app_data.sql
prompt ptl_user
@@data/ptl_user_data.sql
prompt ptl_user_role
@@data/ptl_user_role_data.sql
commit;
prompt ===== install_demo finished =====

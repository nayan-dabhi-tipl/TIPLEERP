-- ====================================================================================================
-- install_phase_01.sql
-- Phase 01 - Database foundation of the DCM ERP portal.
-- Run as the workspace schema (WKSP_TIPLERP) from SQLcl or SQL Developer, from this folder:
--    @install_phase_01.sql
-- Order: tables (parents before children), packages (log, config, portal), seed data.
-- ====================================================================================================
set define off
whenever sqlerror exit failure rollback

prompt === tables ===
prompt dcm_config_param
@@../ddl/tables/dcm_config_param.sql
prompt dcm_error_log
@@../ddl/tables/dcm_error_log.sql
prompt dcm_brand_asset
@@../ddl/tables/dcm_brand_asset.sql
prompt dcm_theme_token
@@../ddl/tables/dcm_theme_token.sql
prompt dcm_menu_category
@@../ddl/tables/dcm_menu_category.sql
prompt dcm_menu_position
@@../ddl/tables/dcm_menu_position.sql
prompt dcm_menu_display
@@../ddl/tables/dcm_menu_display.sql
prompt dcm_app
@@../ddl/tables/dcm_app.sql
prompt dcm_menu
@@../ddl/tables/dcm_menu.sql
prompt dcm_role
@@../ddl/tables/dcm_role.sql
prompt dcm_role_app
@@../ddl/tables/dcm_role_app.sql
prompt dcm_user
@@../ddl/tables/dcm_user.sql
prompt dcm_user_role
@@../ddl/tables/dcm_user_role.sql
prompt dcm_user_pref
@@../ddl/tables/dcm_user_pref.sql
prompt dcm_activity_log
@@../ddl/tables/dcm_activity_log.sql

prompt === packages ===
prompt dcm_log_pkg
@@../packages/dcm_log_pkg.pks
prompt dcm_config_pkg
@@../packages/dcm_config_pkg.pks
prompt dcm_portal_pkg
@@../packages/dcm_portal_pkg.pks
prompt dcm_log_pkg body
@@../packages/dcm_log_pkg.pkb
prompt dcm_config_pkg body
@@../packages/dcm_config_pkg.pkb
prompt dcm_portal_pkg body
@@../packages/dcm_portal_pkg.pkb

prompt === seed data ===
prompt dcm_menu_category
@@../data/dcm_menu_category_data.sql
prompt dcm_menu_position
@@../data/dcm_menu_position_data.sql
prompt dcm_menu_display
@@../data/dcm_menu_display_data.sql
prompt dcm_config_param
@@../data/dcm_config_param_data.sql
prompt dcm_theme_token
@@../data/dcm_theme_token_data.sql
prompt dcm_brand_asset
@@../data/dcm_brand_asset_data.sql
prompt dcm_app
@@../data/dcm_app_data.sql
prompt dcm_menu
@@../data/dcm_menu_data.sql
prompt dcm_role
@@../data/dcm_role_data.sql
prompt dcm_role_app
@@../data/dcm_role_app_data.sql
prompt dcm_user
@@../data/dcm_user_data.sql
prompt dcm_user_role
@@../data/dcm_user_role_data.sql

prompt === invalid objects (expect no rows) ===
select uo.object_name,
       uo.object_type
  from user_objects uo
  where uo.status = 'INVALID'
    and uo.object_name like 'DCM\_%' escape '\';

prompt === phase 01 install complete ===

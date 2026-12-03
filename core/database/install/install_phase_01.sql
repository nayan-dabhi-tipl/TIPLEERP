-- SUPERSEDED (Phase 03b T36): the baseline manifest (core/database/baseline/manifest.txt) and the runner
-- core/tools/upgrade_core.py install tables, constraints, packages and triggers now; use install_core.sql. This script is kept for reference and may differ
-- from the baseline; it is removed when the documentation is revised (T44).
-- ====================================================================================================
-- install_phase_01.sql
-- Phase 01 - Database foundation of the ERP portal (tables, constraints, three packages). Seed data: install_core.sql.
-- Run as the workspace schema (the portal schema) from SQLcl or SQL Developer, from this folder:
--    @install_phase_01.sql
-- Order: tables (parents before children), later constraints, packages (log, session, config, portal; the specs
-- first), audit triggers (they call ptl_session_pkg).
-- The script does not stop at the first error and does not use 'whenever sqlerror exit', so it cannot end the
-- session that runs it. Check the output: 'show errors' lists compile errors after every package, and the last
-- block raises an error if any PTL object is invalid.
-- ====================================================================================================
set define off

prompt === tables ===
prompt ptl_config_param
@@_run_if_missing.sql TABLE ptl_config_param ../ddl/tables/ptl_config_param.sql
prompt ptl_error_log
@@_run_if_missing.sql TABLE ptl_error_log ../ddl/tables/ptl_error_log.sql
prompt ptl_brand_asset
@@_run_if_missing.sql TABLE ptl_brand_asset ../ddl/tables/ptl_brand_asset.sql
prompt ptl_theme_token
@@_run_if_missing.sql TABLE ptl_theme_token ../ddl/tables/ptl_theme_token.sql
prompt ptl_menu_category
@@_run_if_missing.sql TABLE ptl_menu_category ../ddl/tables/ptl_menu_category.sql
prompt ptl_menu_position
@@_run_if_missing.sql TABLE ptl_menu_position ../ddl/tables/ptl_menu_position.sql
prompt ptl_menu_display
@@_run_if_missing.sql TABLE ptl_menu_display ../ddl/tables/ptl_menu_display.sql
prompt ptl_app
@@_run_if_missing.sql TABLE ptl_app ../ddl/tables/ptl_app.sql
prompt ptl_menu
@@_run_if_missing.sql TABLE ptl_menu ../ddl/tables/ptl_menu.sql
prompt ptl_role
@@_run_if_missing.sql TABLE ptl_role ../ddl/tables/ptl_role.sql
prompt ptl_role_app
@@_run_if_missing.sql TABLE ptl_role_app ../ddl/tables/ptl_role_app.sql
prompt ptl_user
@@_run_if_missing.sql TABLE ptl_user ../ddl/tables/ptl_user.sql
prompt ptl_user_role
@@_run_if_missing.sql TABLE ptl_user_role ../ddl/tables/ptl_user_role.sql
prompt ptl_user_pref
@@_run_if_missing.sql TABLE ptl_user_pref ../ddl/tables/ptl_user_pref.sql
prompt ptl_activity_log
@@_run_if_missing.sql TABLE ptl_activity_log ../ddl/tables/ptl_activity_log.sql
prompt ptl_install_version (class C, insert only)
@@_run_if_missing.sql TABLE ptl_install_version ../ddl/tables/ptl_install_version.sql

prompt === constraints added after the first table scripts ===
prompt ptl_ck_app_apex_app_alias
@@_run_if_missing.sql CONSTRAINT ptl_ck_app_apex_app_alias ../ddl/constraints/ptl_ck_app_apex_app_alias.sql
prompt ptl_ck_app_home_page_alias
@@_run_if_missing.sql CONSTRAINT ptl_ck_app_home_page_alias ../ddl/constraints/ptl_ck_app_home_page_alias.sql
prompt ptl_ck_menu_apex_page_alias
@@_run_if_missing.sql CONSTRAINT ptl_ck_menu_apex_page_alias ../ddl/constraints/ptl_ck_menu_apex_page_alias.sql

prompt === packages ===
prompt ptl_log_pkg
@@../packages/ptl_log_pkg.pks
show errors
prompt ptl_session_pkg (identity seam)
@@../packages/ptl_session_pkg.pks
show errors
prompt ptl_config_pkg
@@../packages/ptl_config_pkg.pks
show errors
prompt ptl_portal_pkg
@@../packages/ptl_portal_pkg.pks
show errors
prompt ptl_log_pkg body
@@../packages/ptl_log_pkg.pkb
show errors
prompt ptl_session_pkg body
@@../packages/ptl_session_pkg.pkb
show errors
prompt ptl_config_pkg body
@@../packages/ptl_config_pkg.pkb
show errors
prompt ptl_portal_pkg body
@@../packages/ptl_portal_pkg.pkb
show errors

prompt === audit triggers (they call ptl_session_pkg, so they come after the packages) ===
@@../ddl/triggers/ptl_app_biu.sql
@@../ddl/triggers/ptl_brand_asset_biu.sql
@@../ddl/triggers/ptl_config_param_biu.sql
@@../ddl/triggers/ptl_install_version_bud.sql
@@../ddl/triggers/ptl_menu_biu.sql
@@../ddl/triggers/ptl_menu_category_biu.sql
@@../ddl/triggers/ptl_menu_display_biu.sql
@@../ddl/triggers/ptl_menu_position_biu.sql
@@../ddl/triggers/ptl_role_app_biu.sql
@@../ddl/triggers/ptl_role_biu.sql
@@../ddl/triggers/ptl_theme_token_biu.sql
@@../ddl/triggers/ptl_user_biu.sql
@@../ddl/triggers/ptl_user_pref_biu.sql
@@../ddl/triggers/ptl_user_role_biu.sql

@@_compile_invalid.sql
prompt === invalid objects (expect no rows) ===
select uo.object_name,
       uo.object_type
  from user_objects uo
  where uo.status = 'INVALID'
    and uo.object_name like 'PTL\_%' escape '\';

declare
   l_invalid pls_integer;
begin
   select count(uo.object_name)
     into l_invalid
     from user_objects uo
    where uo.status = 'INVALID'
      and uo.object_name like 'PTL\_%' escape '\';
   if l_invalid > 0 then
      raise_application_error(-20900, 'Phase 01 install failed: ' || l_invalid || ' invalid PTL object(s).');
   end if;
end;
/

prompt === phase 01 install complete ===

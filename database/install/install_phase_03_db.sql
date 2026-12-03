-- ====================================================================================================
-- install_phase_03_db.sql
-- Phase 03 - database part of the portal landing page: parameters, colour changes, four views, package
-- ptl_portal_ui_pkg. Run as the workspace schema (WKSP_TIPLERP) from SQLcl, from this folder, after
-- install_phase_02_db.sql:
--    @install_phase_03_db.sql
-- Re-runnable. The last block raises an error if any PTL object is invalid.
-- ====================================================================================================
set define off
set verify off
set feedback on

prompt === parameters and colours ===
@@../data/ptl_config_param_phase_03_data.sql
@@../data/ptl_theme_token_data.sql
@@../data/ptl_theme_token_phase_03_data.sql
commit;

prompt === views ===
@@../ddl/views/ptl_user_menu_v.sql
@@../ddl/views/ptl_user_app_v.sql
@@../ddl/views/ptl_recent_page_v.sql
@@../ddl/views/ptl_most_used_app_v.sql

prompt === package ptl_portal_ui_pkg ===
@@../packages/ptl_portal_ui_pkg.pks
show errors
@@../packages/ptl_portal_ui_pkg.pkb
show errors

declare
   l_invalid pls_integer;
begin
   select count(*) into l_invalid from user_objects uo where uo.object_name like 'PTL%' and uo.status <> 'VALID';
   if l_invalid > 0 then
      raise_application_error(-20930, l_invalid || ' invalid PTL object(s) after the phase 03 install');
   end if;
end;
/
prompt === phase 03 database install finished ===

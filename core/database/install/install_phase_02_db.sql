-- SUPERSEDED (Phase 03b T36): the baseline manifest (core/database/baseline/manifest.txt) and the runner
-- core/tools/upgrade_core.py install the login columns and the authentication package now; use install_core.sql. This script is kept for reference and may differ
-- from the baseline; it is removed when the documentation is revised (T44).
-- ====================================================================================================
-- install_phase_02_db.sql
-- Phase 02, part 1 - database addendum for the master application (DBA-01 to DBA-08 and the login columns).
-- Run as the workspace schema (the portal schema) from SQLcl, from this folder, after install_phase_01.sql:
--    @install_phase_02_db.sql
-- Re-runnable: the ptl_user change script runs only when the column password_hash does not exist yet.
-- The script does not use 'whenever sqlerror exit'. Check the output: 'show errors' lists compile errors after
-- every package, and the last block raises an error if any PTL object is invalid.
-- ====================================================================================================
set define on
set verify off
set feedback on

prompt === ptl_user login columns (change script, once) ===
column change_script new_value change_script noprint
select case
          when count(utc.column_name) = 0 then '../ddl/changes/phase_02_ptl_user_login.sql'
          else 'skip_change.sql'
       end as change_script
  from user_tab_columns utc
 where utc.table_name = 'PTL_USER'
   and utc.column_name = 'PASSWORD_HASH';
@@&change_script
set define off

prompt === packages ===
prompt ptl_log_pkg
@@../packages/ptl_log_pkg.pks
show errors
prompt ptl_config_pkg
@@../packages/ptl_config_pkg.pks
show errors
prompt ptl_portal_pkg
@@../packages/ptl_portal_pkg.pks
show errors
prompt ptl_auth_pkg
@@../packages/ptl_auth_pkg.pks
show errors
prompt ptl_log_pkg body
@@../packages/ptl_log_pkg.pkb
show errors
prompt ptl_config_pkg body
@@../packages/ptl_config_pkg.pkb
show errors
prompt ptl_portal_pkg body
@@../packages/ptl_portal_pkg.pkb
show errors
prompt ptl_auth_pkg body
@@../packages/ptl_auth_pkg.pkb
show errors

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
      raise_application_error(-20900, 'Phase 02 database install failed: ' || l_invalid || ' invalid PTL object(s).');
   end if;
end;
/

prompt === phase 02 database install complete ===

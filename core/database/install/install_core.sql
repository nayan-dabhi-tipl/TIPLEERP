-- ====================================================================================================
-- install_core.sql - installs or upgrades the core of the ERP portal in the connected schema (Phase 03b T36).
-- Run as the portal schema in SQLcl, FROM THIS FOLDER (the runner is called with a relative path), stdin closed:
--    sql -S -name <connection> @install_core.sql <schema> [<workspace>] [<app_id_base>] [<base_url>] \
--        [<admin_user>] [<runner_connection>] < /dev/null      (write - for a parameter you do not give)
--    schema      the database user you are connected as (checked: the install refuses another schema)
--    workspace   APEX workspace name (printed; used by install_apex)
--    app_id_base application id base, 1 to 5 digits (default 1100; printed; used by install_apex)
--    base_url    base address of the portal, stored in PORTAL_BASE_URL while it is still NOT_SET
--    admin_user  first administrator, created only when no user holds ERP_ADMIN (no password: set_admin_password.sql)
--    runner_connection  the saved SQLcl connection the runner uses (default: PTL_SQLCL_CONNECTION or TIPLERP)
-- What it does: guards, then the runner (core/tools/upgrade_core.py: the baseline manifest and the numbered upgrade
-- scripts, every script once, recorded in ptl_install_version), then checks (no FAILED script, no invalid object),
-- the first administrator and the base address. Fresh install and upgrade are the same run; a system that holds client
-- data is not changed (insert-only seeds, client tables never touched). Demo data: samples/demo/install_demo.sql; a
-- client's data: clients/<code>/install_client.sql.
-- ====================================================================================================
set define on
set verify off
set feedback off
set serveroutput on size unlimited
whenever sqlerror exit failure rollback
column 1 new_value 1 noprint
column 2 new_value 2 noprint
column 3 new_value 3 noprint
column 4 new_value 4 noprint
column 5 new_value 5 noprint
column 6 new_value 6 noprint
set termout off
select '' as "1", '' as "2", '' as "3", '' as "4", '' as "5", '' as "6" from dual where 1 = 0;
-- SQLcl cannot take an empty argument: write - for a parameter you do not give
column p_schema new_value p_schema noprint
column p_workspace new_value p_workspace noprint
column p_app_id_base new_value p_app_id_base noprint
column p_base_url new_value p_base_url noprint
column p_admin_user new_value p_admin_user noprint
column p_connection new_value p_connection noprint
select case when '&1' = '-' then '' else '&1' end as p_schema,
       case when '&2' = '-' then '' else '&2' end as p_workspace,
       case when '&3' = '-' then '' else '&3' end as p_app_id_base,
       case when '&4' = '-' then '' else '&4' end as p_base_url,
       case when '&5' = '-' then '' else '&5' end as p_admin_user,
       case when '&6' = '-' then '' else '&6' end as p_connection
  from dual;
column conn_opt new_value conn_opt noprint
select case when '&p_connection' is null then '' else '--connection &p_connection' end as conn_opt from dual;
column started new_value started noprint
select to_char(localtimestamp, 'YYYY-MM-DD"T"HH24:MI:SS.FF6') as started from dual;
set termout on

prompt ##### guards #####
declare
   co_schema      constant varchar2(128 char) := upper('&p_schema');
   co_app_id_base constant varchar2(10 char) := '&p_app_id_base';
begin
   if co_schema is null then
      raise_application_error(-20960, 'install_core refused: the schema parameter is required (the first argument)');
   end if;
   if user <> co_schema then
      raise_application_error(-20961, 'install_core refused: connected as ' || user
         || ' but the schema parameter is ' || co_schema);
   end if;
   if co_app_id_base is not null and not regexp_like(co_app_id_base, '^[0-9]{1,5}$') then
      raise_application_error(-20962, 'install_core refused: app_id_base must be 1 to 5 digits');
   end if;
   dbms_output.put_line('schema ' || co_schema || ', workspace ' || coalesce('&p_workspace', '(not given)')
      || ', application id base ' || coalesce(co_app_id_base, '1100 (default)'));
end;
/

prompt ##### runner: baseline and numbered upgrade scripts #####
host python3 ../../tools/upgrade_core.py --expect-user &p_schema &conn_opt

prompt ##### checks #####
declare
   l_rows    pls_integer;
   l_failed  pls_integer;
   l_invalid pls_integer;
begin
   select count(*) into l_rows from ptl_install_version;
   if l_rows = 0 then
      raise_application_error(-20963, 'install_core failed: ptl_install_version is empty, the runner did not run');
   end if;
   select count(*)
     into l_failed
     from ptl_install_version v
    where v.status = 'FAILED'
      and v.applied_at >= to_timestamp('&started', 'YYYY-MM-DD"T"HH24:MI:SS.FF6');
   if l_failed > 0 then
      raise_application_error(-20964, 'install_core failed: ' || l_failed
         || ' script(s) failed in this run (see ptl_install_version)');
   end if;
   select count(*)
     into l_invalid
     from user_objects uo
    where uo.status <> 'VALID'
      and uo.object_name like 'PTL\_%' escape '\';
   if l_invalid > 0 then
      raise_application_error(-20965, 'install_core failed: ' || l_invalid || ' invalid ptl_ object(s)');
   end if;
   dbms_output.put_line('checks passed: ' || l_rows || ' version row(s), no failed script, no invalid object');
end;
/

prompt ##### first administrator and base address #####
declare
   co_admin_user constant varchar2(255 char) := '&p_admin_user';
   co_base_url   constant varchar2(1000 char) := q'~&p_base_url~';
   co_app_id_base constant varchar2(10 char) := '&p_app_id_base';
   -- the id plan (D-078): business applications from base + 10 to base + 99; the default base is 1100
   co_default_base constant pls_integer := 1100;
   l_shipped_range varchar2(30 char) := to_char(co_default_base + 10) || '-' || to_char(co_default_base + 99);
   l_base_range    varchar2(30 char);
   l_created     varchar2(1 char);
begin
   if co_admin_user is not null then
      l_created := ptl_portal_pkg.ensure_admin(p_user_name => co_admin_user);
      dbms_output.put_line('ensure_admin(' || co_admin_user || '): '
         || case l_created
               when 'Y' then 'administrator created; set the password with set_admin_password.sql'
               else 'an administrator already exists, nothing changed'
            end);
   end if;
   if co_base_url is not null then
      if ptl_config_pkg.get_text(p_param_code => 'PORTAL_BASE_URL') = 'NOT_SET' then
         ptl_config_pkg.set_value(p_param_code => 'PORTAL_BASE_URL', p_param_value => co_base_url);
         dbms_output.put_line('PORTAL_BASE_URL stored');
      else
         dbms_output.put_line('PORTAL_BASE_URL already set, not changed');
      end if;
   end if;
   -- APP_ID_RANGE follows the app_id_base parameter while it still holds the range of the default base (D-171)
   if co_app_id_base is not null then
      l_base_range := to_char(to_number(co_app_id_base) + 10) || '-' || to_char(to_number(co_app_id_base) + 99);
      if ptl_config_pkg.get_text(p_param_code => 'APP_ID_RANGE') = l_shipped_range
         and l_base_range <> l_shipped_range
      then
         ptl_config_pkg.set_value(p_param_code => 'APP_ID_RANGE', p_param_value => l_base_range);
         dbms_output.put_line('APP_ID_RANGE stored: ' || l_base_range);
      else
         dbms_output.put_line('APP_ID_RANGE not changed');
      end if;
   end if;
   commit;
end;
/
prompt ===== install_core finished =====

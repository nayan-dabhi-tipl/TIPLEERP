-- =====================================================================================================================
-- setup.sql - the one-time ADMIN setup of the ERP portal: the provisioning "robot" (Phase 7, D-173, D-176).
-- Run as ADMIN in OCI Database Actions > SQL with "Run Script" (F5), after precheck.sql reported OK.
-- Safe to run again, also after a run that stopped half way: what exists is kept or replaced, nothing is dropped.
-- It stops at the first error and says where; a compile error is listed line by line from dba_errors.
-- No password is created or stored anywhere.
-- It holds no value of a particular database: it DETECTS where the portal is (the schema that owns the core table
-- PTL_APP, its APEX workspace and its default tablespace), prints what it found and stops with a clear message when the
-- answer is not unique. Then the values can be set in the marked block below (no password there).
-- What it makes:
--    user PTL_PROVISIONER (NO AUTHENTICATION: nobody can sign in as it) with direct grants only,
--    tables PTL_PROVISION_LOG, PTL_PROVISION_JOB_RESULT and PTL_ROBOT_CONFIG (the robot's limits, read only for the
--    portal) and the package PTL_PROVISION in that schema, EXECUTE on the package for the portal schema only.
-- It ends with "SETUP OK (steps 1-5)" and "Robot not proven yet - run selftest.sql": the self-test is the separate
-- script selftest.sql (creates a test schema through the package, checks it and drops it again).
-- =====================================================================================================================
set serveroutput on

-- state for the result section: only the end of step 5 sets STEPS_OK, so a block that did not compile or did not
-- finish can never be reported as OK (also not with a state left over from an earlier run in this session)
begin
   dbms_application_info.set_client_info('PTL_SETUP:STARTED');
end;
/

declare
   -- ==================================================================================================================
   -- VALUES THE DB ADMINISTRATOR MAY SET. Leave them null: then the portal schema, its workspace and its tablespace are
   -- detected, and the robot's limits keep their current values (on the first run: prefix ERP_, largest quota 102400
   -- MB, default quota 1024 MB). A value set here is written to PTL_PROVISIONER.PTL_ROBOT_CONFIG.
   co_set_portal_schema    constant varchar2(128) := null;   -- the schema that owns the core table PTL_APP
   co_set_workspace        constant varchar2(255) := null;   -- the APEX workspace of the portal
   co_set_tablespace       constant varchar2(128) := null;   -- the tablespace of new application schemas
   co_set_schema_prefix    constant varchar2(10)  := null;   -- prefix of every application schema, e.g. ERP_
   co_set_max_quota_mb     constant pls_integer   := null;   -- largest quota in MB the robot gives a schema
   co_set_default_quota_mb constant pls_integer   := null;   -- quota in MB when the portal gives none
   -- ==================================================================================================================

   -- names of the product (not of a database)
   co_mode          constant varchar2(10)  := 'SETUP';               -- SETUP (setup.sql) or UPGRADE (upgrade_robot_*)
   co_robot         constant varchar2(128) := 'PTL_PROVISIONER';     -- the robot schema this script creates
   co_core_table    constant varchar2(128) := 'PTL_APP';             -- a core table: its owner is the portal schema
   co_portal_alias  constant varchar2(30)  := 'PTL-PORTAL';          -- alias of the portal application
   co_apex_role     constant varchar2(128) := 'APEX_ADMINISTRATOR_ROLE';
   co_catalog_role  constant varchar2(128) := 'SELECT_CATALOG_ROLE';
   co_robot_quota   constant varchar2(20)  := '100M';                -- for the robot's own tables
   -- first values of the robot's limits (written only when PTL_ROBOT_CONFIG does not hold them yet)
   co_first_prefix        constant varchar2(10) := 'ERP_';
   co_first_max_quota_mb  constant pls_integer  := 102400;
   co_first_def_quota_mb  constant pls_integer  := 1024;

   l_step      varchar2(200);
   l_count     pls_integer;
   l_src       clob;
   l_portal    varchar2(128);
   l_workspace varchar2(255);
   l_tablespace varchar2(128);
   l_grantee   varchar2(128);

   procedure p(p_text in varchar2 default null) is
   begin
      dbms_output.put_line(p_text);
   end p;

   procedure head(p_text in varchar2) is
   begin
      l_step := p_text;
      p;
      p('== ' || p_text || ' ' || rpad('=', greatest(3, 100 - length(p_text)), '='));
   end head;

   procedure run(p_sql in varchar2) is
   begin
      execute immediate p_sql;
      p('   done: ' || substr(p_sql, 1, 150));
   end run;

   -- compiles one unit; on a compile error (ORA-24344) prints the lines of dba_errors, then stops the setup
   procedure compile_unit(p_src in clob, p_type in varchar2) is
      e_compiled_with_errors exception;
      pragma exception_init(e_compiled_with_errors, -24344);
      l_lines pls_integer := 0;
   begin
      execute immediate p_src;
      p('   done: ' || lower(p_type));
   exception
      when e_compiled_with_errors then
         p('   COMPILE ERRORS in ' || co_robot || '.PTL_PROVISION (' || p_type || '):');
         for e in (select d.type, d.line, d.position, d.attribute, d.text
                     from dba_errors d
                    where d.owner = co_robot
                      and d.name = 'PTL_PROVISION'
                      and d.type = p_type
                    order by d.sequence) loop
            l_lines := l_lines + 1;
            p('   ' || rpad(e.type, 13) || ' line ' || lpad(e.line, 4) || ' pos ' || lpad(e.position, 3) || ' '
              || e.attribute || ': ' || replace(e.text, chr(10), ' '));
         end loop;
         if l_lines = 0 then
            p('   (dba_errors has no lines for it)');
         end if;
         raise_application_error(-20800,
            'The ' || lower(p_type) || ' PTL_PROVISION has compile errors (listed above).');
   end compile_unit;

   function placeholders(p_text in clob) return clob is
   begin
      return replace(p_text, '#ROBOT#', co_robot);
   end placeholders;

   -- one limit of the robot in PTL_ROBOT_CONFIG (dynamic: the table is made by this script). A missing key gets
   -- p_value. An existing key changes only when p_override (the administrator set the value above); a different
   -- detected value is reported and the stored one kept, so a run never widens the robot's limits by itself.
   procedure put_config(
      p_key         in varchar2,
      p_value       in varchar2,
      p_override    in boolean,
      p_description in varchar2
   ) is
      l_old varchar2(4000);
   begin
      execute immediate 'select max(c.config_value) from ' || co_robot || '.ptl_robot_config c where c.config_key = :k'
         into l_old using p_key;
      execute immediate 'select count(*) from ' || co_robot || '.ptl_robot_config c where c.config_key = :k'
         into l_count using p_key;
      if l_count = 0 then
         execute immediate 'insert into ' || co_robot || '.ptl_robot_config (config_key, config_value, description)'
                           || ' values (:k, :v, :d)' using p_key, p_value, p_description;
         p('   ' || rpad(p_key, 24) || p_value || '   (new)');
      elsif p_override and coalesce(l_old, '-') <> coalesce(p_value, '-') then
         execute immediate 'update ' || co_robot || '.ptl_robot_config c set c.config_value = :v,'
                           || ' c.updated_on = systimestamp, c.updated_by = user where c.config_key = :k'
            using p_value, p_key;
         p('   ' || rpad(p_key, 24) || p_value || '   (changed from ' || l_old || ', set in this script)');
      elsif p_value is not null and coalesce(l_old, '-') <> p_value then
         p('   ' || rpad(p_key, 24) || l_old || '   (kept; detected now: ' || p_value
           || ' - set it in the block at the top to change it)');
      else
         p('   ' || rpad(p_key, 24) || l_old || '   (kept)');
      end if;
   end put_config;

   function config_value(p_key in varchar2) return varchar2 is
      l_value varchar2(4000);
   begin
      execute immediate 'select max(c.config_value) from ' || co_robot || '.ptl_robot_config c where c.config_key = :k'
         into l_value using p_key;
      return l_value;
   end config_value;
begin
   dbms_output.enable(null);
   dbms_application_info.set_client_info('PTL_SETUP:STEPS_RUNNING');
   p('PTL ' || co_mode || ' - ' || to_char(systimestamp, 'YYYY-MM-DD HH24:MI:SS TZR') || ' - run by ' || user);
   if user <> 'ADMIN' then
      raise_application_error(-20800, 'Run this script as ADMIN (now: ' || user || ').');
   end if;

   -- ------------------------------------------------------------------ 0
   head('0. Where the portal is (detected)');
   if co_set_portal_schema is not null then
      l_portal := dbms_assert.simple_sql_name(upper(co_set_portal_schema));
      p('   portal schema .......... ' || l_portal || '   (set at the top of this script)');
   else
      select count(*), max(t.owner) into l_count, l_portal from dba_tables t where t.table_name = co_core_table;
      if l_count <> 1 then
         for r in (select t.owner from dba_tables t where t.table_name = co_core_table order by t.owner) loop
            p('   candidate: ' || r.owner);
         end loop;
         raise_application_error(-20800, case when l_count = 0
            then 'No schema owns the table ' || co_core_table || ': install the portal first.'
            else 'More than one schema owns ' || co_core_table || ': set co_set_portal_schema at the top.' end);
      end if;
      p('   portal schema .......... ' || l_portal || '   (owner of ' || co_core_table || ')');
   end if;
   if co_set_workspace is not null then
      l_workspace := upper(co_set_workspace);
      p('   APEX workspace ......... ' || l_workspace || '   (set at the top of this script)');
   else
      execute immediate 'select count(distinct a.workspace), max(a.workspace) from apex_applications a'
                        || ' where a.owner = :o and a.alias = :a'
         into l_count, l_workspace using l_portal, co_portal_alias;
      if l_count <> 1 then
         execute immediate 'select count(*), max(w.workspace_name) from apex_workspace_schemas w where w.schema = :o'
            into l_count, l_workspace using l_portal;
      end if;
      if l_count <> 1 then
         raise_application_error(-20800, 'The APEX workspace of ' || l_portal || ' is not unique (' || l_count
            || ' found): set co_set_workspace at the top.');
      end if;
      p('   APEX workspace ......... ' || l_workspace || '   (of the application ' || co_portal_alias || ')');
   end if;
   if not regexp_like(l_workspace, '^[A-Z0-9_$#]{1,255}$') then
      raise_application_error(-20800, 'Workspace name ' || l_workspace || ' has characters the robot does not accept.');
   end if;
   if co_set_tablespace is not null then
      l_tablespace := dbms_assert.simple_sql_name(upper(co_set_tablespace));
      p('   tablespace ............. ' || l_tablespace || '   (set at the top of this script)');
   else
      select max(u.default_tablespace) into l_tablespace from dba_users u where u.username = l_portal;
      p('   tablespace ............. ' || l_tablespace || '   (default tablespace of ' || l_portal || ')');
   end if;
   select count(*) into l_count from dba_tablespaces t where t.tablespace_name = l_tablespace;
   if l_count = 0 then
      raise_application_error(-20800, 'Tablespace ' || l_tablespace || ' does not exist.');
   end if;
   if co_set_schema_prefix is not null and not regexp_like(upper(co_set_schema_prefix), '^[A-Z][A-Z0-9]{0,8}_$') then
      raise_application_error(-20800,
         'co_set_schema_prefix must be a capital letter, up to 8 capital letters or digits and a closing _.');
   end if;
   if co_set_max_quota_mb is not null and co_set_max_quota_mb < 1
      or co_set_default_quota_mb is not null and co_set_default_quota_mb < 1
   then
      raise_application_error(-20800, 'The quotas must be at least 1 MB.');
   end if;

   -- ------------------------------------------------------------------ 1
   head('1. Robot user ' || co_robot);
   select count(*) into l_count from dba_users d where d.username = co_robot;
   if l_count = 0 and co_mode = 'UPGRADE' then
      raise_application_error(-20800, co_robot || ' does not exist: run setup.sql instead of this upgrade.');
   elsif l_count = 0 then
      run('create user ' || co_robot || ' no authentication default tablespace ' || l_tablespace
          || ' quota ' || co_robot_quota || ' on ' || l_tablespace);
   else
      p('   exists already: made sure it has no password and its quota');
      run('alter user ' || co_robot || ' no authentication');
      run('alter user ' || co_robot || ' quota ' || co_robot_quota || ' on ' || l_tablespace);
   end if;

   -- ------------------------------------------------------------------ 2
   -- Direct grants only: roles are not active inside a definer-rights package. The role for APEX is the one exception:
   -- it is used only by the robot's own one-off scheduler jobs, which run with the owner's default roles (D-173).
   head('2. Privileges of ' || co_robot || ' (direct grants)');
   run('grant create session, create table, create view, create sequence, create procedure, create trigger, '
       || 'create type, create synonym, create materialized view, create job to ' || co_robot || ' with admin option');
   run('grant create user, alter user, drop user to ' || co_robot);
   -- CREATE ANY INDEX: the primary key of a table that the robot creates in a new schema is an index in that schema
   -- (fix 2: without it CREATE TABLE ... PRIMARY KEY in another schema fails with ORA-01031)
   run('grant create any table, create any index, create any synonym, grant any object privilege, '
       || 'select any dictionary to ' || co_robot);
   run('grant ' || co_apex_role || ' to ' || co_robot);
   -- SELECT_CATALOG_ROLE is a fallback only: the robot's jobs use it when a dictionary view cannot be read with the
   -- direct grant SELECT ANY DICTIONARY. Without it the robot still works where the direct grant is enough.
   begin
      run('grant ' || co_catalog_role || ' to ' || co_robot);
   exception
      when others then
         p('   WARNING: ' || co_catalog_role || ' could not be granted (' || sqlerrm || '); continuing without it');
   end;
   run('alter user ' || co_robot || ' default role all');

   -- ------------------------------------------------------------------ 3
   head('3. Tables of the robot');
   select count(*) into l_count from dba_tables d where d.owner = co_robot and d.table_name = 'PTL_PROVISION_LOG';
   if l_count = 0 then
      run('create table ' || co_robot || '.ptl_provision_log (
              log_id       number generated always as identity not null,
              logged_at    timestamp with local time zone default systimestamp not null,
              action_code  varchar2(30 char) not null,
              schema_name  varchar2(128 char),
              status_code  varchar2(10 char) not null,
              detail       varchar2(4000 char),
              session_user varchar2(128 char),
              client_id    varchar2(256 char),
              constraint ptl_pk_provision_log primary key (log_id),
              constraint ptl_ck_provision_log_status check (status_code in (''START'', ''OK'', ''ERROR'', ''INFO''))
           )');
      run('create index ptl_provision_log_idx1 on ' || co_robot || '.ptl_provision_log (schema_name, action_code)');
   else
      p('   PTL_PROVISION_LOG exists already (kept with its rows)');
   end if;
   select count(*)
     into l_count
     from dba_tables d
    where d.owner = co_robot
      and d.table_name = 'PTL_PROVISION_JOB_RESULT';
   if l_count = 0 then
      run('create table ' || co_robot || '.ptl_provision_job_result (
              job_name    varchar2(128 char) not null,
              result_text varchar2(4000 char),
              finished_at timestamp with local time zone default systimestamp not null,
              constraint ptl_pk_provision_job_result primary key (job_name)
           )');
   else
      p('   PTL_PROVISION_JOB_RESULT exists already');
   end if;
   -- the robot's limits (D-176): its own table, read only for the portal (no grant on it); the package reads them at
   -- every call, so the portal can never widen what the robot may do
   select count(*)
     into l_count
     from dba_tables d
    where d.owner = co_robot
      and d.table_name = 'PTL_ROBOT_CONFIG';
   if l_count = 0 then
      run('create table ' || co_robot || '.ptl_robot_config (
              config_key   varchar2(60 char) not null,
              config_value varchar2(4000 char),
              description  varchar2(1000 char),
              updated_on   timestamp with local time zone default systimestamp not null,
              updated_by   varchar2(128 char) default user not null,
              constraint ptl_pk_robot_config primary key (config_key)
           )');
   else
      p('   PTL_ROBOT_CONFIG exists already (its values are kept unless set at the top)');
   end if;
   p('   limits of the robot (' || co_robot || '.PTL_ROBOT_CONFIG):');
   put_config('PROXY_GRANTEE', l_portal, co_set_portal_schema is not null,
              'The portal schema: the only caller, proxy of every application schema, grantee of its tables.');
   put_config('ALLOWED_WORKSPACE', l_workspace, co_set_workspace is not null,
              'The only APEX workspace application schemas are added to.');
   put_config('DEFAULT_TABLESPACE', l_tablespace, co_set_tablespace is not null,
              'Tablespace of every application schema.');
   put_config('ALLOWED_SCHEMA_PREFIX', coalesce(upper(co_set_schema_prefix), co_first_prefix),
              co_set_schema_prefix is not null, 'Every application schema name starts with it.');
   put_config('MAX_QUOTA_MB', to_char(coalesce(co_set_max_quota_mb, co_first_max_quota_mb)),
              co_set_max_quota_mb is not null, 'Largest quota in MB of an application schema.');
   put_config('DEFAULT_QUOTA_MB', to_char(coalesce(co_set_default_quota_mb, co_first_def_quota_mb)),
              co_set_default_quota_mb is not null, 'Quota in MB when the portal gives none.');
   commit;
   l_grantee := dbms_assert.simple_sql_name(config_value('PROXY_GRANTEE'));
   if to_number(config_value('DEFAULT_QUOTA_MB')) > to_number(config_value('MAX_QUOTA_MB')) then
      raise_application_error(-20800, 'DEFAULT_QUOTA_MB is larger than MAX_QUOTA_MB.');
   end if;

   -- ------------------------------------------------------------------ 4
   head('4. Package ' || co_robot || '.PTL_PROVISION');
   l_src := placeholders(q'~create or replace package #ROBOT#.ptl_provision authid definer is
   -- =================================================================================================
   -- ptl_provision - the provisioning robot of the ERP portal (Phase 7, D-173, D-176). Owned by #ROBOT#
   -- (NO AUTHENTICATION), executed only by the portal schema (PROXY_GRANTEE). It creates, describes and
   -- drops the application schemas <ALLOWED_SCHEMA_PREFIX><NAME> and nothing else. Every limit (workspace,
   -- portal schema, prefix, quotas, tablespace) is read from #ROBOT#.PTL_ROBOT_CONFIG at every call; the
   -- portal cannot change that table. Every call is written to ptl_provision_log.
   -- The DDL commits (as DDL always does): call it outside a transaction that must stay open.
   -- =================================================================================================
   -- the schema p_schema (the allowed prefix + capital letters, digits or _, at most 30 characters, must not
   -- exist): NO AUTHENTICATION, quota (null = DEFAULT_QUOTA_MB, at most MAX_QUOTA_MB) on DEFAULT_TABLESPACE,
   -- the developer privileges, proxy CONNECT THROUGH the portal schema, assigned to ALLOWED_WORKSPACE, tables
   -- APP_USERS and APP_SETTINGS with SELECT, INSERT, UPDATE, DELETE for the portal schema. A failure drops
   -- the partly created schema again.
   procedure create_app_schema(
      p_schema   in varchar2,
      p_quota_mb in pls_integer default null
   );

   -- private synonyms in a schema made by this package for the caller's PTL_ objects (comma separated names).
   -- The caller grants the object privileges on its own objects.
   procedure create_synonyms(
      p_schema      in varchar2,
      p_object_list in varchar2
   );

   -- only a schema made by this package, only while it holds nothing but what the package made: removes it from
   -- the workspace and drops it
   procedure drop_app_schema(p_schema in varchar2);

   -- status for the Admin Console, JSON: schema, exists, createdByRobot, inWorkspace, proxyOk, objectCount,
   -- quotaMb, usedMb. Reads only (the workspace check runs as a short scheduler job, see the body).
   function schema_info(p_schema in varchar2) return clob;

   -- the robot's limits as JSON (every key of PTL_ROBOT_CONFIG as text, VERSION, and DB_REGION when the dictionary
   -- shows it), read by the portal (ptl_env_pkg.load_robot_config). Reads only.
   function get_config return clob;
end ptl_provision;~');
   compile_unit(l_src, 'PACKAGE');

   l_src := placeholders(q'~create or replace package body #ROBOT#.ptl_provision is
   -- Every limit comes from PTL_ROBOT_CONFIG at call time (cfg_*; D-176): nothing of a particular database is written
   -- in this code. Only DIRECT privileges count inside this definer-rights package; roles are off. Therefore the body
   -- names no
   -- DBA_ view and no APEX object statically (it always compiles): ALL_USERS is read directly; the other dictionary
   -- views are read with dynamic SQL in this session and, when that is refused, inside a one-off scheduler job of
   -- #ROBOT#, which runs with the owner's default roles (SELECT_CATALOG_ROLE, APEX_ADMINISTRATOR_ROLE). APEX calls
   -- always run in such a job (D-173).
   co_schema_max     constant pls_integer := 30;
   co_robot_version  constant varchar2(10) := '2';
   co_object_pattern constant varchar2(40) := '^PTL_[A-Z0-9_$#]{1,124}$';
   co_job_timeout_s  constant pls_integer := 120;
   co_max_objects    constant pls_integer := 100;
   co_action_create  constant varchar2(30) := 'CREATE_SCHEMA';
   co_action_drop    constant varchar2(30) := 'DROP_SCHEMA';
   co_action_synonym constant varchar2(30) := 'CREATE_SYNONYMS';
   co_ok             constant varchar2(10) := 'OK';
   co_job_error      constant varchar2(10) := 'ERROR: ';
   co_sql_log_len    constant pls_integer := 1000;
   co_err_invalid    constant pls_integer := -20801;
   co_err_exists     constant pls_integer := -20802;
   co_err_not_robot  constant pls_integer := -20803;
   co_err_foreign    constant pls_integer := -20804;
   co_err_apex       constant pls_integer := -20805;
   co_err_failed     constant pls_integer := -20806;
   co_err_dictionary constant pls_integer := -20807;
   co_err_config     constant pls_integer := -20808;
   e_no_view         exception;
   e_no_privilege    exception;
   pragma exception_init(e_no_view, -942);
   pragma exception_init(e_no_privilege, -1031);
   g_failed_sql      varchar2(1000);   -- SQL text of the statement that failed last (for the error message)

   -- ---------------------------------------------------------------- helpers
   procedure log_event(
      p_action in varchar2,
      p_schema in varchar2,
      p_status in varchar2,
      p_detail in varchar2
   ) is
      pragma autonomous_transaction;
   begin
      insert into ptl_provision_log (action_code, schema_name, status_code, detail, session_user, client_id)
      values (p_action, p_schema, p_status, substr(p_detail, 1, 4000),
              sys_context('userenv', 'session_user'), sys_context('userenv', 'client_identifier'));
      commit;
   end log_event;

   -- ---------------------------------------------------------------- limits (PTL_ROBOT_CONFIG)
   function cfg(p_key in varchar2) return varchar2 is
      l_value varchar2(4000);
   begin
      select max(c.config_value) into l_value from ptl_robot_config c where c.config_key = p_key;
      if l_value is null then
         raise_application_error(co_err_config, 'The robot setting ' || p_key || ' is missing in #ROBOT#.'
            || 'PTL_ROBOT_CONFIG. The DB administrator runs setup.sql again.');
      end if;
      return l_value;
   end cfg;

   function cfg_grantee return varchar2 is
   begin
      return dbms_assert.simple_sql_name(cfg('PROXY_GRANTEE'));
   end cfg_grantee;

   function cfg_tablespace return varchar2 is
   begin
      return dbms_assert.simple_sql_name(cfg('DEFAULT_TABLESPACE'));
   end cfg_tablespace;

   function cfg_workspace return varchar2 is
      l_value varchar2(4000) := cfg('ALLOWED_WORKSPACE');
   begin
      if not regexp_like(l_value, '^[A-Z0-9_$#]{1,255}$') then
         raise_application_error(co_err_config, 'The robot setting ALLOWED_WORKSPACE is not a workspace name.');
      end if;
      return l_value;
   end cfg_workspace;

   function cfg_prefix return varchar2 is
      l_value varchar2(4000) := cfg('ALLOWED_SCHEMA_PREFIX');
   begin
      if not regexp_like(l_value, '^[A-Z][A-Z0-9]{0,8}_$') then
         raise_application_error(co_err_config, 'The robot setting ALLOWED_SCHEMA_PREFIX is not a valid prefix.');
      end if;
      return l_value;
   end cfg_prefix;

   function cfg_number(p_key in varchar2) return pls_integer is
      l_value varchar2(4000) := cfg(p_key);
   begin
      if not regexp_like(l_value, '^[0-9]{1,7}$') then
         raise_application_error(co_err_config, 'The robot setting ' || p_key || ' is not a whole number.');
      end if;
      return to_number(l_value);
   end cfg_number;

   function cfg_max_quota_mb return pls_integer is
   begin
      return cfg_number('MAX_QUOTA_MB');
   end cfg_max_quota_mb;

   function checked_schema(p_schema in varchar2) return varchar2 is
      l_schema varchar2(128) := upper(trim(p_schema));
   begin
      if l_schema is null or length(l_schema) > co_schema_max
         or not regexp_like(l_schema, '^' || cfg_prefix || '[A-Z0-9_]+$')
      then
         raise_application_error(co_err_invalid,
            'Schema name must be ' || cfg_prefix || ' followed by capital letters, digits or _, at most '
            || co_schema_max || ' characters (got: ' || substr(p_schema, 1, 60) || ').');
      end if;
      return dbms_assert.simple_sql_name(l_schema);
   end checked_schema;

   -- ALL_USERS lists every user to everybody: no privilege needed
   function user_exists(p_schema in varchar2) return boolean is
      l_count pls_integer;
   begin
      select count(*) into l_count from all_users u where u.username = p_schema;
      return l_count > 0;
   end user_exists;

   -- made by this package: a successful CREATE_SCHEMA without a later successful DROP_SCHEMA
   function made_here(p_schema in varchar2) return boolean is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_provision_log c
       where c.schema_name = p_schema
         and c.action_code = co_action_create
         and c.status_code = co_ok
         and not exists (select null
                           from ptl_provision_log d
                          where d.schema_name = c.schema_name
                            and d.action_code = co_action_drop
                            and d.status_code = co_ok
                            and d.log_id > c.log_id);
      return l_count > 0;
   end made_here;

   -- the SQL text as it goes to the log: one line, at most co_sql_log_len characters
   function sql_for_log(p_sql in varchar2) return varchar2 is
   begin
      return substr(regexp_replace(p_sql, '\s+', ' '), 1, co_sql_log_len);
   end sql_for_log;

   -- one statement of a robot action, logged on its own: INFO "<step> OK | SQL: ..." or ERROR "<step>: <error> |
   -- SQL: ...". The failing statement is kept in g_failed_sql for the error that the action raises.
   procedure run_step(
      p_action in varchar2,
      p_schema in varchar2,
      p_step   in varchar2,
      p_sql    in varchar2
   ) is
   begin
      execute immediate p_sql;
      log_event(p_action, p_schema, 'INFO', p_step || ' OK | SQL: ' || sql_for_log(p_sql));
   exception
      when others then
         g_failed_sql := sql_for_log(p_sql);
         log_event(p_action, p_schema, 'ERROR', p_step || ': ' || sqlerrm || ' | SQL: ' || g_failed_sql);
         raise;
   end run_step;

   -- a one-off scheduler job of #ROBOT# (runs with the owner's default roles). p_statements may set r (varchar2);
   -- the job stores r (default OK), or 'ERROR: <message>', in ptl_provision_job_result; we wait for it.
   function run_job(p_statements in varchar2) return varchar2 is
      l_job    varchar2(128) := dbms_scheduler.generate_job_name('PTL_JOB_');
      l_result varchar2(4000);
      l_waited pls_integer := 0;
   begin
      dbms_scheduler.create_job(
         job_name   => l_job,
         job_type   => 'PLSQL_BLOCK',
         job_action => 'declare r varchar2(4000) := ''' || co_ok || '''; begin ' || p_statements
                       || ' insert into ptl_provision_job_result (job_name, result_text) values (''' || l_job
                       || ''', r); commit; exception when others then rollback; r := substr(''' || co_job_error
                       || ''' || sqlerrm, 1, 4000);'
                       || ' insert into ptl_provision_job_result (job_name, result_text) values ('''
                       || l_job || ''', r); commit; end;',
         enabled    => false,
         auto_drop  => true
      );
      dbms_scheduler.enable(l_job);
      loop
         begin
            select r.result_text into l_result from ptl_provision_job_result r where r.job_name = l_job;
            exit;
         exception
            when no_data_found then
               if l_waited >= co_job_timeout_s then
                  raise_application_error(co_err_apex, 'The scheduler job ' || l_job || ' did not finish within '
                     || co_job_timeout_s || ' seconds.');
               end if;
         end;
         dbms_session.sleep(1);
         l_waited := l_waited + 1;
      end loop;
      delete from ptl_provision_job_result r where r.job_name = l_job;
      commit;
      return l_result;
   end run_job;

   -- one value (as text) of a dictionary query: in this session first (direct privileges), else in a job (default
   -- roles). The query holds only validated names, never input text.
   function dict_value(p_query in varchar2) return varchar2 is
      l_value varchar2(4000);
   begin
      begin
         execute immediate p_query into l_value;
         return l_value;
      exception
         when e_no_view or e_no_privilege then
            null;   -- not readable with the direct privileges: read it in a job below
      end;
      l_value := run_job('execute immediate ''' || replace(p_query, '''', '''''') || ''' into r;');
      if l_value like co_job_error || '%' then
         raise_application_error(co_err_dictionary, 'The dictionary can not be read by #ROBOT# (' || l_value
            || '). Run setup.sql again and send its output to the portal team.');
      end if;
      return l_value;
   end dict_value;

   function in_workspace(p_schema in varchar2) return varchar2 is
   begin
      return run_job('select case when count(*) > 0 then ''Y'' else ''N'' end into r from apex_workspace_schemas s'
                     || ' where s.workspace_name = ''' || cfg_workspace || ''' and s.schema = ''' || p_schema || ''';');
   end in_workspace;

   procedure add_to_workspace(p_schema in varchar2) is
      l_result varchar2(4000);
      l_call   varchar2(400) := 'apex_instance_admin.add_schema(p_workspace => ''' || cfg_workspace
                                || ''', p_schema => ''' || p_schema || ''');';
   begin
      l_result := run_job(l_call);
      if l_result is null or l_result <> co_ok then
         g_failed_sql := sql_for_log('scheduler job: ' || l_call);
         log_event(co_action_create, p_schema, 'ERROR', 'APEX workspace: ' || l_result || ' | SQL: ' || g_failed_sql);
         raise_application_error(co_err_apex, 'Adding ' || p_schema || ' to workspace ' || cfg_workspace || ' failed: '
            || l_result);
      end if;
      log_event(co_action_create, p_schema, 'INFO', 'APEX workspace OK | SQL: scheduler job: ' || sql_for_log(l_call));
   end add_to_workspace;

   procedure remove_from_workspace(p_schema in varchar2) is
      l_result varchar2(4000);
      l_call   varchar2(1000) := 'declare n pls_integer; begin select count(*) into n from apex_workspace_schemas s'
                                 || ' where s.workspace_name = ''' || cfg_workspace || ''' and s.schema = '''
                                 || p_schema || '''; if n > 0 then apex_instance_admin.remove_schema(p_workspace => '''
                                 || cfg_workspace || ''', p_schema => ''' || p_schema || '''); end if; end;';
   begin
      l_result := run_job(l_call);
      if l_result is null or l_result <> co_ok then
         log_event(co_action_drop, p_schema, 'ERROR', 'APEX workspace: ' || l_result || ' | SQL: scheduler job: '
                   || sql_for_log(l_call));
         raise_application_error(co_err_apex,
            'Removing ' || p_schema || ' from workspace ' || cfg_workspace || ' failed: ' || l_result);
      end if;
      log_event(co_action_drop, p_schema, 'INFO', 'APEX workspace OK | SQL: scheduler job: ' || sql_for_log(l_call));
   end remove_from_workspace;

   -- ---------------------------------------------------------------- create
   procedure create_app_schema(
      p_schema   in varchar2,
      p_quota_mb in pls_integer default null
   ) is
      l_quota_mb pls_integer;
      l_schema  varchar2(128);
      l_created boolean := false;
      l_step    varchar2(400);
      l_error   varchar2(4000);

      procedure step(p_step in varchar2, p_sql in varchar2) is
      begin
         l_step := p_step;
         run_step(co_action_create, l_schema, p_step, p_sql);
      end step;
   begin
      l_schema := checked_schema(p_schema);
      l_quota_mb := coalesce(p_quota_mb, cfg_number('DEFAULT_QUOTA_MB'));
      if l_quota_mb < 1 or l_quota_mb > cfg_max_quota_mb then
         raise_application_error(co_err_invalid, 'Quota must be 1 to ' || cfg_max_quota_mb || ' MB.');
      end if;
      if user_exists(l_schema) then
         raise_application_error(co_err_exists, 'Schema ' || l_schema || ' exists already.');
      end if;
      log_event(co_action_create, l_schema, 'START', 'quota ' || l_quota_mb || ' MB');
      g_failed_sql := null;
      begin
         -- privilege of #ROBOT#: CREATE USER (CREATE USER also gives the quota)
         step('create user', 'create user ' || l_schema || ' no authentication default tablespace ' || cfg_tablespace
                             || ' quota ' || l_quota_mb || 'M on ' || cfg_tablespace);
         l_created := true;
         -- each privilege held WITH ADMIN OPTION
         step('developer privileges', 'grant create session, create table, create view, create sequence, '
                                      || 'create procedure, create trigger, create type, create synonym, '
                                      || 'create materialized view, create job to ' || l_schema);
         -- ALTER USER
         step('proxy connect through ' || cfg_grantee,
              'alter user ' || l_schema || ' grant connect through ' || cfg_grantee);
         -- CREATE ANY TABLE for the table; CREATE ANY INDEX for the index of the primary key (made in the new schema);
         -- the new schema's quota. Plain columns, a primary key and check constraints only: no comment, trigger,
         -- identity column or sequence (they would need COMMENT ANY TABLE, CREATE ANY TRIGGER or CREATE ANY SEQUENCE).
         step('table APP_USERS', 'create table ' || l_schema || '.app_users ('
                                 || ' user_name varchar2(255 char) not null,'
                                 || ' full_name varchar2(200 char),'
                                 || ' email varchar2(320 char),'
                                 || ' access_level varchar2(20 char) not null,'
                                 || ' is_active varchar2(1 char) default ''Y'' not null,'
                                 || ' synced_on timestamp with local time zone default systimestamp not null,'
                                 || ' constraint app_users_pk primary key (user_name),'
                                 || ' constraint app_users_level_ck'
                                 || ' check (access_level in (''APP_ADMIN'', ''APP_USER'')),'
                                 || ' constraint app_users_active_ck check (is_active in (''Y'', ''N'')))');
         -- keys: DEFAULT_THEME (setting_value), LOGO_LIGHT and LOGO_DARK (blob_value with mime_type), others later.
         -- Same privileges; the LOB segment and its index are made with the table.
         step('table APP_SETTINGS', 'create table ' || l_schema || '.app_settings ('
                                    || ' setting_key varchar2(100 char) not null,'
                                    || ' setting_value varchar2(4000 char),'
                                    || ' blob_value blob,'
                                    || ' mime_type varchar2(100 char),'
                                    || ' updated_on timestamp with local time zone default systimestamp not null,'
                                    || ' constraint app_settings_pk primary key (setting_key))');
         -- GRANT ANY OBJECT PRIVILEGE
         step('grant APP_USERS to ' || cfg_grantee,
              'grant select, insert, update, delete on ' || l_schema || '.app_users to ' || cfg_grantee);
         step('grant APP_SETTINGS to ' || cfg_grantee,
              'grant select, insert, update, delete on ' || l_schema || '.app_settings to ' || cfg_grantee);
         -- APEX_ADMINISTRATOR_ROLE, in a scheduler job (CREATE JOB)
         l_step := 'APEX workspace ' || cfg_workspace;
         add_to_workspace(l_schema);
      exception
         when others then
            l_error := substr(l_step || ': ' || sqlerrm
                              || case when g_failed_sql is not null then ' | SQL: ' || g_failed_sql end, 1, 1800);
            log_event(co_action_create, l_schema, 'ERROR', l_error);
            if l_created then
               begin
                  execute immediate 'drop user ' || l_schema || ' cascade';
                  log_event(co_action_create, l_schema, 'INFO', 'The partly created schema was dropped again.');
               exception
                  when others then
                     log_event(co_action_create, l_schema, 'ERROR',
                               'Could not drop the partly created schema: ' || sqlerrm);
               end;
            end if;
            raise_application_error(co_err_failed, 'create_app_schema ' || l_schema || ' failed at ' || l_error);
      end;
      log_event(co_action_create, l_schema, co_ok, 'quota ' || l_quota_mb || ' MB; APP_USERS, APP_SETTINGS; proxy '
                || cfg_grantee || '; workspace ' || cfg_workspace);
   end create_app_schema;

   -- ---------------------------------------------------------------- synonyms
   procedure create_synonyms(
      p_schema      in varchar2,
      p_object_list in varchar2
   ) is
      l_schema varchar2(128) := checked_schema(p_schema);
      l_object varchar2(4000);
      l_total  pls_integer := coalesce(regexp_count(p_object_list, '[^,]+'), 0);
      l_target varchar2(400);
      l_done   varchar2(4000);
   begin
      if not made_here(l_schema) or not user_exists(l_schema) then
         raise_application_error(co_err_not_robot, l_schema || ' was not made by this package.');
      end if;
      if l_total = 0 or l_total > co_max_objects then
         raise_application_error(co_err_invalid, 'Give 1 to ' || co_max_objects || ' object names, comma separated.');
      end if;
      for i in 1 .. l_total loop
         l_object := upper(trim(regexp_substr(p_object_list, '[^,]+', 1, i)));
         if not regexp_like(l_object, co_object_pattern) then
            raise_application_error(co_err_invalid, 'Only PTL_ objects of ' || cfg_grantee || ' (got: '
               || substr(l_object, 1, 60) || ').');
         end if;
         l_object := dbms_assert.simple_sql_name(l_object);
         if dict_value('select to_char(count(*)) from dba_objects o where o.owner = ''' || cfg_grantee
                       || ''' and o.object_name = ''' || l_object || ''' and o.object_type in (''TABLE'', ''VIEW'','
                       || ' ''PACKAGE'', ''PROCEDURE'', ''FUNCTION'', ''SEQUENCE'', ''TYPE'')') = '0' then
            raise_application_error(co_err_invalid, l_object || ' is not an object of ' || cfg_grantee || '.');
         end if;
         -- an existing synonym is kept when it points to the same object; any other object of that name refuses
         l_target := dict_value('select max(s.table_owner || ''.'' || s.table_name) from dba_synonyms s'
                                || ' where s.owner = ''' || l_schema
                                || ''' and s.synonym_name = ''' || l_object || '''');
         if l_target is null then
            -- CREATE ANY SYNONYM; ORA-00955 here means another kind of object has that name
            run_step(co_action_synonym, l_schema, 'synonym ' || l_object,
                     'create synonym ' || l_schema || '.' || l_object || ' for ' || cfg_grantee || '.' || l_object);
            l_done := substr(l_done || case when l_done is not null then ', ' end || l_object, 1, 3900);
         elsif l_target <> cfg_grantee || '.' || l_object then
            raise_application_error(co_err_foreign, l_schema || '.' || l_object || ' exists already and is not '
               || 'a synonym for ' || cfg_grantee || '.' || l_object || '.');
         end if;
      end loop;
      log_event(co_action_synonym, l_schema, co_ok, coalesce(l_done, '(all existed)'));
   exception
      when others then
         log_event(co_action_synonym, l_schema, 'ERROR', sqlerrm);
         raise;
   end create_synonyms;

   -- ---------------------------------------------------------------- drop
   procedure drop_app_schema(p_schema in varchar2) is
      l_schema  varchar2(128) := checked_schema(p_schema);
      l_foreign varchar2(4000);
   begin
      if not made_here(l_schema) then
         raise_application_error(co_err_not_robot,
            l_schema || ' was not made by this package: it is never dropped here.');
      end if;
      log_event(co_action_drop, l_schema, 'START', null);
      if user_exists(l_schema) then
         -- anything but the robot's tables, their indexes and LOBs and synonyms to the caller's PTL_ objects
         l_foreign := dict_value(
            'select substr(listagg(o.object_type || '' '' || o.object_name, '', '')'
            || ' within group (order by o.object_type, o.object_name), 1, 3000)'
            || ' from dba_objects o where o.owner = ''' || l_schema || ''' and o.object_name not like ''BIN$%'''
            || ' and not (o.object_type = ''TABLE'' and o.object_name in (''APP_USERS'', ''APP_SETTINGS''))'
            || ' and not (o.object_type = ''INDEX'' and o.object_name in (select i.index_name from dba_indexes i'
            || ' where i.owner = ''' || l_schema || ''' and i.table_name in (''APP_USERS'', ''APP_SETTINGS'')))'
            || ' and not (o.object_type = ''LOB'' and o.object_name in (select l.segment_name from dba_lobs l'
            || ' where l.owner = ''' || l_schema || ''' and l.table_name in (''APP_USERS'', ''APP_SETTINGS'')))'
            || ' and not (o.object_type = ''SYNONYM'' and o.object_name in (select s.synonym_name from dba_synonyms s'
            || ' where s.owner = ''' || l_schema || ''' and s.table_owner = ''' || cfg_grantee || ''''
            || ' and s.table_name like ''PTL\_%'' escape ''\''))');
         if l_foreign is not null then
            raise_application_error(co_err_foreign, l_schema || ' holds objects the robot did not make: ' || l_foreign);
         end if;
         remove_from_workspace(l_schema);
         -- DROP USER
         run_step(co_action_drop, l_schema, 'drop user', 'drop user ' || l_schema || ' cascade');
      end if;
      log_event(co_action_drop, l_schema, co_ok, 'removed from workspace ' || cfg_workspace || ' and dropped');
   exception
      when others then
         log_event(co_action_drop, l_schema, 'ERROR', sqlerrm);
         raise;
   end drop_app_schema;

   -- ---------------------------------------------------------------- info
   -- part p_n (1, 2, ...) of a text a|b|c; an empty part gives null
   function part(p_text in varchar2, p_n in pls_integer) return varchar2 is
      l_start pls_integer := case when p_n = 1 then 1 else instr(p_text, '|', 1, p_n - 1) + 1 end;
      l_end   pls_integer := instr(p_text, '|', 1, p_n);
   begin
      if p_n > 1 and l_start = 1 then
         return null;
      end if;
      return substr(p_text, l_start, case when l_end = 0 then length(p_text) + 1 else l_end end - l_start);
   end part;

   function schema_info(p_schema in varchar2) return clob is
      l_schema varchar2(128) := checked_schema(p_schema);
      l_exists boolean := user_exists(l_schema);
      l_ws     varchar2(4000);
      l_facts  varchar2(4000);
      l_json   json_object_t := json_object_t();
   begin
      l_json.put('schema', l_schema);
      l_json.put('exists', l_exists);
      l_json.put('createdByRobot', made_here(l_schema));
      if l_exists then
         l_ws := in_workspace(l_schema);
         -- proxy count | object count | quota MB (-1 unlimited) | used MB (whole MB), in one dictionary read
         l_facts := dict_value(
            'select (select to_char(count(*)) from dba_proxies x where x.proxy = ''' || cfg_grantee
            || ''' and x.client = ''' || l_schema || ''') || ''|'''
            || ' || (select to_char(count(*)) from dba_objects o where o.owner = ''' || l_schema
            || ''' and o.object_name not like ''BIN$%'') || ''|'''
            || ' || (select to_char(max(case when q.max_bytes < 0 then -1 else round(q.max_bytes / 1048576) end))'
            || ' || ''|'' || to_char(max(round(q.bytes / 1048576)))'
            || ' from dba_ts_quotas q where q.username = ''' || l_schema || ''' and q.tablespace_name = '''
            || cfg_tablespace || ''') from dual');
         if l_ws in ('Y', 'N') then
            l_json.put('inWorkspace', l_ws = 'Y');
         else
            l_json.put_null('inWorkspace');
         end if;
         l_json.put('workspaceCheck', l_ws);
         l_json.put('proxyOk', part(l_facts, 1) <> '0');
         l_json.put('objectCount', to_number(part(l_facts, 2)));
         if part(l_facts, 3) is null then
            l_json.put_null('quotaMb');
            l_json.put_null('usedMb');
         else
            l_json.put('quotaMb', to_number(part(l_facts, 3)));
            l_json.put('usedMb', to_number(part(l_facts, 4)));
         end if;
      end if;
      return l_json.to_clob;
   end schema_info;

   -- ---------------------------------------------------------------- limits for the portal
   function get_config return clob is
      l_json   json_object_t := json_object_t();
      l_region varchar2(4000);
   begin
      for r in (select c.config_key, c.config_value from ptl_robot_config c order by c.config_key) loop
         l_json.put(r.config_key, r.config_value);
      end loop;
      l_json.put('VERSION', co_robot_version);
      begin
         l_region := dict_value('select max(json_value(p.cloud_identity, ''$.REGION'')) from v$pdbs p');
         if l_region is not null then
            l_json.put('DB_REGION', l_region);
         end if;
      exception
         when others then
            null;   -- the region is information only; get_config never fails because of it
      end;
      return l_json.to_clob;
   end get_config;
end ptl_provision;~');
   compile_unit(l_src, 'PACKAGE BODY');
   select count(*)
     into l_count
     from dba_objects o
    where o.owner = co_robot
      and o.object_name = 'PTL_PROVISION'
      and o.status <> 'VALID';
   if l_count > 0 then
      raise_application_error(-20800, 'The package PTL_PROVISION is not valid after compiling.');
   end if;

   -- ------------------------------------------------------------------ 5
   head('5. Who may call the robot');
   run('grant execute on ' || co_robot || '.ptl_provision to ' || l_grantee);
   select count(*)
     into l_count
     from dba_tab_privs d
    where d.owner = co_robot
      and d.grantee = 'PUBLIC';
   p('   grants to PUBLIC on ' || co_robot || ' objects: ' || l_count || ' (must be 0)');
   if l_count > 0 then
      raise_application_error(-20800, co_robot || ' objects are granted to PUBLIC.');
   end if;
   dbms_application_info.set_client_info('PTL_SETUP:STEPS_OK');   -- the only place that sets it
exception
   when others then
      dbms_application_info.set_client_info('PTL_SETUP:FAILED');
      p;
      p('SETUP STOPPED at step "' || l_step || '":');
      p('   ' || sqlerrm);
      p('Nothing after this step was done. Send this whole output to the portal team.');
end;
/

-- ------------------------------------------------------------------ 6. result
-- OK only when the step 0-5 block reached its end. The self-test is selftest.sql: until it says SELF-TEST OK the robot
-- is not proven.
declare
   co_mode constant varchar2(10) := 'SETUP';   -- SETUP (setup.sql) or UPGRADE (upgrade_robot_*.sql)
   l_state varchar2(64);
begin
   dbms_application_info.read_client_info(l_state);
   dbms_output.put_line(null);
   dbms_output.put_line('== 6. RESULT ' || rpad('=', 88, '='));
   if l_state = 'PTL_SETUP:STEPS_OK' then
      dbms_output.put_line(case co_mode when 'UPGRADE' then 'RESULT OK (robot upgraded)'
                                        else 'SETUP OK (steps 1-5)' end);
      dbms_output.put_line('Robot not proven yet - run selftest.sql (as ADMIN, Run Script) and send both outputs.');
   else
      dbms_output.put_line(case co_mode when 'UPGRADE' then 'RESULT FAILED' else 'SETUP NOT OK' end || ' ('
                           || case coalesce(l_state, '-')
                                 when 'PTL_SETUP:STARTED' then 'the main block did not run: see the error above'
                                 when 'PTL_SETUP:STEPS_RUNNING' then 'the main block did not finish'
                                 when 'PTL_SETUP:FAILED' then 'stopped: see SETUP STOPPED above'
                                 else 'unknown state ' || coalesce(l_state, '(none)')
                              end || ').');
      dbms_output.put_line('Send this whole output to the portal team.');
   end if;
   dbms_application_info.set_client_info(null);
end;
/

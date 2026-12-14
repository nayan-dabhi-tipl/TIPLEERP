-- =====================================================================================================================
-- setup.sql - the one-time ADMIN setup of the ERP portal: the provisioning "robot" (Phase 7, D-173).
-- Run as ADMIN in OCI Database Actions > SQL with "Run Script" (F5), after precheck.sql reported OK.
-- Safe to run again, also after a run that stopped half way: what exists is kept or replaced, nothing is dropped.
-- It stops at the first error and says where; a compile error is listed line by line from dba_errors.
-- No password is created or stored anywhere.
-- What it makes:
--    user PTL_PROVISIONER (NO AUTHENTICATION: nobody can sign in as it) with direct grants only,
--    tables PTL_PROVISION_LOG and PTL_PROVISION_JOB_RESULT and the package PTL_PROVISION in that schema,
--    EXECUTE on the package for the portal schema only (no PUBLIC grant).
-- At the end it creates the schema ERP_ZZ_SETUP_TEST through the package, checks it and drops it again (self-test).
-- The names below are the installation values; change them only if the portal team tells you to.
-- =====================================================================================================================
set serveroutput on

declare
   -- ------------------------------------------------------------------ installation values
   co_workspace     constant varchar2(128) := 'TIPLERP';           -- APEX workspace of the portal
   co_caller        constant varchar2(128) := 'WKSP_TIPLERP';      -- schema of the portal: the only caller of the robot
   co_robot         constant varchar2(128) := 'PTL_PROVISIONER';   -- the robot schema
   co_tablespace    constant varchar2(128) := 'DATA';              -- tablespace of the application schemas
   co_apex_role     constant varchar2(128) := 'APEX_ADMINISTRATOR_ROLE';
   co_catalog_role  constant varchar2(128) := 'SELECT_CATALOG_ROLE';
   co_robot_quota   constant varchar2(20)  := '100M';              -- for the robot's own log tables
   co_default_quota constant pls_integer   := 1024;                -- MB per new application schema when none is given

   l_step  varchar2(200);
   l_count pls_integer;
   l_src   clob;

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
      return replace(replace(replace(replace(replace(p_text,
                '#WORKSPACE#', co_workspace),
                '#CALLER#', co_caller),
                '#ROBOT#', co_robot),
                '#TABLESPACE#', co_tablespace),
                '#DEFAULT_QUOTA#', to_char(co_default_quota));
   end placeholders;
begin
   dbms_output.enable(null);
   dbms_application_info.set_client_info('PTL_SETUP:RUNNING');
   p('PTL SETUP - ' || to_char(systimestamp, 'YYYY-MM-DD HH24:MI:SS TZR') || ' - run by ' || user);
   if user <> 'ADMIN' then
      raise_application_error(-20800, 'Run setup.sql as ADMIN (now: ' || user || ').');
   end if;

   -- ------------------------------------------------------------------ 1
   head('1. Robot user ' || co_robot);
   select count(*) into l_count from dba_users d where d.username = co_robot;
   if l_count = 0 then
      run('create user ' || co_robot || ' no authentication default tablespace ' || co_tablespace
          || ' quota ' || co_robot_quota || ' on ' || co_tablespace);
   else
      p('   exists already: made sure it has no password and its quota');
      run('alter user ' || co_robot || ' no authentication');
      run('alter user ' || co_robot || ' quota ' || co_robot_quota || ' on ' || co_tablespace);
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

   -- ------------------------------------------------------------------ 4
   head('4. Package ' || co_robot || '.PTL_PROVISION');
   l_src := placeholders(q'~create or replace package #ROBOT#.ptl_provision authid definer is
   -- =================================================================================================
   -- ptl_provision - the provisioning robot of the ERP portal (Phase 7, D-173). Owned by #ROBOT#
   -- (NO AUTHENTICATION), executed only by #CALLER#. It creates, describes and drops the application
   -- schemas ERP_<NAME> and nothing else. Every call is written to ptl_provision_log.
   -- The DDL commits (as DDL always does): call it outside a transaction that must stay open.
   -- =================================================================================================
   co_workspace        constant varchar2(128) := '#WORKSPACE#';
   co_caller           constant varchar2(128) := '#CALLER#';
   co_tablespace       constant varchar2(128) := '#TABLESPACE#';
   co_default_quota_mb constant pls_integer := #DEFAULT_QUOTA#;
   co_max_quota_mb     constant pls_integer := 102400;

   -- the schema p_schema (^ERP_[A-Z0-9_]{1,26}$, must not exist): NO AUTHENTICATION, quota on the tablespace,
   -- the developer privileges, proxy CONNECT THROUGH the caller, assigned to the APEX workspace, tables
   -- APP_USERS and APP_SETTINGS with SELECT, INSERT, UPDATE, DELETE for the caller. A failure drops the
   -- partly created schema again.
   procedure create_app_schema(
      p_schema   in varchar2,
      p_quota_mb in pls_integer default co_default_quota_mb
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
end ptl_provision;~');
   compile_unit(l_src, 'PACKAGE');

   l_src := placeholders(q'~create or replace package body #ROBOT#.ptl_provision is
   -- Only DIRECT privileges count inside this definer-rights package; roles are off. Therefore the body names no
   -- DBA_ view and no APEX object statically (it always compiles): ALL_USERS is read directly; the other dictionary
   -- views are read with dynamic SQL in this session and, when that is refused, inside a one-off scheduler job of
   -- #ROBOT#, which runs with the owner's default roles (SELECT_CATALOG_ROLE, APEX_ADMINISTRATOR_ROLE). APEX calls
   -- always run in such a job (D-173).
   co_schema_pattern constant varchar2(40) := '^ERP_[A-Z0-9_]{1,26}$';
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

   function checked_schema(p_schema in varchar2) return varchar2 is
      l_schema varchar2(128) := upper(trim(p_schema));
   begin
      if l_schema is null or not regexp_like(l_schema, co_schema_pattern) then
         raise_application_error(co_err_invalid,
            'Schema name must be ERP_ followed by 1 to 26 capital letters, digits or _ (got: '
            || substr(p_schema, 1, 60) || ').');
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
                     || ' where s.workspace_name = ''' || co_workspace || ''' and s.schema = ''' || p_schema || ''';');
   end in_workspace;

   procedure add_to_workspace(p_schema in varchar2) is
      l_result varchar2(4000);
      l_call   varchar2(400) := 'apex_instance_admin.add_schema(p_workspace => ''' || co_workspace
                                || ''', p_schema => ''' || p_schema || ''');';
   begin
      l_result := run_job(l_call);
      if l_result is null or l_result <> co_ok then
         g_failed_sql := sql_for_log('scheduler job: ' || l_call);
         log_event(co_action_create, p_schema, 'ERROR', 'APEX workspace: ' || l_result || ' | SQL: ' || g_failed_sql);
         raise_application_error(co_err_apex, 'Adding ' || p_schema || ' to workspace ' || co_workspace || ' failed: '
            || l_result);
      end if;
      log_event(co_action_create, p_schema, 'INFO', 'APEX workspace OK | SQL: scheduler job: ' || sql_for_log(l_call));
   end add_to_workspace;

   procedure remove_from_workspace(p_schema in varchar2) is
      l_result varchar2(4000);
      l_call   varchar2(1000) := 'declare n pls_integer; begin select count(*) into n from apex_workspace_schemas s'
                                 || ' where s.workspace_name = ''' || co_workspace || ''' and s.schema = '''
                                 || p_schema || '''; if n > 0 then apex_instance_admin.remove_schema(p_workspace => '''
                                 || co_workspace || ''', p_schema => ''' || p_schema || '''); end if; end;';
   begin
      l_result := run_job(l_call);
      if l_result is null or l_result <> co_ok then
         log_event(co_action_drop, p_schema, 'ERROR', 'APEX workspace: ' || l_result || ' | SQL: scheduler job: '
                   || sql_for_log(l_call));
         raise_application_error(co_err_apex,
            'Removing ' || p_schema || ' from workspace ' || co_workspace || ' failed: ' || l_result);
      end if;
      log_event(co_action_drop, p_schema, 'INFO', 'APEX workspace OK | SQL: scheduler job: ' || sql_for_log(l_call));
   end remove_from_workspace;

   -- ---------------------------------------------------------------- create
   procedure create_app_schema(
      p_schema   in varchar2,
      p_quota_mb in pls_integer default co_default_quota_mb
   ) is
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
      if p_quota_mb is null or p_quota_mb < 1 or p_quota_mb > co_max_quota_mb then
         raise_application_error(co_err_invalid, 'Quota must be 1 to ' || co_max_quota_mb || ' MB.');
      end if;
      if user_exists(l_schema) then
         raise_application_error(co_err_exists, 'Schema ' || l_schema || ' exists already.');
      end if;
      log_event(co_action_create, l_schema, 'START', 'quota ' || p_quota_mb || ' MB');
      g_failed_sql := null;
      begin
         -- privilege of #ROBOT#: CREATE USER (CREATE USER also gives the quota)
         step('create user', 'create user ' || l_schema || ' no authentication default tablespace ' || co_tablespace
                             || ' quota ' || p_quota_mb || 'M on ' || co_tablespace);
         l_created := true;
         -- each privilege held WITH ADMIN OPTION
         step('developer privileges', 'grant create session, create table, create view, create sequence, '
                                      || 'create procedure, create trigger, create type, create synonym, '
                                      || 'create materialized view, create job to ' || l_schema);
         -- ALTER USER
         step('proxy connect through ' || co_caller,
              'alter user ' || l_schema || ' grant connect through ' || co_caller);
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
         step('grant APP_USERS to ' || co_caller,
              'grant select, insert, update, delete on ' || l_schema || '.app_users to ' || co_caller);
         step('grant APP_SETTINGS to ' || co_caller,
              'grant select, insert, update, delete on ' || l_schema || '.app_settings to ' || co_caller);
         -- APEX_ADMINISTRATOR_ROLE, in a scheduler job (CREATE JOB)
         l_step := 'APEX workspace ' || co_workspace;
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
      log_event(co_action_create, l_schema, co_ok, 'quota ' || p_quota_mb || ' MB; APP_USERS, APP_SETTINGS; proxy '
                || co_caller || '; workspace ' || co_workspace);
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
            raise_application_error(co_err_invalid, 'Only PTL_ objects of ' || co_caller || ' (got: '
               || substr(l_object, 1, 60) || ').');
         end if;
         l_object := dbms_assert.simple_sql_name(l_object);
         if dict_value('select to_char(count(*)) from dba_objects o where o.owner = ''' || co_caller
                       || ''' and o.object_name = ''' || l_object || ''' and o.object_type in (''TABLE'', ''VIEW'','
                       || ' ''PACKAGE'', ''PROCEDURE'', ''FUNCTION'', ''SEQUENCE'', ''TYPE'')') = '0' then
            raise_application_error(co_err_invalid, l_object || ' is not an object of ' || co_caller || '.');
         end if;
         -- an existing synonym is kept when it points to the same object; any other object of that name refuses
         l_target := dict_value('select max(s.table_owner || ''.'' || s.table_name) from dba_synonyms s'
                                || ' where s.owner = ''' || l_schema
                                || ''' and s.synonym_name = ''' || l_object || '''');
         if l_target is null then
            -- CREATE ANY SYNONYM; ORA-00955 here means another kind of object has that name
            run_step(co_action_synonym, l_schema, 'synonym ' || l_object,
                     'create synonym ' || l_schema || '.' || l_object || ' for ' || co_caller || '.' || l_object);
            l_done := substr(l_done || case when l_done is not null then ', ' end || l_object, 1, 3900);
         elsif l_target <> co_caller || '.' || l_object then
            raise_application_error(co_err_foreign, l_schema || '.' || l_object || ' exists already and is not '
               || 'a synonym for ' || co_caller || '.' || l_object || '.');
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
            || ' where s.owner = ''' || l_schema || ''' and s.table_owner = ''' || co_caller || ''''
            || ' and s.table_name like ''PTL\_%'' escape ''\''))');
         if l_foreign is not null then
            raise_application_error(co_err_foreign, l_schema || ' holds objects the robot did not make: ' || l_foreign);
         end if;
         remove_from_workspace(l_schema);
         -- DROP USER
         run_step(co_action_drop, l_schema, 'drop user', 'drop user ' || l_schema || ' cascade');
      end if;
      log_event(co_action_drop, l_schema, co_ok, 'removed from workspace ' || co_workspace || ' and dropped');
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
            'select (select to_char(count(*)) from dba_proxies x where x.proxy = ''' || co_caller
            || ''' and x.client = ''' || l_schema || ''') || ''|'''
            || ' || (select to_char(count(*)) from dba_objects o where o.owner = ''' || l_schema
            || ''' and o.object_name not like ''BIN$%'') || ''|'''
            || ' || (select to_char(max(case when q.max_bytes < 0 then -1 else round(q.max_bytes / 1048576) end))'
            || ' || ''|'' || to_char(max(round(q.bytes / 1048576)))'
            || ' from dba_ts_quotas q where q.username = ''' || l_schema || ''' and q.tablespace_name = '''
            || co_tablespace || ''') from dual');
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
   run('grant execute on ' || co_robot || '.ptl_provision to ' || co_caller);
   select count(*)
     into l_count
     from dba_tab_privs d
    where d.owner = co_robot
      and d.grantee = 'PUBLIC';
   p('   grants to PUBLIC on ' || co_robot || ' objects: ' || l_count || ' (must be 0)');
   if l_count > 0 then
      raise_application_error(-20800, co_robot || ' objects are granted to PUBLIC.');
   end if;
exception
   when others then
      dbms_application_info.set_client_info('PTL_SETUP:FAILED');
      p;
      p('SETUP STOPPED at step "' || l_step || '":');
      p('   ' || sqlerrm);
      p('Nothing after this step was done. Send this whole output to the portal team.');
end;
/

-- ------------------------------------------------------------------ 6. self-test
-- The package is called with dynamic SQL, so this block also runs (and says why it skips) when the package is missing.
declare
   co_test   constant varchar2(128) := 'ERP_ZZ_SETUP_TEST';
   l_state   varchar2(64);
   l_step    varchar2(200);
   l_count   pls_integer;
   l_info    clob;
   l_caller  varchar2(128);
   l_ws      varchar2(128);
   l_mark    number;   -- last log_id of ptl_provision_log before this test

   -- the robot's log lines of this test (every statement with its SQL text); dynamic, the table is the robot's
   procedure print_log is
      type t_text is table of varchar2(4000);
      l_lines t_text;
   begin
      execute immediate 'select to_char(l.log_id) || '' '' || rpad(l.action_code, 16) || rpad(l.status_code, 6)'
                        || ' || l.detail from ptl_provisioner.ptl_provision_log l'
                        || ' where l.schema_name = :s and l.log_id > :m order by l.log_id'
         bulk collect into l_lines using co_test, coalesce(l_mark, 0);
      p('   robot log of this test (ptl_provisioner.ptl_provision_log):');
      for i in 1 .. l_lines.count loop
         p('      ' || l_lines(i));
      end loop;
   exception
      when others then
         p('   (the robot log could not be read: ' || sqlerrm || ')');
   end print_log;

   procedure p(p_text in varchar2 default null) is
   begin
      dbms_output.put_line(p_text);
   end p;

   procedure check_true(p_ok in boolean, p_what in varchar2) is
   begin
      l_step := p_what;
      if not p_ok then
         raise_application_error(-20800, 'check failed: ' || p_what);
      end if;
      p('   ok: ' || p_what);
   end check_true;

   procedure call_robot(p_call in varchar2, p_schema in varchar2) is
   begin
      execute immediate 'begin ptl_provisioner.ptl_provision.' || p_call || '; end;' using p_schema;
   end call_robot;
begin
   dbms_output.enable(null);
   dbms_application_info.read_client_info(l_state);
   p;
   p('== 6. SELF-TEST ' || rpad('=', 85, '='));
   if l_state is null or l_state <> 'PTL_SETUP:RUNNING' then
      p('   skipped: setup did not finish ('
        || coalesce(l_state, 'run setup.sql as one script with Run Script') || ')');
      return;
   end if;
   l_step := 'read the installation values from the package';
   execute immediate 'begin :c := ptl_provisioner.ptl_provision.co_caller;'
                     || ' :w := ptl_provisioner.ptl_provision.co_workspace; end;'
      using out l_caller, out l_ws;
   execute immediate 'select max(l.log_id) from ptl_provisioner.ptl_provision_log l' into l_mark;

   -- a test schema left by an earlier failed run is removed first, through the package (so only when the robot made
   -- it; otherwise the package refuses and the self-test stops here with that message)
   select count(*) into l_count from dba_users d where d.username = co_test;
   if l_count > 0 then
      l_step := 'remove the test schema ' || co_test || ' of an earlier run through the package';
      call_robot('drop_app_schema(:s)', co_test);
      p('   removed the test schema of an earlier run');
   end if;

   l_step := 'create ' || co_test || ' through the package';
   call_robot('create_app_schema(:s, 10)', co_test);
   p('   ok: ' || l_step);

   select count(*) into l_count from dba_users d where d.username = co_test and d.authentication_type = 'NONE';
   check_true(l_count = 1, 'schema exists with NO AUTHENTICATION');
   select count(*)
     into l_count
     from dba_tables d
    where d.owner = co_test
      and d.table_name in ('APP_USERS', 'APP_SETTINGS');
   check_true(l_count = 2, 'tables APP_USERS and APP_SETTINGS exist');
   select count(*)
     into l_count
     from dba_tab_privs d
    where d.owner = co_test
      and d.grantee = l_caller
      and d.privilege in ('SELECT', 'INSERT', 'UPDATE', 'DELETE');
   check_true(l_count = 8, 'SELECT, INSERT, UPDATE, DELETE on both tables for ' || l_caller);
   select count(*) into l_count from dba_proxies d where d.proxy = l_caller and d.client = co_test;
   check_true(l_count = 1, 'proxy CONNECT THROUGH ' || l_caller);
   l_step := 'schema_info';
   execute immediate 'begin :i := ptl_provisioner.ptl_provision.schema_info(:s); end;' using out l_info, co_test;
   p('   schema_info: ' || dbms_lob.substr(l_info, 400, 1));
   check_true(json_value(l_info, '$.inWorkspace') = 'true', 'assigned to APEX workspace ' || l_ws);

   l_step := 'drop ' || co_test || ' through the package';
   call_robot('drop_app_schema(:s)', co_test);
   select count(*) into l_count from dba_users d where d.username = co_test;
   check_true(l_count = 0, 'test schema dropped again');
   print_log;
   p('SELF-TEST OK');
exception
   when others then
      dbms_application_info.set_client_info('PTL_SETUP:FAILED');
      p('SELF-TEST FAILED at step "' || l_step || '":');
      p('   ' || sqlerrm);
      print_log;
      -- remove the test schema when the robot made it (best effort; the next run removes it otherwise)
      begin
         select count(*) into l_count from dba_users d where d.username = co_test;
         if l_count > 0 then
            call_robot('drop_app_schema(:s)', co_test);
            p('   the test schema was dropped again');
         end if;
      exception
         when others then
            p('   the test schema could not be dropped: ' || sqlerrm);
      end;
      p('The robot is installed but not proven. Send this whole output to the portal team.');
end;
/

-- ------------------------------------------------------------------ 7. result
declare
   l_state varchar2(64);
begin
   dbms_application_info.read_client_info(l_state);
   dbms_output.put_line(null);
   dbms_output.put_line('== 7. RESULT ' || rpad('=', 88, '='));
   if l_state = 'PTL_SETUP:RUNNING' then
      dbms_output.put_line('SETUP OK');
      dbms_output.put_line('Send this whole output to the portal team.');
   else
      dbms_output.put_line('SETUP NOT OK (' || coalesce(l_state, 'unknown state') || ') - see the messages above.');
   end if;
   dbms_application_info.set_client_info(null);
end;
/

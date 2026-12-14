-- =====================================================================================================================
-- setup.sql - the one-time ADMIN setup of the ERP portal: the provisioning "robot" (Phase 7, D-173).
-- Run as ADMIN in OCI Database Actions > SQL with "Run Script" (F5), after precheck.sql reported OK.
-- Safe to run twice. It stops at the first error and says where. No password is created or stored anywhere.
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
   run('grant create session, create table, create view, create sequence, create procedure, create trigger, create type, '
       || 'create synonym, create materialized view, create job to ' || co_robot || ' with admin option');
   run('grant create user, alter user, drop user to ' || co_robot);
   run('grant create any table, create any synonym, grant any object privilege, select any dictionary to ' || co_robot);
   run('grant ' || co_apex_role || ' to ' || co_robot);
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
   select count(*) into l_count from dba_tables d where d.owner = co_robot and d.table_name = 'PTL_PROVISION_JOB_RESULT';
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
   execute immediate l_src;
   p('   done: package specification');

   l_src := placeholders(q'~create or replace package body #ROBOT#.ptl_provision is
   co_schema_pattern constant varchar2(40) := '^ERP_[A-Z0-9_]{1,26}$';
   co_object_pattern constant varchar2(40) := '^PTL_[A-Z0-9_$#]{1,124}$';
   co_job_timeout_s  constant pls_integer := 120;
   co_max_objects    constant pls_integer := 500;
   co_action_create  constant varchar2(30) := 'CREATE_SCHEMA';
   co_action_drop    constant varchar2(30) := 'DROP_SCHEMA';
   co_action_synonym constant varchar2(30) := 'CREATE_SYNONYMS';
   co_ok             constant varchar2(10) := 'OK';
   co_err_invalid    constant pls_integer := -20801;
   co_err_exists     constant pls_integer := -20802;
   co_err_not_robot  constant pls_integer := -20803;
   co_err_foreign    constant pls_integer := -20804;
   co_err_apex       constant pls_integer := -20805;
   co_err_failed     constant pls_integer := -20806;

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
            'Schema name must be ERP_ followed by 1 to 26 capital letters, digits or _ (got: ' || substr(p_schema, 1, 60) || ').');
      end if;
      return dbms_assert.simple_sql_name(l_schema);
   end checked_schema;

   function user_exists(p_schema in varchar2) return boolean is
      l_count pls_integer;
   begin
      select count(*) into l_count from dba_users d where d.username = p_schema;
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

   -- APEX instance administration needs APEX_ADMINISTRATOR_ROLE, and roles are off inside this definer-rights
   -- package. The statement therefore runs as a one-off scheduler job of #ROBOT#: a job runs with the default
   -- roles of its owner (D-173). The job writes its result into ptl_provision_job_result; we wait for it.
   function run_apex_job(p_statements in varchar2) return varchar2 is
      l_job    varchar2(128) := dbms_scheduler.generate_job_name('PTL_APEX_');
      l_result varchar2(4000);
      l_waited pls_integer := 0;
   begin
      dbms_scheduler.create_job(
         job_name   => l_job,
         job_type   => 'PLSQL_BLOCK',
         job_action => 'declare r varchar2(4000) := ''OK''; begin ' || p_statements
                       || ' insert into ptl_provision_job_result (job_name, result_text) values (''' || l_job
                       || ''', r); commit; exception when others then rollback; r := substr(''ERROR: '' || sqlerrm, 1, 4000);'
                       || ' insert into ptl_provision_job_result (job_name, result_text) values (''' || l_job
                       || ''', r); commit; end;',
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
                  raise_application_error(co_err_apex, 'The APEX step did not finish within ' || co_job_timeout_s
                     || ' seconds (scheduler job ' || l_job || ').');
               end if;
         end;
         dbms_session.sleep(1);
         l_waited := l_waited + 1;
      end loop;
      delete from ptl_provision_job_result r where r.job_name = l_job;
      commit;
      return l_result;
   end run_apex_job;

   function in_workspace(p_schema in varchar2) return varchar2 is
   begin
      return run_apex_job('select case when count(*) > 0 then ''Y'' else ''N'' end into r from apex_workspace_schemas s'
                          || ' where s.workspace_name = ''' || co_workspace || ''' and s.schema = ''' || p_schema || ''';');
   end in_workspace;

   procedure add_to_workspace(p_schema in varchar2) is
      l_result varchar2(4000);
   begin
      l_result := run_apex_job('apex_instance_admin.add_schema(p_workspace => ''' || co_workspace
                               || ''', p_schema => ''' || p_schema || ''');');
      if l_result <> co_ok then
         raise_application_error(co_err_apex, 'Adding ' || p_schema || ' to workspace ' || co_workspace || ' failed: ' || l_result);
      end if;
   end add_to_workspace;

   procedure remove_from_workspace(p_schema in varchar2) is
      l_result varchar2(4000);
   begin
      l_result := run_apex_job('declare n pls_integer; begin select count(*) into n from apex_workspace_schemas s'
                               || ' where s.workspace_name = ''' || co_workspace || ''' and s.schema = ''' || p_schema
                               || '''; if n > 0 then apex_instance_admin.remove_schema(p_workspace => '''
                               || co_workspace || ''', p_schema => ''' || p_schema || '''); end if; end;');
      if l_result <> co_ok then
         raise_application_error(co_err_apex, 'Removing ' || p_schema || ' from workspace ' || co_workspace || ' failed: '
            || l_result);
      end if;
   end remove_from_workspace;

   -- ---------------------------------------------------------------- create
   procedure create_app_schema(
      p_schema   in varchar2,
      p_quota_mb in pls_integer default co_default_quota_mb
   ) is
      l_schema  varchar2(128);
      l_created boolean := false;
      l_step    varchar2(100);
      l_error   varchar2(4000);
   begin
      l_schema := checked_schema(p_schema);
      if p_quota_mb is null or p_quota_mb < 1 or p_quota_mb > co_max_quota_mb then
         raise_application_error(co_err_invalid, 'Quota must be 1 to ' || co_max_quota_mb || ' MB.');
      end if;
      if user_exists(l_schema) then
         raise_application_error(co_err_exists, 'Schema ' || l_schema || ' exists already.');
      end if;
      log_event(co_action_create, l_schema, 'START', 'quota ' || p_quota_mb || ' MB');
      begin
         l_step := 'create user';
         execute immediate 'create user ' || l_schema || ' no authentication default tablespace ' || co_tablespace
                           || ' quota ' || p_quota_mb || 'M on ' || co_tablespace;
         l_created := true;
         l_step := 'developer privileges';
         execute immediate 'grant create session, create table, create view, create sequence, create procedure, '
                           || 'create trigger, create type, create synonym, create materialized view, create job to '
                           || l_schema;
         l_step := 'proxy connect through ' || co_caller;
         execute immediate 'alter user ' || l_schema || ' grant connect through ' || co_caller;
         l_step := 'table APP_USERS';
         execute immediate 'create table ' || l_schema || '.app_users (
               user_name    varchar2(255 char) not null,
               full_name    varchar2(200 char),
               email        varchar2(320 char),
               access_level varchar2(20 char) not null,
               is_active    varchar2(1 char) default ''Y'' not null,
               synced_on    timestamp with local time zone default systimestamp not null,
               constraint app_users_pk primary key (user_name),
               constraint app_users_level_ck check (access_level in (''APP_ADMIN'', ''APP_USER'')),
               constraint app_users_active_ck check (is_active in (''Y'', ''N''))
            )';
         -- keys: DEFAULT_THEME (setting_value), LOGO_LIGHT and LOGO_DARK (blob_value with mime_type), others later
         l_step := 'table APP_SETTINGS';
         execute immediate 'create table ' || l_schema || '.app_settings (
               setting_key   varchar2(100 char) not null,
               setting_value varchar2(4000 char),
               blob_value    blob,
               mime_type     varchar2(100 char),
               updated_on    timestamp with local time zone default systimestamp not null,
               constraint app_settings_pk primary key (setting_key)
            )';
         l_step := 'grants to ' || co_caller;
         execute immediate 'grant select, insert, update, delete on ' || l_schema || '.app_users to ' || co_caller;
         execute immediate 'grant select, insert, update, delete on ' || l_schema || '.app_settings to ' || co_caller;
         l_step := 'APEX workspace ' || co_workspace;
         add_to_workspace(l_schema);
      exception
         when others then
            l_error := substr(l_step || ': ' || sqlerrm, 1, 4000);
            log_event(co_action_create, l_schema, 'ERROR', l_error);
            if l_created then
               begin
                  execute immediate 'drop user ' || l_schema || ' cascade';
                  log_event(co_action_create, l_schema, 'INFO', 'The partly created schema was dropped again.');
               exception
                  when others then
                     log_event(co_action_create, l_schema, 'ERROR', 'Could not drop the partly created schema: ' || sqlerrm);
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
      l_count  pls_integer;
      l_target varchar2(300);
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
            raise_application_error(co_err_invalid, 'Only PTL_ objects of ' || co_caller || ' (got: ' || substr(l_object, 1, 60) || ').');
         end if;
         select count(*)
           into l_count
           from dba_objects o
          where o.owner = co_caller
            and o.object_name = l_object
            and o.object_type in ('TABLE', 'VIEW', 'PACKAGE', 'PROCEDURE', 'FUNCTION', 'SEQUENCE', 'TYPE');
         if l_count = 0 then
            raise_application_error(co_err_invalid, l_object || ' is not an object of ' || co_caller || '.');
         end if;
         begin
            select s.table_owner || '.' || s.table_name
              into l_target
              from dba_synonyms s
             where s.owner = l_schema
               and s.synonym_name = l_object;
            if l_target <> co_caller || '.' || l_object then
               raise_application_error(co_err_foreign, l_schema || '.' || l_object || ' exists and points to ' || l_target || '.');
            end if;
         exception
            when no_data_found then
               execute immediate 'create synonym ' || l_schema || '.' || dbms_assert.simple_sql_name(l_object)
                                 || ' for ' || co_caller || '.' || l_object;
               l_done := substr(l_done || case when l_done is not null then ', ' end || l_object, 1, 3900);
         end;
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
         raise_application_error(co_err_not_robot, l_schema || ' was not made by this package: it is never dropped here.');
      end if;
      log_event(co_action_drop, l_schema, 'START', null);
      if user_exists(l_schema) then
         select substr(listagg(o.object_type || ' ' || o.object_name, ', ') within group (order by o.object_type, o.object_name),
                       1, 3000)
           into l_foreign
           from dba_objects o
          where o.owner = l_schema
            and o.object_name not like 'BIN$%'
            and not (o.object_type = 'TABLE' and o.object_name in ('APP_USERS', 'APP_SETTINGS'))
            and not (o.object_type = 'INDEX'
                     and o.object_name in (select i.index_name
                                             from dba_indexes i
                                            where i.owner = l_schema
                                              and i.table_name in ('APP_USERS', 'APP_SETTINGS')))
            and not (o.object_type = 'LOB'
                     and o.object_name in (select l.segment_name
                                             from dba_lobs l
                                            where l.owner = l_schema
                                              and l.table_name in ('APP_USERS', 'APP_SETTINGS')))
            and not (o.object_type = 'SYNONYM'
                     and o.object_name in (select s.synonym_name
                                             from dba_synonyms s
                                            where s.owner = l_schema
                                              and s.table_owner = co_caller
                                              and s.table_name like 'PTL\_%' escape '\'));
         if l_foreign is not null then
            raise_application_error(co_err_foreign, l_schema || ' holds objects the robot did not make: ' || l_foreign);
         end if;
         remove_from_workspace(l_schema);
         execute immediate 'drop user ' || l_schema || ' cascade';
      end if;
      log_event(co_action_drop, l_schema, co_ok, 'removed from workspace ' || co_workspace || ' and dropped');
   exception
      when others then
         log_event(co_action_drop, l_schema, 'ERROR', sqlerrm);
         raise;
   end drop_app_schema;

   -- ---------------------------------------------------------------- info
   function schema_info(p_schema in varchar2) return clob is
      l_schema  varchar2(128) := checked_schema(p_schema);
      l_exists  varchar2(5) := case when user_exists(l_schema) then 'true' else 'false' end;
      l_robot   varchar2(5) := case when made_here(l_schema) then 'true' else 'false' end;
      l_ws      varchar2(4000);
      l_proxy   pls_integer := 0;
      l_objects pls_integer := 0;
      l_quota   number;
      l_used    number;
      l_json    clob;
   begin
      if l_exists = 'true' then
         l_ws := in_workspace(l_schema);
         select count(*) into l_proxy from dba_proxies x where x.proxy = co_caller and x.client = l_schema;
         select count(*) into l_objects from dba_objects o where o.owner = l_schema and o.object_name not like 'BIN$%';
         select max(case when q.max_bytes < 0 then -1 else round(q.max_bytes / 1048576) end), max(round(q.bytes / 1048576, 1))
           into l_quota, l_used
           from dba_ts_quotas q
          where q.username = l_schema
            and q.tablespace_name = co_tablespace;
      end if;
      select json_object(
                'schema'         value l_schema,
                'exists'         value l_exists format json,
                'createdByRobot' value l_robot format json,
                'inWorkspace'    value case l_ws when 'Y' then 'true' when 'N' then 'false' else 'null' end format json,
                'workspaceCheck' value l_ws,
                'proxyOk'        value case when l_proxy > 0 then 'true' else 'false' end format json,
                'objectCount'    value l_objects,
                'quotaMb'        value l_quota,
                'usedMb'         value l_used
                returning clob)
        into l_json
        from dual;
      return l_json;
   end schema_info;
end ptl_provision;~');
   execute immediate l_src;
   p('   done: package body');
   select count(*) into l_count from dba_objects o where o.owner = co_robot and o.object_name = 'PTL_PROVISION' and o.status <> 'VALID';
   if l_count > 0 then
      for e in (select d.line, d.text from dba_errors d where d.owner = co_robot and d.name = 'PTL_PROVISION' order by d.sequence) loop
         p('   compile error line ' || e.line || ': ' || e.text);
      end loop;
      raise_application_error(-20800, 'The package PTL_PROVISION is not valid.');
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
      p('   skipped: setup did not finish (' || coalesce(l_state, 'run setup.sql as one script with Run Script') || ')');
      return;
   end if;
   l_step := 'read the installation values from the package';
   execute immediate 'begin :c := ptl_provisioner.ptl_provision.co_caller; :w := ptl_provisioner.ptl_provision.co_workspace; end;'
      using out l_caller, out l_ws;

   -- a test schema left by an earlier failed run is removed first (only when the robot made it)
   select count(*) into l_count from dba_users d where d.username = co_test;
   if l_count > 0 then
      l_step := 'remove the test schema of an earlier run';
      call_robot('drop_app_schema(:s)', co_test);
      p('   removed the test schema of an earlier run');
   end if;

   l_step := 'create ' || co_test || ' through the package';
   call_robot('create_app_schema(:s, 10)', co_test);
   p('   ok: ' || l_step);

   select count(*) into l_count from dba_users d where d.username = co_test and d.authentication_type = 'NONE';
   check_true(l_count = 1, 'schema exists with NO AUTHENTICATION');
   select count(*) into l_count from dba_tables d where d.owner = co_test and d.table_name in ('APP_USERS', 'APP_SETTINGS');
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
   p('SELF-TEST OK');
exception
   when others then
      dbms_application_info.set_client_info('PTL_SETUP:FAILED');
      p('SELF-TEST FAILED at step "' || l_step || '":');
      p('   ' || sqlerrm);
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

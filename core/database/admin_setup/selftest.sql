-- =====================================================================================================================
-- selftest.sql - proves the provisioning robot of the ERP portal (Phase 7, D-173). Run as ADMIN in OCI Database
-- Actions > SQL with "Run Script" (F5), after setup.sql ended with "SETUP OK (steps 1-5)". Run it as often as needed;
-- setup.sql does not have to run again.
-- It finds the robot (the owner of the package PTL_PROVISION) and reads its limits with get_config (portal schema,
-- workspace, tablespace, schema prefix): no value of a particular database is written here (D-176). It creates the
-- schema <prefix>ZZ_SETUP_TEST through the package, checks it, drops it again through the package and prints the
-- robot's log lines of this run. A leftover test schema is removed first through the package (the package refuses a
-- schema it did not make). The last line is exactly one of:
--    SELF-TEST OK
--    SELF-TEST FAILED at <step>: <error> / SQL: <statement>
-- =====================================================================================================================
set serveroutput on

-- state for the result section: only the self-test block sets DONE, so a block that did not run cannot look OK
begin
   dbms_application_info.set_client_info('PTL_SELFTEST:STARTED');
end;
/

declare
   co_test_name constant varchar2(30)  := 'ZZ_SETUP_TEST';        -- the test schema is <prefix>ZZ_SETUP_TEST
   co_quota_mb  constant pls_integer   := 10;                     -- quota of the test schema in MB

   co_robot    varchar2(128);   -- found: the owner of the package PTL_PROVISION
   co_test     varchar2(128);   -- <ALLOWED_SCHEMA_PREFIX>ZZ_SETUP_TEST
   l_config    clob;

   type t_text is table of varchar2(4000);

   l_step      varchar2(400) := 'start';
   l_sql       varchar2(4000);          -- the statement of the current step
   l_in_robot  boolean := false;        -- true while a call of the robot package runs
   l_caller    varchar2(128);
   l_ws        varchar2(128);
   l_ts        varchar2(128);
   l_mark      number := 0;             -- last log_id of the robot log before this run
   l_info      clob;
   l_json      json_object_t;
   l_error     varchar2(4000);
   l_robot_sql varchar2(4000);
   l_left      number;

   procedure p(p_text in varchar2 default null) is
   begin
      dbms_output.put_line(p_text);
   end p;

   function lit(p_text in varchar2) return varchar2 is
   begin
      return dbms_assert.enquote_literal(p_text);
   end lit;

   -- one number from a query; the query becomes the statement of the current step
   function num(p_sql in varchar2) return number is
      l_value number;
   begin
      l_sql := p_sql;
      execute immediate p_sql into l_value;
      return l_value;
   end num;

   procedure check_true(p_what in varchar2, p_ok in boolean) is
   begin
      l_step := p_what;
      if p_ok is null or not p_ok then
         raise_application_error(-20800, 'check failed: ' || p_what);
      end if;
      p('   ok: ' || p_what);
   end check_true;

   procedure check_count(p_what in varchar2, p_sql in varchar2, p_expected in number) is
      l_found number;
   begin
      l_step := p_what;
      l_found := num(p_sql);
      if l_found <> p_expected then
         raise_application_error(-20800, 'found ' || l_found || ', expected ' || p_expected);
      end if;
      p('   ok: ' || p_what);
   end check_count;

   -- one call of the robot package, as a dynamic block (so this script compiles also when the package is missing)
   procedure call_robot(p_what in varchar2, p_call in varchar2) is
   begin
      l_step := p_what;
      l_sql := 'begin ' || co_robot || '.ptl_provision.' || p_call || '; end;';
      l_in_robot := true;
      execute immediate l_sql;
      l_in_robot := false;
      p('   ok: ' || p_what);
   end call_robot;

   -- the SQL text of the last robot statement that failed in this run (from its log), or null
   function robot_sql return varchar2 is
      l_value varchar2(4000);
   begin
      execute immediate 'select max(substr(l.detail, instr(l.detail, '' | SQL: '') + 8))'
                        || ' keep (dense_rank last order by l.log_id)'
                        || ' from ' || co_robot || '.ptl_provision_log l'
                        || ' where l.schema_name = :s and l.log_id > :m and l.status_code = ''ERROR'''
                        || ' and instr(l.detail, '' | SQL: '') > 0'
         into l_value using co_test, l_mark;
      return l_value;
   exception
      when others then
         return null;
   end robot_sql;

   -- the robot's log lines of this run (every statement with its SQL text)
   procedure print_log is
      l_lines t_text;
   begin
      execute immediate 'select to_char(l.log_id) || '' '' || rpad(l.action_code, 16) || rpad(l.status_code, 6)'
                        || ' || substr(l.detail, 1, 3900) from ' || co_robot || '.ptl_provision_log l'
                        || ' where l.schema_name = :s and l.log_id > :m order by l.log_id'
         bulk collect into l_lines using co_test, l_mark;
      p;
      p('   robot log of this run (' || co_robot || '.PTL_PROVISION_LOG):');
      for i in 1 .. l_lines.count loop
         p('      ' || l_lines(i));
      end loop;
      if l_lines.count = 0 then
         p('      (no lines)');
      end if;
   exception
      when others then
         p('   (the robot log could not be read: ' || sqlerrm || ')');
   end print_log;
begin
   dbms_output.enable(null);
   p('PTL SELF-TEST - ' || to_char(systimestamp, 'YYYY-MM-DD HH24:MI:SS TZR') || ' - run by ' || user);
   l_step := 'run as ADMIN';
   if user <> 'ADMIN' then
      raise_application_error(-20800, 'Run selftest.sql as ADMIN (now: ' || user || ').');
   end if;

   p;
   p('== 1. The robot ' || rpad('=', 84, '='));
   l_step := 'find the robot (the owner of the package PTL_PROVISION)';
   l_sql := 'select owner from dba_objects where object_name = ''PTL_PROVISION'' and object_type = ''PACKAGE''';
   select count(*), max(o.owner)
     into l_left, co_robot
     from dba_objects o
    where o.object_name = 'PTL_PROVISION'
      and o.object_type = 'PACKAGE';
   if l_left <> 1 then
      raise_application_error(-20800, l_left || ' schemas own a package PTL_PROVISION (expected 1): run setup.sql.');
   end if;
   co_robot := dbms_assert.simple_sql_name(co_robot);
   p('   robot .................. ' || co_robot);
   check_count('package and body ' || co_robot || '.PTL_PROVISION are valid',
               'select count(*) from dba_objects o where o.owner = ' || lit(co_robot)
               || ' and o.object_name = ''PTL_PROVISION'' and o.status = ''VALID''', 2);
   l_step := 'read the robot''s limits with get_config';
   l_sql := 'begin :c := ' || co_robot || '.ptl_provision.get_config; end;';
   l_in_robot := true;
   execute immediate l_sql using out l_config;
   l_in_robot := false;
   p('   get_config: ' || dbms_lob.substr(l_config, 1000, 1));
   l_json := json_object_t.parse(l_config);
   l_caller := dbms_assert.simple_sql_name(l_json.get_string('PROXY_GRANTEE'));
   l_ws := l_json.get_string('ALLOWED_WORKSPACE');
   l_ts := dbms_assert.simple_sql_name(l_json.get_string('DEFAULT_TABLESPACE'));
   co_test := dbms_assert.simple_sql_name(l_json.get_string('ALLOWED_SCHEMA_PREFIX') || co_test_name);
   check_true('largest quota of the robot allows the test quota of ' || co_quota_mb || ' MB',
              to_number(l_json.get_string('MAX_QUOTA_MB')) >= co_quota_mb);
   p('   portal schema ' || l_caller || ', workspace ' || l_ws || ', tablespace ' || l_ts || ', test schema '
     || co_test);
   l_step := 'read the position of the robot log';
   l_mark := num('select coalesce(max(l.log_id), 0) from ' || co_robot || '.ptl_provision_log l');

   p;
   p('== 2. Create ' || co_test || ' ' || rpad('=', 68, '='));
   l_step := 'look for a leftover ' || co_test;
   if num('select count(*) from dba_users d where d.username = ' || lit(co_test)) > 0 then
      call_robot('remove the leftover ' || co_test || ' through drop_app_schema',
                 'drop_app_schema(' || lit(co_test) || ')');
   end if;
   call_robot('create ' || co_test || ' through create_app_schema',
              'create_app_schema(' || lit(co_test) || ', ' || co_quota_mb || ')');

   p;
   p('== 3. Check ' || co_test || ' ' || rpad('=', 69, '='));
   check_count('user exists with NO AUTHENTICATION',
               'select count(*) from dba_users d where d.username = ' || lit(co_test)
               || ' and d.authentication_type = ''NONE''', 1);
   check_count('quota ' || co_quota_mb || ' MB on ' || l_ts,
               'select count(*) from dba_ts_quotas q where q.username = ' || lit(co_test)
               || ' and q.tablespace_name = ' || lit(l_ts)
               || ' and q.max_bytes = ' || to_char(co_quota_mb * 1048576), 1);
   check_count('the 10 developer privileges',
               'select count(*) from dba_sys_privs d where d.grantee = ' || lit(co_test)
               || ' and d.privilege in (''CREATE SESSION'', ''CREATE TABLE'', ''CREATE VIEW'', ''CREATE SEQUENCE'','
               || ' ''CREATE PROCEDURE'', ''CREATE TRIGGER'', ''CREATE TYPE'', ''CREATE SYNONYM'','
               || ' ''CREATE MATERIALIZED VIEW'', ''CREATE JOB'')', 10);
   check_count('proxy CONNECT THROUGH ' || l_caller,
               'select count(*) from dba_proxies x where x.proxy = ' || lit(l_caller)
               || ' and x.client = ' || lit(co_test), 1);
   check_count('assigned to APEX workspace ' || l_ws,
               'select count(*) from apex_workspace_schemas s where s.workspace_name = ' || lit(l_ws)
               || ' and s.schema = ' || lit(co_test), 1);
   check_count('tables APP_USERS and APP_SETTINGS exist',
               'select count(*) from dba_tables t where t.owner = ' || lit(co_test)
               || ' and t.table_name in (''APP_USERS'', ''APP_SETTINGS'')', 2);
   check_count('SELECT, INSERT, UPDATE, DELETE on both tables for ' || l_caller,
               'select count(*) from dba_tab_privs d where d.owner = ' || lit(co_test)
               || ' and d.grantee = ' || lit(l_caller)
               || ' and d.table_name in (''APP_USERS'', ''APP_SETTINGS'')'
               || ' and d.privilege in (''SELECT'', ''INSERT'', ''UPDATE'', ''DELETE'')', 8);

   l_step := 'schema_info';
   l_sql := 'begin :i := ' || co_robot || '.ptl_provision.schema_info(' || lit(co_test) || '); end;';
   l_in_robot := true;
   execute immediate l_sql using out l_info;
   l_in_robot := false;
   p('   schema_info: ' || dbms_lob.substr(l_info, 1000, 1));
   l_json := json_object_t.parse(l_info);
   check_true('schema_info: exists', l_json.get_boolean('exists'));
   check_true('schema_info: createdByRobot', l_json.get_boolean('createdByRobot'));
   check_true('schema_info: inWorkspace', l_json.get_boolean('inWorkspace'));
   check_true('schema_info: proxyOk', l_json.get_boolean('proxyOk'));

   p;
   p('== 4. Drop ' || co_test || ' ' || rpad('=', 70, '='));
   call_robot('drop ' || co_test || ' through drop_app_schema', 'drop_app_schema(' || lit(co_test) || ')');
   check_count('user is gone', 'select count(*) from dba_users d where d.username = ' || lit(co_test), 0);
   check_count('removed from APEX workspace ' || l_ws,
               'select count(*) from apex_workspace_schemas s where s.workspace_name = ' || lit(l_ws)
               || ' and s.schema = ' || lit(co_test), 0);

   print_log;
   p;
   p('SELF-TEST OK');
   dbms_application_info.set_client_info('PTL_SELFTEST:DONE');
exception
   when others then
      l_error := replace(sqlerrm, chr(10), ' ');
      if l_in_robot then
         l_robot_sql := robot_sql;
      end if;
      print_log;
      -- remove the test schema again when it is left (through the package: only when the robot made it)
      begin
         select count(*) into l_left from dba_users d where d.username = co_test;
         if l_left > 0 then
            execute immediate 'begin ' || co_robot || '.ptl_provision.drop_app_schema(' || lit(co_test) || '); end;';
            p('   clean-up: ' || co_test || ' was dropped again');
         end if;
      exception
         when others then
            p('   clean-up: ' || co_test || ' could not be dropped: ' || sqlerrm);
      end;
      p;
      p('SELF-TEST FAILED at ' || l_step || ': ' || l_error || ' / SQL: ' || coalesce(l_robot_sql, l_sql, '(none)'));
      dbms_application_info.set_client_info('PTL_SELFTEST:DONE');
end;
/

-- ------------------------------------------------------------------ result when the self-test block did not run
declare
   l_state varchar2(64);
begin
   dbms_application_info.read_client_info(l_state);
   if l_state is null or l_state <> 'PTL_SELFTEST:DONE' then
      dbms_output.put_line('SELF-TEST FAILED at start: the self-test block did not run (see the error above) / SQL: '
                           || '(none)');
   end if;
   dbms_application_info.set_client_info(null);
end;
/

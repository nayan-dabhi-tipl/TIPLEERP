-- =====================================================================================================================
-- precheck.sql - READ-ONLY check before the one-time ADMIN setup of the ERP portal (Phase 7, D-173).
-- Run as ADMIN in OCI Database Actions > SQL with "Run Script" (F5). It only reads: SELECT and dbms_output.
-- No DDL, no DML, no grants. Send the whole output (Script Output panel) back to the portal team.
-- It finds the portal itself (D-176): the portal schema is the owner of the core table PTL_APP, the workspace is the
-- one of the application PTL-PORTAL and the tablespace is the portal schema's default. Nothing to edit here.
-- =====================================================================================================================
set serveroutput on

declare
   -- ------------------------------------------------------------------ product names (not database values)
   co_robot       constant varchar2(128) := 'PTL_PROVISIONER';   -- the robot schema that setup.sql creates
   co_core_table  constant varchar2(128) := 'PTL_APP';           -- a core table: its owner is the portal schema
   co_portal_alias constant varchar2(30) := 'PTL-PORTAL';        -- alias of the portal application
   -- ------------------------------------------------------------------ detected in section 1
   co_workspace   varchar2(255);   -- APEX workspace of the portal
   co_caller      varchar2(128);   -- schema of the portal (the only caller of the robot)
   co_tablespace  varchar2(128);   -- tablespace of the application schemas
   l_prefix       varchar2(30) := 'ERP_';   -- schema prefix of the robot (its PTL_ROBOT_CONFIG once installed)
   co_apex_role   constant varchar2(128) := 'APEX_ADMINISTRATOR_ROLE';
   co_catalog_role constant varchar2(128) := 'SELECT_CATALOG_ROLE';     -- optional: dictionary fallback of the robot

   type t_list is table of varchar2(128);
   -- privileges the robot passes on to every new application schema: setup.sql grants them WITH ADMIN OPTION
   l_pass_on t_list := t_list('CREATE SESSION', 'CREATE TABLE', 'CREATE VIEW', 'CREATE SEQUENCE', 'CREATE PROCEDURE',
                              'CREATE TRIGGER', 'CREATE TYPE', 'CREATE SYNONYM', 'CREATE MATERIALIZED VIEW',
                              'CREATE JOB');
   -- privileges the robot uses itself (granted without ADMIN OPTION)
   -- (CREATE ANY INDEX: the primary key index of a table the robot creates in a new schema, fix 2)
   l_own     t_list := t_list('CREATE USER', 'ALTER USER', 'DROP USER', 'CREATE ANY TABLE', 'CREATE ANY INDEX',
                              'CREATE ANY SYNONYM', 'GRANT ANY OBJECT PRIVILEGE', 'SELECT ANY DICTIONARY');
   -- privileges ADMIN uses while running setup.sql (in this session, directly or through a role)
   l_setup   t_list := t_list('CREATE USER', 'ALTER USER', 'CREATE ANY TABLE', 'CREATE ANY PROCEDURE',
                              'EXECUTE ANY PROCEDURE', 'SELECT ANY TABLE', 'GRANT ANY OBJECT PRIVILEGE');

   l_roles    t_list;
   l_names    t_list;
   l_missing  varchar2(32767);
   l_count    pls_integer;
   l_text     varchar2(4000);
   l_grant_any_priv varchar2(1);
   l_grant_any_role varchar2(1);

   procedure p(p_text in varchar2 default null) is
   begin
      dbms_output.put_line(p_text);
   end p;

   procedure head(p_text in varchar2) is
   begin
      p;
      p('== ' || p_text || ' ' || rpad('=', greatest(3, 100 - length(p_text)), '='));
   end head;

   procedure miss(p_item in varchar2, p_todo in varchar2) is
   begin
      l_missing := l_missing || chr(10) || '   - ' || p_item || chr(10) || '     what to do: ' || p_todo;
   end miss;

   -- one value from a query given as text; the error text when the view is not there (read only)
   function one(p_sql in varchar2) return varchar2 is
      l_value varchar2(4000);
   begin
      execute immediate p_sql into l_value;
      return l_value;
   exception
      when no_data_found then
         return '(none)';
      when others then
         return '(not readable: ' || substr(sqlerrm, 1, 200) || ')';
   end one;

   function in_session(p_priv in varchar2) return varchar2 is
      l_n pls_integer;
   begin
      select count(*) into l_n from session_privs s where s.privilege = p_priv;
      return case when l_n > 0 then 'Y' else 'N' end;
   end in_session;

   function admin_option(p_priv in varchar2) return varchar2 is
      l_n pls_integer;
   begin
      select count(*)
        into l_n
        from dba_sys_privs d
       where d.grantee = user
         and d.privilege = p_priv
         and d.admin_option = 'YES';
      return case when l_n > 0 then 'Y' else 'N' end;
   end admin_option;
begin
   dbms_output.enable(null);
   p('PTL PRECHECK (read only) - ' || to_char(systimestamp, 'YYYY-MM-DD HH24:MI:SS TZR'));

   -- ------------------------------------------------------------------ 1
   head('1. Who and where');
   p('Connected user .......... ' || user);
   p('Database name ........... ' || sys_context('userenv', 'db_name'));
   p('Container ............... ' || sys_context('userenv', 'con_name'));
   p('Database version ........ ' || one('select version_full from product_component_version where rownum = 1'));
   p('Cloud service ........... ' || coalesce(sys_context('userenv', 'cloud_service'), '(not an Autonomous Database)'));
   p('APEX version ............ ' || one('select version_no from apex_release'));
   p('job_queue_processes ..... ' || one('select value from v$parameter where name = ''job_queue_processes'''));
   if user <> 'ADMIN' then
      miss('This check did not run as ADMIN (it ran as ' || user || ').',
           'Sign in as ADMIN and run precheck.sql again.');
   end if;
   -- the portal, detected the same way setup.sql does it
   select count(*), max(t.owner) into l_count, co_caller from dba_tables t where t.table_name = co_core_table;
   if l_count = 1 then
      p('Portal schema ........... ' || co_caller || ' (owner of ' || co_core_table || ')');
   else
      p('Portal schema ........... NOT FOUND (' || l_count || ' owners of ' || co_core_table || ')');
      miss(l_count || ' schemas own ' || co_core_table || ' (expected 1)',
           case when l_count = 0 then 'Install the portal first.'
                else 'Tell the portal team; setup.sql then needs co_set_portal_schema at its top.' end);
      co_caller := null;
   end if;
   co_workspace := one('select max(a.workspace) from apex_applications a where a.owner = '
                       || dbms_assert.enquote_literal(co_caller) || ' and a.alias = '
                       || dbms_assert.enquote_literal(co_portal_alias));
   if co_workspace is null or co_workspace like '(%' then   -- '(none)' or '(not readable ...)'
      co_workspace := one('select max(w.workspace_name) from apex_workspace_schemas w where w.schema = '
                          || dbms_assert.enquote_literal(co_caller));
   end if;
   p('Portal workspace ........ ' || coalesce(co_workspace, '(none)'));
   select max(u.default_tablespace) into co_tablespace from dba_users u where u.username = co_caller;
   p('Portal tablespace ....... ' || coalesce(co_tablespace, '(none)'));

   -- ------------------------------------------------------------------ 2
   head('2. Privileges of ' || user || ' (Y = held, ADMIN OPTION = may pass it on)');
   l_grant_any_priv := in_session('GRANT ANY PRIVILEGE');
   l_grant_any_role := in_session('GRANT ANY ROLE');
   p('GRANT ANY PRIVILEGE in this session: ' || l_grant_any_priv
     || '   GRANT ANY ROLE in this session: ' || l_grant_any_role);
   p;
   p(rpad('Privilege the robot passes on', 32) || rpad('held', 6) || rpad('ADMIN OPTION', 14)
     || 'can be granted WITH ADMIN OPTION');
   for i in 1 .. l_pass_on.count loop
      p(rpad(l_pass_on(i), 32) || rpad(in_session(l_pass_on(i)), 6) || rpad(admin_option(l_pass_on(i)), 14)
        || case when admin_option(l_pass_on(i)) = 'Y' or l_grant_any_priv = 'Y' then 'yes' else 'NO' end);
      if admin_option(l_pass_on(i)) = 'N' and l_grant_any_priv = 'N' then
         miss(l_pass_on(i) || ' can not be granted WITH ADMIN OPTION by ' || user,
              'Ask Oracle support / the tenancy owner, or tell the portal team (they will choose another way).');
      end if;
   end loop;
   p;
   p(rpad('Privilege the robot uses', 32) || rpad('held', 6) || rpad('ADMIN OPTION', 14) || 'can be granted');
   for i in 1 .. l_own.count loop
      p(rpad(l_own(i), 32) || rpad(in_session(l_own(i)), 6) || rpad(admin_option(l_own(i)), 14)
        || case when admin_option(l_own(i)) = 'Y' or l_grant_any_priv = 'Y' then 'yes' else 'NO' end);
      if admin_option(l_own(i)) = 'N' and l_grant_any_priv = 'N' then
         miss(l_own(i) || ' can not be granted by ' || user, 'Tell the portal team; send this output.');
      end if;
   end loop;
   p;
   p(rpad('Privilege used while setup.sql runs', 40) || 'held in this session');
   for i in 1 .. l_setup.count loop
      p(rpad(l_setup(i), 40) || in_session(l_setup(i)));
      if in_session(l_setup(i)) = 'N' then
         miss(user || ' does not hold ' || l_setup(i), 'Run the scripts as ADMIN of the Autonomous Database.');
      end if;
   end loop;
   p;
   p('UNLIMITED TABLESPACE in this session: ' || in_session('UNLIMITED TABLESPACE')
     || ' (not needed: every schema gets a quota on ' || co_tablespace || ')');

   -- ------------------------------------------------------------------ 3
   head('3. Roles of ' || user);
   for r in (
      select d.granted_role, d.admin_option, d.default_role
        from dba_role_privs d
       where d.grantee = user
       order by d.granted_role
   ) loop
      p(rpad(r.granted_role, 40) || 'admin option ' || rpad(r.admin_option, 5) || 'default ' || r.default_role);
   end loop;
   l_roles := t_list(co_apex_role, 'PDB_DBA', 'DWROLE');
   for i in 1 .. l_roles.count loop
      select count(*) into l_count from dba_role_privs d where d.grantee = user and d.granted_role = l_roles(i);
      p('Holds ' || rpad(l_roles(i), 34) || case when l_count > 0 then 'yes' else 'no' end);
   end loop;

   -- ------------------------------------------------------------------ 4
   head('4. APEX');
   select count(*) into l_count from dba_roles d where d.role = co_apex_role;
   p('Role ' || co_apex_role || ' exists ........ ' || case when l_count > 0 then 'yes' else 'NO' end);
   select count(*)
     into l_count
     from dba_role_privs d
    where d.grantee = user
      and d.granted_role = co_apex_role
      and d.admin_option = 'YES';
   p('Role can be granted to the robot ... '
     || case when l_count > 0 or l_grant_any_role = 'Y' then 'yes' else 'NO' end
     || ' (admin option on the role: ' || case when l_count > 0 then 'Y' else 'N' end
     || ', GRANT ANY ROLE: ' || l_grant_any_role || ')');
   if l_count = 0 and l_grant_any_role = 'N' then
      miss(co_apex_role || ' can not be granted to ' || co_robot,
           'The robot adds schemas to the workspace with apex_instance_admin.add_schema, which needs this role.');
   end if;
   -- optional: only a fallback for dictionary reads (the robot reads with the direct grant SELECT ANY DICTIONARY)
   select count(*)
     into l_count
     from dba_role_privs d
    where d.grantee = user
      and d.granted_role = co_catalog_role
      and d.admin_option = 'YES';
   p('Role ' || co_catalog_role || ' can be granted ... '
     || case when l_count > 0 or l_grant_any_role = 'Y' then 'yes' else 'no (optional: setup.sql only warns)' end);
   p('apex_instance_admin visible ........ '
     || one('select ''yes ('' || owner || ''.'' || object_name || '' '' || object_type || '')'' from all_objects '
            || 'where object_name = ''APEX_INSTANCE_ADMIN'' and object_type = ''SYNONYM'' and owner = ''PUBLIC'''));
   l_text := one('select count(*) from apex_workspaces where workspace = ''' || co_workspace || '''');
   p('Workspace ' || co_workspace || ' exists ............ '
     || case l_text when '1' then 'yes' else 'NO (' || l_text || ')' end);
   if l_text <> '1' then
      miss('APEX workspace ' || co_workspace || ' not found', 'Check the workspace name with the portal team.');
   end if;
   p('Schemas assigned to ' || co_workspace || ':');
   begin
      execute immediate 'select s.schema from apex_workspace_schemas s where s.workspace_name = :w order by s.schema'
         bulk collect into l_names using co_workspace;
      for i in 1 .. l_names.count loop
         p('   ' || l_names(i));
      end loop;
      if l_names.count = 0 then
         p('   (none visible)');
      end if;
   exception
      when others then
         p('   (not readable: ' || substr(sqlerrm, 1, 200) || ')');
   end;

   -- ------------------------------------------------------------------ 5
   head('5. Tablespace and users');
   select count(*) into l_count from dba_tablespaces d where d.tablespace_name = co_tablespace;
   p('Tablespace ' || co_tablespace || ' exists ........... ' || case when l_count > 0 then 'yes' else 'NO' end);
   if l_count = 0 then
      miss('Tablespace ' || co_tablespace || ' not found', 'Tell the portal team which tablespace to use.');
   end if;
   select count(*) into l_count from dba_users d where d.username = co_caller;
   p('User ' || co_caller || ' exists ........ ' || case when l_count > 0 then 'yes' else 'NO' end);
   if l_count = 0 then
      miss('User ' || co_caller || ' not found', 'Check the workspace schema name with the portal team.');
   end if;
   select count(*) into l_count from dba_users d where d.username = co_robot;
   p('User ' || co_robot || ' exists ..... '
     || case when l_count > 0 then 'yes (setup.sql was run before; it may run again)'
             else 'no (expected before the first setup)' end);
   if l_count > 0 then
      -- state of an earlier (maybe half finished) setup: read only, setup.sql replaces what is not valid
      for r in (
         select o.object_type, o.status
           from dba_objects o
          where o.owner = co_robot
            and o.object_name = 'PTL_PROVISION'
          order by o.object_type
      ) loop
         p('   ' || rpad(r.object_type, 13) || ' PTL_PROVISION ... ' || r.status);
      end loop;
      select count(*) into l_count from dba_errors d where d.owner = co_robot and d.name = 'PTL_PROVISION';
      p('   compile error lines of PTL_PROVISION: ' || l_count || ' (setup.sql compiles it again)');
      for r in (
         select d.granted_role, d.default_role
           from dba_role_privs d
          where d.grantee = co_robot
          order by d.granted_role
      ) loop
         p('   role ' || rpad(r.granted_role, 30) || ' default ' || r.default_role);
      end loop;
   end if;
   select count(*) into l_count from dba_users d where d.username = co_robot;
   if l_count > 0 then
      -- the robot's own limits (setup.sql keeps them; read only here)
      begin
         execute immediate 'select max(c.config_value) from ' || co_robot || '.ptl_robot_config c'
                           || ' where c.config_key = ''ALLOWED_SCHEMA_PREFIX'''
            into l_text;
         l_prefix := coalesce(l_text, l_prefix);
         p('   PTL_ROBOT_CONFIG ........ present (schema prefix ' || l_prefix || ')');
      exception
         when others then
            p('   PTL_ROBOT_CONFIG ........ not there yet (setup.sql or upgrade_robot_001.sql creates it)');
      end;
   end if;
   p('Existing users named ' || l_prefix || '%:');
   l_count := 0;
   for r in (
      select d.username, d.created, d.authentication_type
        from dba_users d
       where d.username like replace(l_prefix, '_', '\_') || '%' escape '\'
       order by d.username
   ) loop
      p('   ' || rpad(r.username, 32) || to_char(r.created, 'YYYY-MM-DD') || '  ' || r.authentication_type);
      l_count := l_count + 1;
   end loop;
   if l_count = 0 then
      p('   (none)');
   end if;

   -- ------------------------------------------------------------------ 6
   head('6. Result');
   if l_missing is null then
      p('PRECHECK RESULT: OK');
      p('Next: run setup.sql the same way (as ADMIN, Run Script) and send its output back.');
   else
      p('PRECHECK RESULT: MISSING ->' || l_missing);
      p;
      p('Do not run setup.sql yet. Send this whole output to the portal team.');
   end if;
end;
/

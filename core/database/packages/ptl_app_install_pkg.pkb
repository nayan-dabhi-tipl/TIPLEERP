create or replace package body ptl_app_install_pkg is
   -- =================================================================================================
   -- ptl_app_install_pkg body - see the specification. Phase 7 step 2b (D-175).
   -- =================================================================================================

   co_module_name     constant varchar2(30 char) := 'ptl_app_install_pkg';
   co_yes             constant varchar2(1 char) := 'Y';
   co_no              constant varchar2(1 char) := 'N';
   co_robot_package   constant varchar2(30 char) := 'ptl_provision';
   co_robot_read      constant varchar2(30 char) := 'PTL_PROVISION_READ';   -- upgrade_robot_002.sql (D-180)
   co_schema_pattern  constant varchar2(40 char) := '^[A-Z][A-Z0-9_]{0,29}$';
   co_table_users     constant varchar2(30 char) := 'APP_USERS';
   co_table_settings  constant varchar2(30 char) := 'APP_SETTINGS';
   -- markers of the SQL export of the starter (apex_export, one file)
   co_mark_app_name   constant varchar2(60 char) := ',p_substitution_string_[0-9]{2}=>''APP_NAME''';
   co_mark_value_tag  constant varchar2(30 char) := ',p_substitution_value_';
   co_mark_app_code   constant varchar2(60 char) := ',p_name=>''APP_CODE''';
   co_mark_set_value  constant varchar2(30 char) := ',p_value=>''';
   co_mark_salt       constant varchar2(30 char) := ',p_checksum_salt=>''';
   co_mark_page       constant varchar2(40 char) := 'prompt --application/pages/page_';
   co_mark_component  constant varchar2(40 char) := 'prompt --application/';
   co_test_page_alias constant varchar2(30 char) := 'THEME-COVERAGE';   -- starter test page, not copied (new_app.py)
   co_value_window    constant pls_integer := 400;   -- a value follows its marker within this many characters
   co_salt_length     constant pls_integer := 64;
   -- fix 7B-2: on the HIGH and MEDIUM services of an Autonomous Database every session may run DML in parallel; a
   -- table changed that way can not be read or changed again before the commit (ORA-12838). sync_users and
   -- write_settings change APP_USERS and APP_SETTINGS more than once in one transaction, so each of these statements
   -- runs serially. A hint, because alter session is refused inside a transaction (ORA-12841) and the Admin Console
   -- calls sync_users in the middle of one.
   co_serial          constant varchar2(60 char) := ' /*+ disable_parallel_dml no_parallel */ ';
   e_not_granted      exception;   -- ORA-01927: cannot REVOKE privileges you did not grant
   e_no_user          exception;   -- ORA-01917: user or role does not exist
   e_no_grantee       exception;   -- ORA-01918: user does not exist
   pragma exception_init(e_not_granted, -1927);
   pragma exception_init(e_no_user, -1917);
   pragma exception_init(e_no_grantee, -1918);

   -- ---------------------------------------------------------------- helpers
   procedure log_unexpected(p_routine in varchar2, p_context in varchar2 default null) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   -- the robot package, qualified with its owner (ROBOT_OWNER, detected by ptl_env_pkg from the EXECUTE grant)
   function robot return varchar2 is
      l_owner varchar2(128 char) := ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_owner, p_required => co_no);
   begin
      if l_owner is null then
         raise_application_error(co_err_robot, 'The provisioning robot is not installed (no ROBOT_OWNER). The DB '
            || 'administrator runs the one-time setup; then press Re-detect on Environment settings.');
      end if;
      return dbms_assert.enquote_name(l_owner, false) || '.' || co_robot_package;
   end robot;

   function app_schema_of(p_app_code in varchar2) return varchar2 is
      l_schema ptl_app.schema_name%type;
   begin
      select a.schema_name into l_schema from ptl_app a where a.app_code = upper(p_app_code);
      return l_schema;
   exception
      when no_data_found then
         return null;
   end app_schema_of;

   -- ---------------------------------------------------------------- checks
   function robot_problem return varchar2 is
      l_status varchar2(4000 char);
   begin
      ptl_env_pkg.load_robot_config;
      l_status := ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_status, p_required => co_no);
      if l_status = ptl_env_pkg.co_robot_ok then
         return null;
      end if;
      return 'The provisioning robot is not reachable (' || coalesce(l_status, 'no status') || ').';
   exception
      when others then
         log_unexpected(p_routine => 'robot_problem');
         raise;
   end robot_problem;

   function checked_schema(p_schema in varchar2) return varchar2 is
      l_prefix varchar2(30 char) := ptl_env_pkg.get(p_key => ptl_env_pkg.co_app_schema_prefix);
   begin
      if p_schema is null or not regexp_like(p_schema, co_schema_pattern) or p_schema not like l_prefix || '%'
         or length(p_schema) <= length(l_prefix)
      then
         raise_application_error(co_err_check, 'The schema name ' || coalesce(p_schema, '(none)')
            || ' does not fit: capital letters, digits and _, at most 30 characters, starting with ' || l_prefix
            || '.');
      end if;
      return dbms_assert.simple_sql_name(p_schema);
   end checked_schema;

   function schema_exists(p_schema in varchar2) return varchar2 is
      l_count pls_integer;
   begin
      select count(*) into l_count from all_users u where u.username = p_schema;
      return case when l_count > 0 then co_yes else co_no end;
   end schema_exists;

   -- ---------------------------------------------------------------- robot
   procedure create_schema(
      p_schema   in varchar2,
      p_quota_mb in number
   ) is
      l_schema varchar2(128 char) := checked_schema(p_schema);
   begin
      execute immediate 'begin ' || robot || '.create_app_schema(p_schema => :s, p_quota_mb => :q); end;'
         using l_schema, p_quota_mb;
   exception
      when e_check or e_robot then
         raise;
      when others then
         log_unexpected(p_routine => 'create_schema', p_context => p_schema);
         raise;
   end create_schema;

   procedure create_synonyms(p_schema in varchar2) is
      l_schema varchar2(128 char) := checked_schema(p_schema);
   begin
      execute immediate 'begin ' || robot || '.create_synonyms(p_schema => :s, p_object_list => :l); end;'
         using l_schema, object_list;
   exception
      when e_check or e_robot then
         raise;
      when others then
         log_unexpected(p_routine => 'create_synonyms', p_context => p_schema);
         raise;
   end create_synonyms;

   procedure drop_schema(p_schema in varchar2) is
      l_schema varchar2(128 char) := checked_schema(p_schema);
   begin
      execute immediate 'begin ' || robot || '.drop_app_schema(p_schema => :s); end;' using l_schema;
   exception
      when e_check or e_robot then
         raise;
      when others then
         log_unexpected(p_routine => 'drop_schema', p_context => p_schema);
         raise;
   end drop_schema;

   function schema_info(p_schema in varchar2) return clob is
      l_schema varchar2(128 char) := checked_schema(p_schema);
      l_info   clob;
   begin
      execute immediate 'begin :i := ' || robot || '.schema_info(p_schema => :s); end;' using out l_info, l_schema;
      return l_info;
   exception
      when e_check or e_robot then
         raise;
      when others then
         log_unexpected(p_routine => 'schema_info', p_context => p_schema);
         raise;
   end schema_info;

   -- ---------------------------------------------------------------- grants
   function object_list return varchar2 is
      l_list varchar2(4000 char);
   begin
      select listagg(o.object_name, ',') within group (order by o.display_seq)
        into l_list
        from ptl_app_schema_object o
       where o.is_active = co_yes;
      return l_list;
   end object_list;

   procedure grant_objects(p_schema in varchar2) is
      l_schema varchar2(128 char) := checked_schema(p_schema);
   begin
      for r in (
         select o.object_name, o.privilege_code
           from ptl_app_schema_object o
          where o.is_active = co_yes
          order by o.display_seq
      ) loop
         -- privilege_code is EXECUTE or SELECT (check constraint), the object a PTL_ object of this schema
         execute immediate 'grant ' || case r.privilege_code when 'SELECT' then 'select' else 'execute' end
                           || ' on ' || dbms_assert.simple_sql_name(r.object_name) || ' to ' || l_schema;
      end loop;
   exception
      when e_check then
         raise;
      when others then
         log_unexpected(p_routine => 'grant_objects', p_context => p_schema);
         raise;
   end grant_objects;

   function revoke_objects(p_schema in varchar2) return varchar2 is
      l_schema varchar2(128 char) := checked_schema(p_schema);
      l_left   varchar2(4000 char);
   begin
      for r in (
         select o.object_name, o.privilege_code
           from ptl_app_schema_object o
          order by o.display_seq
      ) loop
         begin
            execute immediate 'revoke ' || case r.privilege_code when 'SELECT' then 'select' else 'execute' end
                              || ' on ' || dbms_assert.simple_sql_name(r.object_name) || ' from ' || l_schema;
         exception
            when e_not_granted or e_no_user or e_no_grantee then
               null;   -- nothing to take back (not granted, or the schema is gone)
            when others then
               -- one object must not stop the others (ORA-04021: the package is in use by a running session)
               log_unexpected(p_routine => 'revoke_objects', p_context => l_schema || ' / ' || r.object_name);
               l_left := substr(l_left || case when l_left is not null then ', ' end || r.object_name || ' ('
                                || regexp_substr(sqlerrm, 'ORA-[0-9]{5}') || ')', 1, 4000);
         end;
      end loop;
      return l_left;
   end revoke_objects;

   function in_workspace(p_schema in varchar2) return varchar2 is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from apex_workspace_schemas w
       where w.workspace_name = ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_name)
         and w.schema = upper(p_schema);
      return case when l_count > 0 then co_yes else co_no end;
   end in_workspace;

   -- ---------------------------------------------------------------- export changes
   -- replaces the quoted value that follows p_tag (within co_value_window characters after p_pos) by p_value
   function put_value(
      p_src   in clob,
      p_pos   in number,
      p_tag   in varchar2,
      p_value in varchar2,
      p_what  in varchar2
   ) return clob is
      l_start number;
      l_end   number;
   begin
      if coalesce(p_pos, 0) = 0 then
         raise_application_error(co_err_install, 'The export of the starter has no ' || p_what || '.');
      end if;
      l_start := instr(p_src, p_tag, p_pos);
      if l_start = 0 or l_start - p_pos > co_value_window then
         raise_application_error(co_err_install, 'The export of the starter has no value for ' || p_what || '.');
      end if;
      l_start := instr(p_src, '''', l_start) + 1;
      l_end := instr(p_src, '''', l_start);
      return substr(p_src, 1, l_start - 1) || replace(p_value, '''', '''''') || substr(p_src, l_end);
   end put_value;

   function new_salt return varchar2 is
      l_salt varchar2(64 char);
   begin
      for i in 1 .. co_salt_length loop
         l_salt := l_salt || to_char(trunc(dbms_random.value(0, 16)), 'FMX');
      end loop;
      return l_salt;
   end new_salt;

   -- the export without the starter's test page (from its page prompt to the next component prompt)
   function without_test_page(p_src in clob) return clob is
      l_alias number := instr(p_src, ',p_alias=>''' || co_test_page_alias || '''');
      l_start number := 0;
      l_next  number;
      l_end   number;
   begin
      if l_alias = 0 then
         return p_src;
      end if;
      l_next := instr(p_src, co_mark_page);
      while l_next > 0 and l_next < l_alias loop
         l_start := l_next;
         l_next := instr(p_src, co_mark_page, l_next + 1);
      end loop;
      l_end := instr(p_src, co_mark_component, l_alias);
      if l_start = 0 or l_end = 0 then
         raise_application_error(co_err_install, 'The test page of the starter could not be left out.');
      end if;
      return substr(p_src, 1, l_start - 1) || substr(p_src, l_end);
   end without_test_page;

   function adjusted(
      p_src      in clob,
      p_name     in varchar2,
      p_app_code in varchar2
   ) return clob is
      l_src clob := p_src;
   begin
      l_src := put_value(l_src, regexp_instr(l_src, co_mark_app_name), co_mark_value_tag, p_name,
                         'substitution APP_NAME');
      l_src := put_value(l_src, instr(l_src, co_mark_app_code), co_mark_set_value, p_app_code,
                         'application setting APP_CODE');
      l_src := put_value(l_src, instr(l_src, co_mark_salt), co_mark_salt, new_salt, 'checksum salt');
      return without_test_page(l_src);
   end adjusted;

   -- ---------------------------------------------------------------- APEX session of a job (fix 2b-2)
   -- the workspace (security group) id of the current APEX context: the session's, else the one APEX has set
   function current_workspace_id return varchar2 is
   begin
      return coalesce(sys_context('APEX$SESSION', 'WORKSPACE_ID'), to_char(apex_custom_auth.get_security_group_id));
   exception
      when others then
         -- only read for a check or an error message: no context means "none"
         log_unexpected(p_routine => 'current_workspace_id');
         return null;
   end current_workspace_id;

   function workspace_context return varchar2 is
   begin
      return 'workspace ' || ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_name, p_required => co_no) || ' ('
             || ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_id, p_required => co_no) || '); APEX session '
             || coalesce(sys_context('APEX$SESSION', 'APP_SESSION'), 'none') || ', application '
             || coalesce(sys_context('APEX$SESSION', 'APP_ID'), '-') || ', workspace id '
             || coalesce(current_workspace_id, '-') || ', user '
             || coalesce(sys_context('APEX$SESSION', 'APP_USER'), '-') || ', read in this session: session user '
             || sys_context('USERENV', 'SESSION_USER') || ', current user ' || sys_context('USERENV', 'CURRENT_USER')
             || ', current schema ' || sys_context('USERENV', 'CURRENT_SCHEMA');
   end workspace_context;

   procedure assert_workspace is
      l_expected varchar2(40 char) := ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_id, p_required => co_no);
   begin
      if l_expected is null or coalesce(current_workspace_id, '-') <> l_expected then
         raise_application_error(co_err_install, 'No APEX session in the portal''s workspace: ' || workspace_context
            || '.');
      end if;
   end assert_workspace;

   procedure set_workspace_context is
      l_portal varchar2(128 char) := ptl_env_pkg.get(p_key => ptl_env_pkg.co_portal_schema, p_required => co_no);
   begin
      if sys_context('APEX$SESSION', 'APP_SESSION') is not null then
         -- an APEX page: APEX refuses the install and removal APIs here ("An API call has been prohibited")
         raise_application_error(co_err_install, 'The APEX application is installed and removed only by the '
            || 'provisioning jobs, not in a page request [' || workspace_context || '].');
      end if;
      if sys_context('USERENV', 'SESSION_USER') <> coalesce(l_portal, '-') then
         raise_application_error(co_err_install, 'The provisioning job runs as database user '
            || sys_context('USERENV', 'SESSION_USER') || ', not as the portal schema ' || l_portal || '. Run the core '
            || 'upgrade connected as the portal schema: it makes the jobs again.');
      end if;
      -- what an imported export file does in SQLcl: the workspace of the portal, then the install API
      apex_util.set_workspace(p_workspace => ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_name));
      assert_workspace;
   exception
      when e_install then
         raise;
      when others then
         log_unexpected(p_routine => 'set_workspace_context');
         raise_application_error(co_err_install, 'The APEX workspace could not be set: ' || substr(sqlerrm, 1, 300)
            || ' [' || workspace_context || ']');
   end set_workspace_context;

   -- ---------------------------------------------------------------- APEX application
   procedure install_app(
      p_app_id   in number,
      p_alias    in varchar2,
      p_name     in varchar2,
      p_app_code in varchar2,
      p_schema   in varchar2
   ) is
      l_schema varchar2(128 char) := checked_schema(p_schema);
      l_files  apex_t_export_files;
   begin
      -- runs in a provisioning job of the portal schema, after set_workspace_context (fix 2b-3, D-175)
      assert_workspace;
      l_files := apex_export.get_application(
                    p_application_id          => ptl_env_pkg.get_number(p_key => ptl_env_pkg.co_starter_app_id),
                    p_split                   => false,
                    p_with_ir_public_reports  => false,
                    p_with_ir_private_reports => false,
                    p_with_ir_notifications   => false
                 );
      if l_files.count <> 1 then
         raise_application_error(co_err_install, 'The export of the starter gave ' || l_files.count
            || ' files (expected 1).');
      end if;
      l_files(1).contents := adjusted(l_files(1).contents, p_name, upper(p_app_code));

      apex_application_install.clear_all;
      apex_application_install.set_workspace(p_workspace => ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_name));
      apex_application_install.set_application_id(p_application_id => p_app_id);
      apex_application_install.generate_offset;
      apex_application_install.set_schema(p_schema => l_schema);
      apex_application_install.set_application_name(p_application_name => p_name);
      apex_application_install.set_application_alias(p_application_alias => upper(p_alias));
      apex_application_install.set_auto_install_sup_obj(p_auto_install_sup_obj => false);
      apex_application_install.install(p_source => l_files, p_overwrite_existing => false);
      apex_application_install.clear_all;
   exception
      when e_check or e_install then
         apex_application_install.clear_all;
         raise;
      when others then
         log_unexpected(p_routine => 'install_app', p_context => p_app_code || ' / ' || p_app_id);
         apex_application_install.clear_all;
         raise;
   end install_app;

   function app_installed(
      p_app_id in number,
      p_schema in varchar2
   ) return varchar2 is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from apex_applications x
       where x.application_id = p_app_id
         and x.owner = p_schema;
      return case when l_count > 0 then co_yes else co_no end;
   end app_installed;

   procedure remove_app(
      p_app_id in number,
      p_schema in varchar2
   ) is
   begin
      if app_installed(p_app_id, p_schema) = co_yes then
         assert_workspace;
         apex_application_install.clear_all;
         apex_application_install.set_workspace(
            p_workspace => ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_name));
         apex_application_install.remove_application(p_application_id => p_app_id);
         apex_application_install.clear_all;
      end if;
   exception
      when others then
         log_unexpected(p_routine => 'remove_app', p_context => p_app_id || ' / ' || p_schema);
         apex_application_install.clear_all;
         raise;
   end remove_app;

   -- ---------------------------------------------------------------- updates and the repository (Phase 7B, D-180)
   function developer_change(p_app_id in number) return date is
      l_changed date;
   begin
      select max(c.changed_on)
        into l_changed
        from (select x.last_updated_on as changed_on, x.last_updated_by as changed_by
                from apex_applications x
               where x.application_id = p_app_id
              union all
              select p.last_updated_on, p.last_updated_by
                from apex_application_pages p
               where p.application_id = p_app_id) c
       where c.changed_on is not null
         and upper(c.changed_by) in (select upper(u.user_name)
                                       from apex_workspace_apex_users u
                                      where u.is_application_developer = 'Yes'
                                         or u.is_admin = 'Yes');
      return l_changed;
   end developer_change;

   function refresh_app(p_app_code in varchar2) return varchar2 is
      l_code     ptl_app.app_code%type := upper(trim(p_app_code));
      l_status   ptl_app.status_code%type;
      l_schema   varchar2(128 char);
      l_grants   pls_integer := 0;
      l_synonyms pls_integer;
   begin
      if sys_context('APEX$SESSION', 'APP_SESSION') is not null then
         raise_application_error(co_err_check, 'refresh_app runs from core/tools/sync_apps.py, not from a page.');
      end if;
      begin
         select a.status_code, a.schema_name into l_status, l_schema from ptl_app a where a.app_code = l_code;
      exception
         when no_data_found then
            raise_application_error(co_err_check, 'Application ' || l_code || ' does not exist.');
      end;
      if l_status not in (ptl_registry_pkg.co_status_setup, ptl_registry_pkg.co_status_live,
                          ptl_registry_pkg.co_status_disabled)
      then
         return 'skipped, status ' || l_status;
      end if;
      if l_schema is null or ptl_registry_pkg.made_by_portal(l_schema) = co_no then
         return 'no schema of its own, nothing to refresh';
      end if;
      l_schema := checked_schema(l_schema);
      if schema_exists(l_schema) = co_no then
         raise_application_error(co_err_check, 'The schema ' || l_schema || ' does not exist.');
      end if;
      -- only what is missing: a grant that is there already is not given again
      for r in (
         select o.object_name, o.privilege_code
           from ptl_app_schema_object o
          where o.is_active = co_yes
            and not exists (select null
                              from user_tab_privs_made p
                             where p.grantee = l_schema
                               and p.table_name = o.object_name
                               and p.privilege = o.privilege_code)
          order by o.display_seq
      ) loop
         -- the same two values as in grant_objects: the privilege is checked by a constraint, the name by dbms_assert
         execute immediate 'grant ' || case r.privilege_code when 'SELECT' then 'select' else 'execute' end
                           || ' on ' || dbms_assert.simple_sql_name(r.object_name) || ' to ' || l_schema;
         l_grants := l_grants + 1;
      end loop;
      select count(*)
        into l_synonyms
        from ptl_app_schema_object o
       where o.is_active = co_yes
         and not exists (select null
                           from all_synonyms s
                          where s.owner = l_schema
                            and s.synonym_name = o.object_name);
      if l_synonyms > 0 then
         create_synonyms(p_schema => l_schema);   -- the robot keeps the ones that exist
      end if;
      sync_users(p_app_code => l_code);
      write_settings(p_app_code => l_code);
      return l_grants || ' grant(s) and ' || l_synonyms || ' synonym(s) added, APP_USERS and APP_SETTINGS written';
   exception
      when e_check or e_robot then
         raise;
      when others then
         log_unexpected(p_routine => 'refresh_app', p_context => p_app_code);
         raise;
   end refresh_app;

   function robot_can_read return varchar2 is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from all_objects o
       where o.owner = ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_owner, p_required => co_no)
         and o.object_name = co_robot_read
         and o.object_type = 'PACKAGE';
      return case when l_count > 0 then co_yes else co_no end;
   end robot_can_read;

   function schema_ddl(p_schema in varchar2) return clob is
      l_schema varchar2(128 char) := checked_schema(p_schema);
      l_ddl    clob;
   begin
      if robot_can_read = co_no then
         raise_application_error(co_err_robot, 'The robot can not read a schema yet: the DB administrator runs '
            || 'core/database/admin_setup/upgrade_robot_002.sql once.');
      end if;
      execute immediate 'begin :d := '
                        || dbms_assert.enquote_name(ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_owner), false)
                        || '.' || lower(co_robot_read) || '.schema_ddl(p_schema => :s); end;'
         using out l_ddl, l_schema;
      return l_ddl;
   exception
      when e_check or e_robot then
         raise;
      when others then
         log_unexpected(p_routine => 'schema_ddl', p_context => p_schema);
         raise;
   end schema_ddl;

   -- ---------------------------------------------------------------- copies into the application schema
   function has_app_tables(p_schema in varchar2) return varchar2 is
      l_count pls_integer;
   begin
      if p_schema is null then
         return co_no;
      end if;
      select count(*)
        into l_count
        from all_tables t
       where t.owner = p_schema
         and t.table_name in (co_table_users, co_table_settings);
      return case when l_count = 2 then co_yes else co_no end;
   end has_app_tables;

   procedure sync_users(p_app_code in varchar2) is
      l_schema ptl_app.schema_name%type := app_schema_of(p_app_code);
      l_table  varchar2(300 char);
   begin
      if has_app_tables(l_schema) = co_no then
         return;
      end if;
      l_table := checked_schema(l_schema) || '.' || lower(co_table_users);
      execute immediate
         'merge' || co_serial || 'into ' || l_table || ' t
          using (select u.user_name, u.full_name, u.email, au.access_level, u.is_active
                   from ptl_app_user au
                   join ptl_app a on a.id = au.app_id
                   join ptl_user u on u.id = au.user_id
                  where a.app_code = :c) s
             on (t.user_name = s.user_name)
           when matched then
                update set t.full_name    = s.full_name,
                           t.email        = s.email,
                           t.access_level = s.access_level,
                           t.is_active    = s.is_active,
                           t.synced_on    = systimestamp
           when not matched then
                insert (user_name, full_name, email, access_level, is_active, synced_on)
                values (s.user_name, s.full_name, s.email, s.access_level, s.is_active, systimestamp)'
         using upper(p_app_code);
      execute immediate
         'delete' || co_serial || 'from ' || l_table || ' t
           where not exists (select null
                               from ptl_app_user au
                               join ptl_app a on a.id = au.app_id
                               join ptl_user u on u.id = au.user_id
                              where a.app_code = :c
                                and u.user_name = t.user_name)'
         using upper(p_app_code);
   exception
      when e_check then
         raise;
      when others then
         log_unexpected(p_routine => 'sync_users', p_context => p_app_code);
         raise;
   end sync_users;

   procedure put_setting(
      p_table in varchar2,
      p_key   in varchar2,
      p_value in varchar2,
      p_blob  in blob,
      p_mime  in varchar2
   ) is
   begin
      if p_value is null and p_blob is null then
         execute immediate 'delete' || co_serial || 'from ' || p_table || ' t where t.setting_key = :k' using p_key;
         return;
      end if;
      execute immediate
         'merge' || co_serial || 'into ' || p_table || ' t
          using (select :k as setting_key from dual) s
             on (t.setting_key = s.setting_key)
           when matched then
                update set t.setting_value = :v, t.blob_value = :b, t.mime_type = :m, t.updated_on = systimestamp
           when not matched then
                insert (setting_key, setting_value, blob_value, mime_type, updated_on)
                values (:k2, :v2, :b2, :m2, systimestamp)'
         using p_key, p_value, p_blob, p_mime, p_key, p_value, p_blob, p_mime;
   end put_setting;

   procedure write_settings(p_app_code in varchar2) is
      l_schema ptl_app.schema_name%type := app_schema_of(p_app_code);
      l_table  varchar2(300 char);
      l_theme  ptl_app_theme.theme_code%type;

      procedure logo(p_key in varchar2, p_variant in varchar2) is
         l_blob blob;
         l_mime ptl_app_logo.mime_type%type;
      begin
         select max(g.mime_type)
           into l_mime
           from ptl_app_logo g
          where g.app_code = upper(p_app_code)
            and g.variant_code = p_variant;
         if l_mime is not null then
            select g.content
              into l_blob
              from ptl_app_logo g
             where g.app_code = upper(p_app_code)
               and g.variant_code = p_variant;
         end if;
         put_setting(l_table, p_key, null, l_blob, l_mime);
      end logo;
   begin
      if has_app_tables(l_schema) = co_no then
         return;
      end if;
      l_table := checked_schema(l_schema) || '.' || lower(co_table_settings);
      select max(t.theme_code)
        into l_theme
        from ptl_app_theme t
        join ptl_app a on a.id = t.app_id
       where a.app_code = upper(p_app_code);
      put_setting(l_table, co_setting_theme, l_theme, null, null);
      logo(co_setting_logo_light, ptl_brand_pkg.co_variant_light);
      logo(co_setting_logo_dark, ptl_brand_pkg.co_variant_dark);
   exception
      when e_check then
         raise;
      when others then
         log_unexpected(p_routine => 'write_settings', p_context => p_app_code);
         raise;
   end write_settings;
end ptl_app_install_pkg;
/

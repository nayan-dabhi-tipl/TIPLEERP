create or replace package body ptl_registry_pkg is
   -- =================================================================================================
   -- ptl_registry_pkg body - see the specification. Phase 4 (D-170 to D-172).
   -- =================================================================================================

   co_module_name   constant varchar2(30 char) := 'ptl_registry_pkg';
   co_yes           constant varchar2(1 char) := 'Y';
   co_schema_max    constant pls_integer := 30;
   co_suffix_max    constant pls_integer := 99;
   co_display_step  constant pls_integer := 10;
   co_code_pattern  constant varchar2(30 char) := '^[A-Z][A-Z0-9_]{1,29}$';
   co_icon_pattern  constant varchar2(30 char) := '^[a-z0-9 -]{1,100}$';
   co_color_pattern constant varchar2(30 char) := '^#[0-9a-fA-F]{6}$';
   co_core_alias    constant varchar2(10 char) := 'PTL-%';
   co_msg_waiting   constant varchar2(100 char) := 'Registered. Retry setup creates the schema and the app.';
   co_msg_ready     constant varchar2(100 char) := 'Ready for set-up';
   co_message_max   constant pls_integer := 1000;   -- ptl_app.status_message
   co_column_step   constant varchar2(30 char) := 'provision_step';   -- change log column of a provisioning step
   co_column_live_on constant varchar2(30 char) := 'live_on';          -- change log column of Go live (TP1-19)
   co_log_time_format constant varchar2(30 char) := 'YYYY-MM-DD HH24:MI:SS TZR';
   -- fix round 1 (TP1-16): the one date and time format of the Admin Console
   co_time_format     constant varchar2(30 char) := 'YYYY-MM-DD HH24:MI';
   co_date_format     constant varchar2(30 char) := 'YYYY-MM-DD';
   co_table_app     constant varchar2(30 char) := 'ptl_app';
   g_insert_allowed boolean := false;   -- true only while this package inserts a ptl_app row (D-177)
   co_no            constant varchar2(1 char) := 'N';
   -- background run (fix 2b-1): job names PTL_PROV_<code>_<part>, the job runs run_provision
   -- the jobs of ddl/jobs/ptl_provision_jobs.sql (fix 2b-3): made by the portal schema, they run as it
   co_job_part_1    constant varchar2(30 char) := 'PTL_PROV_PART_1';
   co_job_part_2    constant varchar2(30 char) := 'PTL_PROV_PART_2';
   co_job_remove    constant varchar2(30 char) := 'PTL_PROV_REMOVE';
   co_part_schema   constant varchar2(1 char) := '1';
   co_part_app      constant varchar2(1 char) := '2';
   co_part_remove   constant varchar2(1 char) := 'R';
   co_error_max     constant pls_integer := 600;   -- the error part of a FAILED message
   co_cause_max     constant pls_integer := 280;   -- the database error inside it (the job context follows)
   co_undo_max      constant pls_integer := 340;   -- the Undone part of a FAILED message
   co_undo_err_max  constant pls_integer := 160;   -- one error inside the Undone part
   co_page_applications constant varchar2(30 char) := 'APPLICATIONS';   -- Admin Console page 30 (page alias)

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

   procedure refuse(p_message in varchar2) is
   begin
      raise_application_error(co_err_invalid_value, p_message);
   end refuse;

   procedure assert_module_admin is
   begin
      if ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) <> co_yes then
         raise_application_error(co_err_not_allowed,
            'Only the Module Admin can register applications or change their status.');
      end if;
   end assert_module_admin;

   function schema_taken(
      p_schema_name in ptl_app.schema_name%type,
      p_app_code    in ptl_app.app_code%type
   ) return boolean is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from (select u.username as schema_name
                from all_users u
               where u.username = p_schema_name
              union all
              select a.schema_name
                from ptl_app a
               where a.schema_name = p_schema_name
                 and a.app_code <> coalesce(p_app_code, '-'));
      return l_count > 0;
   end schema_taken;

   function apex_app_exists(
      p_apex_app_id in ptl_app.apex_app_id%type,
      p_alias       in ptl_app.apex_app_alias%type
   ) return boolean is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from apex_applications x
       where x.application_id = p_apex_app_id
          or upper(x.alias) = upper(p_alias);
      return l_count > 0;
   end apex_app_exists;

   -- the message for the short code (and with CREATE the planned alias), null when both may be used
   function code_message(
      p_app_code  in ptl_app.app_code%type,
      p_apex_mode in varchar2
   ) return varchar2 is
      l_count pls_integer;
      l_alias ptl_app.apex_app_alias%type := plan_alias(p_app_code);
   begin
      if p_app_code is null or not regexp_like(p_app_code, co_code_pattern) then
         return 'Short code: 2 to 30 capital letters, digits or _, starting with a letter.';
      end if;
      select count(*) into l_count from ptl_app a where a.app_code = p_app_code;
      if l_count > 0 then
         return 'The short code ' || p_app_code || ' is already used by another application.';
      end if;
      if p_apex_mode = co_apex_create then
         if l_alias like co_core_alias then
            return 'The short code can not start with PTL_.';
         end if;
         select count(*)
           into l_count
           from (select a.apex_app_alias as alias_name from ptl_app a where a.apex_app_alias = l_alias
                 union all
                 select x.alias from apex_applications x where upper(x.alias) = l_alias);
         if l_count > 0 then
            return 'The APEX alias ' || l_alias || ' is already used. Choose another short code.';
         end if;
      end if;
      return null;
   end code_message;

   -- the APEX application to link (D-172): of the workspace, not a core one, used by no application yet
   procedure get_link_app(
      p_link_alias  in  ptl_app.apex_app_alias%type,
      p_apex_app_id out ptl_app.apex_app_id%type,
      p_schema_name out ptl_app.schema_name%type
   ) is
   begin
      select x.application_id, substr(x.owner, 1, co_schema_max)
        into p_apex_app_id, p_schema_name
        from apex_applications x
       where upper(x.alias) = upper(p_link_alias)
         and upper(x.alias) not like co_core_alias
         and not exists (select null
                           from ptl_app a
                          where a.apex_app_alias = upper(x.alias)
                             or a.apex_app_id = x.application_id);
   exception
      when no_data_found then
         raise_application_error(co_err_not_found,
            'Choose an APEX application of the workspace that no application uses yet.');
   end get_link_app;

   procedure log_status(
      p_app_code   in ptl_app.app_code%type,
      p_old_status in varchar2,
      p_new_status in varchar2
   ) is
   begin
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => p_app_code,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'status_code',
         p_old_value    => p_old_status,
         p_new_value    => p_new_status
      );
   end log_status;

   -- ---------------------------------------------------------------- planning
   function status_label(p_status_code in varchar2) return varchar2 deterministic is
   begin
      return case p_status_code
                when co_status_registered   then 'Registered'
                when co_status_provisioning then 'Provisioning'
                when co_status_setup        then co_label_in_setup
                when co_status_live         then 'Live'
                when co_status_disabled     then 'Disabled'
                when co_status_archived     then 'Archived'
                when co_status_failed       then 'Failed'
             end;
   end status_label;

   function plan_schema_name(
      p_app_name in ptl_app.app_name%type,
      p_app_code in ptl_app.app_code%type default null
   ) return ptl_app.schema_name%type is
      l_base ptl_app.schema_name%type;
      l_name ptl_app.schema_name%type;
      l_part varchar2(4000 char);
   begin
      l_part := regexp_replace(upper(p_app_name), '[^A-Z0-9]', '_');
      l_part := trim(both '_' from regexp_replace(l_part, '_{2,}', '_'));
      if l_part is null then
         return null;
      end if;
      -- the prefix is an environment value (APP_SCHEMA_PREFIX, D-176), the one the robot allows
      l_base := rtrim(substr(ptl_env_pkg.get(ptl_env_pkg.co_app_schema_prefix) || l_part, 1, co_schema_max), '_');
      for i in 1 .. co_suffix_max loop
         l_name := case
                      when i = 1 then l_base
                      else rtrim(substr(l_base, 1, co_schema_max - length(to_char(i)) - 1), '_') || '_' || i
                   end;
         if not schema_taken(l_name, upper(trim(p_app_code))) then
            return l_name;
         end if;
      end loop;
      refuse('No free schema name is left for ' || l_base || '. Choose another name.');
      return null;
   exception
      when e_invalid_value or ptl_env_pkg.e_missing then
         raise;
      when others then
         log_unexpected(p_routine => 'plan_schema_name', p_context => p_app_name);
         raise;
   end plan_schema_name;

   function next_app_id return ptl_app.apex_app_id%type is
      l_range varchar2(4000 char);
      l_low   pls_integer;
      l_high  pls_integer;
      l_id    ptl_app.apex_app_id%type;
   begin
      -- the range is an environment value (APP_ID_RANGE in ptl_env_config, D-176)
      l_range := ptl_env_pkg.get(ptl_env_pkg.co_app_id_range);
      l_low   := ptl_env_pkg.get_range_part(ptl_env_pkg.co_app_id_range, 1);
      l_high  := ptl_env_pkg.get_range_part(ptl_env_pkg.co_app_id_range, 2);
      select min(r.n)
        into l_id
        from (select l_low + level - 1 as n from dual connect by level <= l_high - l_low + 1) r
       where not exists (select null from ptl_app a where a.apex_app_id = r.n)
         and not exists (select null from apex_applications x where x.application_id = r.n);
      return l_id;
   exception
      when e_invalid_value or ptl_env_pkg.e_missing or ptl_env_pkg.e_invalid then
         raise;
      when others then
         log_unexpected(p_routine => 'next_app_id', p_context => l_range);
         raise;
   end next_app_id;

   function plan_alias(p_app_code in ptl_app.app_code%type) return ptl_app.apex_app_alias%type is
   begin
      return replace(upper(trim(p_app_code)), '_', '-');
   end plan_alias;

   function preview_json(
      p_app_name   in ptl_app.app_name%type,
      p_app_code   in ptl_app.app_code%type,
      p_apex_mode  in varchar2,
      p_link_alias in ptl_app.apex_app_alias%type
   ) return clob is
      l_mode    varchar2(10 char) := upper(coalesce(p_apex_mode, co_apex_create));
      l_code    ptl_app.app_code%type := upper(trim(p_app_code));
      l_app_id  ptl_app.apex_app_id%type;
      l_schema  ptl_app.schema_name%type;
      l_alias   ptl_app.apex_app_alias%type;
      l_message varchar2(4000 char);
      l_linked  varchar2(5 char) := 'false';
      l_json    clob;
   begin
      assert_module_admin;
      if l_mode = co_apex_link then
         if p_link_alias is not null then
            get_link_app(p_link_alias, l_app_id, l_schema);
            l_alias := upper(p_link_alias);
            l_linked := 'true';
         end if;
      else
         l_app_id := next_app_id;
         l_schema := plan_schema_name(p_app_name, l_code);
         l_alias := case when l_code is not null then plan_alias(l_code) end;
      end if;
      if l_code is not null then
         l_message := code_message(l_code, l_mode);
      end if;
      select json_object(
                'appId'       value l_app_id,
                'schema'      value l_schema,
                'alias'       value l_alias,
                'codeMessage' value l_message,
                'linked'      value l_linked format json
                returning clob
             )
        into l_json
        from dual;
      return l_json;
   exception
      when e_not_allowed or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'preview_json', p_context => p_app_code);
         raise;
   end preview_json;

   -- ---------------------------------------------------------------- registration
   function register_app(
      p_app_name        in ptl_app.app_name%type,
      p_app_code        in ptl_app.app_code%type,
      p_app_group_name  in ptl_app.app_group_name%type,
      p_description     in ptl_app.description%type,
      p_icon_class      in ptl_app.icon_class%type,
      p_color_hex       in ptl_app.color_hex%type,
      p_apex_mode       in varchar2,
      p_link_alias      in ptl_app.apex_app_alias%type,
      p_admin_email     in ptl_user.email%type,
      p_admin_full_name in ptl_user.full_name%type,
      p_admin_password  in varchar2,
      p_theme_value     in varchar2
   ) return ptl_app.app_code%type is
      l_code    ptl_app.app_code%type := upper(trim(p_app_code));
      l_name    ptl_app.app_name%type := trim(p_app_name);
      l_mode    varchar2(10 char) := upper(coalesce(p_apex_mode, co_apex_create));
      l_icon    ptl_app.icon_class%type := lower(trim(p_icon_class));
      l_message varchar2(4000 char);
      l_status  varchar2(20 char);
      l_app_id  ptl_app.apex_app_id%type;
      l_schema  ptl_app.schema_name%type;
      l_alias   ptl_app.apex_app_alias%type;
      l_seq     ptl_app.display_seq%type;
      l_admin   ptl_user.user_name%type;
   begin
      assert_module_admin;
      if l_name is null or length(l_name) > 200 then
         refuse('Name is required (at most 200 characters).');
      end if;
      if l_mode not in (co_apex_create, co_apex_link) then
         refuse('Choose how the APEX application is made.');
      end if;
      l_message := code_message(l_code, l_mode);
      if l_message is not null then
         refuse(l_message);
      end if;
      if l_icon is null or not regexp_like(l_icon, co_icon_pattern) then
         refuse('Icon: a Font APEX class such as fa-folder.');
      end if;
      if p_color_hex is null or not regexp_like(p_color_hex, co_color_pattern) then
         refuse('Colour: choose a colour (#rrggbb).');
      end if;
      if length(trim(p_app_group_name)) > 100 or length(trim(p_description)) > 1000 then
         refuse('Group: at most 100 characters; description: at most 1000 characters.');
      end if;
      if trim(p_admin_email) is null then
         refuse('App Admin: type the e-mail address.');
      end if;

      if l_mode = co_apex_link then
         get_link_app(p_link_alias, l_app_id, l_schema);
         l_alias := upper(p_link_alias);
         l_status := co_status_setup;
         l_message := 'Linked to the APEX application ' || l_app_id || '. Add the users, check the app settings, '
                      || 'then use Go live.';
      else
         l_app_id := next_app_id;
         if l_app_id is null then
            raise_application_error(co_err_no_app_id, 'No free application id is left in ' || co_param_app_id_range
               || ' (' || ptl_env_pkg.get(ptl_env_pkg.co_app_id_range) || ').');
         end if;
         l_schema := plan_schema_name(l_name, l_code);
         if l_schema is null then
            refuse('Name: use at least one letter or digit.');
         end if;
         l_alias := plan_alias(l_code);
         l_status := co_status_registered;
         l_message := co_msg_waiting;
      end if;

      select coalesce(max(a.display_seq), 0) + co_display_step into l_seq from ptl_app a;
      g_insert_allowed := true;   -- the single entry point (trigger ptl_app_entry_bi, D-177)
      begin
         insert into ptl_app (app_code, app_name, description, app_group_name, apex_app_alias, icon_class, color_hex,
                              display_seq, is_active, lifecycle_code, status_message, apex_app_id, schema_name,
                              registered_by, registered_on, source_code)
         values (l_code, l_name, trim(p_description), trim(p_app_group_name), l_alias, l_icon, lower(p_color_hex),
                 l_seq, co_yes, l_status, l_message, l_app_id, l_schema,
                 ptl_session_pkg.get_user_name, systimestamp, co_source_portal);
         g_insert_allowed := false;
      exception
         when others then
            g_insert_allowed := false;
            raise;
      end;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => l_code,
         p_action_code  => ptl_change_pkg.co_action_create,
         p_new_value    => l_name || ' (' || l_status || ', APEX application ' || l_app_id || ', schema '
                           || l_schema || ')'
      );

      -- the App Admin: a known e-mail is linked (password untouched), a new one is created (D-166)
      l_admin := ptl_access_pkg.create_user_for_app(
                    p_app_code      => l_code,
                    p_email         => p_admin_email,
                    p_full_name     => p_admin_full_name,
                    p_temp_password => p_admin_password,
                    p_access_level  => ptl_access_pkg.co_level_admin
                 );

      if p_theme_value is not null then
         ptl_theme_pkg.set_app_theme(
            p_app_code       => l_code,
            p_theme_value    => p_theme_value,
            p_mode_code      => null,
            p_choice_allowed => null
         );
      end if;

      -- CREATE: the caller runs provision_app after this transaction (Phase 7 step 2b, D-175: the robot's DDL and the
      -- APEX install commit, so they can not be part of the registration transaction)
      return l_code;
   exception
      when e_not_allowed or e_invalid_value or e_not_found or e_no_app_id
        or ptl_access_pkg.e_not_allowed or ptl_access_pkg.e_invalid_value or ptl_access_pkg.e_not_found
        or ptl_auth_pkg.e_password_rule_violated
      then
         raise;
      when others then
         log_unexpected(p_routine => 'register_app', p_context => p_app_code || ' / ' || l_admin);
         raise;
   end register_app;

   -- ---------------------------------------------------------------- the schemas the portal made (Phase 6)
   -- the change log line of step 2 of a provisioning run: the portal's own record that the robot made a schema
   function schema_step_text(p_schema in varchar2) return varchar2 is
   begin
      return 'Step 2 of 6: schema ' || p_schema || ' created';
   end schema_step_text;

   function made_by_portal(p_schema in varchar2) return varchar2 is
      l_text  varchar2(200 char) := schema_step_text(upper(p_schema));
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_change_log c
       where c.table_name = co_table_app
         and c.column_name = co_column_step
         and c.new_value = l_text;
      return case when l_count > 0 then co_yes else co_no end;
   end made_by_portal;

   -- ---------------------------------------------------------------- single entry point (Phase 6, D-177)
   function insert_allowed return varchar2 is
   begin
      return case when g_insert_allowed then co_yes else co_no end;
   end insert_allowed;

   function add_repo_app(
      p_app_code        in ptl_app.app_code%type,
      p_app_name        in ptl_app.app_name%type,
      p_apex_app_alias  in ptl_app.apex_app_alias%type,
      p_icon_class      in ptl_app.icon_class%type,
      p_color_hex       in ptl_app.color_hex%type,
      p_display_seq     in ptl_app.display_seq%type,
      p_description     in ptl_app.description%type default null,
      p_app_group_name  in ptl_app.app_group_name%type default null,
      p_home_page_alias in ptl_app.home_page_alias%type default null,
      p_is_active       in ptl_app.is_active%type default 'Y',
      p_apex_app_id     in ptl_app.apex_app_id%type default null
   ) return ptl_app.id%type is
      l_code  ptl_app.app_code%type := upper(trim(p_app_code));
      l_alias ptl_app.apex_app_alias%type := upper(trim(p_apex_app_alias));
      l_id    ptl_app.id%type;
      l_count pls_integer;
   begin
      if sys_context('APEX$SESSION', 'APP_SESSION') is not null then
         raise_application_error(co_err_not_allowed, 'In the Admin Console a new application is made with Register '
            || 'application; add_repo_app is for scripts and tools of the repository.');
      end if;
      begin
         select a.id into l_id from ptl_app a where a.app_code = l_code;
         return l_id;   -- exists: unchanged (insert only, D-087 rule 3 style)
      exception
         when no_data_found then
            null;   -- a new application: inserted below
      end;
      if l_code is null or not regexp_like(l_code, co_code_pattern) then
         refuse('Application code: capital letters, digits and _, starting with a letter, at most 30.');
      end if;
      if l_alias is null or l_alias like co_core_alias then
         refuse('Give the APEX alias of the application; an alias starting with PTL- belongs to the core.');
      end if;
      select count(*)
        into l_count
        from ptl_app a
       where upper(a.apex_app_alias) = l_alias
          or a.apex_app_id = p_apex_app_id;
      if l_count > 0 then
         refuse('Another application already uses the alias ' || l_alias
                || case when p_apex_app_id is not null then ' or the App ID ' || p_apex_app_id end || '.');
      end if;
      g_insert_allowed := true;
      begin
         insert into ptl_app (app_code, app_name, description, app_group_name, apex_app_alias, home_page_alias,
                              icon_class, color_hex, display_seq, is_active, apex_app_id)
         values (l_code, trim(p_app_name), trim(p_description), trim(p_app_group_name), l_alias,
                 upper(coalesce(trim(p_home_page_alias), ptl_shell_pkg.co_home_page_alias)), trim(p_icon_class),
                 lower(trim(p_color_hex)), p_display_seq, coalesce(p_is_active, co_yes), p_apex_app_id)
         returning id into l_id;
         g_insert_allowed := false;
      exception
         when others then
            g_insert_allowed := false;
            raise;
      end;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => l_code,
         p_action_code  => ptl_change_pkg.co_action_create,
         p_new_value    => trim(p_app_name) || ' (' || l_alias || ', kept in the repository)'
      );
      return l_id;
   exception
      when e_not_allowed or e_invalid_value then
         raise;
      when others then
         log_unexpected(p_routine => 'add_repo_app', p_context => p_app_code);
         raise;
   end add_repo_app;

   function esc(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html(p_text);
   end esc;

   procedure fact(p_label in varchar2, p_value in varchar2) is
   begin
      htp.p('<div class="ptl-fact"><dt>' || esc(p_label) || '</dt><dd>' || esc(coalesce(p_value, '-')) || '</dd></div>');
   end fact;

   -- ---------------------------------------------------------------- source of an application (Phase 7B, D-180)
   function source_text(
      p_source_code    in ptl_app.source_code%type,
      p_last_pulled_on in ptl_app.last_pulled_on%type,
      p_repo_path      in ptl_app.repo_path%type
   ) return varchar2 is
   begin
      return case
                when p_source_code = co_source_portal then 'Portal-created (not in repo)'
                when p_last_pulled_on is null then 'In repo'
                else 'In repo - last pulled ' || to_char(p_last_pulled_on, co_time_format) || ' ('
                     || p_repo_path || ')'
             end;
   end source_text;

   procedure mark_pulled(
      p_app_code  in ptl_app.app_code%type,
      p_repo_path in ptl_app.repo_path%type,
      p_pulled_on in ptl_app.last_pulled_on%type
   ) is
      l_code   ptl_app.app_code%type := upper(trim(p_app_code));
      l_source ptl_app.source_code%type;
      l_pulled ptl_app.last_pulled_on%type;
      l_path   ptl_app.repo_path%type;
   begin
      if sys_context('APEX$SESSION', 'APP_SESSION') is not null then
         raise_application_error(co_err_not_allowed, 'An application is pulled into the repository with '
            || 'core/tools/pull_app.py, not from a page.');
      end if;
      if trim(p_repo_path) is null or p_pulled_on is null then
         refuse('Give the folder of the repository and the time of the export.');
      end if;
      begin
         select a.source_code, a.last_pulled_on, a.repo_path
           into l_source, l_pulled, l_path
           from ptl_app a
          where a.app_code = l_code
            for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Application ' || l_code || ' does not exist.');
      end;
      update ptl_app a
         set a.source_code    = co_source_repo,
             a.last_pulled_on = p_pulled_on,
             a.repo_path      = trim(p_repo_path)
       where a.app_code = l_code;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => l_code,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'source_code',
         p_old_value    => source_text(l_source, l_pulled, l_path),
         p_new_value    => source_text(co_source_repo, p_pulled_on, trim(p_repo_path))
      );
   exception
      when e_not_allowed or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'mark_pulled', p_context => p_app_code);
         raise;
   end mark_pulled;

   procedure render_status_card(p_app_code in ptl_app.app_code%type) is
      l_poll pls_integer;   -- PROVISION_POLL_SECONDS
   begin
      for r in (
         select v.status_code, v.status_label, v.status_message, v.apex_app_id, v.schema_name, v.registered_on,
                v.registered_by, v.live_on, v.link_status, v.source_text
           from ptl_admin_app_v v
          where v.app_code = upper(p_app_code)
      ) loop
         htp.p('<div class="ptl-status-head"><span class="ptl-badge ptl-badge--' || esc(r.status_code) || '">'
               || esc(r.status_label) || '</span>');
         if r.status_message is not null then
            htp.p('<p class="ptl-status-msg">' || esc(r.status_message) || '</p>');
         end if;
         htp.p('</div>');
         if r.status_code = co_status_provisioning then
            if provision_running(p_app_code) = co_yes then
               l_poll := ptl_env_pkg.get_number(ptl_env_pkg.co_provision_poll_s);
               htp.p('<p class="ptl-progress" data-ptl-poll-seconds="' || l_poll || '">'
                     || '<span class="fa fa-spinner fa-anim-spin" aria-hidden="true"></span>'
                     || esc('Running in the background. This page refreshes every ' || l_poll
                            || ' seconds until the run ends; you may leave it and come back.') || '</p>');
            else
               htp.p('<p class="ptl-note">' || esc('The background run stopped without a result. Use Remove '
                     || 'application, then register the application again.') || '</p>');
            end if;
         end if;
         htp.p('<dl class="ptl-facts">');
         fact('App ID', to_char(r.apex_app_id));
         fact('Schema', r.schema_name);
         fact('APEX application', r.link_status);
         fact('Source', r.source_text);
         fact('Registered', to_char(r.registered_on, co_date_format) || ' - ' || r.registered_by);
         fact('Live since', to_char(r.live_on, co_date_format));
         htp.p('</dl>');
      end loop;
   exception
      when others then
         log_unexpected(p_routine => 'render_status_card', p_context => p_app_code);
         raise;
   end render_status_card;

   procedure render_checklist is
      type t_list is table of varchar2(200 char);
      l_items t_list := t_list(
         'Sign-in with the portal account',
         'Theme with light and dark mode and the theme picker',
         'Menu at the top, left or right, and Customize menu',
         'Home page with cards',
         'Coming soon pages for menus that are not built yet',
         'Search and deep links',
         'Its logo in the header, the switcher and the portal tile',
         'App Admin and App User access'
      );
   begin
      htp.p('<ul class="ptl-checklist">');
      for i in 1 .. l_items.count loop
         htp.p('<li><span class="fa fa-check" aria-hidden="true"></span>' || esc(l_items(i)) || '</li>');
      end loop;
      htp.p('</ul>');
   end render_checklist;

   function next_step_message(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_name   ptl_app.app_name%type;
      l_status varchar2(20 char);
      l_app_id ptl_app.apex_app_id%type;
      l_schema ptl_app.schema_name%type;
   begin
      select a.app_name, a.status_code, a.apex_app_id, a.schema_name
        into l_name, l_status, l_app_id, l_schema
        from ptl_app a
       where a.app_code = upper(p_app_code);
      return case l_status
                when co_status_setup then
                   l_name || ' is ready for set-up: schema ' || l_schema || ', APEX application ' || l_app_id
                   || '. Its App Admin can now add users and check the app settings; then use Go live.'
                when co_status_provisioning then
                   l_name || ' is registered. Its schema and APEX application are being created in the background; '
                   || 'this page shows each step.'
                when co_status_failed then
                   l_name || ' is registered, but creating it failed. The reason is on this page; fix it and '
                   || 'use Retry setup, or Remove application.'
                else
                   l_name || ' is registered (App ID ' || l_app_id || ', schema ' || l_schema
                   || '). Use Retry setup to create its schema and APEX application.'
             end;
   exception
      when no_data_found then
         return null;
      when others then
         log_unexpected(p_routine => 'next_step_message', p_context => p_app_code);
         raise;
   end next_step_message;

   -- ---------------------------------------------------------------- provisioning (Phase 7 step 2b, D-175)
   -- status and message of the application, one change log line for the step, then COMMIT: every step must stay
   -- visible (and the robot's DDL and the APEX install commit by themselves in between anyway)
   procedure save_progress(
      p_app_code in ptl_app.app_code%type,
      p_status   in varchar2,
      p_message  in varchar2,
      p_step     in varchar2
   ) is
      l_old varchar2(20 char);
   begin
      select a.status_code into l_old from ptl_app a where a.app_code = p_app_code;
      update ptl_app a
         set a.lifecycle_code = p_status,
             a.status_message = substr(p_message, 1, co_message_max)
       where a.app_code = p_app_code;
      if l_old <> p_status then
         log_status(p_app_code, l_old, p_status);
      end if;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => p_app_code,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => co_column_step,
         p_new_value    => substr(p_step, 1, co_message_max)
      );
      commit;
   end save_progress;

   -- the reason why provisioning can not start, null when everything fits (nothing is created here)
   function provision_problem(
      p_schema in varchar2,
      p_app_id in number,
      p_alias  in varchar2
   ) return varchar2 is
      l_problem   varchar2(1000 char) := ptl_app_install_pkg.robot_problem;
      l_prefix    varchar2(30 char);
      l_quota     number;
      l_max_quota number;
      l_count     pls_integer;
   begin
      if l_problem is not null then
         return l_problem;
      end if;
      l_prefix := ptl_env_pkg.get(p_key => ptl_env_pkg.co_app_schema_prefix);
      if l_prefix <> coalesce(ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_prefix, p_required => 'N'), '-') then
         return 'The schema prefix ' || l_prefix || ' is not the prefix the robot allows ('
                || ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_prefix, p_required => 'N') || ').';
      end if;
      if p_schema is null or not regexp_like(p_schema, '^[A-Z][A-Z0-9_]{0,29}$') or p_schema not like l_prefix || '%'
         or length(p_schema) <= length(l_prefix)
      then
         return 'The planned schema ' || coalesce(p_schema, '(none)') || ' does not start with ' || l_prefix
                || ' or is not a valid name of at most 30 characters.';
      end if;
      if ptl_app_install_pkg.schema_exists(p_schema) = co_yes then
         return 'A database user ' || p_schema || ' exists already. Remove the application and register it again.';
      end if;
      l_quota := ptl_env_pkg.get_number(p_key => ptl_env_pkg.co_app_schema_quota_mb);
      l_max_quota := ptl_env_pkg.get_number(p_key => ptl_env_pkg.co_robot_max_quota_mb);
      if l_quota is null or l_quota < 1 or l_quota > l_max_quota then
         return 'The schema quota of ' || l_quota || ' MB is not between 1 and the robot''s largest quota of '
                || l_max_quota || ' MB.';
      end if;
      if ptl_env_pkg.get(p_key => ptl_env_pkg.co_workspace_name)
         <> coalesce(ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_workspace, p_required => 'N'), '-')
         or ptl_env_pkg.get(p_key => ptl_env_pkg.co_portal_schema)
            <> coalesce(ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_grantee, p_required => 'N'), '-')
      then
         return 'The robot serves the workspace ' || ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_workspace,
                p_required => 'N') || ' and the schema ' || ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_grantee,
                p_required => 'N') || ', not this portal. The DB administrator runs the robot setup again.';
      end if;
      if p_app_id is null
         or p_app_id < ptl_env_pkg.get_range_part(p_key => ptl_env_pkg.co_app_id_range, p_part => 1)
         or p_app_id > ptl_env_pkg.get_range_part(p_key => ptl_env_pkg.co_app_id_range, p_part => 2)
      then
         return 'The App ID ' || coalesce(to_char(p_app_id), '(none)') || ' is not in the range '
                || ptl_env_pkg.get(p_key => ptl_env_pkg.co_app_id_range) || '.';
      end if;
      if apex_app_exists(p_app_id, p_alias) then
         return 'An APEX application with the id ' || p_app_id || ' or the alias ' || p_alias || ' exists already.';
      end if;
      select count(*)
        into l_count
        from apex_applications x
       where x.application_id = ptl_env_pkg.get_number(p_key => ptl_env_pkg.co_starter_app_id);
      if l_count = 0 then
         return 'The starter application (STARTER_APP_ID) is not installed in this workspace.';
      end if;
      return null;
   end provision_problem;

   -- ---------------------------------------------------------------- background run (fix 2b-1 to 2b-3, D-175)
   -- The run is two scheduler jobs: part 1 (steps 2-3: schema, grants, synonyms) and part 2 (steps 4-6: install,
   -- users, settings), a new database session that starts after the robot added the schema to the APEX workspace.
   -- The jobs are made once by the portal schema itself (ddl/jobs/ptl_provision_jobs.sql) and run as it, without an
   -- APEX session - the way SQLcl installs an export file. A third job removes an APEX application for Remove
   -- application. The portal only sets their arguments and starts them (dbms_scheduler.run_job).
   function job_name(p_part in varchar2) return varchar2 is
   begin
      return case p_part
                when co_part_schema then co_job_part_1
                when co_part_app    then co_job_part_2
                else co_job_remove
             end;
   end job_name;

   -- Y when the job of a part runs now (for any application)
   function job_running(p_part in varchar2) return boolean is
      l_job   varchar2(30 char) := job_name(p_part);
      l_count pls_integer;
   begin
      select count(*) into l_count from user_scheduler_running_jobs r where r.job_name = l_job;
      return l_count > 0;
   end job_running;

   function provision_running(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_code  ptl_app.app_code%type := upper(p_app_code);
      l_count pls_integer;
      l_grace pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_provision_grace_s);
   begin
      -- a job of this application runs, or its last step is so recent that the next part is just starting
      select count(*)
        into l_count
        from user_scheduler_running_jobs r
        join user_scheduler_job_args g
          on g.job_name = r.job_name
         and g.argument_position = 1
       where r.job_name in (co_job_part_1, co_job_part_2)
         and g.value = l_code;
      if l_count = 0 then
         select count(*)
           into l_count
           from ptl_app a
          where a.app_code = l_code
            and a.status_code = co_status_provisioning
            and a.updated_at > systimestamp - numtodsinterval(l_grace, 'SECOND');
      end if;
      return case when l_count > 0 then co_yes else co_no end;
   end provision_running;

   -- sets the arguments of the job of one part and starts it in the background (it runs as the portal schema)
   procedure start_part(
      p_app_code     in varchar2,
      p_part         in varchar2,
      p_requested_by in varchar2
   ) is
      l_job   varchar2(30 char) := job_name(p_part);
      l_count pls_integer;
   begin
      select count(*) into l_count from user_scheduler_jobs j where j.job_name = l_job;
      if l_count = 0 then
         raise_application_error(co_err_wrong_status, 'The provisioning job ' || l_job || ' does not exist. Run the '
            || 'core upgrade connected as the portal schema: it makes the jobs.');
      end if;
      if job_running(p_part) then
         raise_application_error(co_err_wrong_status, 'Another application is being created or removed right now ('
            || l_job || '). Try again in a minute.');
      end if;
      dbms_scheduler.set_job_argument_value(job_name => l_job, argument_position => 1, argument_value => p_app_code);
      dbms_scheduler.set_job_argument_value(job_name => l_job, argument_position => 2, argument_value => p_part);
      dbms_scheduler.set_job_argument_value(job_name => l_job, argument_position => 3,
                                            argument_value => p_requested_by);
      begin
         dbms_scheduler.run_job(job_name => l_job, use_current_session => false);
      exception
         when others then
            -- the job is kept disabled between runs; where run_job does not start a disabled job in the background,
            -- enabling it does (it has no schedule, so it runs at once and is disabled again after the run)
            log_unexpected(p_routine => 'start_part run_job', p_context => l_job || ' / ' || p_app_code);
            dbms_scheduler.enable(name => l_job);
      end;
   exception
      when e_wrong_status then
         raise;
      when others then
         log_unexpected(p_routine => 'start_part', p_context => l_job || ' / ' || p_app_code);
         raise;
   end start_part;

   -- true only inside the scheduler job of this part (run_provision is in the specification for the job only)
   function in_own_job(p_part in varchar2) return boolean is
      l_job   varchar2(30 char) := job_name(p_part);
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from user_scheduler_running_jobs r
       where r.job_name = l_job
         and r.session_id = to_number(sys_context('USERENV', 'SID'));
      return l_count > 0;
   end in_own_job;

   -- undoes a failed run and returns what happened to each part. Order: the APEX application, the schema made in
   -- this run (dropping it takes its grants and synonyms with it), then - only while the schema is still there - the
   -- grants. Every part is tried on its own and never raises.
   function undo_run(
      p_app_code in varchar2,
      p_app_id   in number,
      p_schema   in varchar2,
      p_made     in boolean,
      p_granted  in boolean
   ) return varchar2 is
      l_done varchar2(1000 char);
      l_left varchar2(4000 char);

      procedure note(p_text in varchar2) is
      begin
         l_done := substr(l_done || case when l_done is not null then '; ' end || p_text, 1, co_undo_max);
      end note;

      function short_error return varchar2 is
      begin
         return substr(sqlerrm, 1, co_undo_err_max);
      end short_error;
   begin
      if p_schema is null then
         return null;
      end if;
      begin
         if ptl_app_install_pkg.app_installed(p_app_id, p_schema) = co_yes then
            ptl_app_install_pkg.remove_app(p_app_id => p_app_id, p_schema => p_schema);
            note('APEX application ' || p_app_id || ' removed');
         end if;
      exception
         when others then
            log_unexpected(p_routine => 'undo_run app', p_context => p_app_code);
            note('APEX application ' || p_app_id || ' NOT removed: ' || short_error);
      end;
      if p_made then
         begin
            ptl_app_install_pkg.drop_schema(p_schema => p_schema);
            note('schema ' || p_schema || ' dropped with its grants and synonyms');
         exception
            when others then
               log_unexpected(p_routine => 'undo_run schema', p_context => p_app_code);
               note('schema ' || p_schema || ' NOT dropped: ' || short_error);
         end;
      end if;
      if p_granted then
         begin
            if ptl_app_install_pkg.schema_exists(p_schema) = co_yes then
               l_left := ptl_app_install_pkg.revoke_objects(p_schema => p_schema);
               note(case when l_left is null then 'grants revoked'
                         else 'grants NOT revoked: ' || substr(l_left, 1, co_undo_err_max) end);
            end if;
         exception
            when others then
               log_unexpected(p_routine => 'undo_run grants', p_context => p_app_code);
               note('grants NOT revoked: ' || short_error);
         end;
      end if;
      return l_done;
   end undo_run;

   -- the FAILED status of a run; never raises (the run's error is logged already)
   procedure save_failure(
      p_app_code in varchar2,
      p_step     in varchar2,
      p_error    in varchar2,
      p_undone   in varchar2
   ) is
   begin
      save_progress(p_app_code, co_status_failed,
                    'Failed at step ' || p_step || ': ' || substr(p_error, 1, co_error_max)
                    || case when p_undone is not null then ' Undone: ' || p_undone || '.' end,
                    'Provisioning failed at step ' || p_step || ': ' || substr(p_error, 1, co_error_max)
                    || case when p_undone is not null then ' Undone: ' || p_undone || '.' end);
   exception
      when others then
         log_unexpected(p_routine => 'save_failure', p_context => p_app_code || ' / ' || p_step);
         rollback;
   end save_failure;

   procedure provision_app(p_app_code in ptl_app.app_code%type) is
      l_code    ptl_app.app_code%type := upper(trim(p_app_code));
      l_status  varchar2(20 char);
      l_schema  ptl_app.schema_name%type;
      l_app_id  ptl_app.apex_app_id%type;
      l_alias   ptl_app.apex_app_alias%type;
      l_problem varchar2(1000 char);
      l_step    varchar2(100 char);
      l_error   varchar2(1000 char);
   begin
      assert_module_admin;
      -- the registration (or the Retry) is saved first: the background run works on the saved row
      commit;
      begin
         select a.status_code, a.schema_name, a.apex_app_id, a.apex_app_alias
           into l_status, l_schema, l_app_id, l_alias
           from ptl_app a
          where a.app_code = l_code;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Application ' || l_code || ' does not exist.');
      end;
      if l_status <> co_status_registered then
         raise_application_error(co_err_wrong_status, 'Only a registered application can be created.');
      end if;

      -- 0. checks: nothing is made when something does not fit
      l_step := '0 Check';
      l_problem := provision_problem(l_schema, l_app_id, l_alias);
      if l_problem is not null then
         save_progress(l_code, co_status_failed, 'Not started: ' || l_problem, 'Provisioning not started: '
                       || l_problem);
         return;
      end if;
      -- 1. status PROVISIONING, then the background run starts
      l_step := '1 Start';
      save_progress(l_code, co_status_provisioning, 'Step 2 of 6: creating schema ' || l_schema || '...',
                    'Step 1 of 6: provisioning started by ' || ptl_session_pkg.get_user_name);
      start_part(l_code, co_part_schema, ptl_session_pkg.get_user_name);
   exception
      when e_not_allowed or e_not_found or e_wrong_status then
         raise;
      when others then
         l_error := substr(sqlerrm, 1, co_error_max);
         log_unexpected(p_routine => 'provision_app', p_context => l_code || ' / step ' || l_step);
         rollback;
         save_failure(l_code, l_step, l_error, null);
   end provision_app;

   procedure run_provision(
      p_app_code     in varchar2,
      p_part         in varchar2,
      p_requested_by in varchar2
   ) is
      l_code    ptl_app.app_code%type := upper(trim(p_app_code));
      l_status  varchar2(20 char);
      l_name    ptl_app.app_name%type;
      l_schema  ptl_app.schema_name%type;
      l_app_id  ptl_app.apex_app_id%type;
      l_alias   ptl_app.apex_app_alias%type;
      l_step    varchar2(100 char);
      -- part 2 runs only after part 1 made the schema and granted the objects
      l_made    boolean := p_part = co_part_app;
      l_granted boolean := p_part = co_part_app;
      l_error   varchar2(1000 char);
   begin
      if p_part not in (co_part_schema, co_part_app, co_part_remove) or not in_own_job(p_part) then
         raise_application_error(co_err_not_allowed, 'run_provision runs only in its own provisioning job.');
      end if;
      -- before any apex_* call: the portal's workspace, as in SQLcl (checks that the job runs as the portal schema)
      l_step := case p_part when co_part_schema then '2 Create schema' when co_part_app then '4 Install application'
                            else 'Remove APEX application' end;
      ptl_app_install_pkg.set_workspace_context;
      begin
         select a.status_code, a.app_name, a.schema_name, a.apex_app_id, a.apex_app_alias
           into l_status, l_name, l_schema, l_app_id, l_alias
           from ptl_app a
          where a.app_code = l_code;
      exception
         when no_data_found then
            return;   -- removed meanwhile: nothing to do
      end;
      if p_part = co_part_remove then
         -- Remove application (remove_app waits for this job): the APEX application of the application's schema
         ptl_app_install_pkg.remove_app(p_app_id => l_app_id, p_schema => l_schema);
         return;
      end if;
      if l_status <> co_status_provisioning then
         return;      -- archived meanwhile: the run stops
      end if;

      if p_part = co_part_schema then
         -- 2. the schema, made by the robot
         l_step := '2 Create schema';
         ptl_app_install_pkg.create_schema(
            p_schema   => l_schema,
            p_quota_mb => ptl_env_pkg.get_number(p_key => ptl_env_pkg.co_app_schema_quota_mb)
         );
         l_made := true;
         save_progress(l_code, co_status_provisioning, 'Step 3 of 6: granting the portal objects to ' || l_schema
                       || '...', schema_step_text(l_schema));
         -- 3. grants of the portal's own objects, then the robot's synonyms for the same list
         l_step := '3 Grants and synonyms';
         l_granted := true;
         ptl_app_install_pkg.grant_objects(p_schema => l_schema);
         ptl_app_install_pkg.create_synonyms(p_schema => l_schema);
         save_progress(l_code, co_status_provisioning, 'Step 4 of 6: installing application ' || l_app_id || '...',
                       'Step 3 of 6: grants and synonyms for ' || ptl_app_install_pkg.object_list);
         -- part 2 in a new session
         l_step := '4 Install application';
         start_part(l_code, co_part_app, p_requested_by);
      else
         -- 4. the APEX application, a copy of the starter
         l_step := '4 Install application';
         ptl_app_install_pkg.install_app(
            p_app_id   => l_app_id,
            p_alias    => l_alias,
            p_name     => l_name,
            p_app_code => l_code,
            p_schema   => l_schema
         );
         save_progress(l_code, co_status_provisioning, 'Step 5 of 6: writing the app users and settings...',
                       'Step 4 of 6: APEX application ' || l_app_id || ' (' || l_alias || ') installed');
         -- 5. the App Admins into APP_USERS, logo and default theme into APP_SETTINGS
         l_step := '5 Users and settings';
         ptl_app_install_pkg.sync_users(p_app_code => l_code);
         ptl_app_install_pkg.write_settings(p_app_code => l_code);
         save_progress(l_code, co_status_provisioning, 'Step 6 of 6: finishing...',
                       'Step 5 of 6: APP_USERS and APP_SETTINGS written');
         -- 6. ready
         l_step := '6 Ready';
         save_progress(l_code, co_status_setup, co_msg_ready, 'Step 6 of 6: ready for set-up');
      end if;
   exception
      when e_not_allowed then
         raise;
      when others then
         l_error := substr(sqlerrm, 1, co_cause_max);
         log_unexpected(p_routine => 'run_provision', p_context => l_code || ' / step ' || l_step || ' / '
                                                             || ptl_app_install_pkg.workspace_context);
         rollback;
         if p_part = co_part_remove then
            -- remove_app (page) reads this message when the APEX application is still there
            save_progress(l_code, co_status_failed, 'Removal stopped at the APEX application: ' || l_error || ' ['
                          || ptl_app_install_pkg.workspace_context || ']', 'Removal stopped at the APEX application: '
                          || l_error);
            return;
         end if;
         if l_step = '4 Install application' and p_part = co_part_app then
            -- names the most likely cause of a refused parsing schema
            begin
               l_error := substr(l_error || ' (APEX lists ' || l_schema || ' in the workspace: '
                                 || ptl_app_install_pkg.in_workspace(l_schema) || ')', 1, co_error_max);
            exception
               when others then
                  log_unexpected(p_routine => 'run_provision in_workspace', p_context => l_code);
            end;
         end if;
         -- the context the job had, for the next reader of the message (fix 2b-2)
         l_error := substr(l_error || ' [' || ptl_app_install_pkg.workspace_context || ']', 1, co_error_max);
         -- the undo uses the job's APEX session (removing an application needs it); closed afterwards
         save_failure(l_code, l_step, l_error, undo_run(l_code, l_app_id, l_schema, l_made, l_granted));
   end run_provision;

   function app_exists(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_count pls_integer;
   begin
      select count(*) into l_count from ptl_app a where a.app_code = upper(p_app_code);
      return case when l_count > 0 then co_yes else co_no end;
   end app_exists;

   procedure render_app_not_found is
   begin
      htp.p('<div class="ptl-note"><span class="fa fa-info-circle ptl-note-icon" aria-hidden="true"></span><div><p>'
            || esc('Application not found. It may have been removed, or the link did not name an application.')
            || '</p><p><a href="' || esc(apex_page.get_url(p_page => co_page_applications)) || '">'
            || esc('Back to Applications') || '</a></p></div></div>');
   end render_app_not_found;

   function can_remove(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_app a
       where a.app_code = upper(p_app_code)
         and a.status_code in (co_status_registered, co_status_setup, co_status_failed, co_status_provisioning)
         and a.live_on is null
         and (a.status_code <> co_status_provisioning or provision_running(a.app_code) = co_no);
      return case when l_count > 0 then co_yes else co_no end;
   end can_remove;

   -- Y when the application's schema was made by the robot (its prefix and the robot's own log say so)
   function robot_schema(p_schema in varchar2) return boolean is
      l_json json_object_t;
   begin
      if p_schema is null
         or p_schema not like ptl_env_pkg.get(p_key => ptl_env_pkg.co_app_schema_prefix) || '%'
         or ptl_app_install_pkg.schema_exists(p_schema) = 'N'
      then
         return false;
      end if;
      l_json := json_object_t.parse(ptl_app_install_pkg.schema_info(p_schema => p_schema));
      return coalesce(l_json.get_boolean('createdByRobot'), false);
   end robot_schema;

   -- starts the removal job for the APEX application and waits until it is gone; raises the job's message otherwise
   procedure remove_apex_app(
      p_app_code in varchar2,
      p_app_id   in number,
      p_schema   in varchar2
   ) is
      l_waited  pls_integer := 0;
      l_wait    pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_remove_wait_s);
      l_grace   pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_remove_grace_s);
      l_check   pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_remove_check_s);
      l_message ptl_app.status_message%type;
   begin
      start_part(p_app_code, co_part_remove, ptl_session_pkg.get_user_name);
      commit;   -- the job reads the saved row
      loop
         exit when ptl_app_install_pkg.app_installed(p_app_id, p_schema) = co_no;
         if l_waited >= l_wait or (l_waited > l_grace and not job_running(co_part_remove)) then
            select a.status_message into l_message from ptl_app a where a.app_code = p_app_code;
            raise_application_error(co_err_wrong_status, 'The APEX application ' || p_app_id || ' was not removed'
               || case when l_message like 'Removal stopped%' then ': ' || l_message
                       else ' within ' || l_waited || ' seconds. Try again later.' end);
         end if;
         dbms_session.sleep(l_check);
         l_waited := l_waited + l_check;
      end loop;
   end remove_apex_app;

   procedure remove_app(
      p_app_code     in ptl_app.app_code%type,
      p_confirm_name in varchar2
   ) is
      l_code    ptl_app.app_code%type := upper(trim(p_app_code));
      l_id      ptl_app.id%type;
      l_name    ptl_app.app_name%type;
      l_schema  ptl_app.schema_name%type;
      l_app_id  ptl_app.apex_app_id%type;
      l_status  varchar2(20 char);
      l_problem varchar2(1000 char);
      l_robot   boolean := false;
      l_done    varchar2(1000 char);
   begin
      assert_module_admin;
      begin
         select a.id, a.app_name, a.schema_name, a.apex_app_id, a.status_code
           into l_id, l_name, l_schema, l_app_id, l_status
           from ptl_app a
          where a.app_code = l_code;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Application ' || l_code || ' does not exist.');
      end;
      if can_remove(l_code) = 'N' then
         raise_application_error(co_err_wrong_status, 'Only an application that never went live (Registered, In '
            || 'setup, Failed, or Provisioning with a stopped run) can be removed. Use Disable or Archive for the '
            || 'others.');
      end if;
      if p_confirm_name is null or trim(p_confirm_name) <> l_name then
         refuse('Type the name of the application exactly as shown: ' || l_name);
      end if;

      if l_schema like ptl_env_pkg.get(p_key => ptl_env_pkg.co_app_schema_prefix) || '%'
         and ptl_app_install_pkg.schema_exists(l_schema) = co_yes
      then
         l_problem := ptl_app_install_pkg.robot_problem;
         if l_problem is not null then
            refuse(l_problem || ' Nothing was removed.');
         end if;
         l_robot := robot_schema(l_schema);
      end if;
      -- the registration is saved before the steps that commit by themselves
      commit;
      if l_robot then
         -- 1. the APEX application made for this schema (a linked application of another schema is kept); APEX
         -- refuses its removal API in a page request, so the removal job does it and this request waits (fix 2b-3)
         if ptl_app_install_pkg.app_installed(l_app_id, l_schema) = co_yes then
            remove_apex_app(l_code, l_app_id, l_schema);
            l_done := 'APEX application ' || l_app_id || ' removed';
         end if;
         -- 2. the schema, by the robot (it refuses a schema that holds objects it did not make: shown as is); dropping
         -- it takes the grants of the portal's objects and the synonyms with it (fix 2b-1: no separate revoke, which
         -- waited on packages in use with ORA-04021)
         begin
            ptl_app_install_pkg.drop_schema(p_schema => l_schema);
         exception
            when others then
               l_problem := substr(sqlerrm, 1, 600);
               save_progress(l_code, co_status_failed,
                             'Removal stopped at the schema: ' || l_problem
                             || case when l_done is not null then ' (' || l_done || ')' end,
                             'Removal stopped at the schema: ' || l_problem);
               raise_application_error(co_err_wrong_status, l_problem);
         end;
         l_done := substr(l_done || case when l_done is not null then ', ' end || 'schema ' || l_schema
                          || ' dropped with its grants and synonyms', 1, 1000);
      end if;
      -- 4. the portal rows of the application (it never went live: its activity rows are set-up visits only)
      delete from ptl_activity_log l
       where l.app_id = l_id
          or l.menu_id in (select m.id from ptl_menu m where m.app_id = l_id);
      delete from ptl_user_pref p where p.app_id = l_id;
      delete from ptl_role_app r where r.app_id = l_id;
      delete from ptl_app_user u where u.app_id = l_id;
      delete from ptl_app_theme t where t.app_id = l_id;
      ptl_theme_pkg.remove_app_theme(p_app_code => l_code);
      delete from ptl_app_logo g where g.app_code = l_code;
      delete from ptl_menu m where m.app_id = l_id;
      delete from ptl_app a where a.id = l_id;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => l_code,
         p_action_code  => ptl_change_pkg.co_action_delete,
         p_old_value    => substr(l_name || ' (' || l_status || ', APEX application ' || l_app_id || ', schema '
                                  || l_schema || ')' || case when l_done is not null then '; ' || l_done end,
                                  1, 4000)
      );
   exception
      when e_not_allowed or e_invalid_value or e_not_found or e_wrong_status then
         raise;
      when others then
         log_unexpected(p_routine => 'remove_app', p_context => p_app_code);
         raise;
   end remove_app;

   procedure render_remove_summary(p_app_code in ptl_app.app_code%type) is
   begin
      for r in (
         select a.app_name, a.schema_name, a.apex_app_id, a.status_code
           from ptl_app a
          where a.app_code = upper(p_app_code)
      ) loop
         htp.p('<div class="ptl-note ptl-note--warning"><span class="fa fa-warning ptl-note-icon" aria-hidden="true">'
               || '</span><div><p>Remove ' || esc(r.app_name) || ' completely. This cannot be undone:</p><ul>'
               || '<li>its APEX application ' || esc(to_char(r.apex_app_id))
               || ' when it was created for this application (a linked application is kept)</li>'
               || '<li>the grants of the portal objects and the schema ' || esc(coalesce(r.schema_name, '-'))
               || ' when the robot created it (the robot refuses a schema that holds other objects)</li>'
               || '<li>its access rows, theme, logos and menus in the portal</li></ul>'
               || '<p>The change log keeps a record.</p></div></div>');
      end loop;
   end render_remove_summary;

   procedure render_register_progress is
   begin
      -- the preview delay of the page (ptl-access.js) travels with this region
      htp.p('<div id="ptl-register-progress" class="ptl-progress" role="status" aria-live="polite" hidden'
            || ' data-ptl-preview-delay-ms="' || ptl_env_pkg.get_number(ptl_env_pkg.co_preview_delay_ms) || '">'
            || '<span class="fa fa-spinner fa-anim-spin" aria-hidden="true"></span><div><p>'
            || esc('Registering...') || '</p><ol><li>' || esc('The application is saved.') || '</li><li>'
            || esc('With Create automatically the schema and the application are made in the background.')
            || '</li><li>' || esc('The application page opens and shows each step.')
            || '</li></ol></div></div>');
   end render_register_progress;

   procedure render_poll_marker is
      l_count pls_integer;
      l_poll  pls_integer;   -- PROVISION_POLL_SECONDS
   begin
      select count(*)
        into l_count
        from ptl_app a
       where a.status_code = co_status_provisioning
         and provision_running(a.app_code) = co_yes;
      if l_count > 0 then
         l_poll := ptl_env_pkg.get_number(ptl_env_pkg.co_provision_poll_s);
         htp.p('<p class="ptl-progress" data-ptl-poll-seconds="' || l_poll || '">'
               || '<span class="fa fa-spinner fa-anim-spin" aria-hidden="true"></span>'
               || esc(l_count || ' application(s) in Provisioning. This list refreshes every ' || l_poll
                      || ' seconds while a run is going on.') || '</p>');
      end if;
   exception
      when others then
         log_unexpected(p_routine => 'render_poll_marker');
         raise;
   end render_poll_marker;

   procedure render_schema_card(p_app_code in ptl_app.app_code%type) is
      l_schema  ptl_app.schema_name%type;
      l_status  varchar2(20 char);
      l_portal  varchar2(128 char) := ptl_env_pkg.get(p_key => ptl_env_pkg.co_portal_schema, p_required => 'N');
      l_prefix  varchar2(30 char) := ptl_env_pkg.get(p_key => ptl_env_pkg.co_app_schema_prefix, p_required => 'N');
      l_json    json_object_t;

      function yes_no(p_key in varchar2) return varchar2 is
      begin
         return case when l_json.get_boolean(p_key) then 'Yes'
                     when l_json.get(p_key) is null or l_json.get(p_key).is_null then 'Unknown'
                     else 'No' end;
      end yes_no;

      procedure note(p_text in varchar2) is
      begin
         htp.p('<p class="ptl-note">' || esc(p_text) || '</p>');
      end note;
   begin
      select a.schema_name, a.status_code
        into l_schema, l_status
        from ptl_app a
       where a.app_code = upper(p_app_code);
      if l_schema is null then
         note('No schema: the application was registered before Phase 7 and uses the portal schema.');
         return;
      end if;
      if l_status = co_status_registered or l_schema not like l_prefix || '%' then
         htp.p('<dl class="ptl-facts">');
         fact('Schema', l_schema);
         htp.p('</dl>');
         note(case when l_status = co_status_registered then 'Planned: the schema is created when the application '
                   || 'is created (Create automatically, or Retry setup).'
                   else 'The schema of a linked APEX application: it is not managed by the provisioning robot.' end);
         return;
      end if;
      -- the robot status of the last check (no refresh while the page renders)
      if coalesce(ptl_env_pkg.get(p_key => ptl_env_pkg.co_robot_status, p_required => 'N'), '-')
         <> ptl_env_pkg.co_robot_ok
      then
         htp.p('<dl class="ptl-facts">');
         fact('Schema', l_schema);
         htp.p('</dl>');
         note('The provisioning robot was not reachable at the last check (Environment settings, Re-detect).');
         return;
      end if;
      l_json := json_object_t.parse(ptl_app_install_pkg.schema_info(p_schema => l_schema));
      htp.p('<dl class="ptl-facts">');
      fact('Schema', l_schema);
      fact('Exists', yes_no('exists'));
      if l_json.get_boolean('exists') then
         fact('Created by the robot', yes_no('createdByRobot'));
         fact('In the APEX workspace', yes_no('inWorkspace'));
         fact('Proxy for ' || l_portal, yes_no('proxyOk'));
         fact('Objects', to_char(l_json.get_number('objectCount')));
         fact('Quota / used', case when l_json.get_number('quotaMb') = -1 then 'Unlimited'
                                   else to_char(l_json.get_number('quotaMb')) || ' MB' end
                              || ' / ' || coalesce(to_char(l_json.get_number('usedMb')), '0') || ' MB');
      end if;
      htp.p('</dl>');
      if l_json.get_boolean('exists') then
         htp.p('<p class="ptl-hint">SQL Developer / SQLcl: user <code>' || esc(l_portal || '[' || l_schema || ']')
               || '</code> with the ' || esc(l_portal) || ' password.</p>');
      end if;
   exception
      when no_data_found then
         note('The application does not exist (any more).');
      when others then
         -- reviewed (D-175): a status card shows the robot's error instead of breaking the application page
         log_unexpected(p_routine => 'render_schema_card', p_context => p_app_code);
         note('The schema status could not be read now: ' || sqlerrm);
   end render_schema_card;

   procedure change_status(
      p_app_code in ptl_app.app_code%type,
      p_action   in varchar2
   ) is
      l_code     ptl_app.app_code%type := upper(trim(p_app_code));
      l_action   varchar2(20 char) := upper(trim(p_action));
      l_old      varchar2(20 char);
      l_new      varchar2(20 char);
      l_message  ptl_app.status_message%type;
      l_app_id   ptl_app.apex_app_id%type;
      l_alias    ptl_app.apex_app_alias%type;
      l_live_on  ptl_app.live_on%type;
      l_reg_on   ptl_app.registered_on%type;
      l_old_msg  ptl_app.status_message%type;
   begin
      assert_module_admin;
      begin
         select a.status_code, a.apex_app_id, a.apex_app_alias, a.live_on, a.registered_on, a.status_message
           into l_old, l_app_id, l_alias, l_live_on, l_reg_on, l_old_msg
           from ptl_app a
          where a.app_code = l_code
            for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Application ' || l_code || ' does not exist.');
      end;
      l_message := l_old_msg;
      if l_action = co_action_go_live then
         if l_old <> co_status_setup then
            raise_application_error(co_err_wrong_status, 'Only an application in set-up can go live.');
         end if;
         if not apex_app_exists(l_app_id, l_alias) then
            raise_application_error(co_err_wrong_status,
               'The APEX application ' || coalesce(to_char(l_app_id), l_alias) || ' does not exist yet.');
         end if;
         l_new := co_status_live;
         l_message := null;
      elsif l_action = co_action_disable then
         if l_old not in (co_status_live, co_status_setup, co_status_registered, co_status_failed) then
            raise_application_error(co_err_wrong_status, 'This application can not be disabled now.');
         end if;
         l_new := co_status_disabled;
         l_message := 'Disabled: hidden from every user. Enable shows it again.';
      elsif l_action = co_action_enable then
         if l_old <> co_status_disabled then
            raise_application_error(co_err_wrong_status, 'Only a disabled application can be enabled.');
         end if;
         l_new := case
                     when l_live_on is not null or l_reg_on is null then co_status_live
                     when apex_app_exists(l_app_id, l_alias) then co_status_setup
                     else co_status_registered
                  end;
         l_message := case when l_new = co_status_registered then co_msg_waiting end;
      elsif l_action = co_action_archive then
         if l_old = co_status_archived then
            raise_application_error(co_err_wrong_status, 'The application is archived already.');
         end if;
         if l_old = co_status_provisioning then
            raise_application_error(co_err_wrong_status, 'Wait until the setup run ends (fix 2b-3).');
         end if;
         l_new := co_status_archived;
         l_message := 'Archived: hidden from every user. Its schema and data are kept.';
      elsif l_action = co_action_retry then
         if l_old not in (co_status_failed, co_status_registered) then
            raise_application_error(co_err_wrong_status, 'Only a failed or registered setup can be run again.');
         end if;
         l_new := co_status_registered;
      else
         refuse('Unknown action ' || l_action || '.');
      end if;

      -- fix round 1 (TP1-19): only Go live sets Live since; Enable after Disable keeps it as it was (also when empty,
      -- for an application that was loaded as live)
      update ptl_app a
         set a.lifecycle_code = l_new,
             a.status_message = l_message,
             a.live_by        = case when l_action = co_action_go_live and a.live_on is null
                                     then ptl_session_pkg.get_user_name else a.live_by end,
             a.live_on        = case when l_action = co_action_go_live and a.live_on is null
                                     then systimestamp else a.live_on end
       where a.app_code = l_code;
      if l_old <> l_new then
         log_status(l_code, l_old, l_new);
      end if;
      if l_action = co_action_go_live and l_live_on is null then
         ptl_change_pkg.log_change(
            p_table_name   => co_table_app,
            p_business_key => l_code,
            p_action_code  => ptl_change_pkg.co_action_update,
            p_column_name  => co_column_live_on,
            p_new_value    => to_char(systimestamp, co_log_time_format)
         );
      end if;
      if l_action = co_action_retry then
         -- provision_app commits this change first, then starts the background run from the start (D-175)
         provision_app(p_app_code => l_code);
      end if;
   exception
      when e_not_allowed or e_invalid_value or e_not_found or e_wrong_status then
         raise;
      when others then
         log_unexpected(p_routine => 'change_status', p_context => p_app_code || ' / ' || p_action);
         raise;
   end change_status;
end ptl_registry_pkg;
/

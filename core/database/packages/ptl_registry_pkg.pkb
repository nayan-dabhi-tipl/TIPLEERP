create or replace package body ptl_registry_pkg is
   -- =================================================================================================
   -- ptl_registry_pkg body - see the specification. Phase 4 (D-170 to D-172).
   -- =================================================================================================

   co_module_name   constant varchar2(30 char) := 'ptl_registry_pkg';
   co_yes           constant varchar2(1 char) := 'Y';
   co_schema_prefix constant varchar2(10 char) := 'ERP_';
   co_schema_max    constant pls_integer := 30;
   co_suffix_max    constant pls_integer := 99;
   co_display_step  constant pls_integer := 10;
   co_code_pattern  constant varchar2(30 char) := '^[A-Z][A-Z0-9_]{1,29}$';
   co_icon_pattern  constant varchar2(30 char) := '^[a-z0-9 -]{1,100}$';
   co_color_pattern constant varchar2(30 char) := '^#[0-9a-fA-F]{6}$';
   co_core_alias    constant varchar2(10 char) := 'PTL-%';
   co_msg_waiting   constant varchar2(100 char) := 'Waiting for the one-time ADMIN setup (schema + app creation)';
   co_table_app     constant varchar2(30 char) := 'ptl_app';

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
      l_base := rtrim(substr(co_schema_prefix || l_part, 1, co_schema_max), '_');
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
      when e_invalid_value then
         raise;
      when others then
         log_unexpected(p_routine => 'plan_schema_name', p_context => p_app_name);
         raise;
   end plan_schema_name;

   function next_app_id return ptl_app.apex_app_id%type is
      l_range varchar2(4000 char) := ptl_config_pkg.get_text(p_param_code => co_param_app_id_range);
      l_low   pls_integer;
      l_high  pls_integer;
      l_id    ptl_app.apex_app_id%type;
   begin
      l_low  := to_number(regexp_substr(l_range, '^\s*(\d+)\s*-\s*(\d+)\s*$', 1, 1, null, 1));
      l_high := to_number(regexp_substr(l_range, '^\s*(\d+)\s*-\s*(\d+)\s*$', 1, 1, null, 2));
      if l_low is null or l_high is null or l_high < l_low then
         refuse('The parameter ' || co_param_app_id_range || ' must be two numbers first-last, the lower one first.');
      end if;
      select min(r.n)
        into l_id
        from (select l_low + level - 1 as n from dual connect by level <= l_high - l_low + 1) r
       where not exists (select null from ptl_app a where a.apex_app_id = r.n)
         and not exists (select null from apex_applications x where x.application_id = r.n);
      return l_id;
   exception
      when e_invalid_value then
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
               || ' (' || ptl_config_pkg.get_text(p_param_code => co_param_app_id_range) || ').');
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
      insert into ptl_app (app_code, app_name, description, app_group_name, apex_app_alias, icon_class, color_hex,
                           display_seq, is_active, lifecycle_code, status_message, apex_app_id, schema_name,
                           registered_by, registered_on)
      values (l_code, l_name, trim(p_description), trim(p_app_group_name), l_alias, l_icon, lower(p_color_hex),
              l_seq, co_yes, l_status, l_message, l_app_id, l_schema,
              ptl_session_pkg.get_user_name, systimestamp);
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

      if l_mode = co_apex_create then
         provision_app(p_app_code => l_code);
      end if;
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

   function esc(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html(p_text);
   end esc;

   procedure fact(p_label in varchar2, p_value in varchar2) is
   begin
      htp.p('<div class="ptl-fact"><dt>' || esc(p_label) || '</dt><dd>' || esc(coalesce(p_value, '-')) || '</dd></div>');
   end fact;

   procedure render_status_card(p_app_code in ptl_app.app_code%type) is
   begin
      for r in (
         select v.status_code, v.status_label, v.status_message, v.apex_app_id, v.schema_name, v.registered_on,
                v.registered_by, v.live_on, v.link_status
           from ptl_admin_app_v v
          where v.app_code = upper(p_app_code)
      ) loop
         htp.p('<div class="ptl-status-head"><span class="ptl-badge ptl-badge--' || esc(r.status_code) || '">'
               || esc(r.status_label) || '</span>');
         if r.status_message is not null then
            htp.p('<p class="ptl-status-msg">' || esc(r.status_message) || '</p>');
         end if;
         htp.p('</div><dl class="ptl-facts">');
         fact('App ID', to_char(r.apex_app_id));
         fact('Schema', r.schema_name);
         fact('APEX application', r.link_status);
         fact('Registered', to_char(r.registered_on, 'DD Mon YYYY') || ' - ' || r.registered_by);
         fact('Live since', to_char(r.live_on, 'DD Mon YYYY'));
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
                   l_name || ' is registered and linked to the APEX application ' || l_app_id
                   || '. Its App Admin can now add users and check the app settings; then use Go live.'
                else
                   l_name || ' is registered (App ID ' || l_app_id || ', schema ' || l_schema
                   || '). It waits for the one-time ADMIN setup that creates its schema and APEX application. '
                   || 'Its App Admin already sees it on the landing page with the badge ' || co_label_in_setup || '.'
             end;
   exception
      when no_data_found then
         return null;
      when others then
         log_unexpected(p_routine => 'next_step_message', p_context => p_app_code);
         raise;
   end next_step_message;

   procedure provision_app(p_app_code in ptl_app.app_code%type) is
      l_code    ptl_app.app_code%type := upper(trim(p_app_code));
      l_status  varchar2(20 char);
      l_message ptl_app.status_message%type;
   begin
      assert_module_admin;
      begin
         select a.status_code, a.status_message
           into l_status, l_message
           from ptl_app a
          where a.app_code = l_code
            for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Application ' || l_code || ' does not exist.');
      end;
      if l_status <> co_status_registered then
         raise_application_error(co_err_wrong_status, 'Only a registered application waits for its setup.');
      end if;
      -- PHASE 7: create the schema, install the starter copy, create APP_USERS and call
      -- ptl_access_pkg.sync_app_users here (ADMIN-owned package), then set SETUP or FAILED.
      update ptl_app a
         set a.status_message = co_msg_waiting
       where a.app_code = l_code;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => l_code,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'status_message',
         p_old_value    => l_message,
         p_new_value    => co_msg_waiting
      );
   exception
      when e_not_allowed or e_not_found or e_wrong_status then
         raise;
      when others then
         log_unexpected(p_routine => 'provision_app', p_context => p_app_code);
         raise;
   end provision_app;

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
         l_new := co_status_archived;
         l_message := 'Archived: hidden from every user. Its schema and data are kept.';
      elsif l_action = co_action_retry then
         if l_old <> co_status_failed then
            raise_application_error(co_err_wrong_status, 'Only a failed setup can be retried.');
         end if;
         l_new := co_status_registered;
      else
         refuse('Unknown action ' || l_action || '.');
      end if;

      update ptl_app a
         set a.lifecycle_code = l_new,
             a.status_message = l_message,
             a.live_by        = case when l_new = co_status_live and a.live_on is null
                                     then ptl_session_pkg.get_user_name else a.live_by end,
             a.live_on        = case when l_new = co_status_live and a.live_on is null
                                     then systimestamp else a.live_on end
       where a.app_code = l_code;
      log_status(l_code, l_old, l_new);
      if l_action = co_action_retry then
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

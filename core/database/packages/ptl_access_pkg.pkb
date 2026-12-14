create or replace package body ptl_access_pkg is

   co_module_name     constant varchar2(30 char) := 'ptl_access_pkg';
   co_sep             constant varchar2(1 char) := ':';
   co_key_sep         constant varchar2(1 char) := '/';
   co_table           constant varchar2(30 char) := 'ptl_app_user';
   co_column_level    constant varchar2(30 char) := 'access_level';
   co_role_admin      constant ptl_role.role_code%type := 'ERP_ADMIN';
   co_user_pattern    constant varchar2(40 char) := '^[A-Z0-9][A-Z0-9_.@-]{1,254}$';
   co_email_pattern   constant varchar2(60 char) := '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$';
   co_password_marker constant varchar2(30 char) := '(set when the user was added)';
   co_param_min_len   constant ptl_config_param.param_code%type := 'PASSWORD_MIN_LENGTH';
   co_password_length constant pls_integer := 12;
   -- letters and digits without the ones that are easy to mix up (I, l, O, 0, 1)
   co_letters         constant varchar2(60 char) := 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
   co_digits          constant varchar2(10 char) := '23456789';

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

   function list_has(p_list in varchar2, p_value in varchar2) return boolean is
   begin
      return instr(co_sep || p_list || co_sep, co_sep || p_value || co_sep) > 0;
   end list_has;

   -- the list in capitals without blanks around the entries
   function clean_list(p_list in varchar2) return varchar2 is
      l_list varchar2(32767);
   begin
      select listagg(distinct upper(trim(l.column_value)), co_sep) within group (order by upper(trim(l.column_value)))
        into l_list
        from table(apex_string.split(p_list, co_sep)) l
       where trim(l.column_value) is not null;
      return l_list;
   end clean_list;

   function key_of(p_app_code in varchar2, p_user_name in varchar2) return varchar2 is
   begin
      return p_app_code || co_key_sep || p_user_name;
   end key_of;

   function caller return ptl_user.user_name%type is
   begin
      return ptl_session_pkg.find_user_name;
   end caller;

   function app_id_of(p_app_code in varchar2) return ptl_app.id%type is
      l_id ptl_app.id%type;
   begin
      select a.id into l_id from ptl_app a where a.app_code = upper(p_app_code);
      return l_id;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'Application ' || p_app_code || ' does not exist.');
   end app_id_of;

   function user_id_of(p_user_name in varchar2) return ptl_user.id%type is
      l_id ptl_user.id%type;
   begin
      select u.id into l_id from ptl_user u where u.user_name = upper(p_user_name);
      return l_id;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'User ' || p_user_name || ' does not exist.');
   end user_id_of;

   function check_level(p_access_level in varchar2) return ptl_app_user.access_level%type is
      l_level ptl_app_user.access_level%type := upper(trim(p_access_level));
   begin
      if l_level is null or l_level not in (co_level_admin, co_level_user) then
         refuse('Level must be App User or App Admin.');
      end if;
      return l_level;
   end check_level;

   -- the direct level of the user on the application, null when there is no ptl_app_user row
   function direct_level(p_app_id in number, p_user_id in number) return ptl_app_user.access_level%type is
      l_level ptl_app_user.access_level%type;
   begin
      select au.access_level
        into l_level
        from ptl_app_user au
       where au.app_id = p_app_id
         and au.user_id = p_user_id
         for update;
      return l_level;
   exception
      when no_data_found then
         return null;
   end direct_level;

   -- APP_ADMIN rows of the application other than the given user
   function other_admin_count(p_app_id in number, p_user_id in number) return pls_integer is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_app_user au
       where au.app_id = p_app_id
         and au.user_id <> p_user_id
         and au.access_level = co_level_admin;
      return l_count;
   end other_admin_count;

   procedure assert_module_admin is
   begin
      if is_module_admin(p_user_name => caller) = co_no then
         raise_application_error(co_err_not_allowed, 'Only the Module Admin may change the access of a user.');
      end if;
   end assert_module_admin;

   -- server-side scope check: the caller is the Module Admin or an APP_ADMIN of this application
   procedure assert_app_admin(p_app_code in varchar2) is
   begin
      if is_app_admin(p_user_name => caller, p_app_code => upper(p_app_code)) = co_no then
         raise_application_error(
            co_err_not_allowed,
            'You are not an App Admin of application ' || upper(p_app_code) || '.'
         );
      end if;
   end assert_app_admin;

   -- insert, change or remove one direct row with change log; no permission check (the callers check)
   procedure write_row(
      p_app_code  in varchar2,
      p_user_name in varchar2,
      p_app_id    in number,
      p_user_id   in number,
      p_old_level in varchar2,
      p_new_level in varchar2
   ) is
      l_key varchar2(400 char) := key_of(p_app_code, p_user_name);
      l_by  ptl_app_user.granted_by%type := coalesce(caller, ptl_session_pkg.get_audit_user);
   begin
      if p_old_level is null and p_new_level is not null then
         insert into ptl_app_user (app_id, user_id, access_level, granted_by, granted_on)
         values (p_app_id, p_user_id, p_new_level, l_by, systimestamp);
         ptl_change_pkg.log_change(
            p_table_name   => co_table,
            p_business_key => l_key,
            p_action_code  => ptl_change_pkg.co_action_create,
            p_column_name  => co_column_level,
            p_new_value    => p_new_level
         );
      elsif p_old_level is not null and p_new_level is null then
         delete from ptl_app_user au
          where au.app_id = p_app_id
            and au.user_id = p_user_id;
         ptl_change_pkg.log_change(
            p_table_name   => co_table,
            p_business_key => l_key,
            p_action_code  => ptl_change_pkg.co_action_delete,
            p_column_name  => co_column_level,
            p_old_value    => p_old_level
         );
      elsif p_old_level <> p_new_level then
         update ptl_app_user au
            set au.access_level = p_new_level,
                au.granted_by   = l_by,
                au.granted_on   = systimestamp
          where au.app_id = p_app_id
            and au.user_id = p_user_id;
         ptl_change_pkg.log_change(
            p_table_name   => co_table,
            p_business_key => l_key,
            p_action_code  => ptl_change_pkg.co_action_update,
            p_column_name  => co_column_level,
            p_old_value    => p_old_level,
            p_new_value    => p_new_level
         );
      end if;
      -- Phase 7 step 2b (D-175): an application with its own schema keeps a copy of its users in APP_USERS (same
      -- transaction; nothing happens for an application without such a schema)
      if coalesce(p_old_level, '-') <> coalesce(p_new_level, '-') then
         ptl_app_install_pkg.sync_users(p_app_code => p_app_code);
      end if;
   end write_row;

   -- ---------------------------------------------------------------- checks
   function has_app_access(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return varchar2 is
      l_result varchar2(1 char);
      -- Phase 4 (D-170): an application in set-up is open only to the Module Admin and its App Admins
      l_module_admin varchar2(1 char) := is_module_admin(p_user_name => p_user_name);
   begin
      select case
                when exists (
                   select null
                     from ptl_user u
                     join ptl_app a
                       on a.app_code = p_app_code
                    where u.user_name = upper(p_user_name)
                      and u.is_active = co_yes
                      and ((a.status_code = ptl_registry_pkg.co_status_live
                            and (exists (
                                    select null
                                      from ptl_user_role ur
                                      join ptl_role r
                                        on r.id = ur.role_id
                                      join ptl_role_app ra
                                        on ra.role_id = r.id
                                     where ur.user_id = u.id
                                       and r.is_active = co_yes
                                       and ra.app_id = a.id
                                 )
                                 or exists (
                                    select null
                                      from ptl_app_user au
                                     where au.user_id = u.id
                                       and au.app_id = a.id
                                 )))
                           or (a.status_code in (ptl_registry_pkg.co_status_registered,
                                                 ptl_registry_pkg.co_status_provisioning,
                                                 ptl_registry_pkg.co_status_setup,
                                                 ptl_registry_pkg.co_status_failed)
                               and (l_module_admin = co_yes
                                    or exists (
                                       select null
                                         from ptl_app_user au
                                        where au.user_id = u.id
                                          and au.app_id = a.id
                                          and au.access_level = co_level_admin
                                    ))))
                ) then co_yes
                else co_no
             end
        into l_result
        from dual;
      return l_result;
   exception
      when others then
         log_unexpected(p_routine => 'has_app_access', p_context => p_user_name || ' / ' || p_app_code);
         raise;
   end has_app_access;

   function is_module_admin(p_user_name in ptl_user.user_name%type) return varchar2 is
      l_result varchar2(1 char);
   begin
      select case
                when exists (
                   select null
                     from ptl_user u
                     join ptl_user_role ur
                       on ur.user_id = u.id
                     join ptl_role r
                       on r.id = ur.role_id
                    where u.user_name = upper(p_user_name)
                      and u.is_active = co_yes
                      and r.is_active = co_yes
                      and r.role_code = co_role_admin
                ) then co_yes
                else co_no
             end
        into l_result
        from dual;
      return l_result;
   exception
      when others then
         log_unexpected(p_routine => 'is_module_admin', p_context => p_user_name);
         raise;
   end is_module_admin;

   function is_app_admin(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return varchar2 is
      l_result varchar2(1 char);
   begin
      if p_user_name is null then
         return co_no;
      end if;
      if is_module_admin(p_user_name => p_user_name) = co_yes then
         return co_yes;
      end if;
      select case
                when exists (
                   select null
                     from ptl_app_user au
                     join ptl_user u
                       on u.id = au.user_id
                     join ptl_app a
                       on a.id = au.app_id
                    where u.user_name = upper(p_user_name)
                      and u.is_active = co_yes
                      and a.app_code = upper(p_app_code)
                      and a.is_active = co_yes
                      and au.access_level = co_level_admin
                ) then co_yes
                else co_no
             end
        into l_result
        from dual;
      return l_result;
   exception
      when others then
         log_unexpected(p_routine => 'is_app_admin', p_context => p_user_name || ' / ' || p_app_code);
         raise;
   end is_app_admin;

   function is_console_user(p_user_name in ptl_user.user_name%type) return varchar2 is
      l_result varchar2(1 char);
   begin
      if p_user_name is null then
         return co_no;
      end if;
      if is_module_admin(p_user_name => p_user_name) = co_yes then
         return co_yes;
      end if;
      select case
                when exists (
                   select null
                     from ptl_app_user au
                     join ptl_user u
                       on u.id = au.user_id
                     join ptl_app a
                       on a.id = au.app_id
                    where u.user_name = upper(p_user_name)
                      and u.is_active = co_yes
                      and a.is_active = co_yes
                      and au.access_level = co_level_admin
                ) then co_yes
                else co_no
             end
        into l_result
        from dual;
      return l_result;
   exception
      when others then
         log_unexpected(p_routine => 'is_console_user', p_context => p_user_name);
         raise;
   end is_console_user;

   -- ---------------------------------------------------------------- Module Admin
   -- The Module Admin may leave an application without APP_ADMIN here: the Module Admin manages every application.
   procedure set_user_apps(
      p_user_name  in ptl_user.user_name%type,
      p_admin_apps in varchar2,
      p_user_apps  in varchar2
   ) is
      l_name    ptl_user.user_name%type := upper(trim(p_user_name));
      l_user_id ptl_user.id%type;
      l_admins  varchar2(32767) := clean_list(p_admin_apps);
      l_all     varchar2(32767) := clean_list(p_admin_apps || co_sep || p_user_apps);
      l_unknown ptl_app.app_code%type;
      l_level   ptl_app_user.access_level%type;
   begin
      assert_module_admin;
      l_user_id := user_id_of(l_name);
      select min(substr(upper(trim(l.column_value)), 1, 30))
        into l_unknown
        from table(apex_string.split(l_all, co_sep)) l
       where trim(l.column_value) is not null
         and not exists (select null from ptl_app a where a.app_code = upper(trim(l.column_value)));
      if l_unknown is not null then
         refuse('Application ' || l_unknown || ' does not exist. Pick applications from the list.');
      end if;
      -- rows that stay, change or go
      for r in (
         select a.id as app_id, a.app_code, au.access_level
           from ptl_app_user au
           join ptl_app a
             on a.id = au.app_id
          where au.user_id = l_user_id
          order by a.app_code
            for update of au.access_level
      ) loop
         l_level := case
                       when not list_has(l_all, r.app_code) then null
                       when list_has(l_admins, r.app_code) then co_level_admin
                       else co_level_user
                    end;
         write_row(r.app_code, l_name, r.app_id, l_user_id, r.access_level, l_level);
      end loop;
      -- new rows
      for r in (
         select a.id as app_id, a.app_code
           from ptl_app a
          where instr(co_sep || l_all || co_sep, co_sep || a.app_code || co_sep) > 0
            and not exists (select null from ptl_app_user au where au.app_id = a.id and au.user_id = l_user_id)
          order by a.app_code
      ) loop
         l_level := case when list_has(l_admins, r.app_code) then co_level_admin else co_level_user end;
         write_row(r.app_code, l_name, r.app_id, l_user_id, null, l_level);
      end loop;
   exception
      when e_not_allowed or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_user_apps', p_context => p_user_name);
         raise;
   end set_user_apps;

   -- ---------------------------------------------------------------- Module Admin or APP_ADMIN of the application
   procedure add_app_user(
      p_app_code     in ptl_app.app_code%type,
      p_user_name    in ptl_user.user_name%type,
      p_access_level in ptl_app_user.access_level%type
   ) is
      l_app     ptl_app.app_code%type := upper(trim(p_app_code));
      l_name    ptl_user.user_name%type := upper(trim(p_user_name));
      l_level   ptl_app_user.access_level%type;
      l_app_id  ptl_app.id%type;
      l_user_id ptl_user.id%type;
   begin
      assert_app_admin(l_app);
      l_level := check_level(p_access_level);
      l_app_id := app_id_of(l_app);
      l_user_id := user_id_of(l_name);
      if direct_level(l_app_id, l_user_id) is not null then
         refuse('User ' || l_name || ' already has access to ' || l_app || '. Change the level in the list.');
      end if;
      write_row(l_app, l_name, l_app_id, l_user_id, null, l_level);
   exception
      when e_not_allowed or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'add_app_user', p_context => p_app_code || ' / ' || p_user_name);
         raise;
   end add_app_user;

   procedure set_app_user_level(
      p_app_code     in ptl_app.app_code%type,
      p_user_name    in ptl_user.user_name%type,
      p_access_level in ptl_app_user.access_level%type
   ) is
      l_app     ptl_app.app_code%type := upper(trim(p_app_code));
      l_name    ptl_user.user_name%type := upper(trim(p_user_name));
      l_level   ptl_app_user.access_level%type;
      l_old     ptl_app_user.access_level%type;
      l_app_id  ptl_app.id%type;
      l_user_id ptl_user.id%type;
   begin
      assert_app_admin(l_app);
      l_level := check_level(p_access_level);
      l_app_id := app_id_of(l_app);
      l_user_id := user_id_of(l_name);
      l_old := direct_level(l_app_id, l_user_id);
      if l_old is null then
         refuse('User ' || l_name || ' has no direct access to ' || l_app || ' (access through a role is read only).');
      end if;
      if l_old = co_level_admin and l_level = co_level_user and other_admin_count(l_app_id, l_user_id) = 0 then
         raise_application_error(
            co_err_last_admin,
            l_name || ' is the last App Admin of ' || l_app || '. Make another user App Admin first.'
         );
      end if;
      write_row(l_app, l_name, l_app_id, l_user_id, l_old, l_level);
   exception
      when e_not_allowed or e_invalid_value or e_not_found or e_last_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'set_app_user_level', p_context => p_app_code || ' / ' || p_user_name);
         raise;
   end set_app_user_level;

   procedure remove_app_user(
      p_app_code  in ptl_app.app_code%type,
      p_user_name in ptl_user.user_name%type
   ) is
      l_app     ptl_app.app_code%type := upper(trim(p_app_code));
      l_name    ptl_user.user_name%type := upper(trim(p_user_name));
      l_old     ptl_app_user.access_level%type;
      l_app_id  ptl_app.id%type;
      l_user_id ptl_user.id%type;
   begin
      assert_app_admin(l_app);
      l_app_id := app_id_of(l_app);
      l_user_id := user_id_of(l_name);
      l_old := direct_level(l_app_id, l_user_id);
      if l_old is null then
         refuse('User ' || l_name || ' has no direct access to ' || l_app || ' (access through a role is read only).');
      end if;
      if l_old = co_level_admin and other_admin_count(l_app_id, l_user_id) = 0 then
         raise_application_error(
            co_err_last_admin,
            l_name || ' is the last App Admin of ' || l_app || '. Make another user App Admin first.'
         );
      end if;
      write_row(l_app, l_name, l_app_id, l_user_id, l_old, null);
   exception
      when e_not_allowed or e_invalid_value or e_not_found or e_last_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'remove_app_user', p_context => p_app_code || ' / ' || p_user_name);
         raise;
   end remove_app_user;

   function create_user_for_app(
      p_app_code      in ptl_app.app_code%type,
      p_email         in ptl_user.email%type,
      p_full_name     in ptl_user.full_name%type,
      p_temp_password in varchar2,
      p_access_level  in ptl_app_user.access_level%type
   ) return ptl_user.user_name%type is
      l_app     ptl_app.app_code%type := upper(trim(p_app_code));
      l_email   ptl_user.email%type := lower(trim(p_email));
      l_name    ptl_user.user_name%type;
      l_level   ptl_app_user.access_level%type;
      l_app_id  ptl_app.id%type;
      l_user_id ptl_user.id%type;
   begin
      assert_app_admin(l_app);
      l_level := check_level(p_access_level);
      l_app_id := app_id_of(l_app);
      if l_email is null or length(l_email) > 320 or not regexp_like(l_email, co_email_pattern) then
         refuse('E-mail address is not valid.');
      end if;
      begin
         select u.id, u.user_name
           into l_user_id, l_name
           from ptl_user u
          where lower(u.email) = l_email
             or u.user_name = upper(l_email);
      exception
         when no_data_found then
            l_user_id := null;
         when too_many_rows then
            refuse('More than one user has this e-mail address. Ask the Module Admin to give the access.');
      end;
      if l_user_id is null then
         -- new user: user name = the e-mail in capitals
         l_name := upper(l_email);
         if not regexp_like(l_name, co_user_pattern) then
            refuse('The e-mail address can be used as a user name only with letters, digits and . _ @ -.');
         end if;
         if trim(p_full_name) is null then
            refuse('Full name is required for a new user.');
         end if;
         if length(trim(p_full_name)) > 200 then
            refuse('Full name can have at most 200 characters.');
         end if;
         if p_temp_password is null then
            refuse('Type or generate a temporary password.');
         end if;
         insert into ptl_user (user_name, full_name, email, is_active)
         values (l_name, trim(p_full_name), l_email, co_yes)
         returning id into l_user_id;
         ptl_change_pkg.log_change(
            p_table_name   => 'ptl_user',
            p_business_key => l_name,
            p_action_code  => ptl_change_pkg.co_action_create,
            p_new_value    => trim(p_full_name)
         );
         -- password rules of ptl_auth_pkg (its message is shown as it is); must change it at the first sign-in
         ptl_auth_pkg.set_password(p_username => l_name, p_new_password => p_temp_password);
         ptl_change_pkg.log_change(
            p_table_name   => 'ptl_user',
            p_business_key => l_name,
            p_action_code  => ptl_change_pkg.co_action_update,
            p_column_name  => 'password',
            p_new_value    => co_password_marker
         );
      elsif direct_level(l_app_id, l_user_id) is not null then
         refuse('User ' || l_name || ' already has access to ' || l_app || '. Change the level in the list.');
      end if;
      write_row(l_app, l_name, l_app_id, l_user_id, null, l_level);
      return l_name;
   exception
      when e_not_allowed or e_invalid_value or e_not_found or ptl_auth_pkg.e_password_rule_violated then
         raise;
      when others then
         log_unexpected(p_routine => 'create_user_for_app', p_context => p_app_code || ' / ' || p_email);
         raise;
   end create_user_for_app;

   function get_direct_level(
      p_app_code  in ptl_app.app_code%type,
      p_user_name in ptl_user.user_name%type
   ) return ptl_app_user.access_level%type is
      l_level ptl_app_user.access_level%type;
   begin
      select max(au.access_level)
        into l_level
        from ptl_app_user au
        join ptl_app a
          on a.id = au.app_id
        join ptl_user u
          on u.id = au.user_id
       where a.app_code = upper(p_app_code)
         and u.user_name = upper(p_user_name);
      return l_level;
   exception
      when others then
         log_unexpected(p_routine => 'get_direct_level', p_context => p_app_code || ' / ' || p_user_name);
         raise;
   end get_direct_level;

   function admin_app_or_default(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return ptl_app.app_code%type is
      l_app ptl_app.app_code%type;
   begin
      if p_app_code is not null and is_app_admin(p_user_name => p_user_name, p_app_code => p_app_code) = co_yes then
         return upper(p_app_code);
      end if;
      -- Phase 4 (4.4): an application in set-up first, so the landing banner opens the application to finish
      select min(a.app_code) keep (dense_rank first order by case when a.status_code = ptl_registry_pkg.co_status_live
                                                                  then 1 else 0 end,
                                                             upper(a.app_name), a.app_code)
        into l_app
        from ptl_app a
       where a.is_active = co_yes
         and ptl_access_pkg.is_app_admin(p_user_name => p_user_name, p_app_code => a.app_code) = co_yes;
      return l_app;
   exception
      when others then
         log_unexpected(p_routine => 'admin_app_or_default', p_context => p_user_name || ' / ' || p_app_code);
         raise;
   end admin_app_or_default;

   function find_user_by_email(p_email in ptl_user.email%type) return ptl_user.full_name%type is
      l_email ptl_user.email%type := lower(trim(p_email));
      l_name  ptl_user.full_name%type;
   begin
      if l_email is null or is_console_user(p_user_name => caller) = co_no then
         return null;
      end if;
      select min(u.full_name)
        into l_name
        from ptl_user u
       where lower(u.email) = l_email
          or u.user_name = upper(l_email);
      return l_name;
   exception
      when others then
         log_unexpected(p_routine => 'find_user_by_email');
         raise;
   end find_user_by_email;

   function apps_left_without_admin_json(
      p_user_name  in ptl_user.user_name%type,
      p_admin_apps in varchar2
   ) return clob is
      l_name   ptl_user.user_name%type := upper(trim(p_user_name));
      l_admins varchar2(32767) := clean_list(p_admin_apps);
      l_json   clob;
   begin
      assert_module_admin;
      apex_json.initialize_clob_output;
      apex_json.open_array;
      for r in (
         select a.app_code,
                a.app_name
           from ptl_app_user au
           join ptl_user u
             on u.id = au.user_id
           join ptl_app a
             on a.id = au.app_id
          where u.user_name = l_name
            and au.access_level = co_level_admin
            and not exists (select null
                              from ptl_app_user o
                             where o.app_id = au.app_id
                               and o.user_id <> au.user_id
                               and o.access_level = co_level_admin)
          order by a.app_name
      ) loop
         if not list_has(l_admins, r.app_code) then
            apex_json.write(r.app_name || ' (' || r.app_code || ')');
         end if;
      end loop;
      apex_json.close_array;
      l_json := apex_json.get_clob_output;
      apex_json.free_output;
      return l_json;
   exception
      when e_not_allowed then
         apex_json.free_output;
         raise;
      when others then
         apex_json.free_output;
         log_unexpected(p_routine => 'apps_left_without_admin_json', p_context => p_user_name);
         raise;
   end apps_left_without_admin_json;

   function get_user_access_json(p_user_name in ptl_user.user_name%type) return clob is
      l_json clob;
   begin
      assert_module_admin;
      select json_object(
                'user'      value u.user_name,
                'label'     value u.full_name || ' - ' || coalesce(u.email, u.user_name),
                'fullName'  value u.full_name,
                'email'     value u.email,
                'status'    value u.status_text,
                -- UI fix 1: status code for the badge (ACTIVE, INACTIVE, LOCKED, NO_PASSWORD) and the application count
                'statusCode' value upper(replace(u.status_text, ' ', '_')),
                'appCount'  value u.app_count,
                'allApps'   value (select json_arrayagg(a.app_code order by a.app_code returning clob)
                                     from ptl_app a
                                    where a.is_active = co_yes) format json,
                'userApps'  value (select json_arrayagg(a.app_code order by a.app_code returning clob)
                                     from ptl_app_user au
                                     join ptl_app a
                                       on a.id = au.app_id
                                    where au.user_id = u.id
                                      and au.access_level = co_level_user) format json,
                'adminApps' value (select json_arrayagg(a.app_code order by a.app_code returning clob)
                                     from ptl_app_user au
                                     join ptl_app a
                                       on a.id = au.app_id
                                    where au.user_id = u.id
                                      and au.access_level = co_level_admin) format json,
                'roleApps'  value (select json_arrayagg(x.app_label order by x.app_label returning clob)
                                     from (select distinct a.app_name || ' (' || a.app_code || ')' as app_label
                                             from ptl_user_role ur
                                             join ptl_role r
                                               on r.id = ur.role_id
                                             join ptl_role_app ra
                                               on ra.role_id = r.id
                                             join ptl_app a
                                               on a.id = ra.app_id
                                            where ur.user_id = u.id
                                              and r.is_active = co_yes) x) format json
                returning clob
             )
        into l_json
        from (select v.user_name, v.full_name, v.email, v.status_text, v.app_count, w.id
                from ptl_admin_user_v v
                join ptl_user w
                  on w.user_name = v.user_name
               where v.user_name = upper(trim(p_user_name))) u;
      return l_json;
   exception
      when no_data_found then
         return to_clob('{"user":null}');
      when e_not_allowed then
         raise;
      when others then
         log_unexpected(p_routine => 'get_user_access_json', p_context => p_user_name);
         raise;
   end get_user_access_json;

   function find_user_json(p_email in ptl_user.email%type) return clob is
      l_name ptl_user.full_name%type := find_user_by_email(p_email => p_email);
      l_json clob;
   begin
      select json_object('name' value l_name returning clob) into l_json from dual;
      return l_json;
   exception
      when others then
         log_unexpected(p_routine => 'find_user_json', p_context => p_email);
         raise;
   end find_user_json;

   function generate_password return varchar2 is
      l_length   pls_integer := greatest(co_password_length,
                                         coalesce(ptl_config_pkg.get_number(p_param_code => co_param_min_len), 0));
      l_all      varchar2(70 char) := co_letters || co_digits;
      l_password varchar2(200 char);
   begin
      -- one letter and one digit first, so the rules REQUIRE_LETTER and REQUIRE_DIGIT always hold
      l_password := substr(co_letters, trunc(dbms_random.value(1, length(co_letters) + 1)), 1)
                    || substr(co_digits, trunc(dbms_random.value(1, length(co_digits) + 1)), 1);
      for i in 3 .. l_length loop
         l_password := l_password || substr(l_all, trunc(dbms_random.value(1, length(l_all) + 1)), 1);
      end loop;
      return l_password;
   exception
      when others then
         log_unexpected(p_routine => 'generate_password');
         raise;
   end generate_password;

   procedure sync_app_users(p_app_code in ptl_app.app_code%type) is
   begin
      -- Phase 7 step 2b (D-175): the users with direct access of p_app_code into APP_USERS of its own schema
      -- (ptl_app_install_pkg.sync_users). write_row calls the same copy after every add, remove or level change
      -- (pages 73, 75, 76 and the registration); this call is for a full copy (provisioning).
      assert_app_admin(p_app_code);
      ptl_app_install_pkg.sync_users(p_app_code => p_app_code);
   exception
      when e_not_allowed then
         raise;
      when others then
         log_unexpected(p_routine => 'sync_app_users', p_context => p_app_code);
         raise;
   end sync_app_users;
end ptl_access_pkg;
/

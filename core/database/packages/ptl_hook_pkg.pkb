create or replace package body ptl_hook_pkg is

   co_module_name         constant varchar2(30 char) := 'ptl_hook_pkg';
   co_param_prefixes      constant ptl_config_param.param_code%type := 'CLIENT_PREFIXES';
   co_param_max_failures  constant ptl_config_param.param_code%type := 'HOOK_MAX_FAILURES';
   co_param_slow_ms       constant ptl_config_param.param_code%type := 'HOOK_SLOW_MS';
   co_feature_hooks       constant ptl_feature.feature_code%type := 'HOOKS_ENABLED';
   co_none                constant varchar2(4 char) := 'NONE';
   co_core_prefix         constant varchar2(4 char) := 'ptl_';
   co_yes                 constant varchar2(1 char) := 'Y';
   co_no                  constant varchar2(1 char) := 'N';
   co_name_pattern        constant varchar2(60 char) := '^[a-z][a-z0-9_]{0,127}\.[a-z][a-z0-9_]{0,127}$';
   co_ms_per_second       constant pls_integer := 1000;
   co_menu_key_pattern    constant varchar2(60 char) := '^[A-Z0-9_]{1,30}/[A-Z0-9_]{1,60}$';
   co_max_label           constant pls_integer := 40;
   co_max_value           constant pls_integer := 20;

   -- BEFORE_MENU_BUILD cache: the menus hidden for g_filter_user, prepared at g_filter_at (keys APP_CODE/MENU_CODE)
   type t_hidden_type is table of varchar2(1 char) index by varchar2(100 char);
   g_hidden      t_hidden_type;
   g_filter_user varchar2(255 char);
   g_filter_at   timestamp with time zone;

   procedure log_unexpected(p_routine in varchar2, p_context in varchar2 default null) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   function prefix_allowed(p_procedure_name in varchar2) return boolean is
      l_prefixes varchar2(4000 char) := lower(regexp_replace(
                                           ptl_config_pkg.get_text(p_param_code => co_param_prefixes),
                                           '[[:space:]]', ''));
   begin
      if l_prefixes is null or upper(l_prefixes) = co_none or p_procedure_name like co_core_prefix || '%' then
         return false;
      end if;
      for p in (
         select regexp_substr(l_prefixes, '[^,]+', 1, level) as prefix
           from dual
        connect by regexp_substr(l_prefixes, '[^,]+', 1, level) is not null
      ) loop
         if p.prefix <> co_core_prefix and substr(p_procedure_name, 1, length(p.prefix)) = p.prefix then
            return true;
         end if;
      end loop;
      return false;
   end prefix_allowed;

   function validate_procedure(p_procedure_name in ptl_hook.procedure_name%type) return varchar2 is
      l_name    varchar2(261 char) := lower(trim(p_procedure_name));
      l_package varchar2(128 char);
      l_proc    varchar2(128 char);
      l_checked varchar2(261 char);
      l_count   pls_integer;
      l_good    pls_integer;
   begin
      if l_name is null or not regexp_like(l_name, co_name_pattern) then
         return 'Give the hook as package.procedure (lower case letters, digits and _).';
      end if;
      if l_name like co_core_prefix || '%' then
         return 'A core (ptl_) procedure can never be a hook.';
      end if;
      if not prefix_allowed(l_name) then
         return 'The prefix of ' || l_name || ' is not listed in the parameter CLIENT_PREFIXES.';
      end if;
      begin
         l_checked := dbms_assert.qualified_sql_name(l_name);
      exception
         when others then
            return 'The name ' || l_name || ' is not a valid SQL name.';
      end;
      l_package := upper(substr(l_name, 1, instr(l_name, '.') - 1));
      l_proc := upper(substr(l_name, instr(l_name, '.') + 1));
      select count(distinct coalesce(ua.overload, '0'))
        into l_count
        from user_arguments ua
       where ua.package_name = l_package
         and ua.object_name = l_proc;
      if l_count = 0 then
         return 'Procedure ' || l_name || ' does not exist in this schema (or its package is not valid).';
      end if;
      if l_count > 1 then
         return 'Procedure ' || l_name || ' is overloaded; a hook must have exactly one signature.';
      end if;
      select count(*)
        into l_good
        from user_arguments ua
       where ua.package_name = l_package
         and ua.object_name = l_proc
         and ua.data_level = 0
         and ((ua.position = 1 and ua.argument_name = 'P_HOOK_CODE' and ua.data_type = 'VARCHAR2' and ua.in_out = 'IN')
           or (ua.position = 2 and ua.argument_name = 'P_USER_NAME' and ua.data_type = 'VARCHAR2' and ua.in_out = 'IN')
           or (ua.position = 3 and ua.argument_name = 'P_CONTEXT_JSON' and ua.data_type = 'CLOB' and ua.in_out = 'IN')
           or (ua.position = 4 and ua.argument_name = 'P_RESULT_JSON' and ua.data_type = 'CLOB' and ua.in_out = 'OUT'));
      select count(*)
        into l_count
        from user_arguments ua
       where ua.package_name = l_package
         and ua.object_name = l_proc
         and ua.data_level = 0;
      if l_good <> 4 or l_count <> 4 then
         return 'Procedure ' || l_name || ' must have exactly (p_hook_code in varchar2, p_user_name in varchar2, '
                || 'p_context_json in clob, p_result_json out clob).';
      end if;
      return null;
   exception
      when others then
         log_unexpected(p_routine => 'validate_procedure', p_context => p_procedure_name);
         raise;
   end validate_procedure;

   procedure record_failure(
      p_hook_id in ptl_hook.id%type,
      p_message in varchar2
   ) is
   begin
      update ptl_hook h
         set h.failure_count = h.failure_count + 1,
             h.last_error    = substr(p_message, 1, 4000),
             h.last_run_at   = systimestamp,
             h.is_enabled    = case
                                  when h.failure_count + 1
                                       >= ptl_config_pkg.get_number(p_param_code => co_param_max_failures) then co_no
                                  else h.is_enabled
                               end
       where h.id = p_hook_id;
   end record_failure;

   function run(
      p_hook_point_code in ptl_hook_point.hook_point_code%type,
      p_user_name       in varchar2,
      p_context_json    in clob,
      p_denied          out varchar2,
      p_message         out varchar2
   ) return clob is
      l_results clob;
      l_result  clob;
      l_reason  varchar2(4000 char);
      l_start   timestamp with time zone;
      l_ms      number;
      l_any     boolean := false;
      l_obj     json_object_t;
   begin
      p_denied := co_no;
      l_results := '[';
      if ptl_feature_pkg.is_enabled(p_feature_code => co_feature_hooks) = co_no then
         return l_results || ']';
      end if;
      for h in (
         select h.id, h.procedure_name, h.on_error_code, h.failure_count
           from ptl_hook h
          where h.hook_point_code = p_hook_point_code
            and h.is_enabled = co_yes
          order by h.run_seq, h.procedure_name
      ) loop
         l_reason := validate_procedure(h.procedure_name);
         if l_reason is not null then
            ptl_log_pkg.log_error(p_module => co_module_name || '.run', p_message => l_reason,
                                  p_context => p_hook_point_code || ' ' || h.procedure_name);
            record_failure(p_hook_id => h.id, p_message => l_reason);
            if h.on_error_code = co_on_error_deny then
               p_denied := co_yes;
            end if;
            continue;
         end if;
         savepoint ptl_hook_call;
         l_start := systimestamp;
         begin
            l_result := null;
            execute immediate 'begin ' || dbms_assert.qualified_sql_name(h.procedure_name)
                              || '(p_hook_code => :1, p_user_name => :2, p_context_json => :3,'
                              || ' p_result_json => :4); end;'
               using in p_hook_point_code, in p_user_name, in p_context_json, out l_result;
            l_ms := round((extract(second from (systimestamp - l_start))
                           + 60 * extract(minute from (systimestamp - l_start))) * co_ms_per_second);
            if l_ms > ptl_config_pkg.get_number(p_param_code => co_param_slow_ms) then
               ptl_log_pkg.log_error(p_module => co_module_name || '.run', p_message => 'Slow hook: ' || l_ms || ' ms',
                                     p_context => p_hook_point_code || ' ' || h.procedure_name);
            end if;
            if h.failure_count > 0 then
               update ptl_hook x
                  set x.failure_count = 0, x.last_error = null, x.last_elapsed_ms = l_ms, x.last_run_at = systimestamp
                where x.id = h.id;
            end if;
            if l_result is not null and dbms_lob.getlength(l_result) > 0 then
               begin
                  l_obj := json_object_t.parse(l_result);
                  if p_hook_point_code = co_point_post_auth and l_obj.get_boolean('deny') then
                     p_denied := co_yes;
                     p_message := substr(l_obj.get_string('message'), 1, 400);
                  end if;
                  if l_any then
                     dbms_lob.append(l_results, ',');
                  end if;
                  dbms_lob.append(l_results, l_obj.to_clob);
                  l_any := true;
               exception
                  when others then
                     ptl_log_pkg.log_error(p_module => co_module_name || '.run',
                                           p_message => 'The hook returned no valid JSON object; ignored.',
                                           p_context => p_hook_point_code || ' ' || h.procedure_name);
               end;
            end if;
         exception
            when others then
               rollback to savepoint ptl_hook_call;
               ptl_log_pkg.log_error(p_module => co_module_name || '.run', p_message => sqlerrm,
                                     p_backtrace => dbms_utility.format_error_backtrace,
                                     p_context => p_hook_point_code || ' ' || h.procedure_name);
               record_failure(p_hook_id => h.id, p_message => sqlerrm);
               if h.on_error_code = co_on_error_deny then
                  p_denied := co_yes;
               end if;
         end;
      end loop;
      dbms_lob.append(l_results, ']');
      return l_results;
   exception
      when others then
         -- fail open: the core flow continues; the error is logged
         log_unexpected(p_routine => 'run', p_context => p_hook_point_code);
         return '[]';
   end run;

   procedure run(
      p_hook_point_code in ptl_hook_point.hook_point_code%type,
      p_user_name       in varchar2,
      p_context_json    in clob
   ) is
      l_ignored clob;
      l_denied  varchar2(1 char);
      l_message varchar2(400 char);
   begin
      l_ignored := run(
                      p_hook_point_code => p_hook_point_code,
                      p_user_name       => p_user_name,
                      p_context_json    => p_context_json,
                      p_denied          => l_denied,
                      p_message         => l_message
                   );
   end run;

   function test_call(
      p_hook_point_code in ptl_hook_point.hook_point_code%type,
      p_procedure_name  in ptl_hook.procedure_name%type
   ) return varchar2 is
      co_max_text constant pls_integer := 3000;
      l_reason varchar2(4000 char) := validate_procedure(p_procedure_name);
      l_result clob;
      l_text   varchar2(4000 char);
   begin
      if l_reason is not null then
         return 'Not callable: ' || l_reason;
      end if;
      savepoint ptl_hook_test;
      begin
         execute immediate 'begin ' || dbms_assert.qualified_sql_name(lower(trim(p_procedure_name)))
                           || '(p_hook_code => :1, p_user_name => :2, p_context_json => :3, p_result_json => :4); end;'
            using in p_hook_point_code, in ptl_session_pkg.get_audit_user, in '{"test":true}', out l_result;
         l_text := 'Call succeeded. Result: ' || coalesce(dbms_lob.substr(l_result, co_max_text, 1), '(none)');
      exception
         when others then
            l_text := 'Call failed: ' || substr(sqlerrm, 1, co_max_text);
      end;
      rollback to savepoint ptl_hook_test;
      return l_text;
   exception
      when others then
         log_unexpected(p_routine => 'test_call', p_context => p_procedure_name);
         raise;
   end test_call;

   -- ------------------------------------------------------------- calls from the core flows (module-v2 PART C1)
   -- true when the switch is on and at least one hook of the point is enabled (cheap test before building a context)
   function point_active(p_hook_point_code in varchar2) return boolean is
      l_count pls_integer;
   begin
      if ptl_feature_pkg.is_enabled(p_feature_code => co_feature_hooks) = co_no then
         return false;
      end if;
      select count(*)
        into l_count
        from ptl_hook h
       where h.hook_point_code = p_hook_point_code
         and h.is_enabled = co_yes;
      return l_count > 0;
   end point_active;

   function post_auth_denied(
      p_user_name in varchar2,
      p_message   out varchar2
   ) return varchar2 is
      l_results clob;
      l_denied  varchar2(1 char) := co_no;
   begin
      if not point_active(co_point_post_auth) then
         return co_no;
      end if;
      l_results := run(
                      p_hook_point_code => co_point_post_auth,
                      p_user_name       => upper(p_user_name),
                      p_context_json    => json_object('userName' value upper(p_user_name),
                                                       'method' value 'OWN_TABLE'),
                      p_denied          => l_denied,
                      p_message         => p_message
                   );
      return coalesce(l_denied, co_no);
   exception
      when others then
         -- fail open, as run itself (only a hook's own DENY_ON_ERROR can deny)
         log_unexpected(p_routine => 'post_auth_denied', p_context => p_user_name);
         return co_no;
   end post_auth_denied;

   procedure prepare_menu_filter(
      p_user_name in varchar2,
      p_app_code  in varchar2 default null
   ) is
      l_results clob;
      l_denied  varchar2(1 char);
      l_message varchar2(400 char);
      l_array   json_array_t;
      l_obj     json_object_t;
      l_hide    json_array_t;
      l_key     varchar2(4000 char);
   begin
      g_hidden.delete;
      g_filter_user := upper(p_user_name);
      g_filter_at := systimestamp;
      if p_user_name is null or not point_active(co_point_before_menu_build) then
         return;
      end if;
      l_results := run(
                      p_hook_point_code => co_point_before_menu_build,
                      p_user_name       => upper(p_user_name),
                      p_context_json    => json_object('userName' value upper(p_user_name),
                                                       'appCode' value upper(p_app_code)),
                      p_denied          => l_denied,
                      p_message         => l_message
                   );
      l_array := json_array_t.parse(l_results);
      for i in 0 .. l_array.get_size - 1 loop
         if l_array.get(i).is_object then
            l_obj := treat(l_array.get(i) as json_object_t);
            if l_obj.has('hideMenus') and l_obj.get('hideMenus').is_array then
               l_hide := l_obj.get_array('hideMenus');
               for j in 0 .. l_hide.get_size - 1 loop
                  l_key := upper(trim(l_hide.get_string(j)));
                  if l_key is not null and regexp_like(l_key, co_menu_key_pattern) then
                     g_hidden(l_key) := co_yes;
                  end if;
               end loop;
            end if;
         end if;
      end loop;
   exception
      when others then
         -- fail open: no menu is hidden
         g_hidden.delete;
         log_unexpected(p_routine => 'prepare_menu_filter', p_context => p_user_name || ' / ' || p_app_code);
   end prepare_menu_filter;

   function is_menu_hidden(
      p_user_name in varchar2,
      p_app_code  in varchar2,
      p_menu_code in varchar2
   ) return varchar2 is
   begin
      if g_hidden.count = 0
         or g_filter_user is null
         or g_filter_user <> upper(p_user_name)
         or g_filter_at < systimestamp - numtodsinterval(co_filter_seconds, 'SECOND') then
         return co_no;
      end if;
      return case when g_hidden.exists(upper(p_app_code) || '/' || upper(p_menu_code)) then co_yes else co_no end;
   end is_menu_hidden;

   function get_greeting_figures(p_user_name in varchar2) return clob is
      l_results clob;
      l_denied  varchar2(1 char);
      l_message varchar2(400 char);
      l_array   json_array_t;
      l_obj     json_object_t;
      l_figs    json_array_t;
      l_fig     json_object_t;
      l_out     json_array_t := json_array_t();
      l_item    json_object_t;
      l_label   varchar2(4000 char);
      l_value   varchar2(4000 char);
   begin
      if p_user_name is null or not point_active(co_point_greeting_data) then
         return '[]';
      end if;
      l_results := run(
                      p_hook_point_code => co_point_greeting_data,
                      p_user_name       => upper(p_user_name),
                      p_context_json    => json_object('userName' value upper(p_user_name)),
                      p_denied          => l_denied,
                      p_message         => l_message
                   );
      l_array := json_array_t.parse(l_results);
      <<results>>
      for i in 0 .. l_array.get_size - 1 loop
         if l_array.get(i).is_object then
            l_obj := treat(l_array.get(i) as json_object_t);
            if l_obj.has('figures') and l_obj.get('figures').is_array then
               l_figs := l_obj.get_array('figures');
               for j in 0 .. l_figs.get_size - 1 loop
                  exit results when l_out.get_size >= co_max_figures;
                  if l_figs.get(j).is_object then
                     l_fig := treat(l_figs.get(j) as json_object_t);
                     l_label := substr(trim(l_fig.get_string('label')), 1, co_max_label);
                     l_value := substr(trim(l_fig.get_string('value')), 1, co_max_value);
                     if l_label is not null and l_value is not null then
                        l_item := json_object_t();
                        l_item.put('label', l_label);
                        l_item.put('value', l_value);
                        l_out.append(l_item);
                     end if;
                  end if;
               end loop;
            end if;
         end if;
      end loop results;
      return l_out.to_clob;
   exception
      when others then
         log_unexpected(p_routine => 'get_greeting_figures', p_context => p_user_name);
         return '[]';
   end get_greeting_figures;

   procedure after_page_visit(
      p_user_name  in varchar2,
      p_app_code   in varchar2,
      p_page_alias in varchar2,
      p_page_title in varchar2
   ) is
   begin
      if p_user_name is null or not point_active(co_point_after_page_visit) then
         return;
      end if;
      run(
         p_hook_point_code => co_point_after_page_visit,
         p_user_name       => upper(p_user_name),
         p_context_json    => json_object('userName' value upper(p_user_name),
                                          'appCode' value upper(p_app_code),
                                          'pageAlias' value p_page_alias,
                                          'pageTitle' value p_page_title)
      );
   exception
      when others then
         log_unexpected(p_routine => 'after_page_visit', p_context => p_user_name || ' / ' || p_app_code);
   end after_page_visit;

   function check_enabled_hooks return sys.odcivarchar2list is
      l_out    sys.odcivarchar2list := sys.odcivarchar2list();
      l_reason varchar2(4000 char);
   begin
      for h in (
         select h.hook_point_code, h.procedure_name
           from ptl_hook h
          where h.is_enabled = co_yes
          order by h.hook_point_code, h.run_seq
      ) loop
         l_reason := validate_procedure(h.procedure_name);
         if l_reason is not null then
            l_out.extend;
            l_out(l_out.count) := substr(h.hook_point_code || ' ' || h.procedure_name || ': ' || l_reason, 1, 4000);
         end if;
      end loop;
      return l_out;
   exception
      when others then
         log_unexpected(p_routine => 'check_enabled_hooks');
         raise;
   end check_enabled_hooks;

end ptl_hook_pkg;
/

create or replace package body ptl_env_pkg is
   -- =================================================================================================
   -- ptl_env_pkg body - see the specification. Phase 7 step 2a (D-176).
   -- The portal schema is the owner of this package ($$PLSQL_UNIT_OWNER): no schema name is written anywhere.
   -- The core applications are found by their aliases (product names), never by their numbers.
   -- =================================================================================================

   co_module_name   constant varchar2(30 char) := 'ptl_env_pkg';
   co_yes           constant varchar2(1 char) := 'Y';
   co_no            constant varchar2(1 char) := 'N';
   e_bad_zone_region exception;   -- ORA-01882: timezone region not found
   e_bad_zone_offset exception;   -- ORA-01857: not a valid time zone
   pragma exception_init(e_bad_zone_region, -1882);
   pragma exception_init(e_bad_zone_offset, -1857);
   co_table_name    constant varchar2(30 char) := 'ptl_env_config';
   co_type_text     constant varchar2(10 char) := 'TEXT';
   co_type_number   constant varchar2(10 char) := 'NUMBER';
   co_cat_env       constant varchar2(20 char) := 'ENVIRONMENT';
   co_cat_apex      constant varchar2(20 char) := 'APEX';
   co_cat_robot     constant varchar2(20 char) := 'ROBOT';
   co_alias_master  constant varchar2(30 char) := 'PTL-MASTER';
   co_alias_portal  constant varchar2(30 char) := 'PTL-PORTAL';
   co_alias_admin   constant varchar2(30 char) := 'PTL-ADMIN';
   co_alias_starter constant varchar2(30 char) := 'PTL-STARTER';
   co_robot_package constant varchar2(30 char) := 'PTL_PROVISION';
   co_number_format constant varchar2(40 char) := '99999999999999999999D9999999999';
   co_number_nls    constant varchar2(40 char) := 'nls_numeric_characters=''.,''';
   co_contrast_low  constant number := 4.5;   -- WCAG AA, the least a suggestion may be held to (D-181)
   co_contrast_high constant number := 7;     -- WCAG AAA
   co_scheme_styles constant varchar2(60 char) := '^(FIDELITY|CONTENT|TONAL_SPOT|VIBRANT)$';
   co_env_types     constant varchar2(60 char) := '^(DEV|TEST|PROD)$';
   co_class_list    constant varchar2(90 char) :=
      '^(LETTER|UPPER|LOWER|DIGIT|SPECIAL)(,(LETTER|UPPER|LOWER|DIGIT|SPECIAL))*$';
   co_user_prefix_pattern constant varchar2(40 char) := '^[A-Z][A-Z0-9_.-]{1,29}$';
   co_role_admin    constant ptl_role.role_code%type := 'ERP_ADMIN';
   co_range_pattern constant varchar2(40 char) := '^\s*(\d{1,9})\s*-\s*(\d{1,9})\s*$';
   co_prefix_pattern constant varchar2(40 char) := '^[A-Z][A-Z0-9]{0,8}_$';
   co_alias_prefix_pattern constant varchar2(40 char) := '^[A-Z][A-Z0-9]{0,18}-$';
   co_core_prefix   constant varchar2(10 char) := 'PTL-';   -- aliases of the core applications (product name)
   co_url_pattern   constant varchar2(40 char) := '^https?://[^[:space:]<>"]{3,490}$';
   co_owner         constant varchar2(128 char) := $$plsql_unit_owner;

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
      raise_application_error(co_err_invalid, p_message);
   end refuse;

   -- a DETECTED key: inserted when missing, refreshed while it is DETECTED (an ADMIN_SET value is never changed)
   procedure put_detected(
      p_key         in varchar2,
      p_value       in varchar2,
      p_category    in varchar2,
      p_description in varchar2,
      p_type        in varchar2 default co_type_text,
      p_editable    in varchar2 default co_no
   ) is
   begin
      merge into ptl_env_config t
      using (select p_key as config_key from dual) s
         on (t.config_key = s.config_key)
       when matched then
         update
            set t.config_value = p_value,
                t.detected_on  = systimestamp
          where t.source_code = co_source_detected
       when not matched then
         insert (config_key, config_value, value_type, category, source_code, is_editable, description, detected_on)
         values (p_key, p_value, p_type, p_category, co_source_detected, p_editable, p_description, systimestamp);
   end put_detected;

   -- a ROBOT key: always the robot's value, read only here
   procedure put_robot(
      p_key         in varchar2,
      p_value       in varchar2,
      p_description in varchar2,
      p_type        in varchar2 default co_type_text,
      p_category    in varchar2 default co_cat_robot
   ) is
   begin
      merge into ptl_env_config t
      using (select p_key as config_key from dual) s
         on (t.config_key = s.config_key)
       when matched then
         update
            set t.config_value = p_value,
                t.source_code  = co_source_robot,
                t.is_editable  = co_no,
                t.detected_on  = systimestamp
          where t.source_code <> co_source_admin_set
       when not matched then
         insert (config_key, config_value, value_type, category, source_code, is_editable, description, detected_on)
         values (p_key, p_value, p_type, p_category, co_source_robot, co_no, p_description, systimestamp);
   end put_robot;

   function app_id_of(p_alias in varchar2, p_workspace in varchar2) return number is
      l_id number;
   begin
      select max(a.application_id)
        into l_id
        from apex_applications a
       where a.alias = p_alias
         and a.owner = co_owner
         and (p_workspace is null or a.workspace = p_workspace);
      return l_id;
   end app_id_of;

   -- ---------------------------------------------------------------- read
   function get(
      p_key      in varchar2,
      p_required in varchar2 default 'Y'
   ) return varchar2 is
      l_value ptl_env_config.config_value%type;
   begin
      select max(e.config_value) into l_value from ptl_env_config e where e.config_key = upper(p_key);
      if l_value is null and coalesce(p_required, co_yes) = co_yes then
         raise_application_error(co_err_missing, 'The environment value ' || upper(p_key) || ' is not set. Open '
            || 'Admin Console > System > Environment settings and press Re-detect, or set it there.');
      end if;
      return l_value;
   end get;

   function get_number(p_key in varchar2) return number is
      l_value ptl_env_config.config_value%type := get(p_key);
   begin
      if not regexp_like(l_value, '^-?[0-9]+(\.[0-9]+)?$') then
         raise_application_error(co_err_invalid, 'The environment value ' || upper(p_key) || ' is not a number ('
            || substr(l_value, 1, 60) || ').');
      end if;
      -- the decimal point of a stored value is always a point, whatever the session uses
      return to_number(l_value, co_number_format, co_number_nls);
   end get_number;

   function get_range_part(
      p_key  in varchar2,
      p_part in pls_integer
   ) return number is
      l_value ptl_env_config.config_value%type := get(p_key);
      l_low   number := to_number(regexp_substr(l_value, co_range_pattern, 1, 1, null, 1));
      l_high  number := to_number(regexp_substr(l_value, co_range_pattern, 1, 1, null, 2));
   begin
      if l_low is null or l_high is null or l_high < l_low then
         raise_application_error(co_err_invalid, 'The environment value ' || upper(p_key)
            || ' must be two numbers first-last, the lower one first (now: ' || substr(l_value, 1, 60) || ').');
      end if;
      return case when p_part = 1 then l_low else l_high end;
   end get_range_part;

   -- ---------------------------------------------------------------- environment type (Phase 10A, D-182)
   function is_prod return varchar2 is
   begin
      return case when get(co_env_type) = co_env_prod then co_yes else co_no end;
   end is_prod;

   procedure assert_not_prod(p_what in varchar2) is
   begin
      if is_prod = co_yes then
         raise_application_error(co_err_prod, p_what || ' is refused: ' || co_env_type || ' is ' || co_env_prod || '.');
      end if;
   end assert_not_prod;

   function real_admin_count(p_except_user in varchar2 default null) return pls_integer is
      l_count pls_integer;
   begin
      select count(distinct u.user_name)
        into l_count
        from ptl_user u
        join ptl_user_security_v s
          on s.user_name = u.user_name
        join ptl_user_role ur
          on ur.user_id = u.id
        join ptl_role r
          on r.id = ur.role_id
       where r.role_code = co_role_admin
         and r.is_active = co_yes
         and u.is_active = co_yes
         and u.password_hash is not null
         and s.is_demo_user = co_no
         and u.user_name <> coalesce(upper(p_except_user), '-');
      return l_count;
   exception
      when others then
         log_unexpected(p_routine => 'real_admin_count', p_context => p_except_user);
         raise;
   end real_admin_count;

   function get_env_badge_html return varchar2 is
      l_type ptl_env_config.config_value%type := get(co_env_type, co_no);
   begin
      if l_type is null or l_type = co_env_prod then
         return null;
      end if;
      return '<span class="ptl-env-badge ptl-env-badge--' || apex_escape.html_attribute(l_type) || '" title="'
             || 'This is not the live system">' || apex_escape.html(l_type) || '</span>';
   end get_env_badge_html;

   -- ---------------------------------------------------------------- time zone (fix round 1, TP1-08)
   -- Y when p_zone is a time zone region or offset the database knows
   function is_time_zone(p_zone in varchar2) return varchar2 is
      l_probe timestamp with time zone;
   begin
      l_probe := from_tz(localtimestamp, p_zone);
      return co_yes;
   exception
      when e_bad_zone_region or e_bad_zone_offset then
         return co_no;
   end is_time_zone;

   procedure apply_session_time_zone is
      l_zone ptl_env_config.config_value%type := get(co_display_time_zone, co_no);
   begin
      if l_zone is null or coalesce(apex_util.get_session_time_zone, co_none) = l_zone then
         return;
      end if;
      if is_time_zone(l_zone) = co_no then
         ptl_log_pkg.log_error(
            p_module  => co_module_name || '.apply_session_time_zone',
            p_message => 'DISPLAY_TIME_ZONE is not a time zone; the times stay in the database time zone.',
            p_context => substr(l_zone, 1, 100)
         );
         return;
      end if;
      apex_util.set_session_time_zone(p_time_zone => l_zone);
   exception
      when others then
         log_unexpected(p_routine => 'apply_session_time_zone', p_context => substr(l_zone, 1, 100));
         raise;
   end apply_session_time_zone;

   -- ---------------------------------------------------------------- detect
   procedure detect is
      l_value     varchar2(4000 char);
      l_workspace varchar2(255 char);
      l_ws_id     number;
   begin
      put_detected(co_portal_schema, co_owner, co_cat_env,
                   'Schema of the portal: the owner of the core objects (parsing schema of the core applications).');
      put_detected(co_db_name, sys_context('userenv', 'db_name'), co_cat_env, 'Name of the database.');
      put_detected(co_db_service, sys_context('userenv', 'service_name'), co_cat_env,
                   'Database service of the session that detected the values.');
      put_detected(co_db_cloud_service, sys_context('userenv', 'cloud_service'), co_cat_env,
                   'Autonomous Database workload type (OLTP, DWCS, JDCS); empty when not an Autonomous Database.');
      select max(v.version_full) into l_value from product_component_version v;
      put_detected(co_db_version, l_value, co_cat_env, 'Full database version.');
      -- the region is in v$pdbs, which the portal schema usually may not read; the robot reports it then
      begin
         execute immediate 'select max(json_value(p.cloud_identity, ''$.REGION'')) from v$pdbs p' into l_value;
         if l_value is not null then
            put_detected(co_db_region, l_value, co_cat_env, 'Oracle Cloud region of the database.');
         end if;
      exception
         when others then
            null;   -- not readable here: load_robot_config fills it from the robot (never a failure of detect)
      end;
      select max(u.default_tablespace) into l_value from user_users u;
      put_detected(co_default_tablespace, l_value, co_cat_env, 'Default tablespace of the portal schema.');

      select max(r.version_no) into l_value from apex_release r;
      put_detected(co_apex_version, l_value, co_cat_apex, 'Oracle APEX version.');
      -- the workspace of the portal application; else the only workspace of the portal schema
      select max(w.workspace_name), max(w.workspace_id)
        into l_workspace, l_ws_id
        from apex_workspace_schemas w
       where w.schema = co_owner
         and exists (select null
                       from apex_applications a
                      where a.workspace = w.workspace_name
                        and a.alias = co_alias_portal
                        and a.owner = co_owner);
      if l_workspace is null then
         select case when count(*) = 1 then max(w.workspace_name) end,
                case when count(*) = 1 then max(w.workspace_id) end
           into l_workspace, l_ws_id
           from apex_workspace_schemas w
          where w.schema = co_owner;
      end if;
      put_detected(co_workspace_name, l_workspace, co_cat_apex,
                   'APEX workspace of the portal (the workspace of the application ' || co_alias_portal || ').');
      put_detected(co_workspace_id, to_char(l_ws_id), co_cat_apex, 'Id of the APEX workspace of the portal.',
                   co_type_number);
      put_detected(co_master_app_id, to_char(app_id_of(co_alias_master, l_workspace)), co_cat_apex,
                   'Application id of ' || co_alias_master || ' (found by its alias).', co_type_number);
      put_detected(co_portal_app_id, to_char(app_id_of(co_alias_portal, l_workspace)), co_cat_apex,
                   'Application id of ' || co_alias_portal || ' (found by its alias).', co_type_number);
      put_detected(co_admin_app_id, to_char(app_id_of(co_alias_admin, l_workspace)), co_cat_apex,
                   'Application id of ' || co_alias_admin || ' (found by its alias).', co_type_number);
      put_detected(co_starter_app_id, to_char(app_id_of(co_alias_starter, l_workspace)), co_cat_apex,
                   'Application id of ' || co_alias_starter || ', the template of new applications.', co_type_number);
      -- the address is known only inside an APEX session (install and upgrade run in SQLcl and keep the last value)
      if apex_application.g_flow_id is not null then
         put_detected(co_instance_url, apex_util.host_url('SCRIPT'), co_cat_env,
                      'Address of this APEX instance, detected on Re-detect in the Admin Console.',
                      p_editable => co_yes);
      end if;
   exception
      when others then
         log_unexpected(p_routine => 'detect');
         raise;
   end detect;

   -- ---------------------------------------------------------------- robot
   procedure load_robot_config is
      l_owner  varchar2(128 char);
      l_count  pls_integer;
      l_config clob;
      l_json   json_object_t;
      l_keys   json_key_list;
      l_value  varchar2(4000 char);
   begin
      -- the robot is the schema that granted EXECUTE on its package PTL_PROVISION to the portal schema
      select max(p.owner), count(*)
        into l_owner, l_count
        from user_tab_privs_recd p
       where p.table_name = co_robot_package
         and p.privilege = 'EXECUTE';
      if l_count <> 1 then
         put_detected(co_robot_owner, null, co_cat_robot,
                      'Schema of the provisioning robot (it granted EXECUTE on ' || co_robot_package || ').');
         put_robot(co_robot_status, case when l_count = 0 then co_robot_not_installed
                                         else co_robot_error || ': ' || l_count || ' robots granted EXECUTE' end,
                   'Whether the robot answers (get_config).');
         return;
      end if;
      put_detected(co_robot_owner, l_owner, co_cat_robot,
                   'Schema of the provisioning robot (it granted EXECUTE on ' || co_robot_package || ').');
      begin
         execute immediate 'begin :c := ' || dbms_assert.enquote_name(l_owner, false) || '.'
                           || lower(co_robot_package) || '.get_config; end;'
            using out l_config;
         l_json := json_object_t.parse(l_config);
         l_keys := l_json.get_keys;
         for i in 1 .. l_keys.count loop
            l_value := substr(l_json.get_string(l_keys(i)), 1, 4000);
            if l_keys(i) = co_db_region then
               put_robot(co_db_region, l_value, 'Oracle Cloud region of the database (read by the robot).',
                         p_category => co_cat_env);
            else
               put_robot('ROBOT_' || l_keys(i), l_value, 'Limit of the robot, set by the DB administrator in '
                            || l_owner || '.PTL_ROBOT_CONFIG; read only here.',
                         case when l_keys(i) like '%\_MB' escape '\' then co_type_number else co_type_text end);
            end if;
         end loop;
         put_robot(co_robot_status, co_robot_ok, 'Whether the robot answers (get_config).');
      exception
         when others then
            put_robot(co_robot_status, substr(co_robot_error || ': ' || sqlerrm, 1, 4000),
                      'Whether the robot answers (get_config).');
      end;
   exception
      when others then
         log_unexpected(p_routine => 'load_robot_config');
         raise;
   end load_robot_config;

   function refresh_all return varchar2 is
      l_errors varchar2(4000 char);
   begin
      begin
         detect;
      exception
         when others then
            l_errors := 'detect: ' || sqlerrm;
      end;
      begin
         load_robot_config;
      exception
         when others then
            l_errors := substr(l_errors || case when l_errors is not null then '; ' end
                               || 'load_robot_config: ' || sqlerrm, 1, 4000);
      end;
      return l_errors;
   end refresh_all;

   procedure apply_app_id_base(p_base in number) is
   begin
      if p_base is null or p_base <> trunc(p_base) or p_base < 1 or p_base > 99899 then
         refuse('The application id base must be a whole number from 1 to 99899.');
      end if;
      update ptl_env_config e
         set e.config_value = to_char(p_base + 10) || '-' || to_char(p_base + 99)
       where e.config_key = co_app_id_range
         and e.source_code = co_source_default;
   exception
      when e_invalid then
         raise;
      when others then
         log_unexpected(p_routine => 'apply_app_id_base', p_context => to_char(p_base));
         raise;
   end apply_app_id_base;

   -- ---------------------------------------------------------------- Admin Console
   procedure assert_module_admin is
   begin
      if ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) <> co_yes then
         raise_application_error(co_err_not_allowed, 'Only the Module Admin can change the environment settings.');
      end if;
   end assert_module_admin;

   -- a whole number from p_low to p_high, or a refusal that names the limits (tuning keys, D-178)
   function checked_whole_number(
      p_value in varchar2,
      p_low   in pls_integer,
      p_high  in pls_integer,
      p_unit  in varchar2
   ) return varchar2 is
   begin
      if not regexp_like(p_value, '^[0-9]{1,7}$') or to_number(p_value) not between p_low and p_high then
         refuse('Enter a whole number of ' || p_unit || ' from ' || p_low || ' to ' || p_high || '.');
      end if;
      return to_char(to_number(p_value));
   end checked_whole_number;

   -- the value to store for p_key, or a refusal that says why
   function checked_value(p_key in varchar2, p_value in varchar2) return varchar2 is
      l_value  varchar2(4000 char) := trim(p_value);
      l_limit  varchar2(4000 char);
      l_low    number;
      l_high   number;
      l_count  pls_integer;
   begin
      if l_value is null then
         refuse('Enter a value.');
      end if;
      if p_key = co_app_schema_prefix then
         l_value := upper(l_value);
         if not regexp_like(l_value, co_prefix_pattern) then
            refuse('The prefix is a capital letter, up to 8 more capital letters or digits, and a closing _ '
                   || '(for example APP_).');
         end if;
         l_limit := get(co_robot_prefix, co_no);
         if l_limit is not null and l_limit <> l_value then
            refuse('The robot allows only schemas starting with ' || l_limit || '. The DB administrator changes '
                   || 'that in the robot''s own settings first.');
         end if;
      elsif p_key = co_app_schema_quota_mb then
         if not regexp_like(l_value, '^[0-9]{1,7}$') or to_number(l_value) < 1 then
            refuse('The quota is a whole number of MB, at least 1.');
         end if;
         l_limit := get(co_robot_max_quota_mb, co_no);
         if l_limit is not null and to_number(l_value) > to_number(l_limit) then
            refuse('The robot allows at most ' || l_limit || ' MB per schema.');
         end if;
      elsif p_key = co_app_id_range then
         l_low  := to_number(regexp_substr(l_value, co_range_pattern, 1, 1, null, 1));
         l_high := to_number(regexp_substr(l_value, co_range_pattern, 1, 1, null, 2));
         if l_low is null or l_high is null or l_low < 1 or l_high < l_low then
            refuse('Enter two whole numbers first-last, the lower one first.');
         end if;
         l_value := to_char(l_low) || '-' || to_char(l_high);
         -- not over the core applications
         select count(*)
           into l_count
           from ptl_env_config e
          where e.config_key in (co_master_app_id, co_portal_app_id, co_admin_app_id, co_starter_app_id)
            and regexp_like(e.config_value, '^[0-9]+$')
            and to_number(e.config_value) between l_low and l_high;
         if l_count > 0 then
            refuse('The range contains the id of a core application. Choose numbers outside them.');
         end if;
         -- not over an APEX application of the workspace that the portal does not know
         select count(*)
           into l_count
           from apex_applications x
          where x.application_id between l_low and l_high
            and x.owner = co_owner
            and not exists (select null
                              from ptl_app a
                             where a.apex_app_id = x.application_id
                                or upper(a.apex_app_alias) = upper(x.alias));
         if l_count > 0 then
            refuse('The range contains ' || l_count || ' APEX application(s) of the workspace that are not '
                   || 'registered applications. Choose numbers outside them.');
         end if;
      elsif p_key = co_health_stuck_minutes then
         l_value := checked_whole_number(l_value, 1, 1440, 'minutes');
      elsif p_key = co_provision_poll_s then
         l_value := checked_whole_number(l_value, 1, 300, 'seconds');
      elsif p_key = co_provision_grace_s then
         l_value := checked_whole_number(l_value, 10, 3600, 'seconds');
      elsif p_key = co_remove_wait_s then
         l_value := checked_whole_number(l_value, 10, 600, 'seconds');
      elsif p_key = co_remove_grace_s then
         l_value := checked_whole_number(l_value, 1, 60, 'seconds');
      elsif p_key = co_remove_check_s then
         l_value := checked_whole_number(l_value, 1, 10, 'seconds');
      elsif p_key = co_preview_delay_ms then
         l_value := checked_whole_number(l_value, 100, 5000, 'milliseconds');
      elsif p_key = co_logo_min_contrast then
         l_value := replace(l_value, ',', '.');
         if not regexp_like(l_value, '^[0-9]{1,2}(\.[0-9]{1,2})?$')
            or to_number(l_value, co_number_format, co_number_nls) not between co_contrast_low and co_contrast_high
         then
            refuse('Enter a contrast from 4.5 (WCAG AA) to 7 (WCAG AAA), for example 4.5.');
         end if;
      elsif p_key = co_logo_suggestions then
         l_value := checked_whole_number(l_value, 1, 6, 'suggestions');
      elsif p_key = co_logo_max_image_kb then
         l_value := checked_whole_number(l_value, 10, 10000, 'KB');
      elsif p_key = co_logo_sample_px then
         l_value := checked_whole_number(l_value, 32, 512, 'pixels');
      elsif p_key = co_logo_min_alpha then
         l_value := checked_whole_number(l_value, 1, 100, 'percent');
      elsif p_key = co_logo_max_colours then
         l_value := checked_whole_number(l_value, 16, 256, 'colours');
      elsif p_key = co_logo_source_colours then
         l_value := checked_whole_number(l_value, 2, 20, 'colours');
      elsif p_key = co_logo_min_chroma then
         l_value := checked_whole_number(l_value, 0, 90, 'percent');
      elsif p_key = co_logo_difference then
         l_value := checked_whole_number(l_value, 10, 90, 'degrees');
      elsif p_key = co_logo_scheme_style then
         l_value := upper(l_value);
         if not regexp_like(l_value, co_scheme_styles) then
            refuse('Enter FIDELITY, CONTENT, TONAL_SPOT or VIBRANT.');
         end if;
      elsif p_key = co_logo_contrast_level then
         l_value := replace(l_value, ',', '.');
         if not regexp_like(l_value, '^(0(\.[0-9]{1,2})?|1(\.0{1,2})?)$') then
            refuse('Enter a number from 0 (normal) to 1 (highest contrast), for example 0.5.');
         end if;
      elsif p_key = co_env_type then
         l_value := upper(l_value);
         if not regexp_like(l_value, co_env_types) then
            refuse('Enter DEV, TEST or PROD.');
         end if;
         if l_value = co_env_prod and real_admin_count = 0 then
            refuse('No ERP_ADMIN user could sign in: in PROD demo users are blocked. Give a user who is no demo user '
                   || 'the role ERP_ADMIN and a password first.');
         end if;
      elsif p_key = co_sec_hash_iterations then
         l_value := checked_whole_number(l_value, 10000, 1000000, 'iterations');
      elsif p_key = co_sec_max_failed then
         l_value := checked_whole_number(l_value, 3, 20, 'wrong passwords');
      elsif p_key = co_sec_lock_minutes then
         l_value := checked_whole_number(l_value, 1, 1440, 'minutes');
      elsif p_key = co_sec_min_length then
         l_value := checked_whole_number(l_value, 8, 64, 'characters');
      elsif p_key = co_sec_history then
         l_value := checked_whole_number(l_value, 0, 24, 'passwords');
      elsif p_key = co_sec_expiry_days then
         l_value := checked_whole_number(l_value, 0, 1095, 'days');
      elsif p_key = co_sec_signin_log_days then
         l_value := checked_whole_number(l_value, 1, 3650, 'days');
      elsif p_key = co_sec_signin_purge_rows then
         l_value := checked_whole_number(l_value, 10, 10000, 'rows');
      elsif p_key = co_sec_classes then
         l_value := replace(upper(l_value), ' ');
         if l_value <> co_none and not regexp_like(l_value, co_class_list) then
            refuse('Enter one or more of LETTER, UPPER, LOWER, DIGIT, SPECIAL separated by commas, or NONE.');
         end if;
      elsif p_key = co_sec_demo_prefix then
         l_value := upper(l_value);
         if not regexp_like(l_value, co_user_prefix_pattern) then
            refuse('Enter the first characters of the demo user names (2 to 30 capital letters, digits, _ . or -), '
                   || 'for example DEMO_, or NONE.');
         end if;
      elsif p_key = co_sample_alias_prefix then
         l_value := upper(l_value);
         if not regexp_like(l_value, co_alias_prefix_pattern) then
            refuse('The prefix is a capital letter, up to 18 more capital letters or digits, and a closing - '
                   || '(for example SAMPLE-).');
         end if;
         if l_value = co_core_prefix then
            refuse('The prefix ' || co_core_prefix || ' belongs to the core applications.');
         end if;
      elsif p_key = co_display_time_zone then
         if not regexp_like(l_value, '^[A-Za-z0-9_+:/-]{1,64}$') or is_time_zone(l_value) = co_no then
            refuse('Enter a time zone region of the database, for example Europe/London, or an offset such as +05:30.');
         end if;
      elsif p_key = co_instance_url then
         if not regexp_like(l_value, co_url_pattern) then
            -- the example is the detected address of this instance, not a literal (C-09, fix 2b-1)
            refuse('Enter a full web address without spaces, in the form of '
                   || coalesce(get(p_key => co_instance_url, p_required => 'N'), 'the detected instance URL') || '.');
         end if;
      end if;
      return l_value;
   end checked_value;

   procedure set_value(
      p_key   in varchar2,
      p_value in varchar2
   ) is
      l_key      ptl_env_config.config_key%type := upper(trim(p_key));
      l_old      ptl_env_config.config_value%type;
      l_editable ptl_env_config.is_editable%type;
      l_new      ptl_env_config.config_value%type;
   begin
      assert_module_admin;
      begin
         select e.config_value, e.is_editable
           into l_old, l_editable
           from ptl_env_config e
          where e.config_key = l_key
            for update;
      exception
         when no_data_found then
            raise_application_error(co_err_missing, 'The environment value ' || l_key || ' does not exist.');
      end;
      if l_editable <> co_yes then
         raise_application_error(co_err_not_allowed, l_key || ' is detected or comes from the robot; it cannot be '
            || 'changed here.');
      end if;
      l_new := checked_value(l_key, p_value);
      update ptl_env_config e
         set e.config_value = l_new,
             e.source_code  = co_source_admin_set
       where e.config_key = l_key;
      if l_key = co_sec_demo_prefix and is_prod = co_yes and real_admin_count = 0 then
         refuse('With this prefix no ERP_ADMIN user could sign in any more.');
      end if;
      ptl_change_pkg.log_change(
         p_table_name   => co_table_name,
         p_business_key => l_key,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'config_value',
         p_old_value    => l_old,
         p_new_value    => l_new
      );
   exception
      when e_missing or e_invalid or e_not_allowed then
         raise;
      when others then
         log_unexpected(p_routine => 'set_value', p_context => p_key);
         raise;
   end set_value;

   procedure redetect is
      l_errors varchar2(4000 char);
   begin
      assert_module_admin;
      l_errors := refresh_all;
      if l_errors is not null then
         raise_application_error(co_err_invalid, 'Re-detect finished with an error: ' || l_errors);
      end if;
   end redetect;

   procedure render_robot_status is
      l_status  ptl_env_config.config_value%type := get(co_robot_status, co_no);
      l_owner   ptl_env_config.config_value%type := get(co_robot_owner, co_no);
      l_checked ptl_env_config.detected_on%type;
      l_badge   varchar2(20 char);
      l_label   varchar2(40 char);
      l_text    varchar2(4000 char);
   begin
      select max(e.detected_on) into l_checked from ptl_env_config e where e.config_key = co_robot_status;
      if l_status = co_robot_ok then
         l_badge := 'LIVE';
         l_label := 'Robot reachable';
         l_text  := 'The provisioning robot ' || l_owner || ' is installed and answers. Its limits are listed under '
                    || 'Robot below (read only: the DB administrator changes them).';
      elsif l_status is null or l_status = co_robot_not_installed then
         l_badge := 'REGISTERED';
         l_label := 'Robot not installed';
         l_text  := 'The DB administrator runs precheck.sql, setup.sql and selftest.sql of core/database/admin_setup '
                    || 'once; then press Re-detect.';
      else
         l_badge := 'FAILED';
         l_label := 'Robot not reachable';
         l_text  := l_status;
      end if;
      htp.p('<p class="ptl-note"><span class="ptl-badge ptl-badge--' || l_badge || '">' || apex_escape.html(l_label)
            || '</span> ' || apex_escape.html(l_text)
            || case when l_checked is not null then ' <span class="ptl-muted">Checked '
                  || apex_escape.html(to_char(l_checked, 'YYYY-MM-DD HH24:MI')) || '.</span>' end
            || '</p>');
   end render_robot_status;
end ptl_env_pkg;
/

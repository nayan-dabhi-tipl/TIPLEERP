create or replace package body ptl_health_pkg is
   -- =================================================================================================
   -- ptl_health_pkg body - see the specification. Phase 6 (D-177). Read only on what it checks.
   -- =================================================================================================

   co_module_name     constant varchar2(30 char) := 'ptl_health_pkg';
   -- fix round 1 (TP1-16): the one time format of the Admin Console
   co_time_format constant varchar2(30 char) := 'YYYY-MM-DD HH24:MI';
   co_yes             constant varchar2(1 char) := 'Y';
   co_no              constant varchar2(1 char) := 'N';
   co_core_alias      constant varchar2(10 char) := 'PTL-';      -- aliases of the core applications
   co_reason_max      constant pls_integer := 1000;
   co_object_max      constant pls_integer := 255;
   co_text_max        constant pls_integer := 1000;
   co_table_known     constant varchar2(30 char) := 'ptl_health_known';
   co_column_reason   constant varchar2(30 char) := 'reason';
   co_key_separator   constant varchar2(1 char) := ':';
   -- finding types
   co_type_unregistered constant varchar2(30 char) := 'UNREGISTERED_APP';
   co_type_sample       constant varchar2(30 char) := 'SAMPLE_APP';
   co_type_missing_apex constant varchar2(30 char) := 'MISSING_APEX_APP';
   co_type_orphan       constant varchar2(30 char) := 'ORPHAN_SCHEMA';
   co_type_external     constant varchar2(30 char) := 'EXTERNAL_SCHEMA';
   co_type_schema       constant varchar2(30 char) := 'SCHEMA_PROBLEM';
   co_type_stuck        constant varchar2(30 char) := 'STUCK_PROVISIONING';
   co_type_range        constant varchar2(30 char) := 'APP_ID_RANGE';
   co_type_twice        constant varchar2(30 char) := 'APP_USED_TWICE';
   co_type_not_in_repo  constant varchar2(30 char) := 'APP_NOT_IN_REPO';
   co_type_repo_older   constant varchar2(30 char) := 'REPO_COPY_OLDER';
   -- Admin Console pages (page aliases) and items
   co_page_check      constant varchar2(30 char) := 'HEALTH-CHECK';
   co_page_known      constant varchar2(30 char) := 'HEALTH-KNOWN';
   co_page_register   constant varchar2(30 char) := 'REGISTER-APP';
   co_page_app        constant varchar2(30 char) := 'APPLICATION';
   co_items_register  constant varchar2(60 char) := 'P32_APEX_MODE,P32_LINK_ALIAS';
   co_item_app        constant varchar2(30 char) := 'P31_APP_CODE';
   co_item_finding    constant varchar2(30 char) := 'P89_FINDING_ID';
   co_cache_register  constant varchar2(10 char) := '32';
   co_cache_app       constant varchar2(10 char) := '31';
   co_cache_known     constant varchar2(10 char) := '89';

   g_run_id  ptl_health_run.id%type;
   g_seq     pls_integer;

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
         raise_application_error(co_err_not_allowed, 'Only the Module Admin can run the health check.');
      end if;
   end assert_module_admin;

   function esc(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html(p_text);
   end esc;

   -- an application that never went live gets the application page (Retry setup / Remove), any other Mark as known
   function app_action(p_status in varchar2) return varchar2 is
   begin
      return case
                when p_status in (ptl_registry_pkg.co_status_registered, ptl_registry_pkg.co_status_provisioning,
                                  ptl_registry_pkg.co_status_setup, ptl_registry_pkg.co_status_failed)
                then co_action_open
                else co_action_mark
             end;
   end app_action;

   procedure add_finding(
      p_type         in varchar2,
      p_severity     in varchar2,
      p_object       in varchar2,
      p_explanation  in varchar2,
      p_action       in varchar2,
      p_action_value in varchar2 default null
   ) is
      l_object varchar2(255 char) := substr(p_object, 1, co_object_max);
   begin
      g_seq := g_seq + 1;
      insert into ptl_health_finding (
         run_id, finding_key, finding_type, severity_code, object_name, explanation, action_code, action_value,
         display_seq
      ) values (
         g_run_id, p_type || co_key_separator || l_object, p_type, p_severity, l_object,
         substr(p_explanation, 1, co_text_max), p_action, p_action_value, g_seq
      );
   exception
      when dup_val_on_index then
         null;   -- the same finding twice in one run (two checks reach one object): it is shown once
   end add_finding;

   -- ---------------------------------------------------------------- the checks
   -- a. APEX applications of the workspace that no application row uses (core applications left out)
   procedure check_unregistered(p_workspace in varchar2) is
      l_sample varchar2(60 char) := ptl_env_pkg.get(ptl_env_pkg.co_sample_alias_prefix);
   begin
      for r in (
         select x.application_id, upper(x.alias) as apex_alias, x.application_name
           from apex_applications x
          where x.workspace = p_workspace
            and x.application_id not in (
                   ptl_env_pkg.get_number(ptl_env_pkg.co_master_app_id),
                   ptl_env_pkg.get_number(ptl_env_pkg.co_portal_app_id),
                   ptl_env_pkg.get_number(ptl_env_pkg.co_admin_app_id),
                   ptl_env_pkg.get_number(ptl_env_pkg.co_starter_app_id))
            and coalesce(upper(x.alias), '-') not like co_core_alias || '%'
            and not exists (select 1
                              from ptl_app a
                             where a.apex_app_alias = upper(x.alias)
                                or a.apex_app_id = x.application_id)
          order by x.application_id
      ) loop
         if r.apex_alias like l_sample || '%' then
            add_finding(co_type_sample, co_sev_info, coalesce(r.apex_alias, to_char(r.application_id)),
               'Sample application ' || r.application_id || ' (' || r.application_name || ') of the repository is '
               || 'installed but not registered. Register / link it if it should show in the portal.',
               co_action_register, r.apex_alias);
         elsif r.apex_alias is null then
            add_finding(co_type_unregistered, co_sev_warning, to_char(r.application_id),
               'APEX application ' || r.application_id || ' (' || r.application_name || ') has no alias, so it '
               || 'cannot be linked. Give it an alias in App Builder, then run the check again.', co_action_mark);
         else
            add_finding(co_type_unregistered, co_sev_warning, r.apex_alias,
               'APEX application ' || r.application_id || ' (' || r.application_name || ') is in the workspace '
               || 'but not registered in the portal, so no user can reach it from the portal.',
               co_action_register, r.apex_alias);
         end if;
      end loop;
   end check_unregistered;

   -- b. a registered application whose APEX application is missing (not REGISTERED / FAILED: they have none yet)
   procedure check_missing_apex(p_workspace in varchar2) is
   begin
      for r in (
         select a.app_code, a.app_name, a.apex_app_alias, a.status_code
           from ptl_app a
          where a.status_code in (ptl_registry_pkg.co_status_setup, ptl_registry_pkg.co_status_live)
            and not exists (select 1
                              from apex_applications x
                             where x.workspace = p_workspace
                               and (upper(x.alias) = a.apex_app_alias or x.application_id = a.apex_app_id))
          order by a.app_code
      ) loop
         if r.status_code = ptl_registry_pkg.co_status_setup then
            add_finding(co_type_missing_apex, co_sev_error, r.app_code,
               'Application ' || r.app_name || ' is in set-up but its APEX application '
               || coalesce(r.apex_app_alias, '-') || ' does not exist. Open the application to retry or remove it.',
               co_action_open, r.app_code);
         else
            add_finding(co_type_missing_apex, co_sev_warning, r.app_code,
               'Application ' || r.app_name || ' is live but its APEX application '
               || coalesce(r.apex_app_alias, '-') || ' does not exist; its users see Coming soon.',
               co_action_mark);
         end if;
      end loop;
   end check_missing_apex;

   -- c. schemas with APP_SCHEMA_PREFIX that no application uses
   procedure check_schemas(p_prefix in varchar2) is
   begin
      for r in (
         select u.username
           from all_users u
          where substr(u.username, 1, length(p_prefix)) = p_prefix
            and not exists (select 1 from ptl_app a where a.schema_name = u.username)
          order by u.username
      ) loop
         if ptl_registry_pkg.made_by_portal(r.username) = co_yes then
            add_finding(co_type_orphan, co_sev_warning, r.username,
               'Robot schema without application: the portal created schema ' || r.username
               || ', but no application uses it now.', co_action_mark);
         else
            add_finding(co_type_external, co_sev_info, r.username,
               'External - not managed by the portal. Schema ' || r.username || ' has the application prefix but '
               || 'was not created by the portal; the portal never changes, grants to, uses or removes it.',
               co_action_mark);
         end if;
      end loop;
   end check_schemas;

   -- d. problems of a schema the portal made for an application in set-up, live or disabled
   procedure check_own_schemas is
      l_info    clob;
      l_json    json_object_t;
      l_problem varchar2(1000 char);
      l_count   pls_integer;
      l_robot   boolean := ptl_env_pkg.get(ptl_env_pkg.co_robot_status, p_required => co_no) = ptl_env_pkg.co_robot_ok;

      procedure add_problem(p_text in varchar2) is
      begin
         l_problem := l_problem || case when l_problem is not null then '; ' end || p_text;
      end add_problem;
   begin
      for r in (
         select a.app_code, a.app_name, a.schema_name, a.status_code
           from ptl_app a
          where a.schema_name is not null
            and a.status_code in (ptl_registry_pkg.co_status_setup, ptl_registry_pkg.co_status_live,
                                  ptl_registry_pkg.co_status_disabled)
          order by a.app_code
      ) loop
         if ptl_registry_pkg.made_by_portal(r.schema_name) = co_yes then
            l_problem := null;
            select count(*) into l_count from all_users u where u.username = r.schema_name;
            if l_count = 0 then
               add_problem('the schema does not exist');
            else
               if l_robot then
                  begin
                     l_info := ptl_app_install_pkg.schema_info(p_schema => r.schema_name);
                     l_json := json_object_t.parse(l_info);
                     if not coalesce(l_json.get_boolean('inWorkspace'), false) then
                        add_problem('the schema is not in the workspace');
                     end if;
                     if not coalesce(l_json.get_boolean('proxyOk'), false) then
                        add_problem('the proxy grant is missing');
                     end if;
                  exception
                     when others then
                        -- the robot's answer is logged by ptl_app_install_pkg; the check goes on (read only)
                        add_problem('the schema could not be checked (' || substr(sqlerrm, 1, 200) || ')');
                  end;
               else
                  add_problem('the schema robot is not reachable, so the workspace and the proxy were not checked');
               end if;
               select count(*)
                 into l_count
                 from ptl_app_schema_object o
                where o.is_active = co_yes
                  and not exists (select 1
                                    from user_tab_privs_made p
                                   where p.grantee = r.schema_name
                                     and p.table_name = o.object_name
                                     and p.privilege = o.privilege_code);
               if l_count > 0 then
                  add_problem(l_count || ' grant(s) of the portal objects missing');
               end if;
               select count(*)
                 into l_count
                 from ptl_app_schema_object o
                where o.is_active = co_yes
                  and not exists (select 1
                                    from all_synonyms s
                                   where s.owner = r.schema_name
                                     and s.synonym_name = o.object_name);
               if l_count > 0 then
                  add_problem(l_count || ' synonym(s) of the portal objects missing');
               end if;
            end if;
            if l_problem is not null then
               add_finding(co_type_schema, co_sev_error, r.app_code,
                  'Application ' || r.app_name || ', schema ' || r.schema_name || ': ' || l_problem || '.',
                  app_action(r.status_code), r.app_code);
            end if;
         end if;
      end loop;
   end check_own_schemas;

   -- e. provisioning that stopped: no job for co_stuck_minutes
   procedure check_stuck is
      l_minutes pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_health_stuck_minutes);
   begin
      for r in (
         select a.app_code, a.app_name, a.status_message
           from ptl_app a
          where a.status_code = ptl_registry_pkg.co_status_provisioning
            and a.updated_at < systimestamp - numtodsinterval(l_minutes, 'MINUTE')
          order by a.app_code
      ) loop
         if ptl_registry_pkg.provision_running(r.app_code) = co_no then
            add_finding(co_type_stuck, co_sev_error, r.app_code,
               'Application ' || r.app_name || ' is in Provisioning without a running job for more than '
               || l_minutes || ' minutes (last step: ' || coalesce(r.status_message, '-') || ').',
               co_action_open, r.app_code);
         end if;
      end loop;
   end check_stuck;

   -- f. App ID outside APP_ID_RANGE, or one APEX application used by two applications
   procedure check_app_ids(p_workspace in varchar2) is
      l_low  number := ptl_env_pkg.get_range_part(ptl_env_pkg.co_app_id_range, 1);
      l_high number := ptl_env_pkg.get_range_part(ptl_env_pkg.co_app_id_range, 2);
   begin
      for r in (
         select a.app_code, a.app_name, a.status_code,
                coalesce((select max(x.application_id)
                            from apex_applications x
                           where x.workspace = p_workspace
                             and upper(x.alias) = a.apex_app_alias), a.apex_app_id) as app_id
           from ptl_app a
          where a.status_code <> ptl_registry_pkg.co_status_archived
          order by a.app_code
      ) loop
         if r.app_id is not null and r.app_id not between l_low and l_high then
            add_finding(co_type_range, co_sev_warning, r.app_code,
               'Application ' || r.app_name || ' uses App ID ' || r.app_id || ', outside the range ' || l_low
               || '-' || l_high || ' of this environment.', app_action(r.status_code), r.app_code);
         end if;
      end loop;
      for r in (
         select d.app_ref, listagg(d.app_code, ', ') within group (order by d.app_code) as app_codes
           from (select a.app_code,
                        coalesce(to_char((select max(x.application_id)
                                            from apex_applications x
                                           where x.workspace = p_workspace
                                             and upper(x.alias) = a.apex_app_alias)),
                                 to_char(a.apex_app_id), a.apex_app_alias) as app_ref
                   from ptl_app a
                  where a.status_code <> ptl_registry_pkg.co_status_archived
                    and (a.apex_app_alias is not null or a.apex_app_id is not null)) d
          group by d.app_ref
         having count(*) > 1
          order by d.app_ref
      ) loop
         add_finding(co_type_twice, co_sev_error, r.app_ref,
            'APEX application ' || r.app_ref || ' is used by more than one application: ' || r.app_codes
            || '. Each application needs its own APEX application.', co_action_mark);
      end loop;
   end check_app_ids;

   -- g. Phase 7B (D-180): a live application whose source is only in this database, and a repository copy that is
   --    older than the application
   procedure check_source is
      l_changed date;
      l_pulled  date;
   begin
      for r in (
         select a.app_code, a.app_name, a.apex_app_id, a.source_code, a.status_code, a.last_pulled_on, a.repo_path
           from ptl_app a
          where (a.source_code = ptl_registry_pkg.co_source_portal
                 and a.status_code = ptl_registry_pkg.co_status_live)
             or (a.source_code = ptl_registry_pkg.co_source_repo
                 and a.last_pulled_on is not null
                 and a.status_code <> ptl_registry_pkg.co_status_archived)
          order by a.app_code
      ) loop
         if r.source_code = ptl_registry_pkg.co_source_portal then
            add_finding(co_type_not_in_repo, co_sev_warning, r.app_code,
               'Application ' || r.app_name || ' is live, but its source is only in this database. A developer '
               || 'copies it into the repository with: python3 core/tools/pull_app.py ' || r.app_code,
               co_action_mark);
         else
            l_changed := ptl_app_install_pkg.developer_change(p_app_id => r.apex_app_id);
            -- APEX dates are in the time zone of the database server, like sysdate
            l_pulled := cast(r.last_pulled_on at time zone to_char(systimestamp, 'TZR') as date);
            if l_changed > l_pulled then
               add_finding(co_type_repo_older, co_sev_info, r.app_code,
                  'Application ' || r.app_name || ' was changed in App Builder after it was last pulled into '
                  || r.repo_path || '. Pull it again before the next import from the repository overwrites the '
                  || 'change: python3 core/tools/pull_app.py ' || r.app_code, co_action_mark);
            end if;
         end if;
      end loop;
   end check_source;

   -- ---------------------------------------------------------------- run
   procedure run_check is
      l_start     timestamp with local time zone := systimestamp;
      l_workspace varchar2(255 char);
      l_prefix    varchar2(128 char);
      l_errors    pls_integer;
      l_warnings  pls_integer;
      l_infos     pls_integer;
      l_known     pls_integer;
      l_elapsed   interval day to second;
   begin
      assert_module_admin;
      l_workspace := ptl_env_pkg.get(ptl_env_pkg.co_workspace_name);
      l_prefix    := upper(ptl_env_pkg.get(ptl_env_pkg.co_app_schema_prefix));
      delete from ptl_health_finding;
      insert into ptl_health_run (
         run_on, run_by, error_count, warning_count, info_count, known_count, duration_ms
      ) values (
         l_start, ptl_session_pkg.get_user_name, 0, 0, 0, 0, 0
      ) returning id into g_run_id;
      g_seq := 0;

      check_unregistered(l_workspace);
      check_missing_apex(l_workspace);
      check_schemas(l_prefix);
      check_own_schemas;
      check_stuck;
      check_app_ids(l_workspace);
      check_source;

      select coalesce(sum(case when k.finding_key is null and f.severity_code = co_sev_error then 1 end), 0),
             coalesce(sum(case when k.finding_key is null and f.severity_code = co_sev_warning then 1 end), 0),
             coalesce(sum(case when k.finding_key is null and f.severity_code = co_sev_info then 1 end), 0),
             coalesce(sum(case when k.finding_key is not null then 1 end), 0)
        into l_errors, l_warnings, l_infos, l_known
        from ptl_health_finding f
        left join ptl_health_known k
          on k.finding_key = f.finding_key
       where f.run_id = g_run_id;
      l_elapsed := systimestamp - l_start;
      update ptl_health_run r
         set r.error_count   = l_errors,
             r.warning_count = l_warnings,
             r.info_count    = l_infos,
             r.known_count   = l_known,
             r.duration_ms   = round((extract(minute from l_elapsed) * 60 + extract(second from l_elapsed)) * 1000)
       where r.id = g_run_id;
   exception
      when e_not_allowed then
         raise;
      when others then
         log_unexpected(p_routine => 'run_check');
         raise;
   end run_check;

   -- ---------------------------------------------------------------- known findings
   function finding_key_of(p_finding_id in ptl_health_finding.id%type) return ptl_health_finding.finding_key%type is
      l_key ptl_health_finding.finding_key%type;
   begin
      select f.finding_key into l_key from ptl_health_finding f where f.id = p_finding_id;
      return l_key;
   exception
      when no_data_found then
         refuse('This finding is no longer in the latest run. Run the check again.');
   end finding_key_of;

   procedure mark_known(
      p_finding_id in ptl_health_finding.id%type,
      p_reason     in ptl_health_known.reason%type
   ) is
      l_key    ptl_health_finding.finding_key%type;
      l_reason varchar2(4000 char) := trim(p_reason);
      l_old    ptl_health_known.reason%type;
   begin
      assert_module_admin;
      if l_reason is null then
         refuse('Give the reason why this finding is known.');
      elsif length(l_reason) > co_reason_max then
         refuse('The reason may have at most ' || co_reason_max || ' characters.');
      end if;
      l_key := finding_key_of(p_finding_id);
      begin
         select k.reason into l_old from ptl_health_known k where k.finding_key = l_key;
         update ptl_health_known k
            set k.reason    = l_reason,
                k.marked_by = ptl_session_pkg.get_user_name,
                k.marked_on = systimestamp
          where k.finding_key = l_key;
         ptl_change_pkg.log_change(
            p_table_name   => co_table_known,
            p_business_key => l_key,
            p_action_code  => ptl_change_pkg.co_action_update,
            p_column_name  => co_column_reason,
            p_old_value    => l_old,
            p_new_value    => l_reason
         );
      exception
         when no_data_found then
            insert into ptl_health_known (finding_key, reason, marked_by, marked_on)
            values (l_key, l_reason, ptl_session_pkg.get_user_name, systimestamp);
            ptl_change_pkg.log_change(
               p_table_name   => co_table_known,
               p_business_key => l_key,
               p_action_code  => ptl_change_pkg.co_action_create,
               p_column_name  => co_column_reason,
               p_new_value    => l_reason
            );
      end;
   exception
      when e_not_allowed or e_invalid_value then
         raise;
      when others then
         log_unexpected(p_routine => 'mark_known', p_context => to_char(p_finding_id));
         raise;
   end mark_known;

   procedure unmark_known(p_finding_id in ptl_health_finding.id%type) is
      l_key ptl_health_finding.finding_key%type;
      l_old ptl_health_known.reason%type;
   begin
      assert_module_admin;
      l_key := finding_key_of(p_finding_id);
      delete from ptl_health_known k
       where k.finding_key = l_key
      returning k.reason into l_old;
      if sql%rowcount > 0 then
         ptl_change_pkg.log_change(
            p_table_name   => co_table_known,
            p_business_key => l_key,
            p_action_code  => ptl_change_pkg.co_action_delete,
            p_column_name  => co_column_reason,
            p_old_value    => l_old
         );
      end if;
   exception
      when e_not_allowed or e_invalid_value then
         raise;
      when others then
         log_unexpected(p_routine => 'unmark_known', p_context => to_char(p_finding_id));
         raise;
   end unmark_known;

   -- ---------------------------------------------------------------- labels
   function type_label(p_finding_type in varchar2) return varchar2 deterministic is
   begin
      return case p_finding_type
                when co_type_unregistered then 'Unregistered APEX application'
                when co_type_sample       then 'Sample application'
                when co_type_missing_apex then 'APEX application missing'
                when co_type_orphan       then 'Robot schema without application'
                when co_type_external     then 'External schema'
                when co_type_schema       then 'Schema problem'
                when co_type_stuck        then 'Provisioning stopped'
                when co_type_range        then 'App ID outside the range'
                when co_type_twice        then 'APEX application used twice'
                when co_type_not_in_repo  then 'LIVE app not in repo'
                when co_type_repo_older   then 'Repo copy older than the app'
                else p_finding_type
             end;
   end type_label;

   function severity_label(p_severity_code in varchar2) return varchar2 deterministic is
   begin
      return case p_severity_code
                when co_sev_error   then 'Error'
                when co_sev_warning then 'Warning'
                when co_sev_info    then 'Info'
                when co_sev_known   then 'Known'
                else p_severity_code
             end;
   end severity_label;

   function badge_code(p_severity_code in varchar2, p_known in varchar2) return varchar2 deterministic is
   begin
      return case when p_known = co_yes then co_sev_known else p_severity_code end;
   end badge_code;

   function severity_seq(p_severity_code in varchar2, p_known in varchar2) return pls_integer deterministic is
   begin
      return case
                when p_known = co_yes then 4
                when p_severity_code = co_sev_error then 1
                when p_severity_code = co_sev_warning then 2
                else 3
             end;
   end severity_seq;

   function finding_known(p_finding_id in ptl_health_finding.id%type) return varchar2 is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_health_finding f
        join ptl_health_known k
          on k.finding_key = f.finding_key
       where f.id = p_finding_id;
      return case when l_count > 0 then co_yes else co_no end;
   end finding_known;

   function known_reason(p_finding_id in ptl_health_finding.id%type) return ptl_health_known.reason%type is
      l_reason ptl_health_known.reason%type;
   begin
      select max(k.reason)
        into l_reason
        from ptl_health_finding f
        join ptl_health_known k
          on k.finding_key = f.finding_key
       where f.id = p_finding_id;
      return l_reason;
   end known_reason;

   -- ---------------------------------------------------------------- markup
   procedure counts(
      p_errors   out pls_integer,
      p_warnings out pls_integer,
      p_infos    out pls_integer,
      p_known    out pls_integer
   ) is
   begin
      select coalesce(sum(case when k.finding_key is null and f.severity_code = co_sev_error then 1 end), 0),
             coalesce(sum(case when k.finding_key is null and f.severity_code = co_sev_warning then 1 end), 0),
             coalesce(sum(case when k.finding_key is null and f.severity_code = co_sev_info then 1 end), 0),
             coalesce(sum(case when k.finding_key is not null then 1 end), 0)
        into p_errors, p_warnings, p_infos, p_known
        from ptl_health_finding f
        left join ptl_health_known k
          on k.finding_key = f.finding_key;
   end counts;

   function badge(p_code in varchar2, p_count in pls_integer) return varchar2 is
   begin
      return '<li class="ptl-health-count"><span class="ptl-badge ptl-badge--' || esc(p_code) || '">'
             || esc(severity_label(p_code)) || '</span><span class="ptl-health-num">' || p_count || '</span></li>';
   end badge;

   procedure render_summary is
      l_errors   pls_integer;
      l_warnings pls_integer;
      l_infos    pls_integer;
      l_known    pls_integer;
      l_run_on   ptl_health_run.run_on%type;
      l_run_by   ptl_health_run.run_by%type;
   begin
      begin
         select r.run_on, r.run_by
           into l_run_on, l_run_by
           from ptl_health_run r
          order by r.run_on desc
          fetch first 1 row only;
      exception
         when no_data_found then
            l_run_on := null;
      end;
      if l_run_on is null then
         htp.p('<p class="ptl-note">' || esc('The check has not run yet. Run check looks at the applications, '
               || 'their APEX applications, schemas and App IDs; it changes nothing.') || '</p>');
         return;
      end if;
      counts(l_errors, l_warnings, l_infos, l_known);
      htp.p('<ul class="ptl-health-summary" aria-label="' || esc('Findings of the last run') || '">'
            || badge(co_sev_error, l_errors) || badge(co_sev_warning, l_warnings) || badge(co_sev_info, l_infos)
            || badge(co_sev_known, l_known) || '</ul>');
      htp.p('<p class="ptl-health-when">' || esc('Last run ' || to_char(l_run_on, co_time_format)
            || ' by ' || l_run_by || '. The check changes nothing; Run check shows the current state.') || '</p>');
   exception
      when others then
         log_unexpected(p_routine => 'render_summary');
         raise;
   end render_summary;

   procedure render_overview_tile is
      l_errors   pls_integer;
      l_warnings pls_integer;
      l_infos    pls_integer;
      l_known    pls_integer;
      l_runs     pls_integer;
      l_text     varchar2(200 char);
   begin
      select count(*) into l_runs from ptl_health_run r;
      if l_runs = 0 then
         l_text := 'Health: not checked yet';
      else
         counts(l_errors, l_warnings, l_infos, l_known);
         l_text := 'Health: ' || l_errors || case when l_errors = 1 then ' error, ' else ' errors, ' end
                   || l_warnings || case when l_warnings = 1 then ' warning' else ' warnings' end;
      end if;
      htp.p('<a class="ptl-health-tile' || case when l_errors > 0 then ' ptl-health-tile--bad'
                                                 when l_warnings > 0 then ' ptl-health-tile--warn' end
            || '" href="' || esc(apex_page.get_url(p_page => co_page_check)) || '">'
            || '<span class="fa fa-heartbeat" aria-hidden="true"></span><span>' || esc(l_text) || '</span></a>');
   exception
      when others then
         log_unexpected(p_routine => 'render_overview_tile');
         raise;
   end render_overview_tile;

   function link(p_url in varchar2, p_text in varchar2, p_icon in varchar2) return varchar2 is
   begin
      return '<a class="ptl-health-action" href="' || esc(p_url) || '"><span class="fa ' || p_icon
             || '" aria-hidden="true"></span>' || esc(p_text) || '</a>';
   end link;

   function action_html(
      p_finding_id   in ptl_health_finding.id%type,
      p_action_code  in varchar2,
      p_action_value in varchar2,
      p_known        in varchar2
   ) return varchar2 is
      l_html varchar2(4000 char);
   begin
      if p_action_code = co_action_register and p_action_value is not null then
         l_html := link(apex_page.get_url(p_page => co_page_register, p_clear_cache => co_cache_register,
                                          p_items => co_items_register,
                                          p_values => ptl_registry_pkg.co_apex_link || ',' || p_action_value),
                        'Register / link', 'fa-link') || ' ';
      elsif p_action_code = co_action_open and p_action_value is not null then
         l_html := link(apex_page.get_url(p_page => co_page_app, p_clear_cache => co_cache_app,
                                          p_items => co_item_app, p_values => p_action_value),
                        'Open application', 'fa-external-link') || ' ';
      end if;
      return l_html
             || link(apex_page.get_url(p_page => co_page_known, p_clear_cache => co_cache_known,
                                       p_items => co_item_finding, p_values => to_char(p_finding_id)),
                     case when p_known = co_yes then 'Known - change' else 'Mark as known' end,
                     case when p_known = co_yes then 'fa-check-circle-o' else 'fa-flag-o' end);
   end action_html;

   procedure render_finding(p_finding_id in ptl_health_finding.id%type) is
   begin
      for r in (
         select f.finding_type, f.severity_code, f.object_name, f.explanation, k.reason, k.marked_by, k.marked_on
           from ptl_health_finding f
           left join ptl_health_known k
             on k.finding_key = f.finding_key
          where f.id = p_finding_id
      ) loop
         htp.p('<div class="ptl-status-head"><span class="ptl-badge ptl-badge--'
               || esc(case when r.reason is not null then co_sev_known else r.severity_code end) || '">'
               || esc(case when r.reason is not null then severity_label(co_sev_known)
                           else severity_label(r.severity_code) end)
               || '</span><strong>' || esc(type_label(r.finding_type)) || ': ' || esc(r.object_name)
               || '</strong></div>');
         htp.p('<p>' || esc(r.explanation) || '</p>');
         if r.reason is not null then
            htp.p('<p class="ptl-note">' || esc('Marked as known by ' || r.marked_by || ' on '
                  || to_char(r.marked_on, co_time_format) || ': ' || r.reason) || '</p>');
         end if;
         return;
      end loop;
      htp.p('<p class="ptl-note">' || esc('This finding is no longer in the latest run. Run the check again.')
            || '</p>');
   exception
      when others then
         log_unexpected(p_routine => 'render_finding', p_context => to_char(p_finding_id));
         raise;
   end render_finding;

end ptl_health_pkg;
/

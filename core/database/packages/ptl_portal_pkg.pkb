create or replace package body ptl_portal_pkg is

   co_module_name constant varchar2(30 char) := 'ptl_portal_pkg';

   -- configuration parameter codes (values live in ptl_config_param)
   co_param_recent_count     constant ptl_config_param.param_code%type := 'RECENT_PAGE_COUNT';
   co_param_most_used_count  constant ptl_config_param.param_code%type := 'MOST_USED_APP_COUNT';
   co_param_most_used_days   constant ptl_config_param.param_code%type := 'MOST_USED_DAYS';
   co_param_retention_days   constant ptl_config_param.param_code%type := 'ACTIVITY_LOG_RETENTION_DAYS';
   co_param_default_position constant ptl_config_param.param_code%type := 'DEFAULT_MENU_POSITION';
   co_param_default_display  constant ptl_config_param.param_code%type := 'DEFAULT_MENU_DISPLAY';
   co_scope_all              constant varchar2(4 char) := 'ALL';
   co_scope_app              constant varchar2(4 char) := 'APP';
   co_scope_none             constant varchar2(4 char) := 'NONE';
   co_param_company_name     constant ptl_config_param.param_code%type := 'COMPANY_NAME';
   co_param_company_short    constant ptl_config_param.param_code%type := 'COMPANY_SHORT_NAME';
   co_param_single_icon      constant ptl_config_param.param_code%type := 'APP_ICON_SINGLE_COLOUR';

   -- header html building blocks (class names are styled by ptl-theme.css)
   co_html_brand_open  constant varchar2(40 char)  := '<span class="ptl-brand">';
   co_html_brand_close constant varchar2(10 char)  := '</span>';
   co_html_logo_open   constant varchar2(40 char)  := '<img class="ptl-brand-logo" src="';
   co_html_logo_alt    constant varchar2(10 char)  := '" alt="';
   co_html_logo_close  constant varchar2(10 char)  := '">';
   co_html_badge_open  constant varchar2(40 char)  := '<span class="ptl-brand-badge">';
   co_html_name_open   constant varchar2(40 char)  := '<span class="ptl-brand-name">';
   co_url_scheme_regex constant varchar2(40 char)  := '^[a-z][a-z0-9+.-]*:';
   co_url_http_regex   constant varchar2(40 char)  := '^https?:';

   -- http headers of a served brand asset
   co_hdr_content_length constant varchar2(30 char)  := 'Content-Length: ';
   co_hdr_cache_control  constant varchar2(60 char)  := 'Cache-Control: no-cache';
   co_hdr_nosniff        constant varchar2(60 char)  := 'X-Content-Type-Options: nosniff';
   co_hdr_csp            constant varchar2(120 char) := 'Content-Security-Policy: default-src ''none''; sandbox';
   co_mime_css           constant varchar2(20 char)  := 'text/css';
   co_charset_utf8       constant varchar2(10 char)  := 'utf-8';

   -- fixed technical values
   co_empty_array   constant varchar2(2 char)  := '[]';
   co_css_open      constant varchar2(10 char) := ':root{';
   co_css_close     constant varchar2(1 char)  := '}';
   co_interval_day  constant varchar2(3 char)  := 'DAY';
   co_iso_timestamp constant varchar2(30 char) := 'YYYY-MM-DD"T"HH24:MI:SS"Z"';

   -- -------------------------------------------------------------------------------------------------
   -- private helpers
   -- -------------------------------------------------------------------------------------------------

   procedure log_unexpected(
      p_routine in varchar2,
      p_context in varchar2 default null
   ) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   function get_user_id(p_user_name in ptl_user.user_name%type) return ptl_user.id%type is
      l_user_id ptl_user.id%type;
   begin
      select u.id
        into l_user_id
        from ptl_user u
       where u.user_name = upper(p_user_name)
         and u.is_active = co_yes;
      return l_user_id;
   exception
      when no_data_found then
         raise_application_error(co_err_user_not_found, 'Portal user ' || p_user_name || ' not found or inactive.');
   end get_user_id;

   function get_app_id(p_app_code in ptl_app.app_code%type) return ptl_app.id%type is
      l_app_id ptl_app.id%type;
   begin
      select a.id
        into l_app_id
        from ptl_app a
       where a.app_code = p_app_code
         and a.is_active = co_yes;
      return l_app_id;
   exception
      when no_data_found then
         raise_application_error(co_err_app_not_found, 'Application ' || p_app_code || ' not found or inactive.');
   end get_app_id;

   function get_menu_id(
      p_app_id    in ptl_app.id%type,
      p_menu_code in ptl_menu.menu_code%type
   ) return ptl_menu.id%type is
      l_menu_id ptl_menu.id%type;
   begin
      if p_menu_code is null then
         return null;
      end if;
      select m.id
        into l_menu_id
        from ptl_menu m
       where m.app_id = p_app_id
         and m.menu_code = p_menu_code;
      return l_menu_id;
   exception
      when no_data_found then
         -- a page without a menu entry is still logged, just without the menu link
         return null;
   end get_menu_id;

   -- menu of the application that opens the given page; null when the page is in no menu (or in more than one)
   function get_menu_id_by_alias(
      p_app_id     in ptl_app.id%type,
      p_page_alias in ptl_menu.apex_page_alias%type
   ) return ptl_menu.id%type is
      l_menu_id ptl_menu.id%type;
   begin
      select m.id
        into l_menu_id
        from ptl_menu m
       where m.app_id = p_app_id
         and m.apex_page_alias = upper(p_page_alias)
         and m.is_active = co_yes;
      return l_menu_id;
   exception
      when no_data_found or too_many_rows then
         return null;
   end get_menu_id_by_alias;

   -- -------------------------------------------------------------------------------------------------
   -- access
   -- -------------------------------------------------------------------------------------------------

   function has_app_access(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return varchar2 is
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
                     join ptl_role_app ra
                       on ra.role_id = r.id
                     join ptl_app a
                       on a.id = ra.app_id
                    where u.user_name = upper(p_user_name)
                      and u.is_active = co_yes
                      and r.is_active = co_yes
                      and a.app_code = p_app_code
                      and a.is_active = co_yes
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

   function is_active_user(p_user_name in ptl_user.user_name%type) return varchar2 is
      l_result varchar2(1 char);
   begin
      select case
                when exists (
                   select null
                     from ptl_user u
                    where u.user_name = upper(p_user_name)
                      and u.is_active = co_yes
                ) then co_yes
                else co_no
             end
        into l_result
        from dual;
      return l_result;
   exception
      when others then
         log_unexpected(p_routine => 'is_active_user', p_context => p_user_name);
         raise;
   end is_active_user;

   function is_admin(p_user_name in ptl_user.user_name%type) return varchar2 is
      l_result varchar2(1 char);
   begin
      select case
                when exists (
                   select null
                     from ptl_user u
                     join ptl_user_role ur on ur.user_id = u.id
                     join ptl_role r on r.id = ur.role_id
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
         log_unexpected(p_routine => 'is_admin', p_context => p_user_name);
         raise;
   end is_admin;

   function ensure_admin(
      p_user_name in ptl_user.user_name%type,
      p_full_name in ptl_user.full_name%type default null
   ) return varchar2 is
      l_user_name ptl_user.user_name%type := upper(trim(p_user_name));
      l_role_id   ptl_role.id%type;
      l_user_id   ptl_user.id%type;
      l_holders   pls_integer;
   begin
      if l_user_name is null then
         raise_application_error(co_err_user_name_required, 'ensure_admin: the user name is required');
      end if;
      begin
         select r.id
           into l_role_id
           from ptl_role r
          where r.role_code = co_role_admin;
      exception
         when no_data_found then
            raise_application_error(co_err_role_not_found, 'ensure_admin: role ' || co_role_admin || ' does not exist');
      end;
      select count(*)
        into l_holders
        from ptl_user_role ur
       where ur.role_id = l_role_id;
      if l_holders > 0 then
         return co_no;
      end if;
      begin
         select u.id
           into l_user_id
           from ptl_user u
          where u.user_name = l_user_name;
      exception
         when no_data_found then
            insert into ptl_user (user_name, full_name, is_active, must_change_password)
            values (l_user_name, coalesce(trim(p_full_name), l_user_name), co_yes, co_yes)
            returning id into l_user_id;
      end;
      insert into ptl_user_role (user_id, role_id)
      values (l_user_id, l_role_id);
      return co_yes;
   exception
      when e_user_name_required or e_role_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'ensure_admin', p_context => l_user_name);
         raise;
   end ensure_admin;

   -- -------------------------------------------------------------------------------------------------
   -- landing page data
   -- -------------------------------------------------------------------------------------------------

   function get_user_profile_json(p_user_name in ptl_user.user_name%type) return clob is
      l_json clob;
   begin
      select json_object(
                'userName'    value u.user_name,
                'fullName'    value u.full_name,
                'designation' value u.designation,
                'unit'        value u.unit_name,
                'email'       value u.email,
                'initials'    value upper(
                                       substr(u.full_name, 1, 1)
                                       || case
                                             when instr(u.full_name, ' ', -1) > 0
                                             then substr(u.full_name, instr(u.full_name, ' ', -1) + 1, 1)
                                          end
                                    )
                returning clob
             )
        into l_json
        from ptl_user u
       where u.user_name = upper(p_user_name)
         and u.is_active = co_yes;
      return l_json;
   exception
      when no_data_found then
         raise_application_error(co_err_user_not_found, 'Portal user ' || p_user_name || ' not found or inactive.');
      when others then
         log_unexpected(p_routine => 'get_user_profile_json', p_context => p_user_name);
         raise;
   end get_user_profile_json;

   function get_user_apps_json(p_user_name in ptl_user.user_name%type) return clob is
      l_user_id ptl_user.id%type;
      l_json    clob;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);

      select json_arrayagg(
                json_object(
                   'appCode'     value a.app_code,
                   'name'        value a.app_name,
                   'description' value a.description,
                   'alias'       value a.apex_app_alias,
                   'homePage'    value a.home_page_alias,
                   'icon'        value a.icon_class,
                   'color'       value a.color_hex,
                   'categories'  value (
                      select json_arrayagg(
                                json_object(
                                   'code'  value mc.category_code,
                                   'name'  value mc.category_name,
                                   'icon'  value mc.icon_class,
                                   'menus' value (
                                      select json_arrayagg(
                                                json_object(
                                                   'code'      value m.menu_code,
                                                   'name'      value m.menu_name,
                                                   'pageAlias' value m.apex_page_alias,
                                                   'icon'      value m.icon_class
                                                   returning clob
                                                )
                                                order by m.display_seq
                                                returning clob
                                             )
                                        from ptl_menu m
                                       where m.app_id = a.id
                                         and m.category_code = mc.category_code
                                         and m.is_active = co_yes
                                         and ptl_hook_pkg.is_menu_hidden(p_user_name, a.app_code, m.menu_code) = co_no
                                   ) format json
                                   returning clob
                                )
                                order by mc.display_seq
                                returning clob
                             )
                        from ptl_menu_category mc
                       where exists (
                                select null
                                  from ptl_menu m2
                                 where m2.app_id = a.id
                                   and m2.category_code = mc.category_code
                                   and m2.is_active = co_yes
                                   and ptl_hook_pkg.is_menu_hidden(p_user_name, a.app_code, m2.menu_code) = co_no
                             )
                   ) format json
                   returning clob
                )
                order by a.display_seq
                returning clob
             )
        into l_json
        from ptl_app a
       where a.is_active = co_yes
         and exists (
                select null
                  from ptl_user_role ur
                  join ptl_role r
                    on r.id = ur.role_id
                  join ptl_role_app ra
                    on ra.role_id = r.id
                 where ur.user_id = l_user_id
                   and r.is_active = co_yes
                   and ra.app_id = a.id
             );

      return coalesce(l_json, to_clob(co_empty_array));
   exception
      when e_user_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'get_user_apps_json', p_context => p_user_name);
         raise;
   end get_user_apps_json;

   function get_recent_pages_json(p_user_name in ptl_user.user_name%type) return clob is
      l_user_id ptl_user.id%type;
      l_count   pls_integer;
      l_json    clob;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);
      l_count   := ptl_config_pkg.get_number(p_param_code => co_param_recent_count);

      with page_visit as (
         select al.app_id,
                al.page_alias,
                max(al.page_title) keep (dense_rank last order by al.visited_at) as page_title,
                max(al.menu_id) keep (dense_rank last order by al.visited_at)    as menu_id,
                max(al.visited_at)                                              as last_visited_at
           from ptl_activity_log al
          where al.user_id = l_user_id
          group by al.app_id,
                   al.page_alias
      ),
      latest_page as (
         select pv.app_id,
                pv.page_alias,
                pv.page_title,
                pv.menu_id,
                pv.last_visited_at
           from page_visit pv
           join ptl_app a
             on a.id = pv.app_id
          where a.is_active = co_yes
            and ptl_portal_pkg.has_app_access(p_user_name => p_user_name, p_app_code => a.app_code) = co_yes
          order by pv.last_visited_at desc
          fetch first l_count rows only
      )
      select json_arrayagg(
                json_object(
                   'appCode'      value a.app_code,
                   'appName'      value a.app_name,
                   'appAlias'     value a.apex_app_alias,
                   'icon'         value a.icon_class,
                   'color'        value a.color_hex,
                   'pageAlias'    value lp.page_alias,
                   'pageTitle'    value lp.page_title,
                   'menuCode'     value m.menu_code,
                   'categoryName' value mc.category_name,
                   'visitedAt'    value to_char(sys_extract_utc(lp.last_visited_at), co_iso_timestamp)
                   returning clob
                )
                order by lp.last_visited_at desc
                returning clob
             )
        into l_json
        from latest_page lp
        join ptl_app a
          on a.id = lp.app_id
        left join ptl_menu m
          on m.id = lp.menu_id
        left join ptl_menu_category mc
          on mc.category_code = m.category_code;

      return coalesce(l_json, to_clob(co_empty_array));
   exception
      when e_user_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'get_recent_pages_json', p_context => p_user_name);
         raise;
   end get_recent_pages_json;

   function get_most_used_apps_json(p_user_name in ptl_user.user_name%type) return clob is
      l_user_id ptl_user.id%type;
      l_count   pls_integer;
      l_days    pls_integer;
      l_json    clob;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);
      l_count   := ptl_config_pkg.get_number(p_param_code => co_param_most_used_count);
      l_days    := ptl_config_pkg.get_number(p_param_code => co_param_most_used_days);

      with app_visit as (
         select al.app_id,
                count(al.id) as visit_count
           from ptl_activity_log al
          where al.user_id = l_user_id
            and al.visited_at >= systimestamp - numtodsinterval(l_days, co_interval_day)
          group by al.app_id
      ),
      top_app as (
         select a.app_code,
                a.app_name,
                a.icon_class,
                a.color_hex,
                av.visit_count
           from app_visit av
           join ptl_app a
             on a.id = av.app_id
          where a.is_active = co_yes
            and ptl_portal_pkg.has_app_access(p_user_name => p_user_name, p_app_code => a.app_code) = co_yes
          order by av.visit_count desc,
                   a.display_seq
          fetch first l_count rows only
      )
      select json_arrayagg(
                json_object(
                   'appCode'    value ta.app_code,
                   'appName'    value ta.app_name,
                   'icon'       value ta.icon_class,
                   'color'      value ta.color_hex,
                   'visitCount' value ta.visit_count
                   returning clob
                )
                order by ta.visit_count desc
                returning clob
             )
        into l_json
        from top_app ta;

      return coalesce(l_json, to_clob(co_empty_array));
   exception
      when e_user_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'get_most_used_apps_json', p_context => p_user_name);
         raise;
   end get_most_used_apps_json;

   -- -------------------------------------------------------------------------------------------------
   -- menu layout preference
   -- -------------------------------------------------------------------------------------------------

   function get_menu_pref_json(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return clob is
      l_user_id  ptl_user.id%type;
      l_app_id   ptl_app.id%type;
      l_position ptl_user_pref.position_code%type;
      l_display  ptl_user_pref.display_code%type;
      l_is_set   varchar2(1 char);
      l_scope    varchar2(4 char);
      l_json     clob;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);
      l_app_id  := get_app_id(p_app_code => p_app_code);

      begin
         select up.position_code,
                up.display_code,
                case when up.app_id is null then co_scope_all else co_scope_app end
           into l_position,
                l_display,
                l_scope
           from ptl_user_pref up
          where up.user_id = l_user_id
            and (up.app_id = l_app_id or up.app_id is null)
          order by case when up.app_id is null then 2 else 1 end
          fetch first 1 row only;
         l_is_set := co_yes;
      exception
         when no_data_found then
            l_position := ptl_config_pkg.get_text(p_param_code => co_param_default_position);
            l_display  := ptl_config_pkg.get_text(p_param_code => co_param_default_display);
            l_is_set   := co_no;
            l_scope    := co_scope_none;
      end;

      -- scope (Phase 04, ADB-01): APP = a row for this application, ALL = the all-applications row, NONE = never chosen
      select json_object(
                'position' value l_position,
                'display'  value l_display,
                'isSet'    value l_is_set,
                'scope'    value l_scope
                returning clob
             )
        into l_json
        from dual;
      return l_json;
   exception
      when e_user_not_found or e_app_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'get_menu_pref_json', p_context => p_user_name || ' / ' || p_app_code);
         raise;
   end get_menu_pref_json;

   procedure save_menu_pref(
      p_user_name     in ptl_user.user_name%type,
      p_app_code      in ptl_app.app_code%type,
      p_position_code in ptl_user_pref.position_code%type,
      p_display_code  in ptl_user_pref.display_code%type,
      p_apply_to_all  in varchar2
   ) is
      l_user_id ptl_user.id%type;
      l_app_id  ptl_app.id%type;
      l_count   pls_integer;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);
      l_app_id  := get_app_id(p_app_code => p_app_code);
      -- Phase 04 (ADB-02): only codes of the two lookup tables; a forged Ajax call cannot save anything else
      select count(*)
        into l_count
        from ptl_menu_position mp
        join ptl_menu_display md
          on md.display_code = p_display_code
       where mp.position_code = p_position_code;
      if l_count = 0 or coalesce(p_apply_to_all, co_no) not in (co_yes, co_no) then
         raise_application_error(co_err_invalid_menu_pref, 'Choose a menu position and a menu style.');
      end if;

      if p_apply_to_all = co_yes then
         delete from ptl_user_pref up
          where up.user_id = l_user_id;

         insert into ptl_user_pref (
            user_id,
            app_id,
            position_code,
            display_code
         ) values (
            l_user_id,
            null,
            p_position_code,
            p_display_code
         );
      else
         merge into ptl_user_pref up
         using (
            select l_user_id as user_id,
                   l_app_id  as app_id
              from dual
         ) src
            on (up.user_id = src.user_id and up.app_id = src.app_id)
          when matched then
            update
               set up.position_code = p_position_code,
                   up.display_code  = p_display_code
          when not matched then
            insert (
               user_id,
               app_id,
               position_code,
               display_code
            ) values (
               src.user_id,
               src.app_id,
               p_position_code,
               p_display_code
            );
      end if;
   exception
      when e_user_not_found or e_app_not_found or e_invalid_menu_pref then
         raise;
      when others then
         log_unexpected(p_routine => 'save_menu_pref', p_context => p_user_name || ' / ' || p_app_code);
         raise;
   end save_menu_pref;

   procedure reset_menu_pref(p_user_name in ptl_user.user_name%type) is
      l_user_id ptl_user.id%type;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);
      delete from ptl_user_pref up
       where up.user_id = l_user_id;
   exception
      when e_user_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'reset_menu_pref', p_context => p_user_name);
         raise;
   end reset_menu_pref;

   -- -------------------------------------------------------------------------------------------------
   -- activity
   -- -------------------------------------------------------------------------------------------------

   procedure log_page_visit(
      p_user_name  in ptl_user.user_name%type,
      p_app_code   in ptl_app.app_code%type,
      p_page_alias in ptl_activity_log.page_alias%type,
      p_page_title in ptl_activity_log.page_title%type,
      p_menu_code  in ptl_menu.menu_code%type default null
   ) is
      l_user_id ptl_user.id%type;
      l_app_id  ptl_app.id%type;
      l_menu_id ptl_menu.id%type;
   begin
      l_user_id := get_user_id(p_user_name => p_user_name);
      l_app_id  := get_app_id(p_app_code => p_app_code);
      if p_menu_code is null then
         l_menu_id := get_menu_id_by_alias(p_app_id => l_app_id, p_page_alias => p_page_alias);
      else
         l_menu_id := get_menu_id(p_app_id => l_app_id, p_menu_code => p_menu_code);
      end if;

      insert into ptl_activity_log (
         user_id,
         app_id,
         menu_id,
         page_alias,
         page_title,
         visited_at
      ) values (
         l_user_id,
         l_app_id,
         l_menu_id,
         p_page_alias,
         p_page_title,
         systimestamp
      );
   exception
      when e_user_not_found or e_app_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'log_page_visit', p_context => p_user_name || ' / ' || p_app_code);
         raise;
   end log_page_visit;

   procedure record_page_visit(
      p_user_name  in ptl_user.user_name%type,
      p_app_code   in ptl_app.app_code%type,
      p_page_alias in ptl_activity_log.page_alias%type,
      p_page_title in ptl_activity_log.page_title%type
   ) is
   begin
      log_page_visit(
         p_user_name  => p_user_name,
         p_app_code   => p_app_code,
         p_page_alias => p_page_alias,
         p_page_title => p_page_title
      );
      -- client hook AFTER_PAGE_VISIT (module-v2 PART C1): result ignored, never raises
      ptl_hook_pkg.after_page_visit(
         p_user_name  => p_user_name,
         p_app_code   => p_app_code,
         p_page_alias => p_page_alias,
         p_page_title => p_page_title
      );
   exception
      when others then
         -- D-026: the page must open even when the visit cannot be recorded; the error is logged, not raised
         log_unexpected(p_routine => 'record_page_visit', p_context => p_user_name || ' / ' || p_app_code);
   end record_page_visit;

   procedure purge_activity_log is
      l_days pls_integer;
   begin
      l_days := ptl_config_pkg.get_number(p_param_code => co_param_retention_days);
      delete from ptl_activity_log al
       where al.visited_at < systimestamp - numtodsinterval(l_days, co_interval_day);
   exception
      when others then
         log_unexpected(p_routine => 'purge_activity_log');
         raise;
   end purge_activity_log;

   -- -------------------------------------------------------------------------------------------------
   -- theme and branding
   -- -------------------------------------------------------------------------------------------------

   function get_branding_json return clob is
      l_json clob;
   begin
      select json_object(
                'companyName' value ptl_config_pkg.get_text(p_param_code => co_param_company_name),
                'shortName'   value ptl_config_pkg.get_text(p_param_code => co_param_company_short),
                'hasLogo'     value case when ba.content is not null then co_yes else co_no end,
                'showOnPlate' value ba.show_on_plate,
                'singleIconColour' value ptl_config_pkg.get_text(p_param_code => co_param_single_icon),
                'rowVersion'  value ba.row_version
                returning clob
             )
        into l_json
        from ptl_brand_asset ba
       where ba.asset_code = co_asset_header_logo;
      return l_json;
   exception
      when no_data_found then
         raise_application_error(co_err_brand_asset_not_found, 'Brand asset ' || co_asset_header_logo || ' not found.');
      when others then
         log_unexpected(p_routine => 'get_branding_json');
         raise;
   end get_branding_json;

   function get_header_html(p_logo_url in varchar2) return varchar2 is
      l_company  varchar2(4000 char);
      l_short    varchar2(4000 char);
      l_has_logo varchar2(1 char);
      l_url      varchar2(4000 char) := trim(p_logo_url);
      l_html     varchar2(32000 char);
      l_logo     varchar2(16000 char);
   begin
      l_company := ptl_config_pkg.get_text(p_param_code => co_param_company_name);
      l_short   := ptl_config_pkg.get_text(p_param_code => co_param_company_short);

      select case when exists (
                select null
                  from ptl_brand_asset ba
                 where ba.asset_code = co_asset_header_logo
                   and dbms_lob.getlength(ba.content) > 0
             ) then co_yes else co_no end
        into l_has_logo
        from dual;

      -- only a relative url or an http(s) url may be used as the image source
      if l_url is not null
         and regexp_like(l_url, co_url_scheme_regex, 'i')
         and not regexp_like(l_url, co_url_http_regex, 'i') then
         l_url := null;
      end if;

      l_html := co_html_brand_open;
      -- module-v2b: in an APEX session the logo comes from ptl_brand_pkg (versioned url of PTL_ASSET, the dark logo
      -- or the white plate in dark mode, reserved size); p_logo_url stays for the applications of the release before
      l_logo := case when l_has_logo = co_yes then ptl_brand_pkg.get_company_logo_html(p_alt => l_company) end;
      if l_logo is not null then
         l_html := l_html || l_logo;
      elsif l_has_logo = co_yes and l_url is not null then
         l_html := l_html || co_html_logo_open || apex_escape.html_attribute(l_url)
                   || co_html_logo_alt || apex_escape.html_attribute(l_company) || co_html_logo_close;
      else
         l_html := l_html || co_html_badge_open || apex_escape.html(l_short) || co_html_brand_close;
      end if;
      l_html := l_html || co_html_name_open || apex_escape.html(l_company) || co_html_brand_close
                || co_html_brand_close;
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_header_html');
         raise;
   end get_header_html;

   procedure serve_brand_asset(p_asset_code in ptl_brand_asset.asset_code%type) is
      l_mime_type ptl_brand_asset.mime_type%type;
      l_content   ptl_brand_asset.content%type;
   begin
      select ba.mime_type,
             ba.content
        into l_mime_type,
             l_content
        from ptl_brand_asset ba
       where ba.asset_code = p_asset_code;

      if l_content is null or dbms_lob.getlength(l_content) = 0 or l_mime_type is null then
         raise_application_error(co_err_brand_asset_not_found, 'Brand asset ' || p_asset_code || ' has no file.');
      end if;

      owa_util.mime_header(l_mime_type, false);
      htp.p(co_hdr_content_length || dbms_lob.getlength(l_content));
      htp.p(co_hdr_cache_control);
      htp.p(co_hdr_nosniff);
      htp.p(co_hdr_csp);
      owa_util.http_header_close;
      wpg_docload.download_file(l_content);
   exception
      when no_data_found then
         raise_application_error(co_err_brand_asset_not_found, 'Brand asset ' || p_asset_code || ' not found.');
      when e_brand_asset_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'serve_brand_asset', p_context => p_asset_code);
         raise;
   end serve_brand_asset;

   function get_theme_css return clob is
      l_css clob;
   begin
      select co_css_open
             || listagg(tt.css_variable || ':' || tt.token_value || ';') within group (order by tt.display_seq)
             || co_css_close
        into l_css
        from ptl_theme_token tt;
      return l_css;
   exception
      when others then
         log_unexpected(p_routine => 'get_theme_css');
         raise;
   end get_theme_css;

   procedure serve_theme_css is
   begin
      owa_util.mime_header(co_mime_css, false, co_charset_utf8);
      htp.p(co_hdr_cache_control);
      htp.p(co_hdr_nosniff);
      owa_util.http_header_close;
      apex_util.prn(p_clob => get_theme_css, p_escape => false);
   exception
      when others then
         log_unexpected(p_routine => 'serve_theme_css');
         raise;
   end serve_theme_css;

   function get_theme_tokens_json return clob is
      l_json clob;
   begin
      select json_arrayagg(
                json_object(
                   'code'         value tt.token_code,
                   'name'         value tt.token_name,
                   'group'        value tt.token_group,
                   'cssVariable'  value tt.css_variable,
                   'value'        value tt.token_value,
                   'defaultValue' value tt.default_value,
                   'rowVersion'   value tt.row_version
                   returning clob
                )
                order by tt.display_seq
                returning clob
             )
        into l_json
        from ptl_theme_token tt;
      return coalesce(l_json, to_clob(co_empty_array));
   exception
      when others then
         log_unexpected(p_routine => 'get_theme_tokens_json');
         raise;
   end get_theme_tokens_json;

   procedure save_theme_token(
      p_token_code  in ptl_theme_token.token_code%type,
      p_token_value in ptl_theme_token.token_value%type,
      p_row_version in ptl_theme_token.row_version%type
   ) is
      l_exists varchar2(1 char);
   begin
      update ptl_theme_token tt
         set tt.token_value = lower(p_token_value)
       where tt.token_code = p_token_code
         and tt.row_version = p_row_version;

      if sql%rowcount = 0 then
         select case
                   when exists (
                      select null
                        from ptl_theme_token tt2
                       where tt2.token_code = p_token_code
                   ) then co_yes
                   else co_no
                end
           into l_exists
           from dual;

         if l_exists = co_yes then
            raise_application_error(
               co_err_row_changed,
               'Theme colour ' || p_token_code || ' was changed by someone else. Reload and try again.'
            );
         else
            raise_application_error(co_err_theme_token_not_found, 'Theme colour ' || p_token_code || ' not found.');
         end if;
      end if;
   exception
      when e_row_changed or e_theme_token_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'save_theme_token', p_context => p_token_code);
         raise;
   end save_theme_token;

   procedure save_theme_tokens(p_tokens_json in clob) is
      l_expected pls_integer;
      l_updated  pls_integer;
   begin
      select count(jt.token_code)
        into l_expected
        from json_table(
                p_tokens_json, '$[*]'
                columns (
                   token_code varchar2(50 char) path '$.code'
                )
             ) jt;

      merge into ptl_theme_token tt
      using (
         select jt.token_code,
                jt.token_value,
                jt.row_version
           from json_table(
                   p_tokens_json, '$[*]'
                   columns (
                      token_code  varchar2(50 char) path '$.code',
                      token_value varchar2(7 char)  path '$.value',
                      row_version number            path '$.rowVersion'
                   )
                ) jt
      ) src
         on (tt.token_code = src.token_code and tt.row_version = src.row_version)
       when matched then
         update
            set tt.token_value = lower(src.token_value);

      l_updated := sql%rowcount;
      if l_updated <> l_expected then
         raise_application_error(
            co_err_row_changed,
            'Some theme colours were changed by someone else or do not exist. Reload and try again.'
         );
      end if;
   exception
      when e_row_changed then
         raise;
      when others then
         log_unexpected(p_routine => 'save_theme_tokens');
         raise;
   end save_theme_tokens;

   procedure reset_theme is
   begin
      update ptl_theme_token tt
         set tt.token_value = tt.default_value
       where tt.token_value <> tt.default_value;
   exception
      when others then
         log_unexpected(p_routine => 'reset_theme');
         raise;
   end reset_theme;

   procedure save_brand_asset(
      p_asset_code    in ptl_brand_asset.asset_code%type,
      p_file_name     in ptl_brand_asset.file_name%type,
      p_mime_type     in ptl_brand_asset.mime_type%type,
      p_content       in ptl_brand_asset.content%type,
      p_show_on_plate in ptl_brand_asset.show_on_plate%type
   ) is
   begin
      update ptl_brand_asset ba
         set ba.file_name     = p_file_name,
             ba.mime_type     = p_mime_type,
             ba.content       = p_content,
             ba.show_on_plate = p_show_on_plate
       where ba.asset_code = p_asset_code;

      if sql%rowcount = 0 then
         raise_application_error(co_err_brand_asset_not_found, 'Brand asset ' || p_asset_code || ' not found.');
      end if;
   exception
      when e_brand_asset_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'save_brand_asset', p_context => p_asset_code);
         raise;
   end save_brand_asset;

end ptl_portal_pkg;
/

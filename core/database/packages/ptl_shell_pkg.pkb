create or replace package body ptl_shell_pkg is

   co_module_name     constant varchar2(30 char)  := 'ptl_shell_pkg';
   co_setting_app     constant varchar2(30 char)  := 'APP_CODE';
   co_label_home      constant varchar2(30 char)  := 'Home';
   co_label_crumbs    constant varchar2(30 char)  := 'Breadcrumb';
   co_html_app_open   constant varchar2(60 char)  := '<span class="ptl-app-name">';
   co_html_span_close constant varchar2(10 char)  := '</span>';
   co_cache_seconds   constant pls_integer        := 60;
   co_key_sep         constant varchar2(1 char)   := '|';
   co_label_soon      constant varchar2(30 char)  := 'Coming soon';
   co_text_soon       constant varchar2(60 char)  := 'This screen is under development.';
   co_text_unknown    constant varchar2(100 char) := 'This page does not exist, or you do not have access to it.';
   co_label_all_apps  constant varchar2(30 char)  := 'All apps';
   co_request_sep     constant varchar2(1 char)   := '.';
   co_menu_code_max   constant pls_integer        := 60;
   co_label_no_page   constant varchar2(30 char)  := 'Page not available';
   co_param_company   constant ptl_config_param.param_code%type := 'COMPANY_NAME';
   co_upgrade_like    constant varchar2(30 char)  := 'upgrade/%';
   co_status_ok       constant ptl_install_version.status%type := 'OK';
   co_home_sub        constant varchar2(60 char)  := 'Choose a page to start';
   co_text_no_menus   constant varchar2(100 char) := 'No menu entries are available to you in this application.';

   type t_page_set is table of boolean index by varchar2(200 char);
   g_pages      t_page_set;
   g_pages_time date;

   type t_menu is record (
      menu_name     ptl_menu.menu_name%type,
      category_name varchar2(100 char),
      page_alias    ptl_menu.apex_page_alias%type
   );

   procedure log_unexpected(p_routine in varchar2) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_routine
      );
   end log_unexpected;

   function get_home_page_alias return varchar2 is
   begin
      return co_home_page_alias;
   end get_home_page_alias;

   function get_home_url return varchar2 is
   begin
      return apex_page.get_url(p_page => co_home_page_alias);
   exception
      when others then
         log_unexpected(p_routine => 'get_home_url');
         raise;
   end get_home_url;

   function get_app_code return varchar2 is
   begin
      if sys_context('APEX$SESSION', 'APP_ID') is null then
         return null;
      end if;
      return apex_app_setting.get_value(p_name => co_setting_app);
   exception
      when others then
         log_unexpected(p_routine => 'get_app_code');
         raise;
   end get_app_code;

   function get_app_name return varchar2 is
      l_name ptl_app.app_name%type;
   begin
      select max(a.app_name)
        into l_name
        from ptl_app a
       where a.app_code = get_app_code;
      if l_name is null then
         select max(x.application_name)
           into l_name
           from apex_applications x
          where x.application_id = to_number(sys_context('APEX$SESSION', 'APP_ID'));
      end if;
      return l_name;
   exception
      when others then
         log_unexpected(p_routine => 'get_app_name');
         raise;
   end get_app_name;

   -- the alias of the current page as APEX has it (upper case), null outside APEX
   function get_raw_page_alias return varchar2 is
      l_alias apex_application_pages.page_alias%type;
   begin
      select max(upper(p.page_alias))
        into l_alias
        from apex_application_pages p
       where p.application_id = to_number(sys_context('APEX$SESSION', 'APP_ID'))
         and p.page_id = to_number(v('APP_PAGE_ID'));
      return l_alias;
   end get_raw_page_alias;

   -- the menu entry p_menu_code of the current application when the signed-in user may see it; null fields otherwise
   function find_user_menu(p_menu_code in varchar2) return t_menu is
      l_menu t_menu;
   begin
      if p_menu_code is null or length(p_menu_code) > co_menu_code_max then
         return l_menu;
      end if;
      select max(m.menu_name),
             max(m.category_name),
             max(upper(m.page_alias))
        into l_menu.menu_name,
             l_menu.category_name,
             l_menu.page_alias
        from ptl_user_menu_v m
       where m.app_code = get_app_code
         and m.menu_code = p_menu_code;
      return l_menu;
   end find_user_menu;

   -- the menu entry of the current Coming soon page (request value); null fields on any other page
   function find_coming_soon_menu return t_menu is
      l_menu t_menu;
   begin
      if get_raw_page_alias = co_coming_soon_alias then
         l_menu := find_user_menu(p_menu_code => v('REQUEST'));
      end if;
      return l_menu;
   end find_coming_soon_menu;

   function get_page_alias return varchar2 is
      l_alias apex_application_pages.page_alias%type := get_raw_page_alias;
   begin
      if l_alias = co_coming_soon_alias then
         return coalesce(find_coming_soon_menu().page_alias, l_alias);
      end if;
      return l_alias;
   exception
      when others then
         log_unexpected(p_routine => 'get_page_alias');
         raise;
   end get_page_alias;

   function get_portal_url return varchar2 is
   begin
      return apex_page.get_url(p_application => co_portal_alias, p_page => co_home_page_alias);
   exception
      when others then
         log_unexpected(p_routine => 'get_portal_url');
         raise;
   end get_portal_url;

   function get_app_header_html(p_logo_url in varchar2) return varchar2 is
      l_full_name ptl_user.full_name%type;
   begin
      select max(u.full_name)
        into l_full_name
        from ptl_user u
       where u.user_name = ptl_session_pkg.find_user_name;
      -- module-v2b: the application logo (decorative: the name follows) before the application name
      return ptl_portal_pkg.get_header_html(p_logo_url => p_logo_url, p_env_badge => 'N')
             -- Phase 11 (D-183): ptl-ui.js shows this name and its initials in the user menu
             || case when l_full_name is not null
                     then '<span hidden data-ptl-user-name="' || apex_escape.html_attribute(l_full_name) || '"></span>' end
             || co_html_app_open
             || ptl_brand_pkg.get_app_logo_html(p_app_code => get_app_code, p_alt => null, p_class => 'ptl-app-mark')
             || apex_escape.html(get_app_name) || co_html_span_close
             -- Phase 10A (D-182): DEV or TEST after the application name
             || ptl_env_pkg.get_env_badge_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_app_header_html');
         raise;
   end get_app_header_html;

   -- true when application p_app_alias has a page with alias p_page_alias (cached set of the workspace's page aliases)
   function page_exists(
      p_app_alias  in varchar2,
      p_page_alias in varchar2
   ) return boolean is
   begin
      if g_pages_time is null or g_pages_time < sysdate - co_cache_seconds / 86400 then
         g_pages.delete;
         for r in (
            select upper(a.alias) || co_key_sep || upper(p.page_alias) as page_key
              from apex_application_pages p
              join apex_applications a on a.application_id = p.application_id
             where a.alias is not null
               and p.page_alias is not null
         ) loop
            g_pages(r.page_key) := true;
         end loop;
         g_pages_time := sysdate;
      end if;
      return g_pages.exists(upper(p_app_alias) || co_key_sep || upper(p_page_alias));
   end page_exists;

   function get_page_url(
      p_app_alias  in varchar2,
      p_page_alias in varchar2,
      p_menu_code  in varchar2 default null
   ) return varchar2 is
      l_menu_code ptl_menu.menu_code%type := p_menu_code;
   begin
      if p_page_alias is not null and page_exists(p_app_alias => p_app_alias, p_page_alias => p_page_alias) then
         return apex_page.get_url(p_application => p_app_alias, p_page => p_page_alias);
      end if;
      if l_menu_code is null and p_page_alias is not null then
         select max(m.menu_code)
           into l_menu_code
           from ptl_menu m
           join ptl_app a on a.id = m.app_id
          where upper(a.apex_app_alias) = upper(p_app_alias)
            and m.apex_page_alias = upper(p_page_alias);
      end if;
      if l_menu_code is not null and page_exists(p_app_alias => p_app_alias, p_page_alias => co_coming_soon_alias) then
         return apex_page.get_url(
                   p_application => p_app_alias,
                   p_page        => co_coming_soon_alias,
                   p_request     => l_menu_code
                );
      end if;
      if not page_exists(p_app_alias => p_app_alias, p_page_alias => co_home_page_alias) then
         -- registered in ptl_app, no APEX application yet: the portal's Coming soon page
         return apex_page.get_url(
                   p_application => co_portal_alias,
                   p_page        => co_coming_soon_alias,
                   p_request     => upper(p_app_alias) || co_request_sep || l_menu_code
                );
      end if;
      return apex_page.get_url(p_application => p_app_alias, p_page => co_home_page_alias);
   exception
      when others then
         log_unexpected(p_routine => 'get_page_url ' || p_app_alias || ' ' || p_page_alias);
         raise;
   end get_page_url;

   function get_menu_url(
      p_page_alias in varchar2,
      p_menu_code  in varchar2
   ) return varchar2 is
   begin
      return get_page_url(p_app_alias => v('APP_ALIAS'), p_page_alias => p_page_alias, p_menu_code => p_menu_code);
   exception
      when others then
         log_unexpected(p_routine => 'get_menu_url ' || p_menu_code);
         raise;
   end get_menu_url;

   procedure render_breadcrumb is
      l_alias apex_application_pages.page_alias%type := get_page_alias;
      l_title apex_application_pages.page_title%type;
      l_category varchar2(100 char);

      procedure item(
         p_label   in varchar2,
         p_url     in varchar2,
         p_current in boolean
      ) is
      begin
         if p_current then
            htp.p('<li class="t-Breadcrumb-item is-active"><span class="t-Breadcrumb-label" aria-current="page">'
                  || apex_escape.html(p_label) || '</span></li>');
         else
            htp.p('<li class="t-Breadcrumb-item"><a class="t-Breadcrumb-label" href="'
                  || apex_escape.html_attribute(p_url) || '">' || apex_escape.html(p_label) || '</a></li>');
         end if;
      end item;
   begin
      select max(p.page_title)
        into l_title
        from apex_application_pages p
       where p.application_id = to_number(sys_context('APEX$SESSION', 'APP_ID'))
         and p.page_id = to_number(v('APP_PAGE_ID'));
      if get_raw_page_alias = co_coming_soon_alias then
         l_title := coalesce(find_coming_soon_menu().menu_name, co_label_soon);
      end if;
      htp.p('<nav class="ptl-crumbs" aria-label="' || co_label_crumbs || '"><ol class="t-Breadcrumb">');
      item(p_label => co_label_home, p_url => get_portal_url, p_current => false);
      item(
         p_label   => get_app_name,
         p_url     => apex_page.get_url(p_page => co_home_page_alias),
         p_current => l_alias = co_home_page_alias
      );
      if coalesce(l_alias, '-') <> co_home_page_alias then
         -- Phase 04 full (module-v2 PART D): the menu category of the page, a label without a link (no category page)
         select max(um.category_name)
           into l_category
           from ptl_user_menu_v um
          where um.app_code = get_app_code
            and upper(um.page_alias) = l_alias;
         if l_category is not null then
            htp.p('<li class="t-Breadcrumb-item ptl-crumb-cat"><span class="t-Breadcrumb-label">'
                  || apex_escape.html(l_category) || '</span></li>');
         end if;
         item(p_label => l_title, p_url => null, p_current => true);
      end if;
      htp.p('</ol></nav>');
   exception
      when others then
         log_unexpected(p_routine => 'render_breadcrumb');
         raise;
   end render_breadcrumb;

   -- the application logo of a Coming soon page (decorative), else the wrench icon as before
   function soon_mark(p_app_code in varchar2) return varchar2 is
   begin
      return coalesce(
                ptl_brand_pkg.get_app_logo_html(p_app_code => p_app_code, p_alt => null, p_class => 'ptl-soon-logo'),
                '<span class="ptl-soon-icon fa fa-wrench" aria-hidden="true"></span>'
             );
   end soon_mark;

   procedure render_coming_soon(p_menu_code in varchar2) is
      l_menu t_menu := find_user_menu(p_menu_code => p_menu_code);
      l_app  ptl_app.app_name%type := get_app_name;
   begin
      htp.p('<section class="ptl-soon" aria-labelledby="ptl-soon-title">');
      htp.p(soon_mark(get_app_code));
      htp.p('<h1 class="ptl-soon-title" id="ptl-soon-title">'
            || apex_escape.html(coalesce(l_menu.menu_name, co_label_no_page)) || '</h1>');
      if l_menu.menu_name is not null then
         htp.p('<p class="ptl-soon-meta">' || apex_escape.html(l_app)
               || case when l_menu.category_name is not null
                       then ' &middot; ' || apex_escape.html(l_menu.category_name) end || '</p>');
         htp.p('<p class="ptl-soon-badge"><span class="ptl-badge ptl-badge--INFO">' || co_label_soon || '</span></p>');
         htp.p('<p class="ptl-soon-text">' || co_text_soon || '</p>');
      else
         htp.p('<p class="ptl-soon-text">' || co_text_unknown || '</p>');
      end if;
      htp.p('<p class="ptl-soon-links"><a class="t-Button t-Button--hot" href="'
            || apex_escape.html_attribute(apex_page.get_url(p_page => co_home_page_alias)) || '">'
            || apex_escape.html(l_app) || ' home</a> <a class="t-Button" href="'
            || apex_escape.html_attribute(get_portal_url) || '">' || co_label_all_apps || '</a></p>');
      htp.p('</section>');
   exception
      when others then
         log_unexpected(p_routine => 'render_coming_soon');
         raise;
   end render_coming_soon;

   procedure render_portal_coming_soon(p_request in varchar2) is
      l_alias    ptl_app.apex_app_alias%type := upper(substr(p_request, 1, instr(p_request || co_request_sep,
                                                                                 co_request_sep) - 1));
      l_menu     ptl_menu.menu_code%type := substr(p_request, instr(p_request || co_request_sep, co_request_sep) + 1);
      l_app_name ptl_app.app_name%type;
      l_app_code ptl_app.app_code%type;
      l_title    varchar2(400 char);
      l_category ptl_menu_category.category_name%type;
   begin
      -- only an application of the signed-in user is named (nothing is taken from the URL as text)
      select max(a.app_name), max(a.app_code)
        into l_app_name, l_app_code
        from ptl_user_app_v a
       where upper(a.app_alias) = l_alias;
      if l_app_name is not null and l_menu is not null then
         select max(um.menu_name), max(um.category_name)
           into l_title, l_category
           from ptl_user_menu_v um
           join ptl_user_app_v a on a.app_code = um.app_code
          where upper(a.app_alias) = l_alias
            and um.menu_code = l_menu;
      end if;
      htp.p('<section class="ptl-soon" aria-labelledby="ptl-soon-title">');
      htp.p(soon_mark(l_app_code));
      htp.p('<h1 class="ptl-soon-title" id="ptl-soon-title">'
            || apex_escape.html(coalesce(l_title, l_app_name, co_label_no_page)) || '</h1>');
      if l_app_name is not null then
         htp.p('<p class="ptl-soon-meta">' || apex_escape.html(l_app_name)
               || case when l_category is not null then ' &middot; ' || apex_escape.html(l_category) end || '</p>');
         htp.p('<p class="ptl-soon-badge"><span class="ptl-badge ptl-badge--INFO">' || co_label_soon || '</span></p>');
         htp.p('<p class="ptl-soon-text">' || co_text_soon || '</p>');
      else
         htp.p('<p class="ptl-soon-text">' || co_text_unknown || '</p>');
      end if;
      htp.p('<p class="ptl-soon-links"><a class="t-Button t-Button--hot" href="'
            || apex_escape.html_attribute(get_portal_url) || '">' || co_label_all_apps || '</a></p>');
      htp.p('</section>');
   exception
      when others then
         log_unexpected(p_routine => 'render_portal_coming_soon');
         raise;
   end render_portal_coming_soon;

   procedure render_app_home is
      l_category varchar2(100 char);
      l_icon     ptl_app.icon_class%type;
      l_text     varchar2(500 char);
      l_any      boolean := false;
   begin
      select max(a.icon_class), max(a.description)
        into l_icon, l_text
        from ptl_app a
       where a.app_code = get_app_code;
      htp.p('<div class="ptl-home">');
      -- fix round 1 (TP1-06): the h1 holds the application name only; logo and the line below it stand outside
      htp.p('<div class="ptl-home-head">'
            || coalesce(
                  ptl_brand_pkg.get_app_logo_html(p_app_code => get_app_code, p_alt => null, p_class => 'ptl-home-logo'),
                  '<span class="ptl-home-ico fa ' || apex_escape.html_attribute(coalesce(l_icon, 'fa-cube'))
                  || '" aria-hidden="true"></span>'
               )
            || '<div class="ptl-home-text"><h1 class="ptl-home-title">' || apex_escape.html(get_app_name) || '</h1>'
            || '<p class="ptl-home-sub">' || apex_escape.html(coalesce(l_text, co_home_sub)) || '</p></div></div>');
      for r in (
         select um.category_name,
                um.category_icon,
                um.menu_code,
                um.menu_name,
                um.page_alias,
                um.menu_icon
           from ptl_user_menu_v um
          where um.app_code = get_app_code
            and um.menu_code is not null
          order by um.category_seq,
                   um.menu_seq
      ) loop
         if l_category is null or l_category <> r.category_name then
            if l_category is not null then
               htp.p('</ul></section>');
            end if;
            l_category := r.category_name;
            htp.p('<section class="ptl-home-cat"><h2 class="ptl-home-cat-title"><span class="fa '
                  || apex_escape.html_attribute(r.category_icon) || '" aria-hidden="true"></span>'
                  || apex_escape.html(r.category_name)
                  || '</h2><ul class="t-Cards t-Cards--compact t-Cards--displayIcons t-Cards--cols t-Cards--animRaiseCard'
                  || ' ptl-home-cards">');
         end if;
         htp.p('<li class="t-Cards-item"><div class="t-Card"><a class="t-Card-wrap" href="'
               || apex_escape.html_attribute(get_menu_url(p_page_alias => r.page_alias, p_menu_code => r.menu_code))
               || '"><div class="t-Card-icon"><span class="t-Icon fa ' || apex_escape.html_attribute(r.menu_icon)
               || '" aria-hidden="true"></span></div><div class="t-Card-titleWrap"><h3 class="t-Card-title">'
               || apex_escape.html(r.menu_name) || '</h3></div></a></div></li>');
         l_any := true;
      end loop;
      if l_any then
         htp.p('</ul></section>');
      else
         htp.p('<div class="ptl-empty"><span class="ptl-page-ico fa fa-folder-open-o" aria-hidden="true"></span><p>'
               || co_text_no_menus || '</p><p><a class="t-Button" href="'
               || apex_escape.html_attribute(get_portal_url) || '">' || co_label_all_apps || '</a></p></div>');
      end if;
      htp.p('</div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_app_home');
         raise;
   end render_app_home;

   procedure render_footer is
      l_release ptl_install_version.module_version%type;
   begin
      -- the version of the last numbered upgrade script (like the Core version of ptl_admin_summary_v)
      select max(i.module_version) keep (dense_rank last order by i.script_name)
        into l_release
        from ptl_install_version i
       where i.script_name like co_upgrade_like
         and i.status = co_status_ok;
      htp.p('<div class="ptl-foot ptl-foot-inline"><span>&copy; ' || to_char(sysdate, 'YYYY') || ' '
            || apex_escape.html(ptl_config_pkg.get_text(p_param_code => co_param_company)) || '</span><span>'
            || apex_escape.html(get_app_name)
            || case when l_release is not null then ' &middot; Version ' || apex_escape.html(l_release) end
            || '</span></div>');
   exception
      when others then
         -- the footer is only information: the page must open without it
         log_unexpected(p_routine => 'render_footer');
   end render_footer;

   procedure record_page_visit is
      l_alias varchar2(255 char);
      l_title varchar2(255 char);
      l_menu  t_menu;
   begin
      select coalesce(upper(p.page_alias), to_char(p.page_id)),
             coalesce(p.page_title, p.page_name)
        into l_alias,
             l_title
        from apex_application_pages p
       where p.application_id = to_number(sys_context('APEX$SESSION', 'APP_ID'))
         and p.page_id = to_number(v('APP_PAGE_ID'));
      l_title := apex_plugin_util.replace_substitutions(p_value => l_title, p_escape => false);
      if l_alias = co_coming_soon_alias then
         l_menu := find_coming_soon_menu;
         if l_menu.page_alias is not null then
            l_alias := l_menu.page_alias;
            l_title := l_menu.menu_name;
         end if;
      end if;
      -- never raises: a failure is written to ptl_error_log and the page still opens (D-026)
      ptl_portal_pkg.record_page_visit(
         p_user_name  => ptl_session_pkg.get_user_name,
         p_app_code   => get_app_code,
         p_page_alias => l_alias,
         p_page_title => l_title
      );
   exception
      when others then
         -- D-026: the page must open even when the visit cannot be recorded
         log_unexpected(p_routine => 'record_page_visit');
   end record_page_visit;

end ptl_shell_pkg;
/

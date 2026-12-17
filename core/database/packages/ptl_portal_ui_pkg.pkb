create or replace package body ptl_portal_ui_pkg is

   co_module_name constant varchar2(30 char) := 'ptl_portal_ui_pkg';

   -- configuration parameter codes (values live in ptl_config_param)
   co_param_afternoon constant ptl_config_param.param_code%type := 'GREETING_AFTERNOON_HOUR';
   co_param_evening   constant ptl_config_param.param_code%type := 'GREETING_EVENING_HOUR';
   co_param_max_hits  constant ptl_config_param.param_code%type := 'SEARCH_MAX_RESULTS';
   co_param_min_chars constant ptl_config_param.param_code%type := 'SEARCH_MIN_CHARS';

   -- text of the page (the wireframe wording)
   co_txt_morning    constant varchar2(30 char) := 'Good morning, ';
   co_txt_afternoon  constant varchar2(30 char) := 'Good afternoon, ';
   co_txt_evening    constant varchar2(30 char) := 'Good evening, ';
   co_txt_just_now   constant varchar2(20 char) := 'just now';
   co_txt_yesterday  constant varchar2(20 char) := 'yesterday';
   co_dot            constant varchar2(10 char) := ' &middot; ';
   -- the sign-in headline and text are configuration (parameters LOGIN_HEADLINE and LOGIN_TEXT), not constants
   co_param_login_head constant ptl_config_param.param_code%type := 'LOGIN_HEADLINE';
   co_param_login_text constant ptl_config_param.param_code%type := 'LOGIN_TEXT';
   co_login_icon_count constant pls_integer := 18;
   co_login_accent_step constant pls_integer := 5;
   co_login_accent_pos  constant pls_integer := 2;

   -- http headers
   co_hdr_cache_control constant varchar2(60 char) := 'Cache-Control: no-cache';
   co_hdr_nosniff       constant varchar2(60 char) := 'X-Content-Type-Options: nosniff';
   co_mime_css          constant varchar2(20 char) := 'text/css';
   co_mime_json         constant varchar2(20 char) := 'application/json';
   co_charset_utf8      constant varchar2(10 char) := 'utf-8';

   co_iso_utc_format    constant varchar2(60 char) := 'YYYY-MM-DD"T"HH24:MI:SSTZH:TZM';
   co_minutes_per_hour  constant pls_integer := 60;
   co_hours_per_day     constant pls_integer := 24;
   co_seconds_per_min   constant number := 60;
   co_bar_step          constant pls_integer := 5;
   co_bar_steps_total   constant pls_integer := 20;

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

   procedure put(
      p_clob in out nocopy clob,
      p_text in varchar2
   ) is
   begin
      if p_text is not null then
         dbms_lob.writeappend(p_clob, length(p_text), p_text);
      end if;
   end put;

   function esc(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html(p_text);
   end esc;

   -- a feature switch of ptl_feature (Admin Console, module-v1 STEP 5f)
   function feature_on(p_feature_code in ptl_feature.feature_code%type) return boolean is
   begin
      return ptl_feature_pkg.is_enabled(p_feature_code => p_feature_code) = 'Y';
   end feature_on;

   function attr(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html_attribute(p_text);
   end attr;

   -- icon element: the class comes from the data (Font APEX, CLAUDE.md section 7), escaped as an attribute
   function icon(
      p_icon_class in varchar2,
      p_size_class in varchar2 default null
   ) return varchar2 is
   begin
      return '<span class="fa ' || attr(p_icon_class) || ' i' || p_size_class || '" aria-hidden="true"></span>';
   end icon;

   -- module-v2b: the logo of an application when it has one (decorative: the name is written next to it), else its
   -- icon; p_size_class as for icon()
   function app_mark(
      p_app_code   in varchar2,
      p_icon_class in varchar2,
      p_size_class in varchar2 default null
   ) return varchar2 is
   begin
      return coalesce(
                ptl_brand_pkg.get_app_logo_html(p_app_code => p_app_code, p_alt => null,
                                                p_class => 'i' || p_size_class),
                icon(p_icon_class, p_size_class)
             );
   end app_mark;

   -- the icon box of a tile or panel: class has-logo when the application has a logo (neutral box, no colour)
   function app_box(
      p_app_code   in varchar2,
      p_icon_class in varchar2
   ) return varchar2 is
      l_logo varchar2(16000 char) := ptl_brand_pkg.get_app_logo_html(p_app_code => p_app_code, p_alt => null);
   begin
      return '<span class="aic' || case when l_logo is not null then ' has-logo' end || '">'
             || coalesce(l_logo, icon(p_icon_class)) || '</span>';
   end app_box;

   -- URL of a page of a business application: the page, or its Coming soon page when the application does not have it
   -- yet (ptl_shell_pkg.get_page_url, demo-ready T03), escaped as an attribute
   function app_url(
      p_app_alias  in varchar2,
      p_page_alias in varchar2,
      p_menu_code  in varchar2 default null
   ) return varchar2 is
   begin
      return attr(ptl_shell_pkg.get_page_url(
                     p_app_alias  => p_app_alias,
                     p_page_alias => p_page_alias,
                     p_menu_code  => p_menu_code
                  ));
   end app_url;

   function get_greeting_text(
      p_user_name in ptl_user.user_name%type,
      p_hour      in pls_integer default null
   ) return varchar2 is
      l_hour       pls_integer := coalesce(p_hour, extract(hour from localtimestamp));
      l_first_name varchar2(100 char);
      l_prefix     varchar2(30 char);
   begin
      select p.first_name
        into l_first_name
        from json_table(
                ptl_portal_pkg.get_user_profile_json(p_user_name),
                '$' columns (first_name varchar2(100 char) path '$.fullName')
             ) p;
      l_first_name := regexp_substr(l_first_name, '^[^ ]+');
      if l_hour >= ptl_config_pkg.get_number(p_param_code => co_param_evening) then
         l_prefix := co_txt_evening;
      elsif l_hour >= ptl_config_pkg.get_number(p_param_code => co_param_afternoon) then
         l_prefix := co_txt_afternoon;
      else
         l_prefix := co_txt_morning;
      end if;
      return l_prefix || l_first_name;
   exception
      when others then
         log_unexpected(p_routine => 'get_greeting_text', p_context => p_user_name);
         raise;
   end get_greeting_text;

   function get_relative_time_text(
      p_visited_at in varchar2,
      p_now        in timestamp with time zone default systimestamp
   ) return varchar2 is
      l_then    timestamp with time zone;
      l_minutes pls_integer;
      l_hours   pls_integer;
      l_days    pls_integer;
   begin
      l_then := to_timestamp_tz(replace(p_visited_at, 'Z', '+00:00'), co_iso_utc_format);
      l_minutes := round(
                      (cast(p_now at time zone 'UTC' as date) - cast(l_then at time zone 'UTC' as date))
                      * co_hours_per_day * co_minutes_per_hour
                   );
      if l_minutes < 1 then
         return co_txt_just_now;
      elsif l_minutes < co_minutes_per_hour then
         return l_minutes || ' min ago';
      end if;
      l_hours := round(l_minutes / co_minutes_per_hour);
      if l_hours < co_hours_per_day then
         return l_hours || case when l_hours > 1 then ' hours ago' else ' hour ago' end;
      end if;
      l_days := round(l_hours / co_hours_per_day);
      return case when l_days = 1 then co_txt_yesterday else l_days || ' days ago' end;
   exception
      when others then
         log_unexpected(p_routine => 'get_relative_time_text', p_context => p_visited_at);
         raise;
   end get_relative_time_text;

   function get_header_html(
      p_user_name   in ptl_user.user_name%type,
      p_brand_html  in varchar2,
      p_search_url  in varchar2,
      p_reset_url   in varchar2,
      p_logout_url  in varchar2,
      p_password_url in varchar2 default null
   ) return clob is
      l_html        clob;
      l_full_name   varchar2(200 char);
      l_designation varchar2(200 char);
      l_unit        varchar2(200 char);
      l_initials    varchar2(10 char);
   begin
      select p.full_name, p.designation, p.unit_name, p.initials
        into l_full_name, l_designation, l_unit, l_initials
        from json_table(
                ptl_portal_pkg.get_user_profile_json(p_user_name),
                '$' columns (
                   full_name   varchar2(200 char) path '$.fullName',
                   designation varchar2(200 char) path '$.designation',
                   unit_name   varchar2(200 char) path '$.unit',
                   initials    varchar2(10 char)  path '$.initials'
                )
             ) p;
      dbms_lob.createtemporary(l_html, true);
      put(l_html, '<a class="skip" href="#main">Skip to main content</a>');
      put(l_html, '<header class="hdr"><div class="brand">' || p_brand_html || '</div><div class="sp"></div>');
      if feature_on(ptl_feature_pkg.co_global_search) then
         put(l_html, '<div class="srch" id="ptl-srch" role="search">' || icon('fa-search', ' s'));
         put(l_html, '<input id="ptl-search" type="text" autocomplete="off" role="combobox" aria-expanded="false"');
         put(l_html, ' aria-autocomplete="list" aria-controls="ptl-sres" aria-label="Search menus"');
         put(l_html, ' placeholder="Search any menu across your applications" data-search-url="' || attr(p_search_url));
         put(l_html, '" data-max-results="' || ptl_config_pkg.get_number(p_param_code => co_param_max_hits));
         put(l_html, '" data-min-chars="' || ptl_config_pkg.get_number(p_param_code => co_param_min_chars) || '">');
         put(l_html, '<div class="sres" id="ptl-sres" role="listbox" aria-label="Search results" hidden></div></div>');
         put(l_html, '<button class="hbtn sbtn" type="button" id="ptl-sbtn" aria-label="Search menus"');
         put(l_html, ' aria-controls="ptl-srch" aria-expanded="false">' || icon('fa-search') || '</button>');
      end if;
      put(l_html, '<button class="hbtn" type="button" id="ptl-bell" aria-label="Notifications" aria-disabled="true"');
      put(l_html, ' title="Notifications">' || icon('fa-bell-o') || '</button>');
      put(l_html, '<div class="um"><button class="hav" type="button" id="ptl-hav" aria-haspopup="true"');
      put(l_html, ' aria-expanded="false" aria-controls="ptl-ump" aria-label="' || attr(l_initials) || ', user menu">');
      put(l_html, esc(l_initials));
      put(l_html, '</button><div class="ump" id="ptl-ump" hidden><div class="who"><b>' || esc(l_full_name) || '</b>');
      put(l_html, '<small>' || esc(l_designation) || '</small><small>' || esc(l_unit) || '</small></div>');
      if ptl_theme_pkg.is_switcher_enabled = 'Y' then
         put(l_html, '<button class="umi" type="button" data-ptl-theme-open aria-haspopup="dialog">');
         put(l_html, icon('fa-adjust', ' s') || 'Theme</button>');
      end if;
      if feature_on(ptl_feature_pkg.co_menu_customize_dialog) then
         put(l_html, '<a class="umi" href="' || attr(p_reset_url) || '">' || icon('fa-refresh', ' s'));
         put(l_html, 'Reset menu preferences</a>');
      end if;
      if p_password_url is not null then
         put(l_html, '<a class="umi" href="' || attr(p_password_url) || '">' || icon('fa-key', ' s'));
         put(l_html, 'Change password</a>');
      end if;
      put(l_html, '<a class="umi" href="' || attr(p_logout_url) || '">');
      put(l_html, icon('fa-sign-out', ' s') || 'Sign out</a></div></div></header>');
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_header_html', p_context => p_user_name);
         raise;
   end get_header_html;

   -- FR-16: the application of the last page opened (if the user still has it), else the first application
   function get_selected_app_code return ptl_app.app_code%type is
      l_app_code ptl_app.app_code%type;
   begin
      select coalesce(
                (select r.app_code
                   from ptl_recent_page_v r
                   join ptl_user_app_v a on a.app_code = r.app_code
                  where r.recent_seq = (
                           select min(r2.recent_seq)
                             from ptl_recent_page_v r2
                             join ptl_user_app_v a2 on a2.app_code = r2.app_code
                        )),
                (select a.app_code from ptl_user_app_v a where a.app_seq = 1)
             )
        into l_app_code
        from dual;
      return l_app_code;
   end get_selected_app_code;

   function get_greeting_html(p_user_name in ptl_user.user_name%type) return clob is
      l_html        clob;
      l_designation varchar2(200 char);
      l_unit        varchar2(200 char);
      l_apps        pls_integer;
      l_menus       pls_integer;
      l_recent      pls_integer;
   begin
      select p.designation, p.unit_name
        into l_designation, l_unit
        from json_table(
                ptl_portal_pkg.get_user_profile_json(p_user_name),
                '$' columns (
                   designation varchar2(200 char) path '$.designation',
                   unit_name   varchar2(200 char) path '$.unit'
                )
             ) p;
      select count(*), coalesce(sum(a.menu_count), 0) into l_apps, l_menus from ptl_user_app_v a;
      select count(*) into l_recent from ptl_recent_page_v r;
      dbms_lob.createtemporary(l_html, true);
      put(l_html, '<div class="greet"><div><h1>' || esc(get_greeting_text(p_user_name)) || '</h1><p>');
      put(l_html, esc(l_designation) || case when l_designation is not null and l_unit is not null then co_dot end
                  || esc(l_unit) || '</p></div><div class="stat">');
      put(l_html, '<div><b>' || l_apps || '</b>applications</div><div><b>' || l_menus || '</b>menus available</div>');
      put(l_html, '<div><b>' || l_recent || '</b>recent pages</div>');
      -- client hook GREETING_DATA (module-v2 PART C1): at most 3 figures, checked by ptl_hook_pkg, escaped here
      for f in (
         select g.label, g.value
           from json_table(ptl_hook_pkg.get_greeting_figures(p_user_name), '$[*]'
                   columns (label varchar2(100 char) path '$.label', value varchar2(100 char) path '$.value')) g
      ) loop
         put(l_html, '<div class="stat-hook"><b>' || esc(f.value) || '</b>' || esc(f.label) || '</div>');
      end loop;
      put(l_html, '</div></div>');
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_greeting_html', p_context => p_user_name);
         raise;
   end get_greeting_html;

   -- Phase 4 (D-170): the badge of an application in set-up (tiles; the switcher has its own in ptl_shell_ui_pkg)
   function setup_badge return varchar2 is
   begin
      return '<span class="ptl-setup-badge">' || esc(ptl_registry_pkg.co_label_in_setup) || '</span>';
   end setup_badge;

   -- Phase 4 (4.4): a banner for the App Admin (and the Module Admin) of applications in set-up, with the two
   -- Admin Console pages that finish the set-up. The pages open the first application in set-up of the user.
   procedure put_setup_banner(p_html in out nocopy clob) is
      l_names varchar2(4000 char);
      l_count pls_integer;
   begin
      select count(*),
             substr(listagg(a.app_name, ', ') within group (order by a.app_seq), 1, 3000)
        into l_count, l_names
        from ptl_user_app_v a
       where a.in_setup = ptl_portal_pkg.co_yes;
      if l_count = 0 then
         return;
      end if;
      put(p_html, '<div class="ptl-setup-banner" role="status">' || icon('fa-wrench') || '<div><b>');
      put(p_html, esc(l_names) || case when l_count = 1 then ' is' else ' are' end || ' in set-up.</b> ');
      put(p_html, 'Continue set-up: <a href="' || attr(apex_page.get_url(
                     p_application => ptl_shell_pkg.co_admin_alias, p_page => ptl_registry_pkg.co_page_users))
                  || '">add users</a>, <a href="' || attr(apex_page.get_url(
                     p_application => ptl_shell_pkg.co_admin_alias, p_page => ptl_registry_pkg.co_page_settings))
                  || '">check app settings</a>.</div></div>');
   end put_setup_banner;

   function get_strip_html return clob is
      l_html         clob;
      l_selected_app ptl_app.app_code%type := get_selected_app_code;
      l_apps  pls_integer;
      l_total pls_integer;
      -- Phase C (D-166): the Admin Console tile is for the Module Admin and every App Admin
      l_admin varchar2(1 char) := ptl_access_pkg.is_console_user(p_user_name => ptl_session_pkg.get_user_name);
   begin
      if l_selected_app is null and l_admin = ptl_portal_pkg.co_no then
         return null;
      end if;
      dbms_lob.createtemporary(l_html, true);
      -- Phase 4 (D-170): only live applications count; one in set-up is shown to its admins with a badge
      select count(*) into l_total from ptl_app a where a.status_code = ptl_registry_pkg.co_status_live;
      select count(*) into l_apps from ptl_user_app_v a;
      put_setup_banner(l_html);
      put(l_html, '<div class="strip"><div class="strip-h"><h2>My applications</h2><span>' || l_apps || ' of ');
      put(l_html, l_total || ' applications assigned to you</span></div>');
      put(l_html, '<button class="arr l" type="button" id="ptl-al" aria-label="Previous applications"');
      put(l_html, ' aria-controls="ptl-track" disabled>' || icon('fa-angle-left') || '</button>');
      put(l_html, '<div class="track" id="ptl-track" tabindex="0" role="region" aria-label="Applications">');
      for r in (
         select a.app_code, a.app_name, a.app_alias, a.home_page_alias, a.icon_class, a.menu_count, a.in_setup
           from ptl_user_app_v a
          order by a.app_seq
      ) loop
         put(l_html, '<a class="tile ptl-app-' || attr(r.app_code) || case when r.app_code = l_selected_app
                        then ' on' end || '" href="' || app_url(r.app_alias, r.home_page_alias));
         put(l_html, '" data-app="' || attr(r.app_code) || '" aria-controls="ptl-panel"');
         put(l_html, case when r.app_code = l_selected_app then ' aria-current="true"' end || '>');
         put(l_html, app_box(r.app_code, r.icon_class) || '<b>' || esc(r.app_name) || '</b>'
                     || case when r.in_setup = ptl_portal_pkg.co_yes then setup_badge end || '<small>' || r.menu_count);
         put(l_html, ' menus</small></a>');
      end loop;
      -- Module Admin and App Admins: a tile to the Admin Console (a plain link, it has no menu panel)
      if l_admin = ptl_portal_pkg.co_yes then
         put(l_html, '<a class="tile ptl-admin-tile" href="' || attr(apex_page.get_url(
                        p_application => ptl_shell_pkg.co_admin_alias, p_page => ptl_shell_pkg.co_home_page_alias)));
         put(l_html, '"><span class="aic">' || icon('fa-cogs') || '</span><b>Admin Console</b>');
         put(l_html, '<small>Settings</small></a>');
      end if;
      put(l_html, '</div><button class="arr r" type="button" id="ptl-ar" aria-label="Next applications"');
      put(l_html, ' aria-controls="ptl-track">' || icon('fa-angle-right') || '</button></div>');
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_strip_html');
         raise;
   end get_strip_html;

   function get_quick_access_html return clob is
      l_html       clob;
      l_max_visits number := 0;
      l_width      pls_integer;
      l_any        boolean := false;
      l_recent     boolean := feature_on(ptl_feature_pkg.co_recent_pages);
      l_recent_yn  varchar2(1 char) := case when l_recent then 'Y' else 'N' end;
   begin
      if not feature_on(ptl_feature_pkg.co_quick_access) then
         return null;
      end if;
      dbms_lob.createtemporary(l_html, true);
      put(l_html, '<aside class="card qa" aria-label="Quick access" tabindex="0"><div class="card-h">');
      put(l_html, icon('fa-history'));
      put(l_html, '<h2>Quick access</h2></div>');
      for r in (
         select r.app_code, r.app_name, r.app_alias, r.icon_class, r.page_alias, r.page_title, r.category_name,
                r.visited_at
           from ptl_recent_page_v r
          where r.recent_seq = 1
            and l_recent_yn = 'Y'
      ) loop
         put(l_html, '<div class="resume"><small>Continue where you left off</small><h3>' || esc(r.page_title));
         put(l_html, '</h3><div class="row"><span class="chip">' || app_mark(r.app_code, r.icon_class, ' s')
                     || esc(r.app_name));
         put(l_html, case when r.category_name is not null then co_dot || esc(r.category_name) end);
         put(l_html, '</span><small>' || esc(get_relative_time_text(r.visited_at)) || '</small></div>');
         put(l_html, '<a class="btn" href="' || app_url(r.app_alias, r.page_alias) || '">Resume ');
         put(l_html, icon('fa-arrow-right', ' s') || '</a></div>');
         l_any := true;
      end loop;
      if not l_any and l_recent then
         put(l_html, '<div class="empty">No recent pages yet.</div>');
      end if;
      if l_recent then
         put(l_html, '<div class="sub">Recent pages</div><ul class="rl">');
         l_any := false;
         for r in (
            select r.app_code, r.app_name, r.app_alias, r.icon_class, r.page_alias, r.page_title, r.visited_at
              from ptl_recent_page_v r
             where r.recent_seq > 1
             order by r.recent_seq
         ) loop
            put(l_html, '<li><a href="' || app_url(r.app_alias, r.page_alias) || '"><span class="dot ptl-app-');
            put(l_html, attr(r.app_code) || '">' || app_mark(r.app_code, r.icon_class, ' s')
                        || '</span><span class="t"><b>');
            put(l_html, esc(r.page_title) || '</b><small>' || esc(r.app_name) || '</small></span><time>');
            put(l_html, esc(get_relative_time_text(r.visited_at)) || '</time></a></li>');
            l_any := true;
         end loop;
         if not l_any then
            put(l_html, '<li class="empty">Pages you open will appear here.</li>');
         end if;
         put(l_html, '</ul>');
      end if;
      if feature_on(ptl_feature_pkg.co_most_used) then
         put(l_html, '<div class="sub">Most used applications</div><div class="mu">');
         select coalesce(max(u.visit_count), 0) into l_max_visits from ptl_most_used_app_v u;
         for r in (
            select u.app_code, u.app_name, u.visit_count, a.app_alias, a.home_page_alias
              from ptl_most_used_app_v u
              join ptl_user_app_v a
                on a.app_code = u.app_code
             order by u.usage_seq
         ) loop
            l_width := least(
                          co_bar_steps_total * co_bar_step,
                          greatest(co_bar_step, ceil(r.visit_count / l_max_visits * co_bar_steps_total) * co_bar_step)
                       );
            put(l_html, '<a href="' || app_url(r.app_alias, r.home_page_alias) || '" class="ptl-app-'
                        || attr(r.app_code));
            put(l_html, '" data-prev="');
            put(l_html, attr(r.app_code) || '"><span>' || esc(r.app_name) || '</span><em>' || r.visit_count);
            put(l_html, case when r.visit_count = 1 then ' visit' else ' visits' end || '</em><span class="bar"><i class="ptl-w-' || l_width || '"></i></span></a>');
         end loop;
         put(l_html, '</div>');
      end if;
      put(l_html, '</aside>');
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_quick_access_html');
         raise;
   end get_quick_access_html;

   function get_panels_html return clob is
      l_html         clob;
      l_selected_app ptl_app.app_code%type := get_selected_app_code;
   begin
      dbms_lob.createtemporary(l_html, true);
      if l_selected_app is null then
         put(l_html, '<div class="card"><div class="empty">No application is assigned to you yet.</div></div>');
         return l_html;
      end if;
      put(l_html, '<section class="card mp" id="ptl-panel" aria-live="polite"');
      put(l_html, ' aria-label="Menus of the selected application">');
      for a in (
         select v.app_code, v.app_name, v.description, v.app_alias, v.home_page_alias, v.icon_class,
                v.menu_count, v.category_count
           from ptl_user_app_v v
          order by v.app_seq
      ) loop
         put(l_html, '<div class="mpb ptl-app-' || attr(a.app_code) || '" data-app="' || attr(a.app_code) || '"');
         put(l_html, case when a.app_code <> l_selected_app then ' hidden' end || '><div class="mp-h">');
         put(l_html, app_box(a.app_code, a.icon_class) || '<div class="t"><h2>' || esc(a.app_name));
         put(l_html, '</h2><p>' || esc(a.description) || case when a.description is not null then co_dot end || a.menu_count || ' menus in ' || a.category_count);
         put(l_html, ' categories</p></div><div class="mp-tools"><input class="inp" type="search" data-filter="');
         put(l_html, attr(a.app_code) || '" placeholder="Filter menus in this app" aria-label="Filter menus"');
         put(l_html, ' autocomplete="off"><a class="btn p sm" href="' || app_url(a.app_alias, a.home_page_alias));
         put(l_html, '">Open app ' || icon('fa-arrow-right', ' s') || '</a></div></div>');
         -- the list is the scroll area of the fit-mode layout (CR-01): focusable and named for keyboard users
         put(l_html, '<div class="mgrid" tabindex="0" role="region" aria-label="Menus of ' || esc(a.app_name) || '">');
         for c in (
            select m.category_seq,
                   m.category_name,
                   m.category_icon,
                   count(m.menu_code) as menu_total
              from ptl_user_menu_v m
             where m.app_code = a.app_code
               and m.menu_code is not null -- an application without menus has no category (module-v1 STEP 4)
             group by m.category_seq, m.category_name, m.category_icon
             order by m.category_seq
         ) loop
            put(l_html, '<div class="mcat"><h3>' || icon(c.category_icon, ' s') || esc(c.category_name));
            put(l_html, '<em>' || c.menu_total || '</em></h3>');
            for n in (
               select m.menu_code, m.menu_name, m.page_alias, m.menu_icon
                 from ptl_user_menu_v m
                where m.app_code = a.app_code and m.category_seq = c.category_seq and m.menu_code is not null
                order by m.menu_seq
            ) loop
               put(l_html, '<a class="mi" href="' || app_url(a.app_alias, n.page_alias, n.menu_code) || '">');
               put(l_html, icon(n.menu_icon, ' s') || '<span>' || esc(n.menu_name) || '</span><span class="go">');
               put(l_html, icon('fa-arrow-right', ' s') || '</span></a>');
            end loop;
            put(l_html, '</div>');
         end loop;
         put(l_html, '</div><div class="empty" hidden>No menu matches this filter.</div><div class="mp-f">');
         put(l_html, icon('fa-th-large', ' s') || 'Hover another application above to switch menus. Clicking a menu ');
         put(l_html, 'opens it inside ' || esc(a.app_name) || '.</div></div>');
      end loop;
      put(l_html, '</section>');
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_panels_html');
         raise;
   end get_panels_html;

   function get_login_brand_html(
      p_brand_html in varchar2,
      p_subtitle   in varchar2 default null
   ) return clob is
      l_html   clob;
      l_pos    pls_integer := 0;
      l_layout varchar2(30 char) := ptl_brand_pkg.get_signin_layout;
   begin
      dbms_lob.createtemporary(l_html, true);
      -- module-v2b (D-160): the layout in effect names the panel (class ptl-sl--<layout>); ptl-login.css arranges the
      -- page from it. HERO and SIDE_PANEL may show the uploaded picture (decorative), else the theme gradient.
      put(l_html, '<div class="lgb ptl-sl ptl-sl--' || lower(replace(l_layout, '_', '-')) || '" data-ptl-signin="'
                  || attr(l_layout) || '">');
      put(l_html, ptl_brand_pkg.get_signin_background_html(p_layout_code => l_layout));
      put(l_html, '<div class="brand">' || p_brand_html);
      put(l_html, case when p_subtitle is not null
                       then '<span class="lgsub">' || esc(p_subtitle) || '</span>' end);
      put(l_html, '</div><div class="lgcopy"><h1>' || esc(ptl_config_pkg.get_text(p_param_code => co_param_login_head))
                  || '</h1><p>'
                   || esc(ptl_config_pkg.get_text(p_param_code => co_param_login_text)) || '</p></div>');
      put(l_html, '<div class="lgpic" aria-hidden="true">');
      for r in (
         select a.icon_class
           from ptl_app a
          where a.status_code = ptl_registry_pkg.co_status_live
          order by a.display_seq
          fetch first co_login_icon_count rows only
      ) loop
         put(l_html, '<span' || case when mod(l_pos, co_login_accent_step) = co_login_accent_pos
                                     then ' class="k"' end || '>' || icon(r.icon_class) || '</span>');
         l_pos := l_pos + 1;
      end loop;
      put(l_html, '</div></div>');
      return l_html;
   exception
      when others then
         log_unexpected(p_routine => 'get_login_brand_html');
         raise;
   end get_login_brand_html;

   function get_app_colour_css return clob is
      l_css clob;
   begin
      dbms_lob.createtemporary(l_css, true);
      for r in (
         select a.app_code, a.color_hex
           from ptl_app a
          where a.is_active = ptl_portal_pkg.co_yes
          order by a.display_seq
      ) loop
         put(l_css, '.ptl-app-' || r.app_code || '{--c:' || r.color_hex || '}');
      end loop;
      for i in 1 .. co_bar_steps_total loop
         put(l_css, '.ptl-w-' || (i * co_bar_step) || '{width:' || (i * co_bar_step) || '%}');
      end loop;
      return l_css;
   exception
      when others then
         log_unexpected(p_routine => 'get_app_colour_css');
         raise;
   end get_app_colour_css;

   procedure serve_app_colour_css is
   begin
      owa_util.mime_header(co_mime_css, false, co_charset_utf8);
      htp.p(co_hdr_cache_control);
      htp.p(co_hdr_nosniff);
      owa_util.http_header_close;
      apex_util.prn(p_clob => get_app_colour_css, p_escape => false);
   exception
      when others then
         log_unexpected(p_routine => 'serve_app_colour_css');
         raise;
   end serve_app_colour_css;

   procedure serve_menu_search_json(p_user_name in ptl_user.user_name%type) is
   begin
      owa_util.mime_header(co_mime_json, false, co_charset_utf8);
      htp.p(co_hdr_cache_control);
      htp.p(co_hdr_nosniff);
      owa_util.http_header_close;
      -- client hook BEFORE_MENU_BUILD (module-v2 PART C1): an Ajax call has no before-header process
      ptl_hook_pkg.prepare_menu_filter(p_user_name => p_user_name, p_app_code => ptl_shell_pkg.get_app_code);
      -- GLOBAL_SEARCH off: the search service answers an empty list
      apex_util.prn(p_clob => case when feature_on(ptl_feature_pkg.co_global_search)
                                  then ptl_portal_pkg.get_user_apps_json(p_user_name) else '[]' end,
                    p_escape => false);
   exception
      when others then
         log_unexpected(p_routine => 'serve_menu_search_json', p_context => p_user_name);
         raise;
   end serve_menu_search_json;

end ptl_portal_ui_pkg;
/

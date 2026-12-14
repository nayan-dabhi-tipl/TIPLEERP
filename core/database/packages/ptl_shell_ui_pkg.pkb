create or replace package body ptl_shell_ui_pkg is
   -- Markup of the application menu (see the spec). Class names (ptl-shell.css):
   --   .ptl-amenu.ptl-pos-top|left|right.ptl-disp-both|label|icon   the block;
   --                     data-first-visit Y|N, data-scope ALL|APP|NONE
   --   .ptl-amenu-tools  switcher (.ptl-sw) and search (.ptl-asearch)
   --   .ptl-amenu-list   Dashboard, then one li.ptl-amenu-cat per category: TOP a disclosure button and a list,
   --                     LEFT/RIGHT a heading and the list; .ptl-amenu-text is the visible name (hidden in icon-only
   --                     mode, the link keeps it as accessible name; data-tip gives the tooltip on hover and focus)
   --   dialog.ptl-mdlg   first visit and Customize menu
   -- Every text and URL is escaped with apex_escape; codes are checked against patterns before they become classes.

   co_module_name   constant varchar2(30 char) := 'ptl_shell_ui_pkg';
   co_yes           constant varchar2(1 char) := 'Y';
   co_no            constant varchar2(1 char) := 'N';
   co_pos_top       constant ptl_menu_position.position_code%type := 'TOP';
   co_pos_left      constant ptl_menu_position.position_code%type := 'LEFT';
   co_pos_right     constant ptl_menu_position.position_code%type := 'RIGHT';
   co_disp_both     constant ptl_menu_display.display_code%type := 'ICON_LABEL';
   co_disp_label    constant ptl_menu_display.display_code%type := 'LABEL';
   co_disp_icon     constant ptl_menu_display.display_code%type := 'ICON';
   co_icon_pattern  constant varchar2(30 char) := '^fa-[a-z0-9-]{1,50}$';
   co_icon_default  constant varchar2(30 char) := 'fa-file-o';
   co_icon_home     constant varchar2(30 char) := 'fa-home';
   co_preview_cats  constant pls_integer := 4;
   co_label_home    constant varchar2(30 char) := 'Dashboard';
   co_label_switch  constant varchar2(60 char) := 'Switch application';
   co_label_search  constant varchar2(30 char) := 'Search menus';
   co_label_custom  constant varchar2(30 char) := 'Customize menu';
   co_param_min_chars constant ptl_config_param.param_code%type := 'SEARCH_MIN_CHARS';
   co_param_max_hits  constant ptl_config_param.param_code%type := 'SEARCH_MAX_RESULTS';
   co_param_def_pos   constant ptl_config_param.param_code%type := 'DEFAULT_MENU_POSITION';
   co_param_def_disp  constant ptl_config_param.param_code%type := 'DEFAULT_MENU_DISPLAY';
   co_mime_json     constant varchar2(30 char) := 'application/json';
   co_charset_utf8  constant varchar2(10 char) := 'utf-8';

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

   function esc(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html(p_text);
   end esc;

   function attr(p_text in varchar2) return varchar2 is
   begin
      return apex_escape.html_attribute(p_text);
   end attr;

   function icon(p_class in varchar2) return varchar2 is
   begin
      return '<span class="ptl-amenu-icon fa '
             || case when regexp_like(p_class, co_icon_pattern) then p_class else co_icon_default end
             || '" aria-hidden="true"></span>';
   end icon;

   function text_span(p_text in varchar2) return varchar2 is
   begin
      return '<span class="ptl-amenu-text">' || esc(p_text) || '</span>';
   end text_span;

   function css_code(p_code in varchar2) return varchar2 is
   begin
      return lower(replace(p_code, '_', '-'));
   end css_code;

   procedure reply_json(p_json in clob) is
   begin
      owa_util.mime_header(co_mime_json, false, co_charset_utf8);
      htp.p('Cache-Control: no-cache');
      htp.p('X-Content-Type-Options: nosniff');
      owa_util.http_header_close;
      apex_util.prn(p_clob => p_json, p_escape => false);
   end reply_json;

   -- ---------------------------------------------------------------- the menu block
   function has_app_menu return varchar2 is
      l_app_code ptl_app.app_code%type := ptl_shell_pkg.get_app_code;
      l_count    pls_integer;
   begin
      if l_app_code is null or not apex_authentication.is_authenticated then
         return co_no;
      end if;
      select count(*)
        into l_count
        from ptl_user_menu_v um
       where um.app_code = l_app_code
         and um.menu_code is not null;
      return case when l_count > 0 then co_yes else co_no end;
   exception
      when ptl_portal_pkg.e_user_not_found then
         return co_no;
      when others then
         log_unexpected(p_routine => 'has_app_menu', p_context => l_app_code);
         raise;
   end has_app_menu;

   function can_customize_menu return varchar2 is
   begin
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_menu_customize_dialog) = co_yes then
         return has_app_menu;
      end if;
      return co_no;
   end can_customize_menu;

   procedure render_switcher(p_app_code in varchar2) is
   begin
      htp.p('<div class="ptl-sw">');
      htp.p('<button type="button" class="ptl-sw-btn" aria-expanded="false" aria-controls="ptl-sw-list" data-tip="'
            || attr(co_label_switch) || '">' || icon('fa-th-large') || text_span(ptl_shell_pkg.get_app_name)
            || '<span class="ptl-vh"> - ' || esc(co_label_switch) || '</span>'
            || '<span class="ptl-sw-caret fa fa-chevron-down" aria-hidden="true"></span></button>');
      htp.p('<ul class="ptl-sw-list" id="ptl-sw-list" hidden>');
      for a in (
         select ua.app_code,
                ua.app_name,
                ua.app_alias,
                ua.home_page_alias,
                ua.icon_class,
                ua.in_setup
           from ptl_user_app_v ua
          order by ua.app_seq
      ) loop
         htp.p('<li><a href="'
               || attr(ptl_shell_pkg.get_page_url(p_app_alias => a.app_alias, p_page_alias => a.home_page_alias)) || '"'
               || case when a.app_code = p_app_code then ' aria-current="true"' end || '>'
               || coalesce(ptl_brand_pkg.get_app_logo_html(p_app_code => a.app_code, p_alt => null,
                                                           p_class => 'ptl-amenu-icon'), icon(a.icon_class))
               || '<span>' || esc(a.app_name) || '</span>'
               -- Phase 4 (D-170): an application in set-up, seen only by the Module Admin and its App Admins
               || case when a.in_setup = co_yes
                       then '<span class="ptl-setup-badge">' || esc(ptl_registry_pkg.co_label_in_setup) || '</span>'
                  end || '</a></li>');
      end loop;
      htp.p('</ul></div>');
   end render_switcher;

   procedure render_search is
   begin
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_global_search) = co_no then
         return;
      end if;
      htp.p('<div class="ptl-asearch" role="search">'
            || '<label class="ptl-vh" for="ptl-asearch-input">' || esc(co_label_search) || '</label>'
            || '<span class="ptl-asearch-icon fa fa-search" aria-hidden="true"></span>'
            || '<input type="search" id="ptl-asearch-input" class="ptl-asearch-input" placeholder="'
            || attr(co_label_search) || '" autocomplete="off" role="combobox" aria-expanded="false"'
            || ' aria-controls="ptl-asearch-list" aria-autocomplete="list" data-min-chars="'
            || attr(to_char(ptl_config_pkg.get_number(p_param_code => co_param_min_chars))) || '" data-max-results="'
            || attr(to_char(ptl_config_pkg.get_number(p_param_code => co_param_max_hits))) || '">'
            || '<ul class="ptl-asearch-list" id="ptl-asearch-list" role="listbox" aria-label="'
            || attr(co_label_search) || '" hidden></ul></div>');
   end render_search;

   procedure render_dialog(
      p_app_name in varchar2,
      p_position in varchar2,
      p_display  in varchar2,
      p_scope    in varchar2
   ) is
      l_default_pos ptl_menu_position.position_code%type :=
         ptl_config_pkg.get_text(p_param_code => co_param_def_pos);
      l_default_name ptl_menu_position.position_name%type;
      l_count        pls_integer := 0;
   begin
      select max(mp.position_name) into l_default_name from ptl_menu_position mp where mp.position_code = l_default_pos;
      htp.p('<dialog class="ptl-mdlg" id="ptl-mdlg" aria-labelledby="ptl-mdlg-title" data-pos="' || attr(p_position)
            || '" data-disp="' || attr(p_display) || '" data-first-title="'
            || attr('How do you want the ' || p_app_name || ' menu?') || '" data-custom-title="'
            || attr(co_label_custom || ' - ' || p_app_name) || '">');
      htp.p('<div class="ptl-mdlg-body">');
      htp.p('<h2 class="ptl-mdlg-title" id="ptl-mdlg-title">' || esc(co_label_custom || ' - ' || p_app_name)
            || '</h2>');
      htp.p('<p class="ptl-mdlg-hint">You can change this at any time with ' || esc(co_label_custom) || '.</p>');
      htp.p('<fieldset class="ptl-mdlg-group"><legend>Position</legend><div class="ptl-mdlg-cards">');
      for p in (select mp.position_code, mp.position_name, mp.description
                  from ptl_menu_position mp order by mp.display_seq) loop
         htp.p('<label class="ptl-mdlg-card"><input type="radio" name="ptlMenuPos" value="' || attr(p.position_code)
               || '"'
               || case when p.position_code = p_position then ' checked' end || '>'
               || '<span class="ptl-mdlg-pic ptl-pic-' || css_code(p.position_code) || '" aria-hidden="true">'
               || '<i></i><i></i></span><b>' || esc(p.position_name) || '</b>'
               || case when p.description is not null then '<small>' || esc(p.description) || '</small>' end
               || '</label>');
      end loop;
      htp.p('</div></fieldset>');
      htp.p('<fieldset class="ptl-mdlg-group"><legend>Style</legend><div class="ptl-mdlg-cards">');
      for d in (select md.display_code, md.display_name, md.description
                  from ptl_menu_display md order by md.display_seq) loop
         htp.p('<label class="ptl-mdlg-card"><input type="radio" name="ptlMenuDisp" value="' || attr(d.display_code)
               || '"' || case when d.display_code = p_display then ' checked' end || '>'
               || '<span class="ptl-mdlg-pic ptl-pic-' || css_code(d.display_code) || '" aria-hidden="true">'
               || '<i></i><i></i></span><b>' || esc(d.display_name) || '</b>'
               || case when d.description is not null then '<small>' || esc(d.description) || '</small>' end
               || '</label>');
      end loop;
      htp.p('</div></fieldset>');
      -- live preview: the first categories of this application; the look follows the choice (CSS on data-pos/disp)
      htp.p('<div class="ptl-mdlg-preview" aria-hidden="true"><span class="ptl-mdlg-prevbar"></span><ul>');
      for c in (
         select um.category_name,
                max(um.category_icon) as category_icon
           from ptl_user_menu_v um
          where um.app_code = ptl_shell_pkg.get_app_code
            and um.menu_code is not null
          group by um.category_name, um.category_seq
          order by um.category_seq
      ) loop
         l_count := l_count + 1;
         exit when l_count > co_preview_cats;
         htp.p('<li>' || icon(c.category_icon) || text_span(c.category_name) || '</li>');
      end loop;
      htp.p('</ul></div>');
      htp.p('<label class="ptl-mdlg-all"><input type="checkbox" name="ptlMenuAll" value="Y"'
            || case when p_scope <> 'APP' then ' checked' end || '> Use this setting for all my applications</label>');
      htp.p('<p class="ptl-mdlg-status" role="status" aria-live="polite"></p>');
      htp.p('<div class="ptl-mdlg-buttons">'
            || '<button type="button" class="t-Button ptl-mdlg-skip" data-pos="' || attr(l_default_pos)
            || '" data-disp="'
            || attr(ptl_config_pkg.get_text(p_param_code => co_param_def_disp)) || '">Skip, use default ('
            || esc(coalesce(l_default_name, l_default_pos)) || ')</button>'
            || '<button type="button" class="t-Button ptl-mdlg-cancel">Cancel</button>'
            || '<button type="button" class="t-Button t-Button--hot ptl-mdlg-apply" data-first-label="Apply and open"'
            || ' data-custom-label="Apply">Apply</button></div>');
      htp.p('</div></dialog>');
   end render_dialog;

   procedure render_app_menu is
      l_app_code ptl_app.app_code%type := ptl_shell_pkg.get_app_code;
      l_app_name ptl_app.app_name%type := ptl_shell_pkg.get_app_name;
      l_page     varchar2(255 char) := ptl_shell_pkg.get_page_alias;
      l_pref     json_object_t;
      l_position ptl_menu_position.position_code%type;
      l_display  ptl_menu_display.display_code%type;
      l_scope    varchar2(4 char);
      l_is_set   varchar2(1 char);
      l_top      boolean;
      l_cat      varchar2(100 char) := '~';
      l_cat_no   pls_integer := 0;
      l_home     boolean := l_page = ptl_shell_pkg.co_home_page_alias;
   begin
      l_pref := json_object_t.parse(ptl_portal_pkg.get_menu_pref_json(ptl_session_pkg.get_user_name, l_app_code));
      l_position := l_pref.get_string('position');
      l_display  := l_pref.get_string('display');
      l_scope    := l_pref.get_string('scope');
      l_is_set   := l_pref.get_string('isSet');
      if l_position is null or l_position not in (co_pos_top, co_pos_left, co_pos_right) then
         l_position := co_pos_top;
      end if;
      if l_display is null or l_display not in (co_disp_both, co_disp_label, co_disp_icon) then
         l_display := co_disp_both;
      end if;
      l_top := l_position = co_pos_top;
      htp.p('<div class="ptl-amenu ptl-pos-' || css_code(l_position) || ' ptl-disp-'
            || case l_display when co_disp_both then 'both' when co_disp_label then 'label' else 'icon' end
            || '" data-first-visit="' || case when l_is_set = co_yes then co_no else co_yes end
            || '" data-scope="' || attr(l_scope) || '">');
      htp.p('<nav class="ptl-amenu-nav" aria-label="' || attr(l_app_name || ' menu') || '">');
      htp.p('<div class="ptl-amenu-tools">');
      render_switcher(l_app_code);
      render_search;
      htp.p('</div>');
      htp.p('<ul class="ptl-amenu-list">');
      htp.p('<li class="ptl-amenu-home"><a class="ptl-amenu-link" href="'
            || attr(apex_page.get_url(p_page => ptl_shell_pkg.co_home_page_alias)) || '" data-tip="'
            || attr(co_label_home) || '"' || case when l_home then ' aria-current="page"' end || '>'
            || icon(co_icon_home)
            || text_span(co_label_home) || '</a></li>');
      for m in (
         select um.category_code,
                um.category_name,
                um.category_icon,
                um.menu_code,
                um.menu_name,
                um.page_alias,
                um.menu_icon
           from ptl_user_menu_v um
          where um.app_code = l_app_code
            and um.menu_code is not null
          order by um.category_seq,
                   um.menu_seq
      ) loop
         if m.category_code <> l_cat then
            if l_cat <> '~' then
               htp.p('</ul></li>');
            end if;
            l_cat := m.category_code;
            l_cat_no := l_cat_no + 1;
            htp.p('<li class="ptl-amenu-cat">');
            if l_top then
               htp.p('<button type="button" class="ptl-amenu-catbtn" aria-expanded="false" aria-controls="ptl-amenu-c'
                     || l_cat_no || '" data-tip="' || attr(m.category_name) || '">' || icon(m.category_icon)
                     || text_span(m.category_name)
                     || '<span class="ptl-amenu-caret fa fa-chevron-down" aria-hidden="true"></span></button>');
               htp.p('<ul class="ptl-amenu-sub" id="ptl-amenu-c' || l_cat_no || '" hidden>');
            else
               htp.p('<span class="ptl-amenu-cathead" id="ptl-amenu-h' || l_cat_no || '">' || icon(m.category_icon)
                     || text_span(m.category_name) || '</span>');
               htp.p('<ul class="ptl-amenu-sub" id="ptl-amenu-c' || l_cat_no || '" aria-labelledby="ptl-amenu-h'
                     || l_cat_no || '">');
            end if;
         end if;
         htp.p('<li><a class="ptl-amenu-link" href="'
               || attr(ptl_shell_pkg.get_menu_url(p_page_alias => m.page_alias, p_menu_code => m.menu_code))
               || '" data-tip="' || attr(m.menu_name) || '"'
               || case when upper(m.page_alias) = l_page then ' aria-current="page"' end || '>'
               || icon(m.menu_icon) || text_span(m.menu_name) || '</a></li>');
      end loop;
      if l_cat <> '~' then
         htp.p('</ul></li>');
      end if;
      htp.p('</ul>');
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_menu_customize_dialog) = co_yes then
         htp.p('<button type="button" class="ptl-amenu-customize" data-ptl-menu-customize data-tip="'
               || attr(co_label_custom) || '">' || icon('fa-sliders') || text_span(co_label_custom) || '</button>');
      end if;
      htp.p('</nav>');
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_menu_customize_dialog) = co_yes then
         render_dialog(p_app_name => l_app_name, p_position => l_position, p_display => l_display, p_scope => l_scope);
      end if;
      htp.p('</div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_app_menu', p_context => l_app_code || ':' || l_page);
         raise;
   end render_app_menu;

   -- ---------------------------------------------------------------- Ajax
   procedure serve_save_menu_pref is
      l_json clob;
   begin
      begin
         ptl_portal_pkg.save_menu_pref(
            p_user_name     => ptl_session_pkg.get_user_name,
            p_app_code      => ptl_shell_pkg.get_app_code,
            p_position_code => upper(apex_application.g_x01),
            p_display_code  => upper(apex_application.g_x02),
            p_apply_to_all  => case when apex_application.g_x03 = co_yes then co_yes else co_no end
         );
         l_json := '{"saved":true}';
      exception
         when ptl_portal_pkg.e_invalid_menu_pref then
            l_json := '{"saved":false,"message":"Choose a menu position and a menu style."}';
      end;
      reply_json(l_json);
   exception
      when others then
         log_unexpected(p_routine => 'serve_save_menu_pref', p_context => apex_application.g_x01 || ':'
                                                                         || apex_application.g_x02);
         raise;
   end serve_save_menu_pref;

   procedure serve_reset_menu_pref is
   begin
      ptl_portal_pkg.reset_menu_pref(p_user_name => ptl_session_pkg.get_user_name);
      reply_json('{"saved":true}');
   exception
      when others then
         log_unexpected(p_routine => 'serve_reset_menu_pref');
         raise;
   end serve_reset_menu_pref;

   procedure serve_app_search_json is
      l_list json_array_t := json_array_t();
      l_item json_object_t;
   begin
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_global_search) = co_yes then
         ptl_hook_pkg.prepare_menu_filter(p_user_name => ptl_session_pkg.get_user_name,
                                          p_app_code  => ptl_shell_pkg.get_app_code);
         for m in (
            select ua.app_code,
                   ua.app_name,
                   ua.app_alias,
                   um.category_name,
                   um.menu_code,
                   um.menu_name,
                   um.page_alias,
                   um.menu_icon
              from ptl_user_app_v ua
              join ptl_user_menu_v um
                on um.app_code = ua.app_code
             where um.menu_code is not null
             order by ua.app_seq,
                      um.category_seq,
                      um.menu_seq
         ) loop
            l_item := json_object_t();
            l_item.put('app', m.app_name);
            l_item.put('cat', m.category_name);
            l_item.put('name', m.menu_name);
            l_item.put('icon', case when regexp_like(m.menu_icon, co_icon_pattern) then m.menu_icon
                                    else co_icon_default end);
            -- module-v2b: the application logo next to the application name of a hit (light and optional dark url)
            l_item.put('logo', ptl_brand_pkg.get_app_logo_url(p_app_code => m.app_code));
            l_item.put('logoDark', ptl_brand_pkg.get_app_logo_url(p_app_code     => m.app_code,
                                                                   p_variant_code => ptl_brand_pkg.co_variant_dark));
            l_item.put('url', ptl_shell_pkg.get_page_url(p_app_alias  => m.app_alias,
                                                         p_page_alias => m.page_alias,
                                                         p_menu_code  => m.menu_code));
            l_list.append(l_item);
         end loop;
      end if;
      reply_json(l_list.to_clob);
   exception
      when others then
         log_unexpected(p_routine => 'serve_app_search_json');
         raise;
   end serve_app_search_json;

end ptl_shell_ui_pkg;
/

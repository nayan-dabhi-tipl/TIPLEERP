create or replace package body ptl_shell_pkg is

   co_module_name     constant varchar2(30 char)  := 'ptl_shell_pkg';
   co_setting_app     constant varchar2(30 char)  := 'APP_CODE';
   co_label_home      constant varchar2(30 char)  := 'Home';
   co_label_crumbs    constant varchar2(30 char)  := 'Breadcrumb';
   co_html_app_open   constant varchar2(60 char)  := '<span class="ptl-app-name">';
   co_html_span_close constant varchar2(10 char)  := '</span>';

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

   function get_page_alias return varchar2 is
      l_alias apex_application_pages.page_alias%type;
   begin
      select max(upper(p.page_alias))
        into l_alias
        from apex_application_pages p
       where p.application_id = to_number(sys_context('APEX$SESSION', 'APP_ID'))
         and p.page_id = to_number(v('APP_PAGE_ID'));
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
   begin
      return ptl_portal_pkg.get_header_html(p_logo_url => p_logo_url)
             || co_html_app_open || apex_escape.html(get_app_name) || co_html_span_close;
   exception
      when others then
         log_unexpected(p_routine => 'get_app_header_html');
         raise;
   end get_app_header_html;

   function get_menu_url(
      p_page_alias in varchar2,
      p_menu_code  in varchar2
   ) return varchar2 is
   begin
      return apex_page.get_url(p_page => p_page_alias);
   exception
      when others then
         log_unexpected(p_routine => 'get_menu_url ' || p_menu_code);
         raise;
   end get_menu_url;

   procedure render_breadcrumb is
      l_alias apex_application_pages.page_alias%type := get_page_alias;
      l_title apex_application_pages.page_title%type;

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
      htp.p('<nav class="ptl-crumbs" aria-label="' || co_label_crumbs || '"><ol class="t-Breadcrumb">');
      item(p_label => co_label_home, p_url => get_portal_url, p_current => false);
      item(
         p_label   => get_app_name,
         p_url     => apex_page.get_url(p_page => co_home_page_alias),
         p_current => l_alias = co_home_page_alias
      );
      if coalesce(l_alias, '-') <> co_home_page_alias then
         item(p_label => l_title, p_url => null, p_current => true);
      end if;
      htp.p('</ol></nav>');
   exception
      when others then
         log_unexpected(p_routine => 'render_breadcrumb');
         raise;
   end render_breadcrumb;

end ptl_shell_pkg;
/

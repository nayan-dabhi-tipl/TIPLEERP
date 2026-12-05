create or replace package ptl_shell_pkg is
   -- =================================================================================================
   -- In-app shell of the business applications ("Phase 04 lite", demo-ready T02, D-131): the header with the company
   -- brand and the application name, the URL of the portal ("All apps"), the URL of a menu entry and the breadcrumb
   -- Home > Application > Page. Used by the master application (subscribed by the starter and every copy) and by the
   -- view ptl_app_menu_list_v (the left menu). All markup is escaped here (route R3, D-063). Nothing here commits.
   -- Every function needs an APEX session of a business application (APP_CODE setting).
   -- =================================================================================================

   -- alias of the core portal application and of the home page of every application (D-018)
   co_portal_alias    constant varchar2(30 char) := 'PTL-PORTAL';
   co_home_page_alias constant varchar2(30 char) := 'HOME';

   -- co_home_page_alias for SQL (a package constant can not be read in SQL on 19c)
   function get_home_page_alias return varchar2;

   -- the code of the current business application (application setting APP_CODE); null outside APEX
   function get_app_code return varchar2;

   -- the name of the current business application: ptl_app.app_name of APP_CODE, otherwise the APEX application name
   function get_app_name return varchar2;

   -- the page alias of the current page (upper case), null outside APEX
   function get_page_alias return varchar2;

   -- the URL of the portal home page in the current session ("All apps")
   function get_portal_url return varchar2;

   -- the header brand of a business application: the company brand of ptl_portal_pkg.get_header_html followed by the
   -- application name (escaped)
   function get_app_header_html(p_logo_url in varchar2) return varchar2;

   -- the URL of a menu entry of the current application: its page (by page alias) in the current session
   function get_menu_url(
      p_page_alias in varchar2,
      p_menu_code  in varchar2
   ) return varchar2;

   -- writes the breadcrumb Home (portal) > Application (its home) > Page (current page title) with htp; on the home
   -- page of the application the application is the current entry. No heading element (the page has its own h1).
   procedure render_breadcrumb;
end ptl_shell_pkg;
/

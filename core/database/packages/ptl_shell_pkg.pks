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
   co_admin_alias     constant varchar2(30 char) := 'PTL-ADMIN';
   co_home_page_alias constant varchar2(30 char) := 'HOME';
   -- alias of the Coming soon page of every application made from the starter (demo-ready T03)
   co_coming_soon_alias constant varchar2(30 char) := 'COMING-SOON';

   -- co_home_page_alias for SQL (a package constant can not be read in SQL on 19c)
   function get_home_page_alias return varchar2;

   -- the URL of the home page of the current application (Phase 7 step 2b, D-175: the menu view ptl_app_menu_list_v
   -- calls this instead of apex_page, so the view uses only objects of the portal schema and SELECT on it can be
   -- granted to an application schema)
   function get_home_url return varchar2;

   -- the code of the current business application (application setting APP_CODE); null outside APEX
   function get_app_code return varchar2;

   -- the name of the current business application: ptl_app.app_name of APP_CODE, otherwise the APEX application name
   function get_app_name return varchar2;

   -- the page alias of the current page (upper case), null outside APEX. On the Coming soon page with the code of a
   -- menu entry the user may see as the request value, the page alias of that menu entry (left menu, breadcrumb, visits).
   function get_page_alias return varchar2;

   -- the URL of the portal home page in the current session ("All apps")
   function get_portal_url return varchar2;

   -- the header brand of a business application: the company brand of ptl_portal_pkg.get_header_html followed by the
   -- application name (escaped)
   function get_app_header_html(p_logo_url in varchar2) return varchar2;

   -- THE core rule for the URL of a page of a business application (demo-ready T03): the page itself when the
   -- application has a page with that alias; otherwise the Coming soon page of that application with the menu code as
   -- the request value (p_menu_code, or found in ptl_menu by the page alias); otherwise the application home. The set of
   -- existing pages is cached for co_cache_seconds (pages change only with an import). Used by the portal and the menu.
   -- When the application has no APEX application at all (not built yet), the portal's Coming soon page is used.
   function get_page_url(
      p_app_alias  in varchar2,
      p_page_alias in varchar2,
      p_menu_code  in varchar2 default null
   ) return varchar2;

   -- the URL of a menu entry of the current application (get_page_url of the current application)
   function get_menu_url(
      p_page_alias in varchar2,
      p_menu_code  in varchar2
   ) return varchar2;

   -- writes the breadcrumb Home (portal) > Application (its home) > Category (menu category of the page, no link,
   -- Phase 04 full) > Page (current page title) with htp; on the home page of the application the application is the
   -- current entry. No heading element (the page has its own h1).
   procedure render_breadcrumb;

   -- writes the body of the Coming soon page: the menu entry p_menu_code of the current application, checked against the
   -- menus the signed-in user may see (an unknown code shows a neutral text and nothing from the URL), its category, the
   -- application name, the badge "Coming soon" and links to the application home and All apps. One h1.
   procedure render_coming_soon(p_menu_code in varchar2);

   -- the portal's Coming soon page for an application that is registered but has no APEX application yet
   -- (module-v1 STEP 5c). p_request = <APP ALIAS>.<MENU CODE> or <APP ALIAS>. (get_page_url builds it). Only an
   -- application the signed-in user may use is named; anything else shows the neutral text. One h1.
   procedure render_portal_coming_soon(p_request in varchar2);

   -- writes the home page of a business application (demo-ready T04): h1 = application name, then per category (h2) one
   -- Universal Theme card per menu entry the user may see (icon, name, link by get_menu_url); escaped markup
   procedure render_app_home;

   -- prints the footer of every page (Phase 11, D-183): the company and the year at the left, the application and the
   -- release of the module at the right
   procedure render_footer;

   -- records the visit of the current page in ptl_activity_log through ptl_portal_pkg.record_page_visit (never raises,
   -- D-026); a visit of the Coming soon page is recorded as the visit of its menu entry (alias and name)
   procedure record_page_visit;
end ptl_shell_pkg;
/

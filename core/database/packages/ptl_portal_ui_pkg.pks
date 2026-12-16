create or replace package ptl_portal_ui_pkg is

   -- Markup and files of the portal landing page and the sign-in pages (Phase 03, route R3 of D-063): HTML that
   -- APEX built-in components cannot match is generated here, like ptl_portal_pkg.get_header_html.
   -- Rules for every function:
   -- every value goes through apex_escape, no style attribute, no script, no event handler (strict CSP, D-046).
   -- The data comes from the views ptl_user_app_v, ptl_user_menu_v, ptl_recent_page_v and ptl_most_used_app_v,
   -- so the functions need an APEX session (the views read the APEX user).

   -- Good morning / afternoon / evening, first name. p_hour (0-23) is for tests; null = hour of the session.
   function get_greeting_text(
      p_user_name in ptl_user.user_name%type,
      p_hour      in pls_integer default null
   ) return varchar2;

   -- just now, N min ago, N hours ago, yesterday, N days ago. p_visited_at is the ISO text of the JSON
   -- (YYYY-MM-DDTHH24:MI:SSZ, UTC).
   function get_relative_time_text(
      p_visited_at in varchar2,
      p_now        in timestamp with time zone default systimestamp
   ) return varchar2;

   -- Header of the landing page: brand (p_brand_html is the escaped html of PTL_HEADER_HTML), global menu search,
   -- notifications button, user menu with Reset menu preferences and Sign out. The three urls are plain urls.
   function get_header_html(
      p_user_name   in ptl_user.user_name%type,
      p_brand_html  in varchar2,
      p_search_url  in varchar2,
      p_reset_url   in varchar2,
      p_logout_url  in varchar2,
      p_password_url in varchar2 default null   -- fix 11-1: without it the user menu has no entry Change password
   ) return clob;

   -- Region "Greeting": greeting with the first name, designation and unit, and the three counts.
   function get_greeting_html(p_user_name in ptl_user.user_name%type) return clob;

   -- Region "My applications": the strip of application tiles with the arrows (null if no application is assigned).
   function get_strip_html return clob;

   -- Region "Quick access": Continue where you left off, Recent pages and Most used applications.
   function get_quick_access_html return clob;

   -- Region "Menus": the menu panel of every application, only the selected one is visible (FR-16).
   function get_panels_html return clob;

   -- Brand panel of the sign-in pages (all applications): brand, headline, text and the application icon grid.
   -- p_brand_html is the escaped html of PTL_HEADER_HTML; p_subtitle (optional) is plain text, e.g. the app name.
   function get_login_brand_html(
      p_brand_html in varchar2,
      p_subtitle   in varchar2 default null
   ) return clob;

   -- The css of the application colours (one rule per active application and the bar width classes).
   function get_app_colour_css return clob;

   -- Application process PTL_APP_COLOUR_CSS: one rule .ptl-app-<CODE>{--c:#rrggbb} per active application, no-cache.
   procedure serve_app_colour_css;

   -- Application process PTL_MENU_SEARCH: the menu index (get_user_apps_json) of the user as application/json.
   procedure serve_menu_search_json(p_user_name in ptl_user.user_name%type);

end ptl_portal_ui_pkg;
/

create or replace package ptl_portal_pkg is
   -- =================================================================================================
   -- Portal API used by the Portal application (landing page) and by every business application:
   --    access check, apps and menus for the landing page, recent pages, most used apps,
   --    menu layout preference, page visit logging, theme tokens and branding.
   -- APEX page processes, authorization schemes and Ajax callbacks call this package only.
   -- The caller controls the transaction; nothing here commits.
   -- =================================================================================================

   co_yes constant varchar2(1 char) := 'Y';
   co_no  constant varchar2(1 char) := 'N';

   -- business key of the header logo in ptl_brand_asset; used by the application process that serves the logo
   co_asset_header_logo constant ptl_brand_asset.asset_code%type := 'HEADER_LOGO';

   -- business key of the administrator role (ptl_role.role_code); the only place the code is written in code
   co_role_admin constant ptl_role.role_code%type := 'ERP_ADMIN';

   co_err_user_not_found        constant pls_integer := -20201;
   co_err_app_not_found         constant pls_integer := -20202;
   co_err_no_app_access         constant pls_integer := -20203;
   co_err_theme_token_not_found constant pls_integer := -20204;
   co_err_row_changed           constant pls_integer := -20205;
   co_err_brand_asset_not_found constant pls_integer := -20206;
   co_err_role_not_found        constant pls_integer := -20207;
   co_err_user_name_required    constant pls_integer := -20208;
   co_err_invalid_menu_pref     constant pls_integer := -20209;

   e_user_not_found exception;
   pragma exception_init(e_user_not_found, -20201);
   -- Phase 04: a menu position or style code that is not in ptl_menu_position / ptl_menu_display
   e_invalid_menu_pref exception;
   pragma exception_init(e_invalid_menu_pref, -20209);
   e_app_not_found exception;
   pragma exception_init(e_app_not_found, -20202);
   e_no_app_access exception;
   pragma exception_init(e_no_app_access, -20203);
   e_theme_token_not_found exception;
   pragma exception_init(e_theme_token_not_found, -20204);
   e_row_changed exception;
   pragma exception_init(e_row_changed, -20205);
   e_brand_asset_not_found exception;
   pragma exception_init(e_brand_asset_not_found, -20206);
   e_role_not_found exception;
   pragma exception_init(e_role_not_found, -20207);
   e_user_name_required exception;
   pragma exception_init(e_user_name_required, -20208);

   -- ---------------------------------------------------------------------------------------------
   -- access
   -- ---------------------------------------------------------------------------------------------

   -- Y when the active user holds an active role that grants the active application, else N.
   -- Used by the authorization scheme of every business application.
   function has_app_access(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return varchar2;

   -- Y for an active portal user, else N (also for an unknown user). Used by the Portal application.
   function is_active_user(p_user_name in ptl_user.user_name%type) return varchar2;

   -- Y when the user is active and holds the active administrator role (co_role_admin), else N. Used by the
   -- authorization scheme ptl-is-erp-admin of the master application.
   function is_admin(p_user_name in ptl_user.user_name%type) return varchar2;

   -- Makes sure the portal has an administrator. Only when NO user holds the administrator role yet: the user
   -- p_user_name (upper case) is created (active, must_change_password Y, no password, full name = p_full_name or the
   -- user name) when it does not exist, and gets the administrator role. Returns Y when it did that, N when an
   -- administrator already exists (nothing is changed). The first password is set by the project lead
   -- (core/database/install/set_admin_password.sql). Raises e_user_name_required for an empty name and
   -- e_role_not_found when the role is missing. The caller commits.
   function ensure_admin(
      p_user_name in ptl_user.user_name%type,
      p_full_name in ptl_user.full_name%type default null
   ) return varchar2;

   -- ---------------------------------------------------------------------------------------------
   -- landing page data (json for the landing page JavaScript)
   -- ---------------------------------------------------------------------------------------------

   -- User profile for the greeting: full name, designation, unit, initials.
   function get_user_profile_json(p_user_name in ptl_user.user_name%type) return clob;

   -- Applications the user may open, each with its menu categories and menus.
   function get_user_apps_json(p_user_name in ptl_user.user_name%type) return clob;

   -- Last pages the user opened, newest first, one row per page. Count from RECENT_PAGE_COUNT.
   function get_recent_pages_json(p_user_name in ptl_user.user_name%type) return clob;

   -- Applications the user opened most in the last MOST_USED_DAYS days. Count from MOST_USED_APP_COUNT.
   function get_most_used_apps_json(p_user_name in ptl_user.user_name%type) return clob;

   -- ---------------------------------------------------------------------------------------------
   -- menu layout preference
   -- ---------------------------------------------------------------------------------------------

   -- Effective layout for the user in one application: the app row wins over the all-apps row.
   -- isSet = N means the user never chose a layout and the customize dialog must be shown.
   function get_menu_pref_json(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return clob;

   -- Saves the layout. p_apply_to_all = Y stores one all-apps row and removes per-app rows.
   procedure save_menu_pref(
      p_user_name     in ptl_user.user_name%type,
      p_app_code      in ptl_app.app_code%type,
      p_position_code in ptl_user_pref.position_code%type,
      p_display_code  in ptl_user_pref.display_code%type,
      p_apply_to_all  in varchar2
   );

   -- Removes every layout choice of the user, so the customize dialog shows again.
   procedure reset_menu_pref(p_user_name in ptl_user.user_name%type);

   -- ---------------------------------------------------------------------------------------------
   -- activity
   -- ---------------------------------------------------------------------------------------------

   -- Records that the user opened a page. Called from Page 0 of every business application.
   -- When p_menu_code is null the menu is found from the page alias (ptl_menu.apex_page_alias) of the application.
   procedure log_page_visit(
      p_user_name  in ptl_user.user_name%type,
      p_app_code   in ptl_app.app_code%type,
      p_page_alias in ptl_activity_log.page_alias%type,
      p_page_title in ptl_activity_log.page_title%type,
      p_menu_code  in ptl_menu.menu_code%type default null
   );

   -- Same as log_page_visit for the Page 0 process: a failure is written to ptl_error_log and is not raised,
   -- so a problem with the visit record never blocks the page (D-026, the one allowed exception to re-raise).
   procedure record_page_visit(
      p_user_name  in ptl_user.user_name%type,
      p_app_code   in ptl_app.app_code%type,
      p_page_alias in ptl_activity_log.page_alias%type,
      p_page_title in ptl_activity_log.page_title%type
   );

   -- Deletes activity older than ACTIVITY_LOG_RETENTION_DAYS. Run by a scheduler job that commits.
   procedure purge_activity_log;

   -- ---------------------------------------------------------------------------------------------
   -- theme and branding
   -- ---------------------------------------------------------------------------------------------

   -- Company name, short name and whether a header logo is uploaded. Shown in the header of every page.
   function get_branding_json return clob;

   -- Html of the header brand: the logo image (src = p_logo_url) when a logo is uploaded, otherwise the short-name
   -- badge, then the company name. Every value is escaped here (D-027). p_logo_url is a plain url (not html
   -- escaped), for example apex_page.get_url(p_request => 'APPLICATION_PROCESS=PTL_BRAND_LOGO', p_plain_url => true).
   -- A p_logo_url with a scheme other than http or https is ignored and the badge is shown.
   -- p_env_badge Y adds the environment badge (DEV, TEST; Phase 10A, D-182), N leaves it out (previews).
   function get_header_html(
      p_logo_url  in varchar2,
      p_env_badge in varchar2 default 'Y'
   ) return varchar2;

   -- Writes the file of a branding asset to the http response with its mime type. Only for an application
   -- process (Ajax callback). Raises e_brand_asset_not_found when the asset has no content.
   procedure serve_brand_asset(p_asset_code in ptl_brand_asset.asset_code%type);

   -- All theme tokens as a css rule, for example :root{--ptl-hd:#rrggbb;...}
   function get_theme_css return clob;

   -- Writes get_theme_css to the http response as text/css with Cache-Control: no-cache (D-028). Only for an
   -- application process (Ajax callback).
   procedure serve_theme_css;

   -- All theme tokens with group, label, value, default and row_version, for the theme customizer.
   function get_theme_tokens_json return clob;

   -- Saves one token. p_row_version must match the stored row (optimistic locking).
   procedure save_theme_token(
      p_token_code  in ptl_theme_token.token_code%type,
      p_token_value in ptl_theme_token.token_value%type,
      p_row_version in ptl_theme_token.row_version%type
   );

   -- Saves many tokens from json: [{"code":"HEADER_BG","value":"#rrggbb","rowVersion":1},...]
   procedure save_theme_tokens(p_tokens_json in clob);

   -- Puts every token back to its default value.
   procedure reset_theme;

   -- Replaces a branding file such as HEADER_LOGO. Null content removes the logo.
   procedure save_brand_asset(
      p_asset_code    in ptl_brand_asset.asset_code%type,
      p_file_name     in ptl_brand_asset.file_name%type,
      p_mime_type     in ptl_brand_asset.mime_type%type,
      p_content       in ptl_brand_asset.content%type,
      p_show_on_plate in ptl_brand_asset.show_on_plate%type
   );

end ptl_portal_pkg;
/

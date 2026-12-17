create or replace package ptl_shell_ui_pkg is
   -- =================================================================================================
   -- Phase 04 full (module-v2 PART D): the application menu of every business application, in the position (TOP, LEFT,
   -- RIGHT) and style (ICON_LABEL, LABEL, ICON) the user chose (ptl_user_pref, ptl_portal_pkg.get_menu_pref_json), with
   -- the application switcher, the menu search over all the user's applications, the "Customize menu" button and the
   -- first-visit / Customize dialog (one native <dialog>). Escaped package markup (route R3, D-063), written by the
   -- Page 0 region "Application menu" of the starter (and of every copy, kept in step by sync_apps.py); behaviour in
   -- the static file ptl-shell.js, look in ptl-shell.css (and ptl-design.css for the premium profiles). The menu
   -- replaces the Universal Theme navigation list on pages where it is shown; the Admin Console keeps its own list.
   -- Every function needs an APEX session of a business application (APP_CODE setting). Nothing here commits.
   -- =================================================================================================

   -- Y when the current application is a registered business application (ptl_app, APP_CODE) and the signed-in user
   -- may see at least one menu of it: the condition of the Page 0 region and of the user menu entries
   function has_app_menu return varchar2;

   -- Y when has_app_menu is Y and the feature MENU_CUSTOMIZE_DIALOG is on: the condition of the user menu entries
   -- "Customize menu" and "Reset menu preferences"
   function can_customize_menu return varchar2;

   -- writes the whole menu block with htp (see above); the position and style classes come from the user's preference,
   -- the first visit (no preference yet) is marked with data-first-visit="Y" so ptl-shell.js opens the dialog at once
   procedure render_app_menu;

   -- Ajax entry points (application processes PTL_SAVE_MENU_PREF and PTL_RESET_MENU_PREF of the master): x01 position,
   -- x02 style, x03 Y = use for all my applications. They read the user from the session, never from a parameter, and
   -- reply {"saved":true} or {"saved":false,"message":"..."} (a known refusal, no raw error).
   procedure serve_save_menu_pref;
   procedure serve_reset_menu_pref;

   -- Ajax entry point (application process PTL_APP_SEARCH of the master): the menu search inside an application. One
   -- JSON array over every menu entry of every application the signed-in user may use (client hook BEFORE_MENU_BUILD
   -- applied): [{"app":..,"cat":..,"name":..,"icon":..,"url":..}], URLs by ptl_shell_pkg.get_page_url; [] when the
   -- feature GLOBAL_SEARCH is off. Filtering by the typed text happens in ptl-shell.js.
   procedure serve_app_search_json;
end ptl_shell_ui_pkg;
/

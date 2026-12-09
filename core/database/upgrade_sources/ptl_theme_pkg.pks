create or replace package ptl_theme_pkg is
   -- Theme options and preferences are shared by every application. No procedure commits.

   function is_switcher_enabled return varchar2;

   function get_switcher_data_json return clob;

   procedure save_preference(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   );

   procedure serve_theme_css;

   procedure serve_switcher_data;
end ptl_theme_pkg;
/

create or replace package ptl_theme_pkg is
   -- Ready-made themes (CR-02, module-v1 STEP 4, D-147). Theme options and the user's choice are shared by every
   -- application. A theme is available when it is active and on the company allow-list (THEME_ALLOWED_CODES,
   -- ALL = every active theme). A saved choice of a theme that is no longer available falls back to the company
   -- default theme and keeps the user's mode. No procedure commits; the caller controls the transaction.

   co_mode_light  constant ptl_theme_variant.mode_code%type := 'LIGHT';
   co_mode_dark   constant ptl_theme_variant.mode_code%type := 'DARK';
   co_mode_system constant ptl_user_theme_pref.mode_code%type := 'SYSTEM';

   function is_switcher_enabled return varchar2;

   -- Y when the theme is active and allowed for users
   function is_available(p_theme_code in ptl_theme.theme_code%type) return varchar2;

   -- the theme and mode in effect for a user (null user: the sign-in page, company default)
   procedure resolve(
      p_user_name  in  ptl_user.user_name%type,
      p_theme_code out ptl_theme.theme_code%type,
      p_mode_code  out ptl_user_theme_pref.mode_code%type
   );

   -- WCAG relative luminance (0..1) of a #rrggbb colour and the contrast ratio of two colours
   function luminance(p_hex in varchar2) return number;
   function contrast_ratio(p_first in varchar2, p_second in varchar2) return number;
   -- #000000 or #ffffff, whichever reads better on the colour
   function best_ink(p_background in varchar2) return varchar2;

   -- Y when p_value is a safe CSS value of the design token value type (ptl_design_token.value_type_code:
   -- COLOR, LENGTH, NUMBER, SHADOW, FILTER, GRADIENT, DURATION, EASING, FONT); only such values reach the style sheet
   function is_valid_design_value(
      p_value_type_code in ptl_design_token.value_type_code%type,
      p_value           in varchar2
   ) return varchar2;

   -- the whole theme style sheet for the signed-in user (see the body for the layout)
   function get_theme_css(p_user_name in ptl_user.user_name%type) return clob;

   function get_switcher_data_json return clob;

   procedure save_preference(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   );

   -- Ajax entry points (application processes PTL_THEME_CSS, PTL_THEME_DATA, PTL_THEME_SAVE): they write the reply
   procedure serve_theme_css;
   procedure serve_switcher_data;
   procedure serve_save(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   );
end ptl_theme_pkg;
/

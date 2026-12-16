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
   -- the same inside an application: also Y for the theme that belongs to it (ptl_theme.app_id, the theme from its logo,
   -- D-181), which no other application offers; p_app_code null = is_available
   function is_available_in(
      p_theme_code in ptl_theme.theme_code%type,
      p_app_code   in ptl_app.app_code%type
   ) return varchar2;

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

   -- ================================================================ Phase D (D-167, D-168, D-169)
   -- A choice has a source: PTL (a TIPL theme of ptl_theme), APEX (a Universal Theme style of this APEX instance, read
   -- from apex_application_theme_styles, D-167) or CUSTOM (a theme of ptl_user_custom_theme, D-168).
   -- Three levels (D-169): the user's own choice (when the application allows it) > the application default
   -- (ptl_app_theme) > the portal default (DEFAULT_THEME_CODE, DEFAULT_THEME_MODE). An APEX style fixes the mode:
   -- DARK when its name says Dark, otherwise LIGHT.
   co_source_ptl    constant varchar2(10 char) := 'PTL';
   co_source_apex   constant varchar2(10 char) := 'APEX';
   co_source_custom constant varchar2(10 char) := 'CUSTOM';

   -- the ptl_app code of the running APEX application (by alias), null for the portal, the Admin Console and the master
   function current_app_code return ptl_app.app_code%type;

   -- the choice in effect for a user in an application (p_app_code null: the portal level)
   procedure resolve_choice(
      p_user_name       in  ptl_user.user_name%type,
      p_app_code        in  ptl_app.app_code%type,
      p_source_code     out varchar2,
      p_theme_code      out ptl_theme.theme_code%type,
      p_apex_style_code out ptl_user_theme_pref.apex_style_code%type,
      p_custom_code     out ptl_user_custom_theme.theme_code%type,
      p_mode_code       out ptl_user_theme_pref.mode_code%type,
      p_choice_allowed  out varchar2
   );

   -- the theme style sheet for a user in an application (the overload without p_app_code is the portal level)
   function get_theme_css(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return clob;

   -- saves the user's choice; refused when the running application has fixed its theme
   procedure save_choice(
      p_source_code in varchar2,
      p_code        in varchar2,
      p_mode_code   in ptl_user_theme_pref.mode_code%type
   );
   procedure serve_save_choice(
      p_source_code in varchar2,
      p_code        in varchar2,
      p_mode_code   in ptl_user_theme_pref.mode_code%type
   );

   -- Application process PTL_THEME_STYLE (On Load: Before Header) of every application: sets the APEX theme style of
   -- the session (apex_theme.set_session_style) to the APEX style in effect, or back to the application's own style
   procedure apply_session_style;

   -- ---------------------------------------------------------------- custom themes (D-168)
   -- {"light": {"--ptl-hd": "#..", ...}, "dark": {...}, "checks": [{"label": .., "ratio": 4.8, "ok": true}, ...]}
   function custom_preview_json(
      p_header_hex in varchar2,
      p_accent_hex in varchar2,
      p_button_hex in varchar2,
      p_page_hex   in varchar2
   ) return clob;

   -- the parts ptl_logo_theme_pkg builds its suggestions from (D-181): the values of a variant by token code
   -- (ptl_theme_token), made from four colours; a mix of two colours (p_weight = the part of the first, 0 to 1); the
   -- values as members of the open apex_json object, by css variable
   type t_tokens is table of varchar2(7 char) index by varchar2(30 char);
   -- the plain colours of the portal default theme in one mode (light, dark)
   function default_tokens(p_mode in varchar2) return t_tokens;

   function custom_tokens(
      p_header in varchar2,
      p_accent in varchar2,
      p_button in varchar2,
      p_page   in varchar2,
      p_mode   in varchar2
   ) return t_tokens;
   function mix_hex(
      p_first  in varchar2,
      p_second in varchar2,
      p_weight in number
   ) return varchar2;
   procedure write_token_json(
      p_tokens in t_tokens,
      p_mode   in varchar2
   );

   -- creates (p_theme_code null) or changes a theme of the signed-in user; returns its code (MY_01 .. MY_10)
   function save_custom_theme(
      p_theme_code in ptl_user_custom_theme.theme_code%type,
      p_theme_name in ptl_user_custom_theme.theme_name%type,
      p_header_hex in varchar2,
      p_accent_hex in varchar2,
      p_button_hex in varchar2,
      p_page_hex   in varchar2
   ) return ptl_user_custom_theme.theme_code%type;

   -- deletes a theme of the signed-in user; a choice of it falls back to the TIPL theme kept in the preference
   procedure delete_custom_theme(p_theme_code in ptl_user_custom_theme.theme_code%type);

   -- Ajax entry point PTL_THEME_CUSTOM: p_action PREVIEW, SAVE or DELETE; replies {"ok": true, ...} or
   -- {"ok": false, "message": ..} for a refused value (name in use, too many themes, invalid colour)
   procedure serve_custom(
      p_action     in varchar2,
      p_theme_code in varchar2,
      p_theme_name in varchar2,
      p_header_hex in varchar2,
      p_accent_hex in varchar2,
      p_button_hex in varchar2,
      p_page_hex   in varchar2
   );

   -- HOOK for a later release (no screen yet): the 26 token values of a custom theme by ptl_theme_token.token_code,
   -- {"LIGHT": {"HEADER_BG": "#..", ...}, "DARK": {...}}, exactly the rows a CLIENT theme needs in
   -- ptl_theme_variant_token. A Module Admin feature "make this a portal theme" creates the ptl_theme row and the two
   -- ptl_theme_variant rows and inserts these values; nothing else is needed.
   function custom_theme_tokens_json(
      p_user_name  in ptl_user.user_name%type,
      p_theme_code in ptl_user_custom_theme.theme_code%type
   ) return clob;

   -- ---------------------------------------------------------------- application default (D-169)
   -- p_theme_value: null (portal default), 'PTL:<theme code>' or 'APEX:<style static id>'; p_mode_code null (portal
   -- default), LIGHT, DARK or SYSTEM; p_choice_allowed Y or N. App Admin of the application or Module Admin. Every
   -- change is in the change log; an application with its own schema gets it in APP_SETTINGS at once (D-181).
   procedure set_app_theme(
      p_app_code       in ptl_app.app_code%type,
      p_theme_value    in varchar2,
      p_mode_code      in ptl_app_theme.mode_code%type,
      p_choice_allowed in ptl_app_theme.user_choice_allowed%type
   );
   -- deletes the theme that belongs to the application (ptl_theme.app_id) before the application is removed; a user who
   -- had chosen it gets the portal default theme
   procedure remove_app_theme(p_app_code in ptl_app.app_code%type);
   -- the stored values for the App settings page (theme value as above, Y/N with the portal setting filled in)
   function get_app_theme_value(p_app_code in ptl_app.app_code%type) return varchar2;
   function get_app_mode(p_app_code in ptl_app.app_code%type) return varchar2;
   function get_app_choice_allowed(p_app_code in ptl_app.app_code%type) return varchar2;
end ptl_theme_pkg;
/

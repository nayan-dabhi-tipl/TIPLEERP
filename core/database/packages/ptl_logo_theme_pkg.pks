create or replace package ptl_logo_theme_pkg is
   -- =================================================================================================
   -- ptl_logo_theme_pkg - theme suggestion from a logo (Phase 5, D-181).
   -- The browser reads the colours of the logo and makes the themes with Google's Material Color Utilities
   -- (ptl-logo-theme.js and ptl-material-color.js, fix 5-2; no picture is processed here and nothing is fetched from a
   -- web address). This package is the gate: it accepts a theme only when every colour is valid and every text reaches
   -- LOGO_THEME_MIN_CONTRAST on its background, when it is shown and again when it is applied.
   --   theme  = {"name", "light": {token code: '#rrggbb'}, "dark": {...}} with every token of ptl_theme_token.
   --   apply  = the theme becomes a client theme (ptl_theme with its variants): the one theme of the application
   --   (ptl_theme.app_id) or the theme LOGO_PORTAL of the portal, and the default theme there.
   -- Tuning values: the LOGO_THEME_ keys of ptl_env_config. No commit: the caller controls the transaction.
   -- =================================================================================================
   co_portal_theme constant ptl_theme.theme_code%type := 'LOGO_PORTAL';

   co_err_invalid   constant pls_integer := -20420;
   co_err_not_admin constant pls_integer := -20421;
   e_invalid exception;
   pragma exception_init(e_invalid, -20420);
   e_not_admin exception;
   pragma exception_init(e_not_admin, -20421);

   type t_themes is table of varchar2(32767) index by pls_integer;

   -- p_themes: the themes of the browser, best first. Returns those that pass, at most LOGO_THEME_SUGGESTIONS:
   -- {"suggestions": [{"no": position in p_themes, "contrast", "light": {css variable: value}, "dark": {...}}, ...]}
   function checked_themes_json(p_themes in t_themes) return clob;

   -- Ajax callback LOGO_THEMES of the pages Branding, Register application and App settings: reads the themes from the
   -- request array f01 and writes checked_themes_json
   procedure serve_checked_themes;

   -- The empty panel ptl-logo-theme.js fills: the items, the current logo and the tuning values as data attributes.
   -- p_request: the request of the page submit of Apply; null = the choice is only kept in p_value_item (registration)
   procedure render_panel(
      p_file_item  in varchar2,
      p_value_item in varchar2,
      p_logo_url   in varchar2 default null,
      p_request    in varchar2 default null,
      p_theme_item in varchar2 default null
   );

   -- p_choice_json: a theme as above; it is checked again.
   -- The theme becomes the default theme of the application; the mode and the users' choice setting stay. An
   -- application with its own schema gets it in APP_SETTINGS at once. App Admin of the application or Module Admin.
   procedure apply_to_app(
      p_app_code    in ptl_app.app_code%type,
      p_choice_json in varchar2
   );

   -- the same for the portal default theme (the default mode stays); Module Admin only
   procedure apply_to_portal(p_choice_json in varchar2);
end ptl_logo_theme_pkg;
/

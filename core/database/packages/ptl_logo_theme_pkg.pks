create or replace package ptl_logo_theme_pkg is
   -- =================================================================================================
   -- ptl_logo_theme_pkg - theme suggestion from a logo (Phase 5, D-181).
   -- The browser reads the colours of the logo (ptl-logo-theme.js; no picture is processed here and nothing is fetched
   -- from a web address). This package makes the suggestions from those colours, proves their contrast and applies one:
   --   suggestion = a name and four colours, the format of a custom theme (D-168). The 26 values of its Light and Dark
   --   variants come from ptl_theme_pkg.custom_tokens and are then corrected, hue unchanged, until every text reaches
   --   LOGO_THEME_MIN_CONTRAST on its background; a suggestion that still fails is never returned and never applied.
   --   apply  = the suggestion becomes a client theme (ptl_theme with its variants): the one theme of the application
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

   -- p_colours: the base colours of the logo, largest area first, '#rrggbb,#rrggbb'.
   -- p_accents: its vivid colours, however small (fix 5-1); both null = no usable colour (neutral suggestions).
   -- Every suggestion of a logo with several hues is a pair of a base and an accent; no two have the same pair.
   -- {"neutral": false, "suggestions": [{"name","header","accent","button","page","contrast", "light": {css variable:
   -- value}, "dark": {...}}, ...]}
   function suggestions_json(
      p_colours in varchar2,
      p_accents in varchar2 default null
   ) return clob;

   -- Ajax callback LOGO_THEMES of the pages Branding, Register application and App settings: writes suggestions_json
   procedure serve_suggestions(
      p_colours in varchar2,
      p_accents in varchar2 default null
   );

   -- The empty panel ptl-logo-theme.js fills: the items, the current logo and the tuning values as data attributes.
   -- p_request: the request of the page submit of Apply; null = the choice is only kept in p_value_item (registration)
   procedure render_panel(
      p_file_item  in varchar2,
      p_value_item in varchar2,
      p_logo_url   in varchar2 default null,
      p_request    in varchar2 default null,
      p_theme_item in varchar2 default null
   );

   -- p_choice_json: {"name","header","accent","button","page"} of a suggestion; everything is computed and checked
   -- again. The theme becomes the default theme of the application; the mode and the users' choice setting stay. An
   -- application with its own schema gets it in APP_SETTINGS at once. App Admin of the application or Module Admin.
   procedure apply_to_app(
      p_app_code    in ptl_app.app_code%type,
      p_choice_json in varchar2
   );

   -- the same for the portal default theme (the default mode stays); Module Admin only
   procedure apply_to_portal(p_choice_json in varchar2);
end ptl_logo_theme_pkg;
/

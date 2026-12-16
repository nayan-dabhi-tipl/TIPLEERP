create or replace package body ptl_theme_pkg is
   -- Layout of the theme style sheet (get_theme_css, D-147):
   --   1. :root { the variables of the theme and mode in effect } - for mode SYSTEM two blocks inside
   --      @media (prefers-color-scheme: light|dark). Served in the <head> with the page, so the first paint is right.
   --   2. one block per available theme and mode: html[data-ptl-theme="CODE"][data-ptl-mode="light|dark"] { ... }.
   --      ptl-theme-switcher.js sets these two attributes on <html> when the user picks another theme or mode, which
   --      applies the choice at once without a reload (the attribute selector outranks :root).
   --   3. swatch classes .ptl-theme-swatch--CODE for the switcher.
   -- Every variable block holds the 26 token variables (ptl_theme_token.css_variable), color-scheme, the logo plate and
   -- inks derived here (the text colour that reads best on the status colours and on the accent). The mapping of these
   -- variables onto Universal Theme is the static file ptl-ut.css.
   -- Since module-v2 every block also names its theme, mode and design profile (--ptl-theme-code, --ptl-mode,
   -- --ptl-profile and the profile properties --ptl-p-surface, -header, -nav, -shape, -dialog, -toast) and holds the
   -- design tokens of the variant (ptl_theme_design_token, --ptl-d-*, each value checked by its type). The static boot
   -- script ptl-theme-boot.js copies the names into attributes of <html> (data-ptl-theme, data-ptl-mode,
   -- data-ptl-profile, data-ptl-surface ...) before the body is painted; the static file ptl-design.css styles every
   -- component from those attributes and the --ptl-d-* tokens. A theme without a profile is CLASSIC: no design token,
   -- no rule of ptl-design.css applies, it looks exactly as before.
   -- Phase D (D-167, D-168, D-169): the :root block is the choice in effect after the three levels (resolve_choice):
   -- a TIPL theme, a custom theme of the user (custom_declarations) or an APEX style (apex_declarations: no colour,
   -- the Universal Theme style sheet of the session style gives the look, see apply_session_style).

   co_module_name           constant varchar2(30 char) := 'ptl_theme_pkg';
   -- the environment badge of the headers (Phase 10A, D-182): served with the theme css, which every application
   -- already loads, so no static file of an application changes; the text stands on a surface colour, readable on every header
   co_env_badge_css constant varchar2(600 char) :=
      '.ptl-env-badge{display:inline-block;flex:none;margin-left:.6rem;padding:1px 7px;border:2px solid var(--ptl-warn);'
      || 'border-radius:6px;background:var(--ptl-surf);color:var(--ptl-ink);font:700 11px/1.5 Inter,sans-serif;'
      || 'letter-spacing:.04em;vertical-align:middle;text-shadow:none}'
      || '.ptl-env-badge--TEST{border-color:var(--ptl-acc)}.ptl-brand .ptl-env-badge{margin-left:0}';
   co_feature_switcher      constant ptl_feature.feature_code%type := 'THEME_SWITCHER';
   co_param_default_theme   constant ptl_config_param.param_code%type := 'DEFAULT_THEME_CODE';
   co_param_default_mode    constant ptl_config_param.param_code%type := 'DEFAULT_THEME_MODE';
   co_param_allowed_themes  constant ptl_config_param.param_code%type := 'THEME_ALLOWED_CODES';
   co_all                   constant varchar2(3 char) := 'ALL';
   co_yes                   constant varchar2(1 char) := 'Y';
   co_no                    constant varchar2(1 char) := 'N';
   co_logo_plate_white      constant ptl_theme_variant.logo_plate_code%type := 'WHITE';
   co_white                 constant varchar2(7 char) := '#ffffff';
   co_black                 constant varchar2(7 char) := '#000000';
   co_token_success         constant ptl_theme_token.token_code%type := 'STATUS_SUCCESS';
   co_token_warning         constant ptl_theme_token.token_code%type := 'STATUS_WARNING';
   co_token_error           constant ptl_theme_token.token_code%type := 'STATUS_ERROR';
   co_token_link            constant ptl_theme_token.token_code%type := 'LINK_ACTIVE';
   co_token_header          constant ptl_theme_token.token_code%type := 'HEADER_BG';
   co_token_button          constant ptl_theme_token.token_code%type := 'BUTTON_PRIMARY_BG';
   co_token_page            constant ptl_theme_token.token_code%type := 'PAGE_BG';
   co_profile_classic       constant ptl_design_profile.profile_code%type := 'CLASSIC';
   co_max_design_value      constant pls_integer := 1000;
   co_err_theme_not_available constant pls_integer := -20401;
   co_err_mode_invalid      constant pls_integer := -20402;
   co_err_feature_missing   constant pls_integer := -20403;
   co_err_switcher_disabled constant pls_integer := -20404;
   co_err_no_theme          constant pls_integer := -20405;
   co_err_choice_fixed      constant pls_integer := -20406;
   co_err_custom_invalid    constant pls_integer := -20407;
   co_err_custom_limit      constant pls_integer := -20408;
   co_err_custom_missing    constant pls_integer := -20409;
   co_err_not_app_admin     constant pls_integer := -20410;
   co_param_choice_allowed  constant ptl_config_param.param_code%type := 'THEME_USER_CHOICE_ALLOWED';
   co_param_custom_max      constant ptl_config_param.param_code%type := 'THEME_CUSTOM_MAX';
   co_min_contrast          constant number := 4.5;

   e_theme_not_available exception;
   pragma exception_init(e_theme_not_available, -20401);
   e_mode_invalid exception;
   pragma exception_init(e_mode_invalid, -20402);
   e_switcher_disabled exception;
   pragma exception_init(e_switcher_disabled, -20404);
   e_no_theme exception;
   pragma exception_init(e_no_theme, -20405);
   e_choice_fixed exception;
   pragma exception_init(e_choice_fixed, -20406);
   e_custom_invalid exception;
   pragma exception_init(e_custom_invalid, -20407);
   e_custom_limit exception;
   pragma exception_init(e_custom_limit, -20408);
   e_custom_missing exception;
   pragma exception_init(e_custom_missing, -20409);
   e_not_app_admin exception;
   pragma exception_init(e_not_app_admin, -20410);

   procedure log_unexpected(
      p_routine in varchar2,
      p_context in varchar2 default null
   ) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   -- ---------------------------------------------------------------- colours
   function luminance(p_hex in varchar2) return number is
      l_hex varchar2(6 char) := substr(p_hex, 2, 6);
      function channel(p_pos in pls_integer) return number is
         l_c number := to_number(substr(l_hex, p_pos, 2), 'XX') / 255;
      begin
         return case when l_c <= 0.04045 then l_c / 12.92 else power((l_c + 0.055) / 1.055, 2.4) end;
      end channel;
   begin
      if p_hex is null or not regexp_like(p_hex, '^#[0-9a-fA-F]{6}$') then
         return null;
      end if;
      return 0.2126 * channel(1) + 0.7152 * channel(3) + 0.0722 * channel(5);
   end luminance;

   function contrast_ratio(p_first in varchar2, p_second in varchar2) return number is
      l_a number := luminance(p_first);
      l_b number := luminance(p_second);
   begin
      if l_a is null or l_b is null then
         return null;
      end if;
      return (greatest(l_a, l_b) + 0.05) / (least(l_a, l_b) + 0.05);
   end contrast_ratio;

   function best_ink(p_background in varchar2) return varchar2 is
   begin
      return case
                when coalesce(contrast_ratio(co_white, p_background), 0)
                     >= coalesce(contrast_ratio(co_black, p_background), 0) then co_white
                else co_black
             end;
   end best_ink;

   -- ---------------------------------------------------------------- design token values
   -- A value is accepted only when, after removing the words its type allows, nothing but digits, signs, dots, commas,
   -- brackets, percent signs and spaces is left. Characters that could leave the CSS declaration (; { } < > backslash,
   -- quotes except in a font stack) never pass; the table check constraint repeats the main ones.
   function only_numbers_left(
      p_value in varchar2,
      p_words in varchar2
   ) return boolean is
   begin
      return regexp_like(regexp_replace(lower(p_value), p_words, ' '), '^[-0-9., ()%]*$');
   end only_numbers_left;

   function is_valid_design_value(
      p_value_type_code in ptl_design_token.value_type_code%type,
      p_value           in varchar2
   ) return varchar2 is
      co_colour_words constant varchar2(200 char) := '#[0-9a-f]{8}|#[0-9a-f]{6}|#[0-9a-f]{3}|rgba?\(|transparent';
      l_value varchar2(4000 char) := trim(p_value);
      l_ok    boolean;
   begin
      if l_value is null or length(l_value) > co_max_design_value
         or regexp_like(l_value, '[;{}<>\\]|/\*|\*/|url|expression|import|javascript', 'i') then
         return co_no;
      end if;
      l_ok := case p_value_type_code
         when 'COLOR' then
            regexp_like(l_value, '^(#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?|transparent'
               || '|rgba?\( *[0-9]{1,3} *, *[0-9]{1,3} *, *[0-9]{1,3} *(, *(0|1|0?\.[0-9]{1,3}) *)?\))$')
         when 'LENGTH' then
            regexp_like(l_value, '^(0|-?[0-9]{1,4}(\.[0-9]{1,3})?(px|rem|em))$')
         when 'NUMBER' then
            regexp_like(l_value, '^-?[0-9]{1,4}(\.[0-9]{1,4})?$')
         when 'DURATION' then
            regexp_like(l_value, '^([0-9]{1,4}ms|[0-9](\.[0-9]{1,3})?s)$')
         when 'EASING' then
            regexp_like(l_value, '^(ease|ease-in|ease-out|ease-in-out|linear'
               || '|cubic-bezier\( *-?[0-9.]{1,6} *(, *-?[0-9.]{1,6} *){3}\))$')
         when 'SHADOW' then
            only_numbers_left(l_value, co_colour_words || '|inset|none|px|rem|em')
         when 'FILTER' then
            only_numbers_left(l_value, 'blur\(|saturate\(|brightness\(|contrast\(|none|px')
         when 'GRADIENT' then
            only_numbers_left(l_value, co_colour_words
               || '|radial-gradient\(|linear-gradient\(|circle|ellipse|closest-side|farthest-corner|deg|at|to|top'
               || '|bottom|left|right|px')
         when 'FONT' then
            regexp_like(l_value, '^[A-Za-z0-9 ,"-]{1,300}$')
         else false
      end;
      return case when l_ok then co_yes else co_no end;
   end is_valid_design_value;

   -- ---------------------------------------------------------------- availability and the user's choice
   function is_switcher_enabled return varchar2 is
      l_is_enabled ptl_feature.is_enabled%type;
   begin
      select f.is_enabled
        into l_is_enabled
        from ptl_feature f
       where f.feature_code = co_feature_switcher;
      return l_is_enabled;
   exception
      when no_data_found then
         log_unexpected(p_routine => 'is_switcher_enabled', p_context => co_feature_switcher);
         raise_application_error(co_err_feature_missing, 'The THEME_SWITCHER feature row is missing.');
      when others then
         log_unexpected(p_routine => 'is_switcher_enabled', p_context => co_feature_switcher);
         raise;
   end is_switcher_enabled;

   function allowed_codes return varchar2 is
   begin
      return ',' || upper(regexp_replace(
                       coalesce(ptl_config_pkg.get_text(p_param_code => co_param_allowed_themes), co_all),
                       '[[:space:]]', '')) || ',';
   end allowed_codes;

   function is_available_in(
      p_theme_code in ptl_theme.theme_code%type,
      p_app_code   in ptl_app.app_code%type
   ) return varchar2 is
      l_allowed varchar2(4000 char) := allowed_codes;
      l_count   pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_theme t
        left join ptl_app a
          on a.id = t.app_id
       where t.theme_code = upper(p_theme_code)
         and t.is_active = co_yes
         and (a.app_code = upper(p_app_code)
              or (t.app_id is null
                  and (l_allowed = ',' || co_all || ','
                       or instr(l_allowed, ',' || t.theme_code || ',') > 0)))
         and 2 = (select count(*)
                    from ptl_theme_variant tv
                   where tv.theme_code = t.theme_code
                     and tv.mode_code in (co_mode_light, co_mode_dark));
      return case when l_count = 1 then co_yes else co_no end;
   end is_available_in;

   function is_available(p_theme_code in ptl_theme.theme_code%type) return varchar2 is
   begin
      return is_available_in(p_theme_code => p_theme_code, p_app_code => null);
   end is_available;

   function first_available return ptl_theme.theme_code%type is
   begin
      for t in (
         select t.theme_code
           from ptl_theme t
          where t.is_active = co_yes
          order by t.display_seq,
                   t.theme_code
      ) loop
         if is_available(t.theme_code) = co_yes then
            return t.theme_code;
         end if;
      end loop;
      raise_application_error(co_err_no_theme, 'No theme is available: activate or allow at least one theme.');
   end first_available;

   -- ---------------------------------------------------------------- Phase D: the running application and APEX styles
   function current_app_code return ptl_app.app_code%type is
      l_app_code ptl_app.app_code%type;
   begin
      if apex_application.g_flow_id is null then
         return null;
      end if;
      select a.app_code
        into l_app_code
        from ptl_app a
        join apex_applications aa
          on upper(aa.alias) = a.apex_app_alias
       where aa.application_id = apex_application.g_flow_id;
      return l_app_code;
   exception
      when no_data_found then
         return null;
      when others then
         log_unexpected(p_routine => 'current_app_code');
         raise;
   end current_app_code;

   -- the name of a public Universal Theme style of the running application, null when it has none of this static id
   function style_name(p_style_code in varchar2) return varchar2 is
      l_name apex_application_theme_styles.name%type;
   begin
      if p_style_code is null or apex_application.g_flow_id is null then
         return null;
      end if;
      select s.name
        into l_name
        from apex_application_theme_styles s
        join apex_applications a
          on a.application_id = s.application_id
         and a.theme_number = s.theme_number
       where s.application_id = apex_application.g_flow_id
         and s.static_id = p_style_code
         and s.is_public = 'Yes';
      return l_name;
   exception
      when no_data_found or too_many_rows then
         return null;
   end style_name;

   -- an APEX style has one look: DARK when its name says so (for example "Vita - Dark"), otherwise LIGHT
   function style_mode(p_style_name in varchar2) return varchar2 is
   begin
      return case when lower(p_style_name) like '%dark%' then co_mode_dark else co_mode_light end;
   end style_mode;

   function custom_exists(
      p_user_name  in ptl_user.user_name%type,
      p_theme_code in ptl_user_custom_theme.theme_code%type
   ) return boolean is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_user_custom_theme ct
       where ct.user_name = upper(p_user_name)
         and ct.theme_code = p_theme_code;
      return l_count = 1;
   end custom_exists;

   function portal_choice_allowed return varchar2 is
   begin
      return case when upper(ptl_config_pkg.get_text(p_param_code => co_param_choice_allowed)) = co_no then co_no
                  else co_yes end;
   end portal_choice_allowed;

   procedure resolve_choice(
      p_user_name       in  ptl_user.user_name%type,
      p_app_code        in  ptl_app.app_code%type,
      p_source_code     out varchar2,
      p_theme_code      out ptl_theme.theme_code%type,
      p_apex_style_code out ptl_user_theme_pref.apex_style_code%type,
      p_custom_code     out ptl_user_custom_theme.theme_code%type,
      p_mode_code       out ptl_user_theme_pref.mode_code%type,
      p_choice_allowed  out varchar2
   ) is
   begin
      -- 1. the portal default
      p_source_code := co_source_ptl;
      p_theme_code := upper(ptl_config_pkg.get_text(p_param_code => co_param_default_theme));
      if p_theme_code is null or is_available(p_theme_code) = co_no then
         p_theme_code := first_available;
      end if;
      p_mode_code := upper(ptl_config_pkg.get_text(p_param_code => co_param_default_mode));
      p_choice_allowed := portal_choice_allowed;
      -- 2. the application default
      if p_app_code is not null then
         for r in (
            select at.theme_code,
                   at.apex_style_code,
                   at.mode_code,
                   at.user_choice_allowed
              from ptl_app_theme at
              join ptl_app a
                on a.id = at.app_id
             where a.app_code = p_app_code
         ) loop
            if r.theme_code is not null and is_available_in(r.theme_code, p_app_code) = co_yes then
               p_theme_code := r.theme_code;
            elsif style_name(r.apex_style_code) is not null then
               p_source_code := co_source_apex;
               p_apex_style_code := r.apex_style_code;
            end if;
            p_mode_code := coalesce(r.mode_code, p_mode_code);
            p_choice_allowed := coalesce(r.user_choice_allowed, p_choice_allowed);
         end loop;
      end if;
      -- 3. the user's own choice, when the application allows it
      if p_user_name is not null and p_choice_allowed = co_yes and is_switcher_enabled = co_yes then
         for u in (
            select up.theme_code,
                   up.apex_style_code,
                   up.custom_theme_code,
                   up.mode_code
              from ptl_user_theme_pref up
             where up.user_name = upper(p_user_name)
         ) loop
            if is_available_in(u.theme_code, p_app_code) = co_yes then
               p_theme_code := u.theme_code;
            end if;
            if u.custom_theme_code is not null and custom_exists(p_user_name, u.custom_theme_code) then
               p_source_code := co_source_custom;
               p_custom_code := u.custom_theme_code;
               p_apex_style_code := null;
            elsif style_name(u.apex_style_code) is not null then
               p_source_code := co_source_apex;
               p_apex_style_code := u.apex_style_code;
            else
               p_source_code := co_source_ptl;
               p_apex_style_code := null;
            end if;
            p_mode_code := u.mode_code;
         end loop;
      end if;
      if p_mode_code is null or p_mode_code not in (co_mode_light, co_mode_dark, co_mode_system) then
         p_mode_code := co_mode_light;
      end if;
      if p_source_code = co_source_apex then
         p_mode_code := style_mode(style_name(p_apex_style_code));
      end if;
   exception
      when e_no_theme then
         raise;
      when others then
         log_unexpected(p_routine => 'resolve_choice', p_context => p_user_name || ':' || p_app_code);
         raise;
   end resolve_choice;

   procedure resolve(
      p_user_name  in  ptl_user.user_name%type,
      p_theme_code out ptl_theme.theme_code%type,
      p_mode_code  out ptl_user_theme_pref.mode_code%type
   ) is
      l_source  varchar2(10 char);
      l_style   ptl_user_theme_pref.apex_style_code%type;
      l_custom  ptl_user_custom_theme.theme_code%type;
      l_allowed varchar2(1 char);
   begin
      resolve_choice(p_user_name       => p_user_name,
                     p_app_code        => null,
                     p_source_code     => l_source,
                     p_theme_code      => p_theme_code,
                     p_apex_style_code => l_style,
                     p_custom_code     => l_custom,
                     p_mode_code       => p_mode_code,
                     p_choice_allowed  => l_allowed);
   end resolve;

   -- ---------------------------------------------------------------- style sheet
   -- the declarations of one variant (without selector)
   -- the names of the theme, mode and design profile, read by ptl-theme-boot.js (codes only: [A-Z0-9_])
   function profile_declarations(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_theme_variant.mode_code%type
   ) return varchar2 is
      l_css varchar2(1000 char);
   begin
      l_css := '--ptl-theme-code:' || p_theme_code || ';--ptl-mode:'
         || case p_mode_code when co_mode_dark then 'dark' else 'light' end || ';';
      for p in (
         select dp.profile_code,
                dp.surface_code,
                dp.header_style_code,
                dp.nav_style_code,
                dp.control_shape_code,
                dp.dialog_style_code,
                dp.toast_position_code
           from ptl_theme t
           join ptl_design_profile dp
             on dp.profile_code = coalesce(t.design_profile_code, co_profile_classic)
          where t.theme_code = p_theme_code
      ) loop
         return l_css || '--ptl-profile:' || p.profile_code || ';--ptl-p-surface:' || p.surface_code
            || ';--ptl-p-header:' || p.header_style_code || ';--ptl-p-nav:' || p.nav_style_code
            || ';--ptl-p-shape:' || p.control_shape_code || ';--ptl-p-dialog:' || p.dialog_style_code
            || ';--ptl-p-toast:' || p.toast_position_code || ';';
      end loop;
      return l_css || '--ptl-profile:' || co_profile_classic || ';';
   end profile_declarations;

   -- the design tokens of one variant; a value that fails its type check is left out (and logged)
   function design_declarations(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_theme_variant.mode_code%type
   ) return varchar2 is
      l_css varchar2(32767 char);
   begin
      for r in (
         select dt.token_code,
                dt.css_variable,
                dt.value_type_code,
                tdt.token_value
           from ptl_design_token dt
           join ptl_theme_design_token tdt
             on tdt.token_code = dt.token_code
          where tdt.theme_code = p_theme_code
            and tdt.mode_code = p_mode_code
            and regexp_like(dt.css_variable, '^--ptl-d-[a-z0-9-]+$')
          order by dt.display_seq
      ) loop
         if is_valid_design_value(r.value_type_code, r.token_value) = co_yes then
            l_css := l_css || r.css_variable || ':' || trim(r.token_value) || ';';
         else
            ptl_log_pkg.log_error(
               p_module  => co_module_name || '.design_declarations',
               p_message => 'Design token value refused by its type check; the token is left out.',
               p_context => p_theme_code || ':' || p_mode_code || ':' || r.token_code
            );
         end if;
      end loop;
      return l_css;
   end design_declarations;

   function variant_declarations(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_theme_variant.mode_code%type
   ) return varchar2 is
      l_css        varchar2(32767 char);
      l_logo_plate ptl_theme_variant.logo_plate_code%type;
      l_success    varchar2(7 char);
      l_warning    varchar2(7 char);
      l_error      varchar2(7 char);
      l_link       varchar2(7 char);
      l_button     varchar2(7 char);
   begin
      select tv.logo_plate_code
        into l_logo_plate
        from ptl_theme_variant tv
       where tv.theme_code = p_theme_code
         and tv.mode_code = p_mode_code;
      for r in (
         select tt.token_code,
                tt.css_variable,
                vt.token_value
           from ptl_theme_token tt
           join ptl_theme_variant_token vt
             on vt.token_code = tt.token_code
          where vt.theme_code = p_theme_code
            and vt.mode_code = p_mode_code
            and regexp_like(tt.css_variable, '^--ptl-[a-z0-9-]+$')
            and regexp_like(vt.token_value, '^#[0-9a-fA-F]{6}$')
          order by tt.display_seq
      ) loop
         l_css := l_css || r.css_variable || ':' || lower(r.token_value) || ';';
         case r.token_code
            when co_token_success then l_success := r.token_value;
            when co_token_warning then l_warning := r.token_value;
            when co_token_error then l_error := r.token_value;
            when co_token_link then l_link := r.token_value;
            when co_token_button then l_button := r.token_value;
            else null;
         end case;
      end loop;
      return l_css
         || 'color-scheme:' || case p_mode_code when co_mode_dark then 'dark' else 'light' end || ';'
         || '--ptl-ok-ink:' || best_ink(l_success) || ';'
         || '--ptl-warn-ink:' || best_ink(l_warning) || ';'
         || '--ptl-bad-ink:' || best_ink(l_error) || ';'
         || '--ptl-acc-ink:' || best_ink(l_link) || ';'
         || '--ptl-btn-ring:' || best_ink(l_button) || ';'
         || '--ptl-logo-plate-bg:' || case when l_logo_plate = co_logo_plate_white then co_white else 'transparent' end
         || ';'
         || profile_declarations(p_theme_code, p_mode_code)
         || design_declarations(p_theme_code, p_mode_code);
   end variant_declarations;


   -- ---------------------------------------------------------------- Phase D: custom themes (D-168)
   -- A custom theme is four colours. Its 26 tokens start from the portal default theme of the same mode (neutrals and
   -- status colours) and the four colours replace header, accent, button and page; the Dark variant makes the accent
   -- and the button lighter until they read on the dark surfaces. The inks are the best of black and white.

   function mix_hex(
      p_first  in varchar2,
      p_second in varchar2,
      p_weight in number
   ) return varchar2 is
      l_hex varchar2(7 char) := '#';
   begin
      for i in 0 .. 2 loop
         l_hex := l_hex || lower(to_char(round(
                     to_number(substr(p_first, 2 + i * 2, 2), 'XX') * p_weight
                     + to_number(substr(p_second, 2 + i * 2, 2), 'XX') * (1 - p_weight)), 'FM0X'));
      end loop;
      return l_hex;
   end mix_hex;

   -- p_colour moved step by step toward p_toward until it reaches p_min contrast on p_background
   function readable(
      p_colour     in varchar2,
      p_background in varchar2,
      p_toward     in varchar2,
      p_min        in number
   ) return varchar2 is
      l_colour varchar2(7 char) := p_colour;
   begin
      for i in 1 .. 10 loop
         exit when coalesce(contrast_ratio(l_colour, p_background), 0) >= p_min;
         l_colour := mix_hex(p_toward, p_colour, i / 10);
      end loop;
      return l_colour;
   end readable;

   function default_theme_code return ptl_theme.theme_code%type is
      l_theme_code ptl_theme.theme_code%type := upper(ptl_config_pkg.get_text(p_param_code => co_param_default_theme));
   begin
      if l_theme_code is null or is_available(l_theme_code) = co_no then
         l_theme_code := first_available;
      end if;
      return l_theme_code;
   end default_theme_code;

   function default_tokens(p_mode in varchar2) return t_tokens is
      l_t    t_tokens;
      l_base ptl_theme.theme_code%type := default_theme_code;
   begin
      for r in (
         select vt.token_code,
                lower(vt.token_value) as token_value
           from ptl_theme_variant_token vt
          where vt.theme_code = l_base
            and vt.mode_code = p_mode
            and regexp_like(vt.token_value, '^#[0-9a-fA-F]{6}$')
      ) loop
         l_t(r.token_code) := r.token_value;
      end loop;
      return l_t;
   end default_tokens;

   function custom_tokens(
      p_header in varchar2,
      p_accent in varchar2,
      p_button in varchar2,
      p_page   in varchar2,
      p_mode   in varchar2
   ) return t_tokens is
      l_t     t_tokens;
      l_card  varchar2(7 char);
      l_ink   varchar2(7 char);
   begin
      l_t := default_tokens(p_mode => p_mode);
      l_card := l_t('CARD_BG');
      if p_mode = co_mode_light then
         l_t('PAGE_BG') := p_page;
         if coalesce(contrast_ratio(l_t('TEXT_MAIN'), p_page), 0) < 3 then
            l_ink := best_ink(p_page);
            l_t('TEXT_MAIN') := l_ink;
            l_t('TEXT_SECONDARY') := mix_hex(l_ink, p_page, 0.7);
         end if;
         l_t('HEADER_BG') := p_header;
         l_t('LINK_ACTIVE') := readable(p_accent, l_card, co_black, 4.5);
         l_t('BUTTON_PRIMARY_BG') := p_button;
         l_t('SOFT_PANEL_BG') := mix_hex(p_page, l_card, 0.5);
         l_t('TABLE_HEADER_BG') := mix_hex(p_page, l_card, 0.7);
         l_t('SELECTED_BG') := mix_hex(p_accent, l_card, 0.12);
      else
         l_t('PAGE_BG') := mix_hex(p_page, l_t('PAGE_BG'), 0.06);
         l_t('HEADER_BG') := mix_hex(p_header, l_t('HEADER_BG'), 0.35);
         l_t('LINK_ACTIVE') := readable(p_accent, l_card, co_white, 4.5);
         l_t('BUTTON_PRIMARY_BG') := readable(p_button, l_t('PAGE_BG'), co_white, 3);
         l_t('SELECTED_BG') := mix_hex(l_t('LINK_ACTIVE'), l_card, 0.22);
      end if;
      l_t('HEADER_TEXT') := best_ink(l_t('HEADER_BG'));
      l_t('LOGO_BADGE_BG') := p_accent;
      l_t('LOGO_BADGE_TEXT') := best_ink(p_accent);
      l_t('BUTTON_PRIMARY_TEXT') := best_ink(l_t('BUTTON_PRIMARY_BG'));
      l_t('ICON') := l_t('LINK_ACTIVE');
      l_t('CHART_BAR') := case p_mode when co_mode_light then p_accent else l_t('LINK_ACTIVE') end;
      l_t('CONTINUE_CARD_BG') := l_t('BUTTON_PRIMARY_BG');
      l_t('CONTINUE_CARD_TEXT') := l_t('BUTTON_PRIMARY_TEXT');
      return l_t;
   end custom_tokens;

   -- the variables of a token set: in a CSS declaration list (p_json false) or written as apex_json members
   procedure emit_tokens(
      p_tokens     in            t_tokens,
      p_mode       in            varchar2,
      p_theme_code in            varchar2,
      p_json       in            boolean,
      p_css        in out nocopy varchar2
   ) is
      l_plate ptl_theme_variant.logo_plate_code%type;
      l_base  ptl_theme.theme_code%type := default_theme_code;
      procedure put(p_name in varchar2, p_value in varchar2) is
      begin
         if p_json then
            apex_json.write(p_name, p_value);
         else
            p_css := p_css || p_name || ':' || p_value || ';';
         end if;
      end put;
      function token(p_code in varchar2) return varchar2 is
      begin
         return case when p_tokens.exists(p_code) then p_tokens(p_code) end;
      end token;
   begin
      for r in (
         select tt.token_code,
                tt.css_variable
           from ptl_theme_token tt
          where regexp_like(tt.css_variable, '^--ptl-[a-z0-9-]+$')
          order by tt.display_seq
      ) loop
         if regexp_like(token(r.token_code), '^#[0-9a-f]{6}$') then
            put(r.css_variable, token(r.token_code));
         end if;
      end loop;
      select max(tv.logo_plate_code)
        into l_plate
        from ptl_theme_variant tv
       where tv.theme_code = l_base
         and tv.mode_code = p_mode;
      put('--ptl-ok-ink', best_ink(token(co_token_success)));
      put('--ptl-warn-ink', best_ink(token(co_token_warning)));
      put('--ptl-bad-ink', best_ink(token(co_token_error)));
      put('--ptl-acc-ink', best_ink(token(co_token_link)));
      put('--ptl-btn-ring', best_ink(token(co_token_button)));
      put('--ptl-logo-plate-bg', case when l_plate = co_logo_plate_white then co_white else 'transparent' end);
      if not p_json then
         p_css := p_css || 'color-scheme:' || case p_mode when co_mode_dark then 'dark' else 'light' end || ';'
            || '--ptl-theme-code:' || p_theme_code || ';--ptl-mode:'
            || case p_mode when co_mode_dark then 'dark' else 'light' end || ';--ptl-profile:' || co_profile_classic
            || ';';
      end if;
   end emit_tokens;

   procedure write_token_json(
      p_tokens in t_tokens,
      p_mode   in varchar2
   ) is
      l_css varchar2(1 char);
   begin
      emit_tokens(p_tokens => p_tokens, p_mode => p_mode, p_theme_code => null, p_json => true, p_css => l_css);
   end write_token_json;

   function custom_declarations(
      p_user_name  in ptl_user.user_name%type,
      p_theme_code in ptl_user_custom_theme.theme_code%type,
      p_mode       in varchar2
   ) return varchar2 is
      l_css varchar2(32767 char);
   begin
      for c in (
         select ct.header_hex, ct.accent_hex, ct.button_hex, ct.page_hex
           from ptl_user_custom_theme ct
          where ct.user_name = upper(p_user_name)
            and ct.theme_code = p_theme_code
      ) loop
         emit_tokens(p_tokens     => custom_tokens(c.header_hex, c.accent_hex, c.button_hex, c.page_hex, p_mode),
                     p_mode       => p_mode,
                     p_theme_code => p_theme_code,
                     p_json       => false,
                     p_css        => l_css);
      end loop;
      return l_css;
   end custom_declarations;

   -- an APEX style is in effect: no theme variable is written; ptl-ut.css (html[data-ptl-src="apex"]) takes the
   -- portal variables from the Universal Theme variables of the style, and none of its overrides applies
   function apex_declarations(p_mode in varchar2) return varchar2 is
      l_mode varchar2(5 char) := case p_mode when co_mode_dark then 'dark' else 'light' end;
   begin
      return '--ptl-src:APEX;--ptl-theme-code:APEX;--ptl-mode:' || l_mode || ';--ptl-profile:' || co_profile_classic
         || ';color-scheme:' || l_mode || ';';
   end apex_declarations;

   procedure write_custom_json(
      p_header in varchar2,
      p_accent in varchar2,
      p_button in varchar2,
      p_page   in varchar2
   ) is
      l_css    varchar2(1 char);
      l_tokens t_tokens;
      procedure check_pair(p_label in varchar2, p_first in varchar2, p_second in varchar2) is
         l_ratio number := round(coalesce(contrast_ratio(p_first, p_second), 0), 2);
      begin
         apex_json.open_object;
         apex_json.write('label', p_label);
         apex_json.write('ratio', l_ratio);
         apex_json.write('ok', l_ratio >= co_min_contrast);
         apex_json.close_object;
      end check_pair;
   begin
      apex_json.open_object('light');
      emit_tokens(custom_tokens(p_header, p_accent, p_button, p_page, co_mode_light), co_mode_light, null, true, l_css);
      apex_json.close_object;
      apex_json.open_object('dark');
      emit_tokens(custom_tokens(p_header, p_accent, p_button, p_page, co_mode_dark), co_mode_dark, null, true, l_css);
      apex_json.close_object;
      apex_json.open_array('checks');
      for m in 1 .. 2 loop
         l_tokens := custom_tokens(p_header, p_accent, p_button, p_page,
                                   case m when 1 then co_mode_light else co_mode_dark end);
         check_pair(case m when 1 then 'Light' else 'Dark' end || ': text on the header',
                    l_tokens('HEADER_TEXT'), l_tokens('HEADER_BG'));
         check_pair(case m when 1 then 'Light' else 'Dark' end || ': text on buttons',
                    l_tokens('BUTTON_PRIMARY_TEXT'), l_tokens('BUTTON_PRIMARY_BG'));
         check_pair(case m when 1 then 'Light' else 'Dark' end || ': text on the page background',
                    l_tokens('TEXT_MAIN'), l_tokens('PAGE_BG'));
         check_pair(case m when 1 then 'Light' else 'Dark' end || ': links on cards',
                    l_tokens('LINK_ACTIVE'), l_tokens('CARD_BG'));
      end loop;
      apex_json.close_array;
   end write_custom_json;

   -- THEME_CUSTOM_MAX, at most 99 (the code is MY_ and two digits)
   function custom_max return pls_integer is
   begin
      return least(coalesce(ptl_config_pkg.get_number(p_param_code => co_param_custom_max), 10), 99);
   end custom_max;

   function normal_hex(p_hex in varchar2) return varchar2 is
      l_hex varchar2(100 char) := lower(trim(p_hex));
   begin
      if l_hex is null or not regexp_like(l_hex, '^#[0-9a-f]{6}$') then
         raise_application_error(co_err_custom_invalid, 'Use colours in the form #rrggbb.');
      end if;
      return l_hex;
   end normal_hex;

   function custom_preview_json(
      p_header_hex in varchar2,
      p_accent_hex in varchar2,
      p_button_hex in varchar2,
      p_page_hex   in varchar2
   ) return clob is
      l_json clob;
   begin
      apex_json.initialize_clob_output;
      apex_json.open_object;
      write_custom_json(normal_hex(p_header_hex), normal_hex(p_accent_hex), normal_hex(p_button_hex),
                        normal_hex(p_page_hex));
      apex_json.close_object;
      l_json := apex_json.get_clob_output;
      apex_json.free_output;
      return l_json;
   exception
      when e_custom_invalid then
         apex_json.free_output;
         raise;
      when others then
         apex_json.free_output;
         log_unexpected(p_routine => 'custom_preview_json');
         raise;
   end custom_preview_json;

   function save_custom_theme(
      p_theme_code in ptl_user_custom_theme.theme_code%type,
      p_theme_name in ptl_user_custom_theme.theme_name%type,
      p_header_hex in varchar2,
      p_accent_hex in varchar2,
      p_button_hex in varchar2,
      p_page_hex   in varchar2
   ) return ptl_user_custom_theme.theme_code%type is
      l_user_name ptl_user.user_name%type := ptl_session_pkg.get_user_name;
      l_name      varchar2(4000 char) := trim(p_theme_name);
      l_header    varchar2(7 char) := normal_hex(p_header_hex);
      l_accent    varchar2(7 char) := normal_hex(p_accent_hex);
      l_button    varchar2(7 char) := normal_hex(p_button_hex);
      l_page      varchar2(7 char) := normal_hex(p_page_hex);
      l_max       pls_integer := custom_max;
      l_count     pls_integer;
      l_code      ptl_user_custom_theme.theme_code%type := upper(trim(p_theme_code));
   begin
      if l_name is null or length(l_name) > 60 then
         raise_application_error(co_err_custom_invalid, 'Give the theme a name of at most 60 characters.');
      end if;
      if l_code is null then
         select count(*)
           into l_count
           from ptl_user_custom_theme ct
          where ct.user_name = l_user_name;
         if l_count >= l_max then
            raise_application_error(co_err_custom_limit,
               'You have ' || l_max || ' themes, the largest number. Delete one first.');
         end if;
         select min(n.code)
           into l_code
           from (select 'MY_' || to_char(level, 'FM00') as code from dual connect by level <= l_max) n
          where not exists (select 1
                              from ptl_user_custom_theme ct
                             where ct.user_name = l_user_name
                               and ct.theme_code = n.code);
         insert into ptl_user_custom_theme (user_name, theme_code, theme_name, header_hex, accent_hex, button_hex,
                                            page_hex)
         values (l_user_name, l_code, l_name, l_header, l_accent, l_button, l_page);
      else
         update ptl_user_custom_theme ct
            set ct.theme_name = l_name,
                ct.header_hex = l_header,
                ct.accent_hex = l_accent,
                ct.button_hex = l_button,
                ct.page_hex = l_page
          where ct.user_name = l_user_name
            and ct.theme_code = l_code;
         if sql%rowcount = 0 then
            raise_application_error(co_err_custom_missing, 'This theme does not exist any more.');
         end if;
      end if;
      return l_code;
   exception
      when dup_val_on_index then
         raise_application_error(co_err_custom_invalid, 'You already have a theme with this name.');
      when e_custom_invalid or e_custom_limit or e_custom_missing then
         raise;
      when others then
         log_unexpected(p_routine => 'save_custom_theme', p_context => p_theme_code);
         raise;
   end save_custom_theme;

   procedure delete_custom_theme(p_theme_code in ptl_user_custom_theme.theme_code%type) is
      l_user_name ptl_user.user_name%type := ptl_session_pkg.get_user_name;
   begin
      update ptl_user_theme_pref up
         set up.custom_theme_code = null
       where up.user_name = l_user_name
         and up.custom_theme_code = upper(trim(p_theme_code));
      delete from ptl_user_custom_theme ct
       where ct.user_name = l_user_name
         and ct.theme_code = upper(trim(p_theme_code));
      if sql%rowcount = 0 then
         raise_application_error(co_err_custom_missing, 'This theme does not exist any more.');
      end if;
   exception
      when e_custom_missing then
         raise;
      when others then
         log_unexpected(p_routine => 'delete_custom_theme', p_context => p_theme_code);
         raise;
   end delete_custom_theme;

   function custom_theme_tokens_json(
      p_user_name  in ptl_user.user_name%type,
      p_theme_code in ptl_user_custom_theme.theme_code%type
   ) return clob is
      l_json   clob;
      l_tokens t_tokens;
      l_code   varchar2(30 char);
   begin
      apex_json.initialize_clob_output;
      apex_json.open_object;
      for c in (
         select ct.header_hex, ct.accent_hex, ct.button_hex, ct.page_hex
           from ptl_user_custom_theme ct
          where ct.user_name = upper(p_user_name)
            and ct.theme_code = upper(p_theme_code)
      ) loop
         for m in 1 .. 2 loop
            l_tokens := custom_tokens(c.header_hex, c.accent_hex, c.button_hex, c.page_hex,
                                      case m when 1 then co_mode_light else co_mode_dark end);
            apex_json.open_object(case m when 1 then co_mode_light else co_mode_dark end);
            l_code := l_tokens.first;
            while l_code is not null loop
               apex_json.write(l_code, l_tokens(l_code));
               l_code := l_tokens.next(l_code);
            end loop;
            apex_json.close_object;
         end loop;
      end loop;
      apex_json.close_object;
      l_json := apex_json.get_clob_output;
      apex_json.free_output;
      return l_json;
   exception
      when others then
         apex_json.free_output;
         log_unexpected(p_routine => 'custom_theme_tokens_json', p_context => p_user_name || ':' || p_theme_code);
         raise;
   end custom_theme_tokens_json;

   function swatch_css(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_css varchar2(32767 char);
   begin
      for t in (
         select t.theme_code,
                max(case vt.token_code when co_token_header then vt.token_value end) as header_colour,
                max(case vt.token_code when co_token_button then vt.token_value end) as button_colour,
                max(case vt.token_code when co_token_page then vt.token_value end) as page_colour
           from ptl_theme t
           join ptl_theme_variant_token vt
             on vt.theme_code = t.theme_code
            and vt.mode_code = co_mode_light
          where t.is_active = co_yes
          group by t.theme_code
      ) loop
         if is_available_in(t.theme_code, p_app_code) = co_yes and regexp_like(t.theme_code, '^[A-Z][A-Z0-9_]*$') then
            l_css := l_css || '.ptl-theme-swatch--' || t.theme_code || '{background:linear-gradient(135deg,'
               || t.header_colour || ' 0 50%,' || t.button_colour || ' 50% 75%,' || t.page_colour || ' 75% 100%);}';
         end if;
      end loop;
      return l_css;
   end swatch_css;

   -- ---------------------------------------------------------------- the style sheet
   function root_declarations(
      p_user_name in ptl_user.user_name%type,
      p_source    in varchar2,
      p_theme     in varchar2,
      p_custom    in varchar2,
      p_mode      in varchar2
   ) return varchar2 is
   begin
      return case p_source
                when co_source_apex then apex_declarations(p_mode)
                when co_source_custom then custom_declarations(p_user_name, p_custom, p_mode)
                else variant_declarations(p_theme, p_mode)
             end;
   end root_declarations;

   function get_theme_css(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return clob is
      l_source     varchar2(10 char);
      l_theme_code ptl_theme.theme_code%type;
      l_style      ptl_user_theme_pref.apex_style_code%type;
      l_custom     ptl_user_custom_theme.theme_code%type;
      l_mode_code  ptl_user_theme_pref.mode_code%type;
      l_allowed    varchar2(1 char);
      l_css        clob;
      l_switcher   varchar2(1 char) := is_switcher_enabled;
   begin
      resolve_choice(p_user_name       => p_user_name,
                     p_app_code        => p_app_code,
                     p_source_code     => l_source,
                     p_theme_code      => l_theme_code,
                     p_apex_style_code => l_style,
                     p_custom_code     => l_custom,
                     p_mode_code       => l_mode_code,
                     p_choice_allowed  => l_allowed);
      dbms_lob.createtemporary(l_css, true, dbms_lob.call);
      if l_mode_code = co_mode_system then
         dbms_lob.append(l_css, '@media (prefers-color-scheme: light){:root{'
            || root_declarations(p_user_name, l_source, l_theme_code, l_custom, co_mode_light) || '}}');
         dbms_lob.append(l_css, '@media (prefers-color-scheme: dark){:root{'
            || root_declarations(p_user_name, l_source, l_theme_code, l_custom, co_mode_dark) || '}}');
         -- read by ptl-theme-boot.js: follow a change of the system colour scheme
         dbms_lob.append(l_css, ':root{--ptl-mode-choice:SYSTEM;}');
      else
         dbms_lob.append(l_css, ':root{'
            || root_declarations(p_user_name, l_source, l_theme_code, l_custom, l_mode_code) || '}');
      end if;
      if l_switcher = co_yes then
         for t in (select t.theme_code from ptl_theme t where t.is_active = co_yes order by t.display_seq) loop
            if is_available_in(t.theme_code, p_app_code) = co_yes
               and regexp_like(t.theme_code, '^[A-Z][A-Z0-9_]*$')
            then
               dbms_lob.append(l_css, 'html[data-ptl-theme="' || t.theme_code || '"][data-ptl-mode="light"]{'
                  || variant_declarations(t.theme_code, co_mode_light) || '}');
               dbms_lob.append(l_css, 'html[data-ptl-theme="' || t.theme_code || '"][data-ptl-mode="dark"]{'
                  || variant_declarations(t.theme_code, co_mode_dark) || '}');
            end if;
         end loop;
         dbms_lob.append(l_css, swatch_css(p_app_code));
      end if;
      return l_css;
   exception
      when others then
         log_unexpected(p_routine => 'get_theme_css',
                        p_context => p_user_name || ':' || p_app_code || ':' || l_theme_code || ':' || l_mode_code);
         raise;
   end get_theme_css;

   function get_theme_css(p_user_name in ptl_user.user_name%type) return clob is
   begin
      return get_theme_css(p_user_name => p_user_name, p_app_code => null);
   end get_theme_css;

   -- ---------------------------------------------------------------- switcher data
   -- the file URLs of a style as the dictionary holds them (#THEME_FILES#, #APEX_FILES#, #MIN#, #APEX_VERSION#);
   -- ptl-theme-switcher.js resolves them against the style sheet links of the page and keeps only same-origin files
   procedure write_style_files(
      p_output_url in varchar2,
      p_css_urls   in varchar2
   ) is
   begin
      apex_json.open_array('files');
      if p_output_url is not null then
         apex_json.write(p_output_url);
      end if;
      for f in (
         select trim(regexp_substr(p_css_urls, '[^' || chr(10) || chr(13) || ']+', 1, level)) as url
           from dual
        connect by level <= regexp_count(p_css_urls, '[^' || chr(10) || chr(13) || ']+')
      ) loop
         if f.url is not null and instr(f.url, 'oracle-fonts') = 0 then
            apex_json.write(f.url);
         end if;
      end loop;
      apex_json.close_array;
   end write_style_files;

   function get_switcher_data_json return clob is
      l_user_name  ptl_user.user_name%type := ptl_session_pkg.get_user_name;
      l_source     varchar2(10 char);
      l_theme_code ptl_theme.theme_code%type;
      l_style      ptl_user_theme_pref.apex_style_code%type;
      l_custom     ptl_user_custom_theme.theme_code%type;
      l_mode_code  ptl_user_theme_pref.mode_code%type;
      l_allowed    varchar2(1 char);
      l_json       clob;
      l_enabled    varchar2(1 char) := is_switcher_enabled;
      l_app_code   ptl_app.app_code%type := current_app_code;
   begin
      apex_json.initialize_clob_output;
      apex_json.open_object;
      apex_json.write('enabled', l_enabled);
      if l_enabled = co_yes then
         resolve_choice(p_user_name       => l_user_name,
                        p_app_code        => l_app_code,
                        p_source_code     => l_source,
                        p_theme_code      => l_theme_code,
                        p_apex_style_code => l_style,
                        p_custom_code     => l_custom,
                        p_mode_code       => l_mode_code,
                        p_choice_allowed  => l_allowed);
         apex_json.write('source', l_source);
         apex_json.write('themeCode', l_theme_code);
         apex_json.write('styleCode', l_style);
         apex_json.write('customCode', l_custom);
         apex_json.write('modeCode', l_mode_code);
         apex_json.write('choiceAllowed', l_allowed);
         apex_json.write('customMax', custom_max);
         -- TIPL themes with the four colours of the preview strip (Light variant)
         apex_json.open_array('themes');
         for t in (
            select t.theme_code,
                   t.theme_name,
                   coalesce(t.design_profile_code, co_profile_classic) as profile_code,
                   max(case vt.token_code when co_token_header then lower(vt.token_value) end) as header_colour,
                   max(case vt.token_code when co_token_link then lower(vt.token_value) end) as accent_colour,
                   max(case vt.token_code when co_token_button then lower(vt.token_value) end) as button_colour,
                   max(case vt.token_code when co_token_page then lower(vt.token_value) end) as page_colour
              from ptl_theme t
              left join ptl_theme_variant_token vt
                on vt.theme_code = t.theme_code
               and vt.mode_code = co_mode_light
             where t.is_active = co_yes
             group by t.theme_code, t.theme_name, t.design_profile_code, t.display_seq
             order by t.display_seq, t.theme_code
         ) loop
            if is_available_in(t.theme_code, l_app_code) = co_yes then
               apex_json.open_object;
               apex_json.write('code', t.theme_code);
               apex_json.write('name', t.theme_name);
               apex_json.write('profile', initcap(replace(t.profile_code, '_', ' ')));
               apex_json.open_array('strip');
               apex_json.write(t.header_colour);
               apex_json.write(t.accent_colour);
               apex_json.write(t.button_colour);
               apex_json.write(t.page_colour);
               apex_json.close_array;
               apex_json.close_object;
            end if;
         end loop;
         apex_json.close_array;
         -- the APEX Universal Theme styles of this application, as this APEX instance ships them (D-167)
         apex_json.open_array('apexStyles');
         for s in (
            select s.static_id,
                   s.name,
                   s.is_current,
                   s.theme_roller_output_file_url,
                   s.css_file_urls
              from apex_application_theme_styles s
              join apex_applications a
                on a.application_id = s.application_id
               and a.theme_number = s.theme_number
             where s.application_id = apex_application.g_flow_id
               and s.is_public = 'Yes'
               and s.static_id is not null
             order by s.name
         ) loop
            apex_json.open_object;
            apex_json.write('code', s.static_id);
            apex_json.write('name', s.name);
            apex_json.write('mode', style_mode(s.name));
            apex_json.write('isBase', s.is_current = 'Yes');
            write_style_files(s.theme_roller_output_file_url, s.css_file_urls);
            apex_json.close_object;
         end loop;
         apex_json.close_array;
         -- the user's own themes with their Light and Dark variables for the live preview (D-168)
         apex_json.open_array('customThemes');
         if l_user_name is not null then
            for c in (
               select ct.theme_code, ct.theme_name, ct.header_hex, ct.accent_hex, ct.button_hex, ct.page_hex
                 from ptl_user_custom_theme ct
                where ct.user_name = l_user_name
                order by ct.theme_name
            ) loop
               apex_json.open_object;
               apex_json.write('code', c.theme_code);
               apex_json.write('name', c.theme_name);
               apex_json.write('header', c.header_hex);
               apex_json.write('accent', c.accent_hex);
               apex_json.write('button', c.button_hex);
               apex_json.write('page', c.page_hex);
               write_custom_json(c.header_hex, c.accent_hex, c.button_hex, c.page_hex);
               apex_json.close_object;
            end loop;
         end if;
         apex_json.close_array;
      end if;
      apex_json.close_object;
      l_json := apex_json.get_clob_output;
      apex_json.free_output;
      return l_json;
   exception
      when others then
         apex_json.free_output;
         log_unexpected(p_routine => 'get_switcher_data_json');
         raise;
   end get_switcher_data_json;

   -- ---------------------------------------------------------------- saving the user's choice
   procedure save_choice(
      p_source_code in varchar2,
      p_code        in varchar2,
      p_mode_code   in ptl_user_theme_pref.mode_code%type
   ) is
      l_user_name  ptl_user.user_name%type := ptl_session_pkg.get_user_name;
      l_source_in  varchar2(10 char) := coalesce(upper(trim(p_source_code)), co_source_ptl);
      l_code       varchar2(100 char) := trim(p_code);
      l_mode_code  ptl_user_theme_pref.mode_code%type := upper(trim(p_mode_code));
      l_source     varchar2(10 char);
      l_theme_code ptl_theme.theme_code%type;
      l_style      ptl_user_theme_pref.apex_style_code%type;
      l_custom     ptl_user_custom_theme.theme_code%type;
      l_resolved   ptl_user_theme_pref.mode_code%type;
      l_allowed    varchar2(1 char);
   begin
      if is_switcher_enabled <> co_yes then
         raise_application_error(co_err_switcher_disabled, 'The theme switcher is disabled.');
      end if;
      if l_mode_code is null or l_mode_code not in (co_mode_light, co_mode_dark, co_mode_system) then
         raise_application_error(co_err_mode_invalid, 'Theme mode must be LIGHT, DARK or SYSTEM.');
      end if;
      resolve_choice(p_user_name       => l_user_name,
                     p_app_code        => current_app_code,
                     p_source_code     => l_source,
                     p_theme_code      => l_theme_code,
                     p_apex_style_code => l_style,
                     p_custom_code     => l_custom,
                     p_mode_code       => l_resolved,
                     p_choice_allowed  => l_allowed);
      if l_allowed <> co_yes then
         raise_application_error(co_err_choice_fixed, 'The App Admin has fixed the theme for this application.');
      end if;
      l_style := null;
      l_custom := null;
      case l_source_in
         when co_source_ptl then
            l_theme_code := upper(l_code);
            if l_theme_code is null or is_available_in(l_theme_code, current_app_code) <> co_yes then
               raise_application_error(co_err_theme_not_available, 'This theme is not available.');
            end if;
         when co_source_apex then
            if style_name(l_code) is null then
               raise_application_error(co_err_theme_not_available, 'This APEX style is not available.');
            end if;
            l_style := l_code;
            l_mode_code := style_mode(style_name(l_code));
         when co_source_custom then
            l_custom := upper(l_code);
            if not custom_exists(l_user_name, l_custom) then
               raise_application_error(co_err_theme_not_available, 'This theme does not exist any more.');
            end if;
         else
            raise_application_error(co_err_theme_not_available, 'Unknown theme source.');
      end case;
      -- theme_code keeps a TIPL theme (not null): the one chosen, or the one in effect for an APEX or custom choice
      merge into ptl_user_theme_pref t
      using (select l_user_name as user_name,
                    l_theme_code as theme_code,
                    l_style as apex_style_code,
                    l_custom as custom_theme_code,
                    l_mode_code as mode_code
               from dual) s
         on (t.user_name = s.user_name)
       when matched then
         update
            set t.theme_code = s.theme_code,
                t.apex_style_code = s.apex_style_code,
                t.custom_theme_code = s.custom_theme_code,
                t.mode_code = s.mode_code
       when not matched then
         insert (user_name, theme_code, apex_style_code, custom_theme_code, mode_code)
         values (s.user_name, s.theme_code, s.apex_style_code, s.custom_theme_code, s.mode_code);
   exception
      when e_theme_not_available or e_mode_invalid or e_switcher_disabled or e_choice_fixed then
         raise;
      when others then
         log_unexpected(p_routine => 'save_choice', p_context => p_source_code || ':' || p_code || ':' || p_mode_code);
         raise;
   end save_choice;

   procedure save_preference(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   ) is
   begin
      save_choice(p_source_code => co_source_ptl, p_code => p_theme_code, p_mode_code => p_mode_code);
   end save_preference;

   -- ---------------------------------------------------------------- application default (D-169)
   procedure set_app_theme(
      p_app_code       in ptl_app.app_code%type,
      p_theme_value    in varchar2,
      p_mode_code      in ptl_app_theme.mode_code%type,
      p_choice_allowed in ptl_app_theme.user_choice_allowed%type
   ) is
      l_source  varchar2(10 char) := regexp_substr(p_theme_value, '^[A-Z]+');
      l_code    varchar2(100 char) := substr(p_theme_value, instr(p_theme_value, ':') + 1);
      l_theme   ptl_app_theme.theme_code%type;
      l_style   ptl_app_theme.apex_style_code%type;
      l_mode    ptl_app_theme.mode_code%type := upper(trim(p_mode_code));
      l_allowed ptl_app_theme.user_choice_allowed%type := upper(trim(p_choice_allowed));
      l_old_theme  varchar2(200 char) := get_app_theme_value(p_app_code);
      l_old_mode   ptl_app_theme.mode_code%type := get_app_mode(p_app_code);
      l_old_choice ptl_app_theme.user_choice_allowed%type := get_app_choice_allowed(p_app_code);

      procedure log_value(p_column in varchar2, p_old in varchar2, p_new in varchar2) is
      begin
         ptl_change_pkg.log_change(
            p_table_name   => 'ptl_app_theme',
            p_business_key => upper(p_app_code),
            p_action_code  => ptl_change_pkg.co_action_update,
            p_column_name  => p_column,
            p_old_value    => p_old,
            p_new_value    => p_new
         );
      end log_value;
   begin
      if ptl_access_pkg.is_app_admin(ptl_session_pkg.get_user_name, p_app_code) <> co_yes then
         raise_application_error(co_err_not_app_admin,
            'Only the App Admin of this application or the Module Admin can change its theme.');
      end if;
      if p_theme_value is not null then
         if l_source = co_source_ptl and is_available_in(l_code, p_app_code) = co_yes then
            l_theme := upper(l_code);
         elsif l_source = co_source_apex and style_name(l_code) is not null then
            l_style := l_code;
         else
            raise_application_error(co_err_theme_not_available, 'This theme is not available.');
         end if;
      end if;
      if l_mode is not null and l_mode not in (co_mode_light, co_mode_dark, co_mode_system) then
         raise_application_error(co_err_mode_invalid, 'Theme mode must be LIGHT, DARK or SYSTEM.');
      end if;
      if l_allowed is null or l_allowed not in (co_yes, co_no) then
         l_allowed := portal_choice_allowed;
      end if;
      merge into ptl_app_theme t
      using (select a.id as app_id,
                    l_theme as theme_code,
                    l_style as apex_style_code,
                    l_mode as mode_code,
                    l_allowed as user_choice_allowed
               from ptl_app a
              where a.app_code = p_app_code) s
         on (t.app_id = s.app_id)
       when matched then
         update
            set t.theme_code = s.theme_code,
                t.apex_style_code = s.apex_style_code,
                t.mode_code = s.mode_code,
                t.user_choice_allowed = s.user_choice_allowed
       when not matched then
         insert (app_id, theme_code, apex_style_code, mode_code, user_choice_allowed)
         values (s.app_id, s.theme_code, s.apex_style_code, s.mode_code, s.user_choice_allowed);
      log_value('default theme', l_old_theme, get_app_theme_value(p_app_code));
      log_value('mode_code', l_old_mode, l_mode);
      log_value('user_choice_allowed', l_old_choice, l_allowed);
      -- an application with its own schema keeps a copy in APP_SETTINGS (D-175); nothing happens for the others
      ptl_app_install_pkg.write_settings(p_app_code => p_app_code);
   exception
      when e_theme_not_available or e_mode_invalid or e_not_app_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'set_app_theme', p_context => p_app_code || ':' || p_theme_value);
         raise;
   end set_app_theme;

   procedure remove_app_theme(p_app_code in ptl_app.app_code%type) is
      l_theme_code ptl_theme.theme_code%type;
      l_default    ptl_theme.theme_code%type := default_theme_code;
   begin
      select max(t.theme_code)
        into l_theme_code
        from ptl_theme t
        join ptl_app a
          on a.id = t.app_id
       where a.app_code = upper(p_app_code);
      if l_theme_code is null then
         return;
      end if;
      update ptl_user_theme_pref up
         set up.theme_code = l_default
       where up.theme_code = l_theme_code;
      update ptl_app_theme at
         set at.theme_code = null
       where at.theme_code = l_theme_code;
      delete from ptl_theme_design_token dt where dt.theme_code = l_theme_code;
      delete from ptl_theme_variant_token vt where vt.theme_code = l_theme_code;
      delete from ptl_theme_variant tv where tv.theme_code = l_theme_code;
      delete from ptl_theme t where t.theme_code = l_theme_code;
   exception
      when others then
         log_unexpected(p_routine => 'remove_app_theme', p_context => p_app_code);
         raise;
   end remove_app_theme;

   function get_app_theme_value(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_value varchar2(200 char);
   begin
      select max(case
                    when at.theme_code is not null then co_source_ptl || ':' || at.theme_code
                    when at.apex_style_code is not null then co_source_apex || ':' || at.apex_style_code
                 end)
        into l_value
        from ptl_app_theme at
        join ptl_app a
          on a.id = at.app_id
       where a.app_code = p_app_code;
      return l_value;
   end get_app_theme_value;

   function get_app_mode(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_mode ptl_app_theme.mode_code%type;
   begin
      select max(at.mode_code)
        into l_mode
        from ptl_app_theme at
        join ptl_app a
          on a.id = at.app_id
       where a.app_code = p_app_code;
      return l_mode;
   end get_app_mode;

   function get_app_choice_allowed(p_app_code in ptl_app.app_code%type) return varchar2 is
      l_allowed ptl_app_theme.user_choice_allowed%type;
   begin
      select max(at.user_choice_allowed)
        into l_allowed
        from ptl_app_theme at
        join ptl_app a
          on a.id = at.app_id
       where a.app_code = p_app_code;
      return coalesce(l_allowed, portal_choice_allowed);
   end get_app_choice_allowed;

   -- ---------------------------------------------------------------- the APEX theme style of the session (D-167)
   procedure apply_session_style is
      l_source       varchar2(10 char);
      l_theme_code   ptl_theme.theme_code%type;
      l_style        ptl_user_theme_pref.apex_style_code%type;
      l_custom       ptl_user_custom_theme.theme_code%type;
      l_mode_code    ptl_user_theme_pref.mode_code%type;
      l_allowed      varchar2(1 char);
      l_name         apex_application_theme_styles.name%type;
      l_theme_number apex_applications.theme_number%type;
   begin
      if apex_application.g_flow_id is null or is_switcher_enabled <> co_yes then
         return;
      end if;
      resolve_choice(p_user_name       => ptl_session_pkg.find_user_name,
                     p_app_code        => current_app_code,
                     p_source_code     => l_source,
                     p_theme_code      => l_theme_code,
                     p_apex_style_code => l_style,
                     p_custom_code     => l_custom,
                     p_mode_code       => l_mode_code,
                     p_choice_allowed  => l_allowed);
      -- the style in effect, or the application's own style (a session may have had an APEX style before)
      select a.theme_number,
             coalesce(max(case when s.static_id = l_style and l_source = co_source_apex and s.is_public = 'Yes'
                               then s.name end),
                      max(case when s.is_current = 'Yes' then s.name end))
        into l_theme_number,
             l_name
        from apex_applications a
        join apex_application_theme_styles s
          on s.application_id = a.application_id
         and s.theme_number = a.theme_number
       where a.application_id = apex_application.g_flow_id
       group by a.theme_number;
      if l_name is not null then
         apex_theme.set_session_style(p_theme_number => l_theme_number, p_name => l_name);
      end if;
   exception
      when no_data_found then
         null; -- an application without theme styles keeps its look
      when others then
         log_unexpected(p_routine => 'apply_session_style');
         raise;
   end apply_session_style;

   -- ---------------------------------------------------------------- Ajax replies
   procedure reply_header(p_mime in varchar2) is
   begin
      owa_util.mime_header(p_mime, false, 'utf-8');
      -- APEX refuses "no-store" in an Ajax reply as a malicious header (finding of the agent, upgrade 0006)
      htp.p('Cache-Control: no-cache');
      htp.p('X-Content-Type-Options: nosniff');
      owa_util.http_header_close;
   end reply_header;

   procedure serve_theme_css is
      l_css clob;
   begin
      l_css := get_theme_css(p_user_name => ptl_session_pkg.find_user_name, p_app_code => current_app_code);
      reply_header('text/css');
      apex_util.prn(p_clob => l_css, p_escape => false);
      htp.prn(co_env_badge_css);
      if dbms_lob.istemporary(l_css) = 1 then
         dbms_lob.freetemporary(l_css);
      end if;
   exception
      when others then
         log_unexpected(p_routine => 'serve_theme_css');
         raise;
   end serve_theme_css;

   procedure serve_switcher_data is
      l_json clob;
   begin
      l_json := get_switcher_data_json;
      reply_header('application/json');
      apex_util.prn(p_clob => l_json, p_escape => false);
   exception
      when others then
         log_unexpected(p_routine => 'serve_switcher_data');
         raise;
   end serve_switcher_data;

   procedure write_saved is
   begin
      reply_header('application/json');
      apex_json.initialize_output(p_http_header => false);
      apex_json.open_object;
      apex_json.write('saved', true);
      apex_json.close_object;
   end write_saved;

   procedure serve_save(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   ) is
   begin
      save_preference(p_theme_code => p_theme_code, p_mode_code => p_mode_code);
      write_saved;
   exception
      when e_theme_not_available or e_mode_invalid or e_switcher_disabled or e_choice_fixed then
         raise;
      when others then
         log_unexpected(p_routine => 'serve_save', p_context => p_theme_code || ':' || p_mode_code);
         raise;
   end serve_save;

   procedure serve_save_choice(
      p_source_code in varchar2,
      p_code        in varchar2,
      p_mode_code   in ptl_user_theme_pref.mode_code%type
   ) is
   begin
      save_choice(p_source_code => p_source_code, p_code => p_code, p_mode_code => p_mode_code);
      write_saved;
   exception
      when e_theme_not_available or e_mode_invalid or e_switcher_disabled or e_choice_fixed then
         raise;
      when others then
         log_unexpected(p_routine => 'serve_save_choice', p_context => p_source_code || ':' || p_code);
         raise;
   end serve_save_choice;

   procedure serve_custom(
      p_action     in varchar2,
      p_theme_code in varchar2,
      p_theme_name in varchar2,
      p_header_hex in varchar2,
      p_accent_hex in varchar2,
      p_button_hex in varchar2,
      p_page_hex   in varchar2
   ) is
      l_code   ptl_user_custom_theme.theme_code%type;
      l_header varchar2(7 char);
      l_accent varchar2(7 char);
      l_button varchar2(7 char);
      l_page   varchar2(7 char);
   begin
      if ptl_session_pkg.get_user_name is null or is_switcher_enabled <> co_yes then
         raise_application_error(co_err_switcher_disabled, 'The theme switcher is disabled.');
      end if;
      case upper(p_action)
         when 'PREVIEW' then
            l_header := normal_hex(p_header_hex);
            l_accent := normal_hex(p_accent_hex);
            l_button := normal_hex(p_button_hex);
            l_page := normal_hex(p_page_hex);
            reply_header('application/json');
            apex_json.initialize_output(p_http_header => false);
            apex_json.open_object;
            apex_json.write('ok', true);
            write_custom_json(l_header, l_accent, l_button, l_page);
            apex_json.close_object;
         when 'SAVE' then
            l_code := save_custom_theme(p_theme_code, p_theme_name, p_header_hex, p_accent_hex, p_button_hex,
                                        p_page_hex);
            reply_header('application/json');
            apex_json.initialize_output(p_http_header => false);
            apex_json.open_object;
            apex_json.write('ok', true);
            apex_json.write('code', l_code);
            apex_json.close_object;
         when 'DELETE' then
            delete_custom_theme(p_theme_code);
            reply_header('application/json');
            apex_json.initialize_output(p_http_header => false);
            apex_json.open_object;
            apex_json.write('ok', true);
            apex_json.close_object;
         else
            raise_application_error(co_err_custom_invalid, 'Unknown action.');
      end case;
   exception
      when e_custom_invalid or e_custom_limit or e_custom_missing then
         reply_header('application/json');
         apex_json.initialize_output(p_http_header => false);
         apex_json.open_object;
         apex_json.write('ok', false);
         apex_json.write('message', regexp_replace(sqlerrm, '^ORA-[0-9]+: '));
         apex_json.close_object;
      when e_switcher_disabled then
         raise;
      when others then
         log_unexpected(p_routine => 'serve_custom', p_context => p_action || ':' || p_theme_code);
         raise;
   end serve_custom;

end ptl_theme_pkg;
/

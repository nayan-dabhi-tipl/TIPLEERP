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

   co_module_name           constant varchar2(30 char) := 'ptl_theme_pkg';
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

   e_theme_not_available exception;
   pragma exception_init(e_theme_not_available, -20401);
   e_mode_invalid exception;
   pragma exception_init(e_mode_invalid, -20402);
   e_switcher_disabled exception;
   pragma exception_init(e_switcher_disabled, -20404);
   e_no_theme exception;
   pragma exception_init(e_no_theme, -20405);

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

   function is_available(p_theme_code in ptl_theme.theme_code%type) return varchar2 is
      l_allowed varchar2(4000 char) := allowed_codes;
      l_count   pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_theme t
       where t.theme_code = upper(p_theme_code)
         and t.is_active = co_yes
         and (l_allowed = ',' || co_all || ','
              or instr(l_allowed, ',' || t.theme_code || ',') > 0)
         and 2 = (select count(*)
                    from ptl_theme_variant tv
                   where tv.theme_code = t.theme_code
                     and tv.mode_code in (co_mode_light, co_mode_dark));
      return case when l_count = 1 then co_yes else co_no end;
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

   procedure resolve(
      p_user_name  in  ptl_user.user_name%type,
      p_theme_code out ptl_theme.theme_code%type,
      p_mode_code  out ptl_user_theme_pref.mode_code%type
   ) is
   begin
      if p_user_name is not null and is_switcher_enabled = co_yes then
         begin
            select up.theme_code,
                   up.mode_code
              into p_theme_code,
                   p_mode_code
              from ptl_user_theme_pref up
             where up.user_name = upper(p_user_name);
         exception
            when no_data_found then
               p_theme_code := null;
               p_mode_code := null;
         end;
      end if;
      if p_theme_code is null or is_available(p_theme_code) = co_no then
         p_theme_code := upper(ptl_config_pkg.get_text(p_param_code => co_param_default_theme));
      end if;
      if p_theme_code is null or is_available(p_theme_code) = co_no then
         p_theme_code := first_available;
      end if;
      if p_mode_code is null then
         p_mode_code := upper(ptl_config_pkg.get_text(p_param_code => co_param_default_mode));
      end if;
      if p_mode_code is null or p_mode_code not in (co_mode_light, co_mode_dark, co_mode_system) then
         p_mode_code := co_mode_light;
      end if;
   exception
      when e_no_theme then
         raise;
      when others then
         log_unexpected(p_routine => 'resolve', p_context => p_user_name);
         raise;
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

   function swatch_css return varchar2 is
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
         if is_available(t.theme_code) = co_yes and regexp_like(t.theme_code, '^[A-Z][A-Z0-9_]*$') then
            l_css := l_css || '.ptl-theme-swatch--' || t.theme_code || '{background:linear-gradient(135deg,'
               || t.header_colour || ' 0 50%,' || t.button_colour || ' 50% 75%,' || t.page_colour || ' 75% 100%);}';
         end if;
      end loop;
      return l_css;
   end swatch_css;

   function get_theme_css(p_user_name in ptl_user.user_name%type) return clob is
      l_theme_code ptl_theme.theme_code%type;
      l_mode_code  ptl_user_theme_pref.mode_code%type;
      l_css        clob;
      l_switcher   varchar2(1 char) := is_switcher_enabled;
   begin
      resolve(p_user_name => p_user_name, p_theme_code => l_theme_code, p_mode_code => l_mode_code);
      dbms_lob.createtemporary(l_css, true, dbms_lob.call);
      if l_mode_code = co_mode_system then
         dbms_lob.append(l_css, '@media (prefers-color-scheme: light){:root{'
            || variant_declarations(l_theme_code, co_mode_light) || '}}');
         dbms_lob.append(l_css, '@media (prefers-color-scheme: dark){:root{'
            || variant_declarations(l_theme_code, co_mode_dark) || '}}');
         -- read by ptl-theme-boot.js: follow a change of the system colour scheme
         dbms_lob.append(l_css, ':root{--ptl-mode-choice:SYSTEM;}');
      else
         dbms_lob.append(l_css, ':root{' || variant_declarations(l_theme_code, l_mode_code) || '}');
      end if;
      if l_switcher = co_yes then
         for t in (select t.theme_code from ptl_theme t where t.is_active = co_yes order by t.display_seq) loop
            if is_available(t.theme_code) = co_yes and regexp_like(t.theme_code, '^[A-Z][A-Z0-9_]*$') then
               dbms_lob.append(l_css, 'html[data-ptl-theme="' || t.theme_code || '"][data-ptl-mode="light"]{'
                  || variant_declarations(t.theme_code, co_mode_light) || '}');
               dbms_lob.append(l_css, 'html[data-ptl-theme="' || t.theme_code || '"][data-ptl-mode="dark"]{'
                  || variant_declarations(t.theme_code, co_mode_dark) || '}');
            end if;
         end loop;
         dbms_lob.append(l_css, swatch_css);
      end if;
      return l_css;
   exception
      when others then
         log_unexpected(p_routine => 'get_theme_css',
                        p_context => p_user_name || ':' || l_theme_code || ':' || l_mode_code);
         raise;
   end get_theme_css;

   -- ---------------------------------------------------------------- switcher data and saving
   function get_switcher_data_json return clob is
      l_theme_code ptl_theme.theme_code%type;
      l_mode_code  ptl_user_theme_pref.mode_code%type;
      l_json       clob;
      l_enabled    varchar2(1 char) := is_switcher_enabled;
   begin
      apex_json.initialize_clob_output;
      apex_json.open_object;
      apex_json.write('enabled', l_enabled);
      if l_enabled = co_yes then
         resolve(p_user_name  => ptl_session_pkg.get_user_name,
                 p_theme_code => l_theme_code,
                 p_mode_code  => l_mode_code);
         apex_json.write('themeCode', l_theme_code);
         apex_json.write('modeCode', l_mode_code);
         apex_json.open_array('themes');
         for t in (select t.theme_code, t.theme_name from ptl_theme t where t.is_active = co_yes
                    order by t.display_seq, t.theme_code) loop
            if is_available(t.theme_code) = co_yes then
               apex_json.open_object;
               apex_json.write('code', t.theme_code);
               apex_json.write('name', t.theme_name);
               apex_json.close_object;
            end if;
         end loop;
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

   procedure save_preference(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   ) is
      l_user_name  ptl_user.user_name%type := ptl_session_pkg.get_user_name;
      l_theme_code ptl_theme.theme_code%type := upper(trim(p_theme_code));
      l_mode_code  ptl_user_theme_pref.mode_code%type := upper(trim(p_mode_code));
   begin
      if is_switcher_enabled <> co_yes then
         raise_application_error(co_err_switcher_disabled, 'The theme switcher is disabled.');
      end if;
      if l_mode_code is null or l_mode_code not in (co_mode_light, co_mode_dark, co_mode_system) then
         raise_application_error(co_err_mode_invalid, 'Theme mode must be LIGHT, DARK or SYSTEM.');
      end if;
      if l_theme_code is null or is_available(l_theme_code) <> co_yes then
         raise_application_error(co_err_theme_not_available, 'This theme is not available.');
      end if;
      merge into ptl_user_theme_pref t
      using (select l_user_name as user_name, l_theme_code as theme_code, l_mode_code as mode_code from dual) s
         on (t.user_name = s.user_name)
       when matched then
         update
            set t.theme_code = s.theme_code,
                t.mode_code = s.mode_code
          where t.theme_code <> s.theme_code
             or t.mode_code <> s.mode_code
       when not matched then
         insert (user_name, theme_code, mode_code)
         values (s.user_name, s.theme_code, s.mode_code);
   exception
      when e_theme_not_available or e_mode_invalid or e_switcher_disabled then
         raise;
      when others then
         log_unexpected(p_routine => 'save_preference', p_context => p_theme_code || ':' || p_mode_code);
         raise;
   end save_preference;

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
      l_css := get_theme_css(p_user_name => ptl_session_pkg.find_user_name);
      reply_header('text/css');
      apex_util.prn(p_clob => l_css, p_escape => false);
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

   procedure serve_save(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   ) is
   begin
      save_preference(p_theme_code => p_theme_code, p_mode_code => p_mode_code);
      reply_header('application/json');
      apex_json.initialize_output(p_http_header => false);
      apex_json.open_object;
      apex_json.write('saved', true);
      apex_json.close_object;
   exception
      when e_theme_not_available or e_mode_invalid or e_switcher_disabled then
         raise;
      when others then
         log_unexpected(p_routine => 'serve_save', p_context => p_theme_code || ':' || p_mode_code);
         raise;
   end serve_save;

end ptl_theme_pkg;
/

create or replace package body ptl_logo_theme_pkg is

   co_module_name    constant varchar2(30 char) := 'ptl_logo_theme_pkg';
   co_yes            constant varchar2(1 char) := 'Y';
   co_hex_pattern    constant varchar2(30 char) := '^#[0-9a-f]{6}$';
   co_name_pattern   constant varchar2(40 char) := '^[A-Za-z0-9 &-]{1,60}$';
   co_app_prefix     constant varchar2(10 char) := 'LOGO_A_';
   -- the theme scripts accept codes of at most 30 characters
   co_max_code       constant pls_integer := 30;
   co_hash_length    constant pls_integer := 8;
   co_display_step   constant pls_integer := 10;
   co_param_types    constant ptl_config_param.param_code%type := 'LOGO_ALLOWED_MIME_TYPES';
   co_table_theme    constant varchar2(30 char) := 'ptl_theme';
   co_table_app      constant varchar2(30 char) := 'ptl_app_theme';
   co_theme_length   constant pls_integer := 32767;
   co_log_length     constant pls_integer := 1000;
   co_unreadable     constant varchar2(100 char) :=
      'The suggested theme could not be read. Suggest the themes again.';

   type t_codes is table of varchar2(30 char);
   type r_theme is record (
      theme_name varchar2(60 char),
      light      ptl_theme_pkg.t_tokens,
      dark       ptl_theme_pkg.t_tokens
   );

   procedure log_unexpected(p_routine in varchar2, p_context in varchar2 default null) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   procedure refuse(p_message in varchar2) is
   begin
      raise_application_error(co_err_invalid, p_message);
   end refuse;

   function ratio(p_first in varchar2, p_second in varchar2) return number is
   begin
      return coalesce(ptl_theme_pkg.contrast_ratio(p_first => p_first, p_second => p_second), 0);
   end ratio;

   function min_contrast return number is
   begin
      return ptl_env_pkg.get_number(ptl_env_pkg.co_logo_min_contrast);
   end min_contrast;

   -- ---------------------------------------------------------------- the check of a theme
   -- the smallest contrast of p_text on the given backgrounds
   function lowest_on(
      p_tokens in ptl_theme_pkg.t_tokens,
      p_text   in varchar2,
      p_backs  in t_codes
   ) return number is
      l_low number;
   begin
      for i in 1 .. p_backs.count loop
         l_low := least(coalesce(l_low, 99), ratio(p_text, p_tokens(p_backs(i))));
      end loop;
      return l_low;
   end lowest_on;

   -- the smallest contrast of all text and background pairs of a variant
   function lowest_contrast(p_tokens in ptl_theme_pkg.t_tokens) return number is
   begin
      return least(
         lowest_on(p_tokens, p_tokens('HEADER_TEXT'), t_codes('HEADER_BG')),
         lowest_on(p_tokens, p_tokens('LOGO_BADGE_TEXT'), t_codes('LOGO_BADGE_BG')),
         lowest_on(p_tokens, p_tokens('BUTTON_PRIMARY_TEXT'), t_codes('BUTTON_PRIMARY_BG')),
         lowest_on(p_tokens, p_tokens('BUTTON_SECONDARY_TEXT'), t_codes('BUTTON_SECONDARY_BG')),
         lowest_on(p_tokens, p_tokens('CONTINUE_CARD_TEXT'), t_codes('CONTINUE_CARD_BG')),
         lowest_on(p_tokens, p_tokens('MENU_TEXT'), t_codes('MENU_BG')),
         lowest_on(p_tokens, p_tokens('TEXT_MAIN'),
                   t_codes('CARD_BG', 'PAGE_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG', 'SELECTED_BG')),
         lowest_on(p_tokens, p_tokens('TEXT_SECONDARY'),
                   t_codes('CARD_BG', 'PAGE_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG')),
         lowest_on(p_tokens, p_tokens('LINK_ACTIVE'), t_codes('CARD_BG', 'PAGE_BG', 'SOFT_PANEL_BG', 'SELECTED_BG')),
         lowest_on(p_tokens, p_tokens('STATUS_SUCCESS'), t_codes('CARD_BG')),
         lowest_on(p_tokens, p_tokens('STATUS_WARNING'), t_codes('CARD_BG')),
         lowest_on(p_tokens, p_tokens('STATUS_ERROR'), t_codes('CARD_BG'))
      );
   end lowest_contrast;

   -- the theme that the browser made; every token must be there and be a plain colour
   function read_theme(p_json in varchar2) return r_theme is
      l_obj json_object_t;
      l_out r_theme;

      function variant_of(p_key in varchar2) return ptl_theme_pkg.t_tokens is
         l_part   json_object_t := l_obj.get_object(p_key);
         l_tokens ptl_theme_pkg.t_tokens;
         l_value  varchar2(4000 char);
      begin
         if l_part is null then
            refuse(co_unreadable);
         end if;
         for r in (
            select tt.token_code
              from ptl_theme_token tt
             order by tt.display_seq
         ) loop
            l_value := lower(l_part.get_string(r.token_code));
            if l_value is null or not regexp_like(l_value, co_hex_pattern) then
               refuse(co_unreadable);
            end if;
            l_tokens(r.token_code) := l_value;
         end loop;
         return l_tokens;
      end variant_of;
   begin
      if p_json is null then
         refuse('Choose one of the suggested themes first.');
      end if;
      begin
         l_obj := json_object_t.parse(p_json);
      exception
         when others then
            refuse(co_unreadable);
      end;
      if not regexp_like(coalesce(l_obj.get_string('name'), '?'), co_name_pattern) then
         refuse('The name of the suggested theme is not valid. Suggest the themes again.');
      end if;
      l_out.theme_name := l_obj.get_string('name');
      l_out.light := variant_of('light');
      l_out.dark := variant_of('dark');
      return l_out;
   end read_theme;

   function theme_contrast(p_theme in r_theme) return number is
   begin
      return least(lowest_contrast(p_theme.light), lowest_contrast(p_theme.dark));
   end theme_contrast;

   function checked_themes_json(p_themes in t_themes) return clob is
      l_theme r_theme;
      l_min   number := min_contrast;
      l_max   pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_logo_suggestions);
      l_count pls_integer := 0;
      l_low   number;
      l_json  clob;
   begin
      apex_json.initialize_clob_output;
      apex_json.open_object;
      apex_json.open_array('suggestions');
      for i in 1 .. p_themes.count loop
         exit when l_count >= l_max;
         l_theme := read_theme(p_themes(i));
         l_low := theme_contrast(l_theme);
         if l_low >= l_min then
            l_count := l_count + 1;
            apex_json.open_object;
            apex_json.write('no', i);
            apex_json.write('contrast', trunc(l_low, 1));
            apex_json.open_object('light');
            ptl_theme_pkg.write_token_json(p_tokens => l_theme.light, p_mode => ptl_theme_pkg.co_mode_light);
            apex_json.close_object;
            apex_json.open_object('dark');
            ptl_theme_pkg.write_token_json(p_tokens => l_theme.dark, p_mode => ptl_theme_pkg.co_mode_dark);
            apex_json.close_object;
            apex_json.close_object;
         end if;
      end loop;
      apex_json.close_array;
      apex_json.close_object;
      l_json := apex_json.get_clob_output;
      apex_json.free_output;
      return l_json;
   exception
      when e_invalid then
         apex_json.free_output;
         raise;
      when others then
         apex_json.free_output;
         log_unexpected(p_routine => 'checked_themes_json', p_context => p_themes.count || ' themes');
         raise;
   end checked_themes_json;

   procedure serve_checked_themes is
      l_themes t_themes;
   begin
      for i in 1 .. apex_application.g_f01.count loop
         l_themes(i) := substr(apex_application.g_f01(i), 1, co_theme_length);
      end loop;
      apex_util.prn(p_clob => checked_themes_json(p_themes => l_themes), p_escape => false);
   end serve_checked_themes;

   procedure render_panel(
      p_file_item  in varchar2,
      p_value_item in varchar2,
      p_logo_url   in varchar2 default null,
      p_request    in varchar2 default null,
      p_theme_item in varchar2 default null
   ) is
      l_status    ptl_theme_pkg.t_tokens;
      l_mode_code varchar2(10 char);

      procedure put(p_name in varchar2, p_value in varchar2) is
      begin
         if p_value is not null then
            htp.prn(' data-' || p_name || '="' || apex_escape.html_attribute(p_value) || '"');
         end if;
      end put;
      procedure put_key(p_name in varchar2, p_key in varchar2) is
      begin
         put(p_name, ptl_env_pkg.get(p_key => p_key));
      end put_key;
   begin
      htp.prn('<div class="ptl-lt" id="ptl-logo-theme"');
      put('file-item', p_file_item);
      put('value-item', p_value_item);
      put('theme-item', p_theme_item);
      put('logo-url', p_logo_url);
      put('request', p_request);
      put('types', ptl_config_pkg.get_text(p_param_code => co_param_types));
      put_key('max-kb', ptl_env_pkg.co_logo_max_image_kb);
      put_key('sample-px', ptl_env_pkg.co_logo_sample_px);
      put_key('min-alpha', ptl_env_pkg.co_logo_min_alpha);
      put_key('max-colours', ptl_env_pkg.co_logo_max_colours);
      put_key('source-colours', ptl_env_pkg.co_logo_source_colours);
      put_key('min-chroma', ptl_env_pkg.co_logo_min_chroma);
      put_key('difference', ptl_env_pkg.co_logo_difference);
      put_key('suggestions', ptl_env_pkg.co_logo_suggestions);
      put_key('scheme', ptl_env_pkg.co_logo_scheme_style);
      put_key('contrast-level', ptl_env_pkg.co_logo_contrast_level);
      put_key('min-contrast', ptl_env_pkg.co_logo_min_contrast);
      -- the status colours keep the hues of the portal default theme
      for l_mode in 1 .. 2 loop
         l_mode_code := case l_mode when 1 then ptl_theme_pkg.co_mode_light else ptl_theme_pkg.co_mode_dark end;
         l_status := ptl_theme_pkg.default_tokens(p_mode => l_mode_code);
         put('status-success-' || lower(l_mode_code), l_status('STATUS_SUCCESS'));
         put('status-warning-' || lower(l_mode_code), l_status('STATUS_WARNING'));
         put('status-error-' || lower(l_mode_code), l_status('STATUS_ERROR'));
      end loop;
      htp.p('><p class="ptl-lt-status" role="status" aria-live="polite"></p>'
            || '<div class="ptl-lt-cards" role="radiogroup" aria-label="Suggested themes" hidden></div></div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_panel', p_context => p_file_item);
         raise;
   end render_panel;

   -- ---------------------------------------------------------------- applying a suggestion
   procedure write_tokens(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode       in varchar2,
      p_tokens     in ptl_theme_pkg.t_tokens
   ) is
      l_code  varchar2(30 char) := p_tokens.first;
      l_value varchar2(7 char);
   begin
      while l_code is not null loop
         l_value := p_tokens(l_code);
         merge into ptl_theme_variant_token t
         using (select p_theme_code as theme_code, p_mode as mode_code, l_code as token_code, l_value as token_value
                  from dual) s
            on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)
          when matched then
            update set t.token_value = s.token_value
          when not matched then
            insert (theme_code, mode_code, token_code, token_value)
            values (s.theme_code, s.mode_code, s.token_code, s.token_value);
         l_code := p_tokens.next(l_code);
      end loop;
   end write_tokens;

   -- name and main colours of a stored theme, for the change log; null when there is none
   function summary(p_theme_code in ptl_theme.theme_code%type) return varchar2 is
      l_text varchar2(1000 char);
   begin
      select max(t.theme_name) || ' ('
             || listagg(lower(vt.token_code) || ' ' || vt.token_value, ', ') within group (order by vt.token_code)
             || ')'
        into l_text
        from ptl_theme t
        join ptl_theme_variant_token vt
          on vt.theme_code = t.theme_code
         and vt.mode_code = ptl_theme_pkg.co_mode_light
         and vt.token_code in ('HEADER_BG', 'BUTTON_PRIMARY_BG', 'LINK_ACTIVE', 'PAGE_BG')
       where t.theme_code = p_theme_code
       having count(*) > 0;
      return l_text;
   exception
      when no_data_found then
         return null;
   end summary;

   -- creates the theme or replaces its name and colours; the contrast is proven here again, whatever the browser sent
   procedure store_theme(
      p_theme_code in ptl_theme.theme_code%type,
      p_app_id     in ptl_app.id%type,
      p_theme      in r_theme
   ) is
      l_min   number := min_contrast;
      l_seq   ptl_theme.display_seq%type;
      l_base  ptl_theme.theme_code%type;
      l_mode  ptl_user_theme_pref.mode_code%type;
   begin
      if theme_contrast(p_theme) < l_min then
         refuse('These colours do not reach the contrast of ' || rtrim(to_char(l_min, 'FM990D99'), '.,')
                || ' : 1. Suggest the themes again.');
      end if;
      ptl_theme_pkg.resolve(p_user_name => null, p_theme_code => l_base, p_mode_code => l_mode);
      select coalesce(max(t.display_seq), 0) + co_display_step into l_seq from ptl_theme t;
      merge into ptl_theme t
      using (select p_theme_code as theme_code, p_theme.theme_name as theme_name, p_app_id as app_id from dual) s
         on (t.theme_code = s.theme_code)
       when matched then
         update set t.theme_name = s.theme_name, t.is_active = co_yes
       when not matched then
         insert (theme_code, theme_name, theme_origin_code, is_active, display_seq, app_id)
         values (s.theme_code, s.theme_name, ptl_admin_pkg.co_origin_client, co_yes, l_seq, s.app_id);
      -- the logo plate (the white plate of a light logo in dark mode) as in the portal default theme
      insert into ptl_theme_variant (theme_code, mode_code, logo_plate_code)
      select p_theme_code, tv.mode_code, tv.logo_plate_code
        from ptl_theme_variant tv
       where tv.theme_code = l_base
         and not exists (select null
                           from ptl_theme_variant x
                          where x.theme_code = p_theme_code
                            and x.mode_code = tv.mode_code);
      write_tokens(p_theme_code, ptl_theme_pkg.co_mode_light, p_theme.light);
      write_tokens(p_theme_code, ptl_theme_pkg.co_mode_dark, p_theme.dark);
   end store_theme;

   procedure apply_to_app(
      p_app_code    in ptl_app.app_code%type,
      p_choice_json in varchar2
   ) is
      l_app    ptl_app.app_code%type := upper(trim(p_app_code));
      l_app_id ptl_app.id%type;
      l_theme  r_theme := read_theme(p_choice_json);
      l_code   ptl_theme.theme_code%type;
      l_old    varchar2(1000 char);
   begin
      if ptl_access_pkg.is_app_admin(p_user_name => ptl_session_pkg.get_user_name, p_app_code => l_app) <> co_yes then
         raise_application_error(co_err_not_admin,
            'Only the App Admin of this application or the Module Admin can change its theme.');
      end if;
      select max(a.id), max(t.theme_code)
        into l_app_id, l_code
        from ptl_app a
        left join ptl_theme t on t.app_id = a.id
       where a.app_code = l_app;
      if l_app_id is null then
         refuse('Application ' || l_app || ' does not exist.');
      end if;
      if l_code is null then
         l_code := co_app_prefix || l_app;
         if length(l_code) > co_max_code then
            select substr(l_code, 1, co_max_code - co_hash_length - 1) || '_'
                   || substr(rawtohex(standard_hash(l_app, 'SHA256')), 1, co_hash_length)
              into l_code
              from dual;
         end if;
      end if;
      l_old := summary(l_code);
      store_theme(p_theme_code => l_code, p_app_id => l_app_id, p_theme => l_theme);
      ptl_change_pkg.log_change(
         p_table_name   => co_table_app,
         p_business_key => l_app,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'theme from the logo',
         p_old_value    => l_old,
         p_new_value    => summary(l_code)
      );
      ptl_theme_pkg.set_app_theme(
         p_app_code       => l_app,
         p_theme_value    => ptl_theme_pkg.co_source_ptl || ':' || l_code,
         p_mode_code      => ptl_theme_pkg.get_app_mode(p_app_code => l_app),
         p_choice_allowed => ptl_theme_pkg.get_app_choice_allowed(p_app_code => l_app)
      );
   exception
      when e_invalid or e_not_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'apply_to_app',
                        p_context => p_app_code || ': ' || substr(p_choice_json, 1, co_log_length));
         raise;
   end apply_to_app;

   procedure apply_to_portal(p_choice_json in varchar2) is
      l_theme  r_theme := read_theme(p_choice_json);
      l_old    varchar2(1000 char);
      l_base   ptl_theme.theme_code%type;
      l_mode   ptl_user_theme_pref.mode_code%type;
   begin
      if ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) <> co_yes then
         raise_application_error(co_err_not_admin, 'Only the Module Admin can change the portal theme.');
      end if;
      l_old := summary(co_portal_theme);
      store_theme(p_theme_code => co_portal_theme, p_app_id => null, p_theme => l_theme);
      ptl_change_pkg.log_change(
         p_table_name   => co_table_theme,
         p_business_key => co_portal_theme,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => 'theme from the logo',
         p_old_value    => l_old,
         p_new_value    => summary(co_portal_theme)
      );
      if ptl_theme_pkg.is_available(p_theme_code => co_portal_theme) <> co_yes then
         ptl_admin_pkg.set_theme_allowed(p_theme_code => co_portal_theme, p_is_allowed => co_yes);
      end if;
      ptl_theme_pkg.resolve(p_user_name => null, p_theme_code => l_base, p_mode_code => l_mode);
      ptl_admin_pkg.set_company_theme(p_theme_code => co_portal_theme, p_mode_code => l_mode);
   exception
      when e_invalid or e_not_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'apply_to_portal', p_context => substr(p_choice_json, 1, co_log_length));
         raise;
   end apply_to_portal;

end ptl_logo_theme_pkg;
/

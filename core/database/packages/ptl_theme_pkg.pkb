create or replace package body ptl_theme_pkg is

   co_module_name            constant varchar2(30 char) := 'ptl_theme_pkg';
   co_feature_switcher       constant ptl_feature.feature_code%type := 'THEME_SWITCHER';
   co_mode_light             constant ptl_theme_variant.mode_code%type := 'LIGHT';
   co_mode_dark              constant ptl_theme_variant.mode_code%type := 'DARK';
   co_mode_system            constant ptl_user_theme_pref.mode_code%type := 'SYSTEM';
   co_param_default_theme    constant ptl_config_param.param_code%type := 'DEFAULT_THEME_CODE';
   co_param_default_mode     constant ptl_config_param.param_code%type := 'DEFAULT_THEME_MODE';
   co_param_allowed_themes   constant ptl_config_param.param_code%type := 'THEME_ALLOWED_CODES';
   co_theme_all              constant varchar2(3 char) := 'ALL';
   co_swatch_count           constant pls_integer := 4;
   co_err_theme_not_available constant pls_integer := -20401;
   co_err_mode_invalid       constant pls_integer := -20402;
   co_err_feature_missing    constant pls_integer := -20403;
   co_err_switcher_disabled  constant pls_integer := -20404;
   co_err_theme_incomplete   constant pls_integer := -20405;
   co_err_tokens_incomplete  constant pls_integer := -20406;
   co_css_open               constant varchar2(6 char) := ':root{';
   co_css_close              constant varchar2(1 char) := '}';
   co_css_mode_light         constant varchar2(50 char) := '@media (prefers-color-scheme: light){';
   co_css_mode_dark          constant varchar2(50 char) := '@media (prefers-color-scheme: dark){';

   e_theme_not_available exception;
   pragma exception_init(e_theme_not_available, -20401);
   e_mode_invalid exception;
   pragma exception_init(e_mode_invalid, -20402);
   e_switcher_disabled exception;
   pragma exception_init(e_switcher_disabled, -20404);
   e_theme_incomplete exception;
   pragma exception_init(e_theme_incomplete, -20405);
   e_tokens_incomplete exception;
   pragma exception_init(e_tokens_incomplete, -20406);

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

   function is_theme_allowed(
      p_theme_code in ptl_theme.theme_code%type
   ) return boolean is
      l_allowed_codes varchar2(4000 char);
      l_theme_code    ptl_theme.theme_code%type := upper(trim(p_theme_code));
   begin
      l_allowed_codes := upper(regexp_replace(
         ptl_config_pkg.get_text(p_param_code => co_param_allowed_themes),
         '[[:space:]]',
         ''
      ));

      if l_allowed_codes = co_theme_all then
         return true;
      end if;

      if l_allowed_codes is null
         or not regexp_like(l_allowed_codes, '^[A-Z][A-Z0-9_]*(,[A-Z][A-Z0-9_]*)*$')
      then
         raise_application_error(co_err_theme_not_available, 'Theme allow-list configuration is invalid.');
      end if;

      return instr(',' || l_allowed_codes || ',', ',' || l_theme_code || ',') > 0;
   end is_theme_allowed;

   procedure resolve_preference(
      p_user_name  in  ptl_user.user_name%type,
      p_theme_code out ptl_theme.theme_code%type,
      p_mode_code  out ptl_user_theme_pref.mode_code%type
   ) is
   begin
      if p_user_name is not null then
         begin
            select up.theme_code,
                   up.mode_code
              into p_theme_code,
                   p_mode_code
              from ptl_user_theme_pref up
             where up.user_name = p_user_name;
            if not is_theme_allowed(p_theme_code) then
               p_theme_code := ptl_config_pkg.get_text(p_param_code => co_param_default_theme);
            end if;
            return;
         exception
            when no_data_found then
               null;
         end;
      end if;

      p_theme_code := ptl_config_pkg.get_text(p_param_code => co_param_default_theme);
      p_mode_code  := ptl_config_pkg.get_text(p_param_code => co_param_default_mode);
   end resolve_preference;

   procedure validate_selection(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   ) is
      l_theme_count   pls_integer;
      l_variant_count pls_integer;
   begin
      if p_mode_code is null or p_mode_code not in (co_mode_light, co_mode_dark, co_mode_system) then
         raise_application_error(co_err_mode_invalid, 'Theme mode must be LIGHT, DARK or SYSTEM.');
      end if;

      if not is_theme_allowed(p_theme_code) then
         raise_application_error(
            co_err_theme_not_available,
            'Theme ' || p_theme_code || ' is not available.'
         );
      end if;

      select count(*)
        into l_theme_count
        from ptl_theme t
       where t.theme_code = p_theme_code
         and t.is_active = 'Y';
      if l_theme_count <> 1 then
         raise_application_error(co_err_theme_not_available, 'Theme ' || p_theme_code || ' is not available.');
      end if;

      select count(*)
        into l_variant_count
        from ptl_theme_variant tv
       where tv.theme_code = p_theme_code
         and tv.mode_code in (co_mode_light, co_mode_dark);
      if l_variant_count <> 2 then
         raise_application_error(
            co_err_theme_incomplete,
            'Theme ' || p_theme_code || ' needs Light and Dark variants.'
         );
      end if;
   end validate_selection;

   function variant_css(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_theme_variant.mode_code%type
   ) return varchar2 is
      l_token_count    pls_integer;
      l_expected_count pls_integer;
      l_token_css      varchar2(4000 char);
      l_logo_plate     ptl_theme_variant.logo_plate_code%type;
   begin
      select tv.logo_plate_code
        into l_logo_plate
        from ptl_theme_variant tv
       where tv.theme_code = p_theme_code
         and tv.mode_code = p_mode_code;

      select count(*),
             listagg(tt.css_variable || ':' || vtt.token_value || ';', '')
                within group (order by tt.display_seq)
        into l_token_count,
             l_token_css
        from ptl_theme_variant_token vtt
        join ptl_theme_token tt
          on tt.token_code = vtt.token_code
       where vtt.theme_code = p_theme_code
         and vtt.mode_code = p_mode_code
         and regexp_like(tt.css_variable, '^--ptl-[a-z0-9-]+$');

      select count(*)
        into l_expected_count
        from ptl_theme_token tt;
      if l_expected_count = 0 or l_token_count <> l_expected_count then
         raise_application_error(
            co_err_tokens_incomplete,
            'Theme ' || p_theme_code || ' has incomplete colour tokens.'
         );
      end if;

      return co_css_open || l_token_css || '--ptl-logo-plate-bg:'
         || case when l_logo_plate = 'WHITE' then '#ffffff' else 'transparent' end || ';' || co_css_close
         || '.t-Header .ptl-brand-logo,.ptl-portal .ptl-brand-logo{'
         || 'background-color:var(--ptl-logo-plate-bg);padding:.15rem;border-radius:.2rem;}';
   exception
      when no_data_found then
         raise_application_error(
            co_err_theme_incomplete,
            'Theme ' || p_theme_code || ' has no ' || p_mode_code || ' variant.'
         );
      when e_theme_incomplete or e_tokens_incomplete then
         raise;
      when others then
         log_unexpected(p_routine => 'variant_css', p_context => p_theme_code || ':' || p_mode_code);
         raise;
   end variant_css;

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

   function get_switcher_data_json return clob is
      l_user_name  ptl_user.user_name%type;
      l_theme_code ptl_theme.theme_code%type;
      l_mode_code  ptl_user_theme_pref.mode_code%type;
      l_json       clob;
      l_result     clob;
      l_is_enabled ptl_feature.is_enabled%type;
      l_swatch_count pls_integer;
      l_output_initialized boolean := false;
   begin
      l_is_enabled := is_switcher_enabled;
      apex_json.initialize_clob_output;
      l_output_initialized := true;
      apex_json.open_object;
      apex_json.write('enabled', l_is_enabled);
      if l_is_enabled = 'N' then
         apex_json.close_object;
         l_json := apex_json.get_clob_output;
         dbms_lob.createtemporary(l_result, true, dbms_lob.call);
         dbms_lob.append(l_result, l_json);
         apex_json.free_output;
         l_output_initialized := false;
         return l_result;
      end if;

      l_user_name := ptl_session_pkg.get_user_name;
      resolve_preference(
         p_user_name  => l_user_name,
         p_theme_code => l_theme_code,
         p_mode_code  => l_mode_code
      );
      validate_selection(p_theme_code => l_theme_code, p_mode_code => l_mode_code);

      apex_json.write('themeCode', l_theme_code);
      apex_json.write('modeCode', l_mode_code);
      apex_json.open_array('themes');
      for theme_row in (
         select t.theme_code,
                t.theme_name
           from ptl_theme t
          where t.is_active = 'Y'
          order by t.display_seq,
                   t.theme_code
      ) loop
          if is_theme_allowed(theme_row.theme_code) then
             apex_json.open_object;
             apex_json.write('code', theme_row.theme_code);
             apex_json.write('name', theme_row.theme_name);
             apex_json.open_array('swatches');
             l_swatch_count := 0;
             for swatch_row in (
                select swatch.token_value
                  from (
                       select vtt.token_value,
                              tt.display_seq
                         from ptl_theme_variant_token vtt
                         join ptl_theme_token tt
                           on tt.token_code = vtt.token_code
                        where vtt.theme_code = theme_row.theme_code
                          and vtt.mode_code = co_mode_light
                        order by tt.display_seq
                  ) swatch
                 where rownum <= co_swatch_count
             ) loop
                apex_json.write(swatch_row.token_value);
                l_swatch_count := l_swatch_count + 1;
             end loop;
             if l_swatch_count <> co_swatch_count then
                raise_application_error(
                   co_err_tokens_incomplete,
                   'Theme ' || theme_row.theme_code || ' does not have enough swatch colours.'
                );
             end if;
             apex_json.close_array;
             apex_json.close_object;
         end if;
      end loop;
      apex_json.close_array;
      apex_json.close_object;
      l_json := apex_json.get_clob_output;
      dbms_lob.createtemporary(l_result, true, dbms_lob.call);
      dbms_lob.append(l_result, l_json);
      apex_json.free_output;
      l_output_initialized := false;
      return l_result;
   exception
      when others then
         if l_result is not null and dbms_lob.istemporary(l_result) = 1 then
            dbms_lob.freetemporary(l_result);
         end if;
         if l_output_initialized then
            apex_json.free_output;
         end if;
         log_unexpected(p_routine => 'get_switcher_data_json');
         raise;
   end get_switcher_data_json;

   function theme_swatch_css return varchar2 is
      l_css        varchar2(4000 char);
      l_colours    varchar2(500 char);
      l_colour_count pls_integer;
   begin
      for theme_row in (
         select t.theme_code
           from ptl_theme t
          where t.is_active = 'Y'
          order by t.display_seq,
                   t.theme_code
      ) loop
          if is_theme_allowed(theme_row.theme_code) then
             if not regexp_like(theme_row.theme_code, '^[A-Z][A-Z0-9_]*$') then
                raise_application_error(co_err_theme_incomplete, 'Theme code is not safe for a CSS class.');
             end if;

             select count(*),
                    listagg(
                       vtt.token_value || ' ' ||
                       case tt.token_code
                          when 'HEADER_BG' then '0 25%'
                          when 'BUTTON_PRIMARY_BG' then '25% 50%'
                          when 'LINK_ACTIVE' then '50% 75%'
                          when 'STATUS_SUCCESS' then '75% 100%'
                       end,
                       ','
                    ) within group (order by tt.display_seq)
               into l_colour_count,
                    l_colours
               from ptl_theme_variant_token vtt
               join ptl_theme_token tt
                 on tt.token_code = vtt.token_code
              where vtt.theme_code = theme_row.theme_code
                and vtt.mode_code = co_mode_light
                and tt.token_code in ('HEADER_BG', 'BUTTON_PRIMARY_BG', 'LINK_ACTIVE', 'STATUS_SUCCESS');
             if l_colour_count <> 4 then
                raise_application_error(
                   co_err_tokens_incomplete,
                   'Theme ' || theme_row.theme_code || ' does not have all swatch colours.'
                );
             end if;

             l_css := l_css || '.ptl-theme-swatch--' || theme_row.theme_code
                || '{background:linear-gradient(90deg,' || l_colours || ');}';
          end if;
      end loop;
      return l_css;
   exception
      when e_theme_incomplete or e_tokens_incomplete then
         raise;
      when others then
         log_unexpected(p_routine => 'theme_swatch_css');
         raise;
   end theme_swatch_css;

   procedure save_preference(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_user_theme_pref.mode_code%type
   ) is
      l_user_name  ptl_user.user_name%type;
      l_theme_code ptl_theme.theme_code%type := upper(trim(p_theme_code));
      l_mode_code  ptl_user_theme_pref.mode_code%type := upper(trim(p_mode_code));
   begin
      if is_switcher_enabled <> 'Y' then
         raise_application_error(co_err_switcher_disabled, 'The theme switcher is disabled.');
      end if;
      if l_theme_code is null then
         raise_application_error(co_err_theme_not_available, 'A theme code is required.');
      end if;

      l_user_name := ptl_session_pkg.get_user_name;
      validate_selection(p_theme_code => l_theme_code, p_mode_code => l_mode_code);

      merge into ptl_user_theme_pref t
      using (
         select l_user_name as user_name,
                l_theme_code as theme_code,
                l_mode_code as mode_code
           from dual
      ) s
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
      when e_theme_not_available or e_mode_invalid or e_switcher_disabled or e_theme_incomplete then
         raise;
      when others then
         log_unexpected(p_routine => 'save_preference', p_context => p_theme_code || ':' || p_mode_code);
         raise;
   end save_preference;

   procedure serve_theme_css is
      l_user_name  ptl_user.user_name%type;
      l_theme_code ptl_theme.theme_code%type;
      l_mode_code  ptl_user_theme_pref.mode_code%type;
      l_css        clob;
   begin
      l_user_name := ptl_session_pkg.find_user_name;
      resolve_preference(
         p_user_name  => l_user_name,
         p_theme_code => l_theme_code,
         p_mode_code  => l_mode_code
      );
      validate_selection(p_theme_code => l_theme_code, p_mode_code => l_mode_code);

      if l_mode_code = co_mode_system then
         l_css := to_clob(co_css_mode_light)
            || variant_css(p_theme_code => l_theme_code, p_mode_code => co_mode_light)
            || '}' || co_css_mode_dark
            || variant_css(p_theme_code => l_theme_code, p_mode_code => co_mode_dark)
            || '}';
      else
         l_css := variant_css(p_theme_code => l_theme_code, p_mode_code => l_mode_code);
      end if;
      l_css := l_css || theme_swatch_css;

      owa_util.mime_header('text/css', false, 'utf-8');
      htp.p('Cache-Control: no-cache');
      htp.p('X-Content-Type-Options: nosniff');
      owa_util.http_header_close;
      apex_util.prn(p_clob => l_css, p_escape => false);
      if l_css is not null and dbms_lob.istemporary(l_css) = 1 then
         dbms_lob.freetemporary(l_css);
      end if;
   exception
      when others then
         if l_css is not null and dbms_lob.istemporary(l_css) = 1 then
            dbms_lob.freetemporary(l_css);
         end if;
         log_unexpected(p_routine => 'serve_theme_css', p_context => l_theme_code || ':' || l_mode_code);
         raise;
   end serve_theme_css;

   procedure serve_switcher_data is
      l_json clob;
   begin
      owa_util.mime_header('application/json', false, 'utf-8');
      htp.p('Cache-Control: no-cache');
      htp.p('X-Content-Type-Options: nosniff');
      owa_util.http_header_close;
      l_json := get_switcher_data_json;
      apex_util.prn(p_clob => l_json, p_escape => false);
      if dbms_lob.istemporary(l_json) = 1 then
         dbms_lob.freetemporary(l_json);
      end if;
   exception
      when others then
         if l_json is not null and dbms_lob.istemporary(l_json) = 1 then
            dbms_lob.freetemporary(l_json);
         end if;
         log_unexpected(p_routine => 'serve_switcher_data');
         raise;
   end serve_switcher_data;

end ptl_theme_pkg;
/

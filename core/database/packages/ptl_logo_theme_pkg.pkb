create or replace package body ptl_logo_theme_pkg is

   co_module_name    constant varchar2(30 char) := 'ptl_logo_theme_pkg';
   co_yes            constant varchar2(1 char) := 'Y';
   co_black          constant varchar2(7 char) := '#000000';
   co_white          constant varchar2(7 char) := '#ffffff';
   co_hex_pattern    constant varchar2(30 char) := '^#[0-9a-f]{6}$';
   co_name_pattern   constant varchar2(40 char) := '^[A-Za-z0-9 -]{1,60}$';
   co_graphic_ratio  constant number := 3;       -- WCAG 1.4.11: bars and other graphics
   co_steps          constant pls_integer := 20; -- steps between a colour and black or white when it is corrected
   co_app_prefix     constant varchar2(10 char) := 'LOGO_A_';
   -- the theme scripts accept codes of at most 30 characters
   co_max_code       constant pls_integer := 30;
   co_hash_length    constant pls_integer := 8;
   co_display_step   constant pls_integer := 10;
   co_param_types    constant ptl_config_param.param_code%type := 'LOGO_ALLOWED_MIME_TYPES';
   co_table_theme    constant varchar2(30 char) := 'ptl_theme';
   co_table_app      constant varchar2(30 char) := 'ptl_app_theme';
   co_style_deep     constant varchar2(10 char) := 'Deep';
   co_style_light    constant varchar2(10 char) := 'Light';
   co_style_bold     constant varchar2(10 char) := 'Bold';
   co_style_charcoal constant varchar2(10 char) := 'Charcoal';

   type t_codes is table of varchar2(30 char);
   type r_choice is record (
      theme_name varchar2(60 char),
      header_hex varchar2(7 char),
      accent_hex varchar2(7 char),
      button_hex varchar2(7 char),
      page_hex   varchar2(7 char)
   );
   type t_choices is table of r_choice index by pls_integer;
   type r_recipe is record (colour_no pls_integer, style varchar2(10 char));
   type t_recipes is table of r_recipe index by pls_integer;
   type t_colours is table of varchar2(7 char) index by pls_integer;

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

   function mix(p_first in varchar2, p_second in varchar2, p_weight in number) return varchar2 is
   begin
      return ptl_theme_pkg.mix_hex(p_first => p_first, p_second => p_second, p_weight => p_weight);
   end mix;

   function ratio(p_first in varchar2, p_second in varchar2) return number is
   begin
      return coalesce(ptl_theme_pkg.contrast_ratio(p_first => p_first, p_second => p_second), 0);
   end ratio;

   function min_contrast return number is
   begin
      return ptl_env_pkg.get_number(ptl_env_pkg.co_logo_min_contrast);
   end min_contrast;

   -- ---------------------------------------------------------------- the variants of a suggestion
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

   -- moves the text colour p_code toward black or white until it reads on every background of p_backs
   procedure fit_text(
      p_tokens in out nocopy ptl_theme_pkg.t_tokens,
      p_code   in varchar2,
      p_backs  in t_codes,
      p_toward in varchar2,
      p_min    in number
   ) is
      l_start  varchar2(7 char) := p_tokens(p_code);
      l_colour varchar2(7 char) := l_start;
   begin
      for i in 1 .. co_steps loop
         exit when lowest_on(p_tokens, l_colour, p_backs) >= p_min;
         l_colour := mix(p_toward, l_start, i / co_steps);
      end loop;
      p_tokens(p_code) := l_colour;
   end fit_text;

   -- moves the background p_back away from its ink (black or white, whichever reads better) until the ink reads on it
   procedure fit_background(
      p_tokens in out nocopy ptl_theme_pkg.t_tokens,
      p_back   in varchar2,
      p_ink    in varchar2,
      p_min    in number
   ) is
      l_start  varchar2(7 char) := p_tokens(p_back);
      l_colour varchar2(7 char) := l_start;
      l_ink    varchar2(7 char) := ptl_theme_pkg.best_ink(l_start);
      l_away   varchar2(7 char) := case when l_ink = co_white then co_black else co_white end;
   begin
      for i in 1 .. co_steps loop
         exit when ratio(l_ink, l_colour) >= p_min;
         l_colour := mix(l_away, l_start, i / co_steps);
      end loop;
      p_tokens(p_back) := l_colour;
      p_tokens(p_ink) := l_ink;
   end fit_background;

   -- the 26 values of one variant: the custom theme of the four colours, corrected to the configured contrast
   function variant(
      p_choice in r_choice,
      p_mode   in varchar2,
      p_min    in number
   ) return ptl_theme_pkg.t_tokens is
      l_t      ptl_theme_pkg.t_tokens;
      l_header varchar2(7 char) := p_choice.header_hex;
      l_toward varchar2(7 char) := case when p_mode = ptl_theme_pkg.co_mode_dark then co_white else co_black end;
   begin
      if p_mode = ptl_theme_pkg.co_mode_dark and ptl_theme_pkg.best_ink(l_header) = co_black then
         -- a light header would turn into a dull grey on the dark page: the dark variant uses the deep accent instead
         l_header := mix(p_choice.accent_hex, co_black, 0.5);
      end if;
      l_t := ptl_theme_pkg.custom_tokens(p_header => l_header, p_accent => p_choice.accent_hex,
                                         p_button => p_choice.button_hex, p_page => p_choice.page_hex,
                                         p_mode => p_mode);
      fit_background(l_t, 'HEADER_BG', 'HEADER_TEXT', p_min);
      fit_background(l_t, 'LOGO_BADGE_BG', 'LOGO_BADGE_TEXT', p_min);
      fit_background(l_t, 'BUTTON_PRIMARY_BG', 'BUTTON_PRIMARY_TEXT', p_min);
      l_t('CONTINUE_CARD_BG') := l_t('BUTTON_PRIMARY_BG');
      l_t('CONTINUE_CARD_TEXT') := l_t('BUTTON_PRIMARY_TEXT');
      fit_text(l_t, 'TEXT_MAIN', t_codes('CARD_BG', 'PAGE_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG', 'SELECTED_BG'),
               l_toward, p_min);
      fit_text(l_t, 'TEXT_SECONDARY', t_codes('CARD_BG', 'PAGE_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG'),
               l_toward, p_min);
      fit_text(l_t, 'LINK_ACTIVE', t_codes('CARD_BG', 'PAGE_BG', 'SOFT_PANEL_BG', 'SELECTED_BG'), l_toward, p_min);
      fit_text(l_t, 'STATUS_SUCCESS', t_codes('CARD_BG'), l_toward, p_min);
      fit_text(l_t, 'STATUS_WARNING', t_codes('CARD_BG'), l_toward, p_min);
      fit_text(l_t, 'STATUS_ERROR', t_codes('CARD_BG'), l_toward, p_min);
      fit_text(l_t, 'MENU_TEXT', t_codes('MENU_BG'), ptl_theme_pkg.best_ink(l_t('MENU_BG')), p_min);
      fit_text(l_t, 'BUTTON_SECONDARY_TEXT', t_codes('BUTTON_SECONDARY_BG'),
               ptl_theme_pkg.best_ink(l_t('BUTTON_SECONDARY_BG')), p_min);
      l_t('ICON') := l_t('LINK_ACTIVE');
      fit_text(l_t, 'CHART_BAR', t_codes('CARD_BG'), l_toward, co_graphic_ratio);
      return l_t;
   end variant;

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

   -- ---------------------------------------------------------------- the suggestions
   -- the everyday name of a colour, for the name of the suggestion
   function colour_name(p_hex in varchar2) return varchar2 is
      l_r     number := to_number(substr(p_hex, 2, 2), 'XX') / 255;
      l_g     number := to_number(substr(p_hex, 4, 2), 'XX') / 255;
      l_b     number := to_number(substr(p_hex, 6, 2), 'XX') / 255;
      l_max   number := greatest(l_r, l_g, l_b);
      l_min   number := least(l_r, l_g, l_b);
      l_range number := l_max - l_min;
      l_hue   number;
   begin
      if l_range = 0 then
         return 'grey';
      end if;
      l_hue := case l_max
                  when l_r then 60 * (l_g - l_b) / l_range
                  when l_g then 60 * (l_b - l_r) / l_range + 120
                  else 60 * (l_r - l_g) / l_range + 240
               end;
      if l_hue < 0 then
         l_hue := l_hue + 360;
      end if;
      return case
                when l_hue < 12 or l_hue >= 345 then 'red'
                when l_hue < 42 then case when l_max < 0.6 then 'brown' else 'orange' end
                when l_hue < 68 then case when l_max < 0.6 then 'olive' else 'gold' end
                when l_hue < 155 then 'green'
                when l_hue < 182 then 'teal'
                when l_hue < 200 then 'cyan'
                when l_hue < 232 then 'blue'
                when l_hue < 255 then 'indigo'
                when l_hue < 290 then 'purple'
                else 'pink'
             end;
   end colour_name;

   function read_colours(p_colours in varchar2) return t_colours is
      l_list  varchar2(4000 char) := lower(replace(substr(p_colours, 1, 1000), ' '));
      l_out   t_colours;
      l_value varchar2(100 char);
      l_count pls_integer;
   begin
      -- no colour at all is a valid answer: a logo that is only black, white or grey
      l_count := least(coalesce(regexp_count(l_list, '[^,]+'), 0),
                       ptl_env_pkg.get_number(ptl_env_pkg.co_logo_colour_count));
      for i in 1 .. l_count loop
         l_value := substr(regexp_substr(l_list, '[^,]+', 1, i), 1, 100);
         if not regexp_like(l_value, co_hex_pattern) then
            refuse('The colours of the logo could not be read. Choose the logo again.');
         end if;
         l_out(l_out.count + 1) := l_value;
      end loop;
      return l_out;
   end read_colours;

   -- which colour with which style, best first; recipes of colours the logo does not have are skipped
   function recipes return t_recipes is
      l_out t_recipes;
      procedure add(p_no in pls_integer, p_style in varchar2) is
         l_no pls_integer := l_out.count + 1;
      begin
         l_out(l_no).colour_no := p_no;
         l_out(l_no).style := p_style;
      end add;
   begin
      add(1, co_style_deep);
      add(2, co_style_deep);
      add(1, co_style_light);
      add(1, co_style_bold);
      add(2, co_style_light);
      add(3, co_style_deep);
      add(1, co_style_charcoal);
      add(2, co_style_bold);
      add(3, co_style_light);
      add(2, co_style_charcoal);
      return l_out;
   end recipes;

   function make_choice(
      p_colours in t_colours,
      p_recipe  in r_recipe,
      p_neutral in boolean,
      p_ink     in varchar2
   ) return r_choice is
      l_main   varchar2(7 char) := p_colours(p_recipe.colour_no);
      l_second varchar2(7 char) := l_main;
      l_out    r_choice;
   begin
      if p_colours.count > 1 and not p_neutral then
         l_second := p_colours(case when p_recipe.colour_no = 1 then 2 else 1 end);
      end if;
      l_out.accent_hex := l_main;
      l_out.button_hex := l_main;
      l_out.page_hex := mix(l_main, co_white, 0.04);
      case p_recipe.style
         when co_style_deep then
            l_out.header_hex := mix(l_main, co_black, 0.6);
            l_out.button_hex := l_second;
         when co_style_light then
            l_out.header_hex := mix(l_main, co_white, 0.14);
         when co_style_bold then
            l_out.header_hex := l_main;
         else
            l_out.header_hex := mix(l_main, p_ink, 0.15);
      end case;
      if p_neutral then
         l_out.theme_name := 'Neutral - ' || p_recipe.style || ' '
                             || case p_recipe.colour_no when 1 then 'charcoal' when 2 then 'graphite' else 'grey' end;
      else
         l_out.theme_name := 'From logo - ' || p_recipe.style || ' ' || colour_name(l_main);
      end if;
      return l_out;
   end make_choice;

   function suggestions_json(p_colours in varchar2) return clob is
      l_colours  t_colours := read_colours(p_colours);
      l_neutral  boolean := l_colours.count = 0;
      l_recipes  t_recipes := recipes;
      l_kept     t_choices;
      l_light    ptl_theme_pkg.t_tokens;
      l_dark     ptl_theme_pkg.t_tokens;
      l_choice   r_choice;
      l_min      number := min_contrast;
      l_max      pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_logo_suggestions);
      l_ink      varchar2(7 char);
      l_low      number;
      l_known    boolean;
      l_same     pls_integer;
      l_json     clob;
   begin
      -- the neutral text colour of the portal default theme, the base of the neutral suggestions
      l_light := ptl_theme_pkg.custom_tokens(p_header => co_white, p_accent => co_black, p_button => co_black,
                                             p_page => co_white, p_mode => ptl_theme_pkg.co_mode_light);
      l_ink := l_light('TEXT_MAIN');
      if l_neutral then
         l_colours(1) := l_ink;
         l_colours(2) := mix(l_ink, co_white, 0.75);
         l_colours(3) := mix(co_black, co_white, 0.55);
      end if;
      apex_json.initialize_clob_output;
      apex_json.open_object;
      apex_json.write('neutral', l_neutral);
      apex_json.open_array('suggestions');
      for i in 1 .. l_recipes.count loop
         exit when l_kept.count >= l_max;
         if l_recipes(i).colour_no <= l_colours.count then
            l_choice := make_choice(l_colours, l_recipes(i), l_neutral, l_ink);
            l_known := false;
            l_same := 0;
            for k in 1 .. l_kept.count loop
               l_known := l_known or (l_kept(k).header_hex = l_choice.header_hex
                                      and l_kept(k).button_hex = l_choice.button_hex
                                      and l_kept(k).accent_hex = l_choice.accent_hex);
               if regexp_replace(l_kept(k).theme_name, ' [0-9]+$') = l_choice.theme_name then
                  l_same := l_same + 1;
               end if;
            end loop;
            if l_same > 0 then
               l_choice.theme_name := l_choice.theme_name || ' ' || (l_same + 1);
            end if;
            l_light := variant(l_choice, ptl_theme_pkg.co_mode_light, l_min);
            l_dark := variant(l_choice, ptl_theme_pkg.co_mode_dark, l_min);
            l_low := least(lowest_contrast(l_light), lowest_contrast(l_dark));
            if not l_known and l_low >= l_min then
               l_kept(l_kept.count + 1) := l_choice;
               apex_json.open_object;
               apex_json.write('name', l_choice.theme_name);
               apex_json.write('header', l_choice.header_hex);
               apex_json.write('accent', l_choice.accent_hex);
               apex_json.write('button', l_choice.button_hex);
               apex_json.write('page', l_choice.page_hex);
               apex_json.write('contrast', trunc(l_low, 1));
               apex_json.open_object('light');
               ptl_theme_pkg.write_token_json(p_tokens => l_light, p_mode => ptl_theme_pkg.co_mode_light);
               apex_json.close_object;
               apex_json.open_object('dark');
               ptl_theme_pkg.write_token_json(p_tokens => l_dark, p_mode => ptl_theme_pkg.co_mode_dark);
               apex_json.close_object;
               apex_json.close_object;
            end if;
         end if;
      end loop;
      apex_json.close_array;
      apex_json.close_object;
      l_json := apex_json.get_clob_output;
      apex_json.free_output;
      return l_json;
   exception
      when e_invalid then
         raise;
      when others then
         apex_json.free_output;
         log_unexpected(p_routine => 'suggestions_json', p_context => p_colours);
         raise;
   end suggestions_json;

   procedure serve_suggestions(p_colours in varchar2) is
   begin
      apex_util.prn(p_clob => suggestions_json(p_colours => p_colours), p_escape => false);
   end serve_suggestions;

   procedure render_panel(
      p_file_item  in varchar2,
      p_value_item in varchar2,
      p_logo_url   in varchar2 default null,
      p_request    in varchar2 default null,
      p_theme_item in varchar2 default null
   ) is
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
      put_key('colours', ptl_env_pkg.co_logo_colour_count);
      put_key('rounds', ptl_env_pkg.co_logo_cluster_rounds);
      put_key('distance', ptl_env_pkg.co_logo_colour_distance);
      put_key('min-saturation', ptl_env_pkg.co_logo_min_saturation);
      put_key('min-lightness', ptl_env_pkg.co_logo_min_lightness);
      put_key('max-lightness', ptl_env_pkg.co_logo_max_lightness);
      put_key('min-alpha', ptl_env_pkg.co_logo_min_alpha);
      put_key('min-share', ptl_env_pkg.co_logo_min_share);
      put_key('saturation-weight', ptl_env_pkg.co_logo_saturation_weight);
      htp.p('><p class="ptl-lt-status" role="status" aria-live="polite"></p>'
            || '<div class="ptl-lt-cards" role="radiogroup" aria-label="Suggested themes" hidden></div></div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_panel', p_context => p_file_item);
         raise;
   end render_panel;

   -- ---------------------------------------------------------------- applying a suggestion
   function read_choice(p_choice_json in varchar2) return r_choice is
      l_obj json_object_t;
      l_out r_choice;
      function colour(p_key in varchar2) return varchar2 is
         l_value varchar2(4000 char) := lower(l_obj.get_string(p_key));
      begin
         if l_value is null or not regexp_like(l_value, co_hex_pattern) then
            refuse('The suggested theme could not be read. Suggest the themes again.');
         end if;
         return l_value;
      end colour;
   begin
      if p_choice_json is null then
         refuse('Choose one of the suggested themes first.');
      end if;
      begin
         l_obj := json_object_t.parse(p_choice_json);
      exception
         when others then
            refuse('The suggested theme could not be read. Suggest the themes again.');
      end;
      if not regexp_like(coalesce(l_obj.get_string('name'), '?'), co_name_pattern) then
         refuse('The name of the suggested theme is not valid. Suggest the themes again.');
      end if;
      l_out.theme_name := l_obj.get_string('name');
      l_out.header_hex := colour('header');
      l_out.accent_hex := colour('accent');
      l_out.button_hex := colour('button');
      l_out.page_hex := colour('page');
      return l_out;
   end read_choice;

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
      p_choice     in r_choice
   ) is
      l_min   number := min_contrast;
      l_light ptl_theme_pkg.t_tokens := variant(p_choice, ptl_theme_pkg.co_mode_light, l_min);
      l_dark  ptl_theme_pkg.t_tokens := variant(p_choice, ptl_theme_pkg.co_mode_dark, l_min);
      l_seq   ptl_theme.display_seq%type;
      l_base  ptl_theme.theme_code%type;
      l_mode  ptl_user_theme_pref.mode_code%type;
   begin
      if least(lowest_contrast(l_light), lowest_contrast(l_dark)) < l_min then
         refuse('These colours do not reach the contrast of ' || rtrim(to_char(l_min, 'FM990D99'), '.,')
                || ' : 1. Suggest the themes again.');
      end if;
      ptl_theme_pkg.resolve(p_user_name => null, p_theme_code => l_base, p_mode_code => l_mode);
      select coalesce(max(t.display_seq), 0) + co_display_step into l_seq from ptl_theme t;
      merge into ptl_theme t
      using (select p_theme_code as theme_code, p_choice.theme_name as theme_name, p_app_id as app_id from dual) s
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
      write_tokens(p_theme_code, ptl_theme_pkg.co_mode_light, l_light);
      write_tokens(p_theme_code, ptl_theme_pkg.co_mode_dark, l_dark);
   end store_theme;

   procedure apply_to_app(
      p_app_code    in ptl_app.app_code%type,
      p_choice_json in varchar2
   ) is
      l_app    ptl_app.app_code%type := upper(trim(p_app_code));
      l_app_id ptl_app.id%type;
      l_choice r_choice := read_choice(p_choice_json);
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
      store_theme(p_theme_code => l_code, p_app_id => l_app_id, p_choice => l_choice);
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
         log_unexpected(p_routine => 'apply_to_app', p_context => p_app_code || ': ' || p_choice_json);
         raise;
   end apply_to_app;

   procedure apply_to_portal(p_choice_json in varchar2) is
      l_choice r_choice := read_choice(p_choice_json);
      l_old    varchar2(1000 char);
      l_base   ptl_theme.theme_code%type;
      l_mode   ptl_user_theme_pref.mode_code%type;
   begin
      if ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.get_user_name) <> co_yes then
         raise_application_error(co_err_not_admin, 'Only the Module Admin can change the portal theme.');
      end if;
      l_old := summary(co_portal_theme);
      store_theme(p_theme_code => co_portal_theme, p_app_id => null, p_choice => l_choice);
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
         log_unexpected(p_routine => 'apply_to_portal', p_context => p_choice_json);
         raise;
   end apply_to_portal;

end ptl_logo_theme_pkg;
/

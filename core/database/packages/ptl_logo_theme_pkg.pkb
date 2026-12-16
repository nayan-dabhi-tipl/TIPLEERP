create or replace package body ptl_logo_theme_pkg is

   co_module_name    constant varchar2(30 char) := 'ptl_logo_theme_pkg';
   co_yes            constant varchar2(1 char) := 'Y';
   co_black          constant varchar2(7 char) := '#000000';
   co_white          constant varchar2(7 char) := '#ffffff';
   co_hex_pattern    constant varchar2(30 char) := '^#[0-9a-f]{6}$';
   co_name_pattern   constant varchar2(40 char) := '^[A-Za-z0-9 &-]{1,60}$';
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
   co_style_plain    constant varchar2(10 char) := 'Plain';
   -- lightness (0 to 1, OKLab) of the tones of the styles; the hue is always the one of the logo
   co_tone_deep      constant number := 0.33;
   co_tone_light     constant number := 0.94;
   co_tone_dark      constant number := 0.36;   -- the header of a dark variant at most
   co_dark_part      constant number := 0.88;   -- it is this part as light as the header of the light variant
   co_tint_from      constant number := 0.9;    -- a tone lighter than this and nearly grey is a tint
   co_tint_chroma    constant number := 0.035;  -- the colour of a light header at most
   co_white_ink      constant number := 5;      -- a header in a logo colour is darkened until white reads this well
   co_warm_from      constant number := 20;     -- orange and yellow turn brown when they are darkened: they stay
   co_warm_to        constant number := 75;
   co_vivid_teal     constant number := 0.7;    -- darker than this, cyan is called teal

   type t_codes is table of varchar2(30 char);
   type r_choice is record (
      theme_name varchar2(60 char),
      header_hex varchar2(7 char),
      accent_hex varchar2(7 char),
      button_hex varchar2(7 char),
      page_hex   varchar2(7 char)
   );
   type t_choices is table of r_choice index by pls_integer;
   -- a style with its colours; accent_hex null = a suggestion of one colour
   type r_recipe is record (
      base_hex   varchar2(7 char),
      accent_hex varchar2(7 char),
      base_name  varchar2(20 char),
      style      varchar2(10 char)
   );
   type r_lab is record (l number, a number, b number);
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

   -- ---------------------------------------------------------------- tones of one hue (fix 5-1)
   -- Mixing a colour with white keeps its hue on paper only: blue turns lavender. In OKLab the hue that people see
   -- stays, so every lighter or darker tone here is made in OKLab: only lightness and saturation change.
   function to_lab(p_hex in varchar2) return r_lab is
      l_r   number;
      l_g   number;
      l_b   number;
      l_l   number;
      l_m   number;
      l_s   number;
      l_out r_lab;
      function linear(p_pos in pls_integer) return number is
         l_v number := to_number(substr(p_hex, p_pos, 2), 'XX') / 255;
      begin
         return case when l_v > 0.04045 then power((l_v + 0.055) / 1.055, 2.4) else l_v / 12.92 end;
      end linear;
   begin
      l_r := linear(2);
      l_g := linear(4);
      l_b := linear(6);
      l_l := power(0.4122214708 * l_r + 0.5363325363 * l_g + 0.0514459929 * l_b, 1 / 3);
      l_m := power(0.2119034982 * l_r + 0.6806995451 * l_g + 0.1073969566 * l_b, 1 / 3);
      l_s := power(0.0883024619 * l_r + 0.2817188376 * l_g + 0.6299787005 * l_b, 1 / 3);
      l_out.l := 0.2104542553 * l_l + 0.7936177850 * l_m - 0.0040720468 * l_s;
      l_out.a := 1.9779984951 * l_l - 2.4285922050 * l_m + 0.4505937099 * l_s;
      l_out.b := 0.0259040371 * l_l + 0.7827717662 * l_m - 0.8086757660 * l_s;
      return l_out;
   end to_lab;

   -- p_hex with the lightness p_light and the same hue; the saturation falls only as far as the screen or p_chroma asks
   function tone(
      p_hex    in varchar2,
      p_light  in number,
      p_chroma in number default null
   ) return varchar2 is
      co_room constant number := 0.0005;  -- rounding of the conversion
      l_lab   r_lab := to_lab(p_hex);
      l_part  number := 1;
      l_size  number := sqrt(l_lab.a * l_lab.a + l_lab.b * l_lab.b);
      l_l     number;
      l_m     number;
      l_s     number;
      l_r     number;
      l_g     number;
      l_b     number;
      function channel(p_value in number) return varchar2 is
         l_v number := least(greatest(p_value, 0), 1);
      begin
         l_v := case when l_v > 0.0031308 then 1.055 * power(l_v, 1 / 2.4) - 0.055 else 12.92 * l_v end;
         return lower(to_char(round(l_v * 255), 'FM0X'));
      end channel;
   begin
      if p_light <= 0 then
         return co_black;
      elsif p_light >= 1 then
         return co_white;
      end if;
      if p_chroma < l_size then
         l_part := p_chroma / l_size;
      end if;
      for i in 1 .. 2 * co_steps loop
         l_l := power(p_light + l_part * (0.3963377774 * l_lab.a + 0.2158037573 * l_lab.b), 3);
         l_m := power(p_light - l_part * (0.1055613458 * l_lab.a + 0.0638541728 * l_lab.b), 3);
         l_s := power(p_light - l_part * (0.0894841775 * l_lab.a + 1.2914855480 * l_lab.b), 3);
         l_r := 4.0767416621 * l_l - 3.3077115913 * l_m + 0.2309699292 * l_s;
         l_g := -1.2684380046 * l_l + 2.6097574011 * l_m - 0.3413193965 * l_s;
         l_b := -0.0041960863 * l_l - 0.7034186147 * l_m + 1.7076147010 * l_s;
         exit when least(l_r, l_g, l_b) >= -co_room and greatest(l_r, l_g, l_b) <= 1 + co_room;
         l_part := l_part * 0.94;
      end loop;
      return '#' || channel(l_r) || channel(l_g) || channel(l_b);
   end tone;

   -- a light tone with hardly any colour, as the header of the style Light; a bright yellow is none
   function is_tint(p_hex in varchar2) return boolean is
      l_lab r_lab := to_lab(p_hex);
   begin
      return l_lab.l > co_tint_from
         and sqrt(l_lab.a * l_lab.a + l_lab.b * l_lab.b) < 2 * co_tint_chroma;
   end is_tint;

   -- the tone p_step of co_steps on the way from p_hex to black or white
   function step_tone(p_hex in varchar2, p_toward in varchar2, p_step in pls_integer) return varchar2 is
      l_light number := to_lab(p_hex).l;
   begin
      return tone(p_hex, l_light + (case when p_toward = co_white then 1 else 0 end - l_light) * p_step / co_steps);
   end step_tone;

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

   -- moves the text colour p_code, in tones of its own hue, toward black or white until it reads on every background of
   -- p_backs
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
         l_colour := step_tone(l_start, p_toward, i);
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
         l_colour := step_tone(l_start, l_away, i);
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
      l_toward varchar2(7 char) := case when p_mode = ptl_theme_pkg.co_mode_dark then co_white else co_black end;
      l_card   varchar2(7 char);
      l_header varchar2(7 char);
   begin
      l_t := ptl_theme_pkg.custom_tokens(p_header => p_choice.header_hex, p_accent => p_choice.accent_hex,
                                         p_button => p_choice.button_hex, p_page => p_choice.page_hex,
                                         p_mode => p_mode);
      l_card := l_t('CARD_BG');
      -- custom_tokens reaches its tones by mixing with black and white: the colours of the logo are set again here
      l_t('LINK_ACTIVE') := p_choice.accent_hex;
      l_t('BUTTON_PRIMARY_BG') := p_choice.button_hex;
      l_t('CHART_BAR') := p_choice.accent_hex;
      if p_mode = ptl_theme_pkg.co_mode_dark then
         -- a light header has hardly any colour left: its dark tone comes from the accent, which has the same hue there
         l_header := case when is_tint(p_choice.header_hex) then p_choice.accent_hex else p_choice.header_hex end;
         l_t('HEADER_BG') := tone(l_header, least(to_lab(l_header).l * co_dark_part, co_tone_dark));
         l_t('SELECTED_BG') := mix(p_choice.accent_hex, l_card, 0.22);
         fit_text(l_t, 'BUTTON_PRIMARY_BG', t_codes('PAGE_BG', 'CARD_BG'), co_white, co_graphic_ratio);
      end if;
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
   -- hue in degrees and the strongest channel (0 to 1); p_range: distance of the strongest and the weakest channel
   procedure read_hue(
      p_hex   in  varchar2,
      p_hue   out number,
      p_max   out number,
      p_range out number
   ) is
      l_r number := to_number(substr(p_hex, 2, 2), 'XX') / 255;
      l_g number := to_number(substr(p_hex, 4, 2), 'XX') / 255;
      l_b number := to_number(substr(p_hex, 6, 2), 'XX') / 255;
   begin
      p_max := greatest(l_r, l_g, l_b);
      p_range := p_max - least(l_r, l_g, l_b);
      if p_range = 0 then
         p_hue := 0;
         return;
      end if;
      p_hue := case p_max
                  when l_r then 60 * (l_g - l_b) / p_range
                  when l_g then 60 * (l_b - l_r) / p_range + 120
                  else 60 * (l_r - l_g) / p_range + 240
               end;
      if p_hue < 0 then
         p_hue := p_hue + 360;
      end if;
   end read_hue;

   function hue_of(p_hex in varchar2) return number is
      l_hue   number;
      l_max   number;
      l_range number;
   begin
      read_hue(p_hex => p_hex, p_hue => l_hue, p_max => l_max, p_range => l_range);
      return l_hue;
   end hue_of;

   -- distance of two hues on the colour circle, 0 to 180 degrees
   function hue_distance(p_first in varchar2, p_second in varchar2) return number is
      l_gap number := abs(hue_of(p_first) - hue_of(p_second));
   begin
      return least(l_gap, 360 - l_gap);
   end hue_distance;

   -- the everyday name of a colour, for the name of the suggestion
   function colour_name(p_hex in varchar2) return varchar2 is
      l_hue   number;
      l_max   number;
      l_range number;
   begin
      read_hue(p_hex => p_hex, p_hue => l_hue, p_max => l_max, p_range => l_range);
      return case
                when l_range = 0 then 'grey'
                when l_hue < 12 or l_hue >= 345 then 'red'
                when l_hue < 42 then case when l_max < 0.6 then 'brown' else 'orange' end
                when l_hue < 68 then case when l_max < 0.6 then 'olive' else 'gold' end
                when l_hue < 155 then 'green'
                when l_hue < 172 then 'teal'
                when l_hue < 200 then case when l_max < co_vivid_teal then 'teal' else 'cyan' end
                when l_hue < 243 then 'blue'
                when l_hue < 258 then 'indigo'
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

   -- a header in a colour of the logo with white text; orange and yellow stay as they are, with dark text
   function header_tone(p_hex in varchar2) return varchar2 is
      l_out varchar2(7 char) := p_hex;
   begin
      if hue_of(p_hex) not between co_warm_from and co_warm_to then
         for i in 1 .. co_steps loop
            exit when ratio(co_white, l_out) >= co_white_ink;
            l_out := step_tone(p_hex, co_black, i);
         end loop;
      end if;
      return l_out;
   end header_tone;

   -- What can be suggested, best first. Several hues: pairs of a base and an accent (the vivid colour whose hue is the
   -- farthest from the main colour first), then the accents on charcoal. One hue or none: the styles of that colour.
   function recipes(
      p_bases   in t_colours,
      p_accents in t_colours,
      p_neutral in boolean
   ) return t_recipes is
      l_out    t_recipes;
      l_min    number := ptl_env_pkg.get_number(ptl_env_pkg.co_logo_difference);
      l_sorted t_colours;
      l_known  boolean;
      l_at     pls_integer;

      procedure add(
         p_base   in varchar2,
         p_accent in varchar2,
         p_style  in varchar2,
         p_name   in varchar2 default null
      ) is
         l_no pls_integer := l_out.count + 1;
      begin
         l_out(l_no).base_hex := p_base;
         l_out(l_no).accent_hex := p_accent;
         l_out(l_no).style := p_style;
         l_out(l_no).base_name := p_name;
      end add;

      -- sorted by the distance from the main colour; a hue that is there already is not added
      procedure add_accent(p_hex in varchar2) is
      begin
         for i in 1 .. l_sorted.count loop
            if hue_distance(l_sorted(i), p_hex) < l_min then
               return;
            end if;
         end loop;
         l_at := l_sorted.count + 1;
         while l_at > 1 and hue_distance(p_bases(1), p_hex) > hue_distance(p_bases(1), l_sorted(l_at - 1)) loop
            l_sorted(l_at) := l_sorted(l_at - 1);
            l_at := l_at - 1;
         end loop;
         l_sorted(l_at) := p_hex;
      end add_accent;

      -- the accent number p_no of a base: only hues that are clearly different from it count
      function accent_of(p_base in varchar2, p_no in pls_integer) return varchar2 is
         l_no pls_integer := 0;
      begin
         for i in 1 .. l_sorted.count loop
            if hue_distance(l_sorted(i), p_base) >= l_min then
               l_no := l_no + 1;
               if l_no = p_no then
                  return l_sorted(i);
               end if;
            end if;
         end loop;
         return null;
      end accent_of;
   begin
      if p_neutral then
         add(p_bases(1), null, co_style_deep, 'charcoal');
         add(p_bases(2), null, co_style_deep, 'graphite');
         add(p_bases(1), null, co_style_light, 'charcoal');
         add(p_bases(1), null, co_style_bold, 'charcoal');
         add(p_bases(2), null, co_style_light, 'graphite');
         add(p_bases(3), null, co_style_deep, 'grey');
         return l_out;
      end if;
      for i in 1 .. p_accents.count loop
         add_accent(p_accents(i));
      end loop;
      -- a second colour of the logo that is not vivid is still better than leaving it out
      for i in 1 .. p_bases.count loop
         add_accent(p_bases(i));
      end loop;
      if accent_of(p_bases(1), 1) is null then
         add(p_bases(1), null, co_style_deep);
         add(p_bases(1), null, co_style_light);
         add(p_bases(1), p_bases(1), co_style_charcoal);
         add(p_bases(1), null, co_style_bold);
         return l_out;
      end if;
      -- main colour + best accent, second colour + its best accent, main colour + second accent, third colour ...
      for l_round in 2 .. p_bases.count + l_sorted.count loop
         for l_base in reverse 1 .. least(l_round - 1, p_bases.count) loop
            if accent_of(p_bases(l_base), l_round - l_base) is not null then
               l_known := false;
               for k in 1 .. l_out.count loop
                  l_known := l_known
                     or (hue_distance(l_out(k).base_hex, p_bases(l_base)) < l_min
                         and hue_distance(l_out(k).accent_hex, accent_of(p_bases(l_base), l_round - l_base)) < l_min);
               end loop;
               if not l_known then
                  add(p_bases(l_base), accent_of(p_bases(l_base), l_round - l_base),
                      case when l_round = 2 then co_style_deep else co_style_plain end);
               end if;
            end if;
         end loop;
      end loop;
      for i in 1 .. l_sorted.count loop
         add(p_bases(1), l_sorted(i), co_style_charcoal);
      end loop;
      return l_out;
   end recipes;

   function make_choice(
      p_recipe  in r_recipe,
      p_neutral in boolean,
      p_ink     in varchar2
   ) return r_choice is
      l_main varchar2(7 char) := p_recipe.base_hex;
      l_name varchar2(40 char);
      l_out  r_choice;
   begin
      l_out.accent_hex := coalesce(p_recipe.accent_hex, l_main);
      l_out.button_hex := l_out.accent_hex;
      l_out.page_hex := mix(l_main, co_white, 0.04);
      case p_recipe.style
         when co_style_deep then
            l_out.header_hex := tone(l_main, least(co_tone_deep, to_lab(l_main).l));
         when co_style_light then
            l_out.header_hex := tone(l_main, co_tone_light, co_tint_chroma);
         when co_style_charcoal then
            l_out.header_hex := p_ink;
            l_out.page_hex := mix(p_ink, co_white, 0.04);
         else
            l_out.header_hex := header_tone(l_main);
      end case;
      if p_neutral then
         l_out.theme_name := 'Neutral - ' || p_recipe.style || ' ' || p_recipe.base_name;
         return l_out;
      end if;
      -- the name says what is seen: the header in its own tone, and the accent
      l_name := case p_recipe.style
                   when co_style_charcoal then co_style_charcoal
                   when co_style_plain then initcap(colour_name(l_out.header_hex))
                   else p_recipe.style || ' ' || colour_name(l_main)
                end;
      l_out.theme_name := 'From logo - ' || l_name
                          || case when p_recipe.accent_hex is not null
                                  then ' & ' || colour_name(p_recipe.accent_hex) end;
      return l_out;
   end make_choice;

   function suggestions_json(
      p_colours in varchar2,
      p_accents in varchar2 default null
   ) return clob is
      l_colours  t_colours := read_colours(p_colours);
      l_accents  t_colours := read_colours(p_accents);
      l_neutral  boolean;
      l_recipes  t_recipes;
      l_kept     t_choices;
      l_light    ptl_theme_pkg.t_tokens;
      l_dark     ptl_theme_pkg.t_tokens;
      l_choice   r_choice;
      l_min      number := min_contrast;
      l_max      pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_logo_suggestions);
      l_ink      varchar2(7 char);
      l_low      number;
      l_known    boolean;
      l_json     clob;
   begin
      -- the neutral text colour of the portal default theme, the base of the neutral suggestions
      l_light := ptl_theme_pkg.custom_tokens(p_header => co_white, p_accent => co_black, p_button => co_black,
                                             p_page => co_white, p_mode => ptl_theme_pkg.co_mode_light);
      l_ink := l_light('TEXT_MAIN');
      if l_colours.count = 0 then
         -- a black or white logo with one small vivid part: that part is the colour of the logo
         l_colours := l_accents;
      end if;
      l_neutral := l_colours.count = 0;
      if l_neutral then
         l_colours(1) := l_ink;
         l_colours(2) := mix(l_ink, co_white, 0.75);
         l_colours(3) := mix(co_black, co_white, 0.55);
      end if;
      l_recipes := recipes(p_bases => l_colours, p_accents => l_accents, p_neutral => l_neutral);
      apex_json.initialize_clob_output;
      apex_json.open_object;
      apex_json.write('neutral', l_neutral);
      apex_json.open_array('suggestions');
      for i in 1 .. l_recipes.count loop
         exit when l_kept.count >= l_max;
         l_choice := make_choice(l_recipes(i), l_neutral, l_ink);
         -- two suggestions with one name would look the same: the better one stays
         l_known := false;
         for k in 1 .. l_kept.count loop
            l_known := l_known or l_kept(k).theme_name = l_choice.theme_name;
         end loop;
         if not l_known then
            l_light := variant(l_choice, ptl_theme_pkg.co_mode_light, l_min);
            l_dark := variant(l_choice, ptl_theme_pkg.co_mode_dark, l_min);
            l_low := least(lowest_contrast(l_light), lowest_contrast(l_dark));
            if l_low >= l_min then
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
         log_unexpected(p_routine => 'suggestions_json', p_context => p_colours || ' / ' || p_accents);
         raise;
   end suggestions_json;

   procedure serve_suggestions(
      p_colours in varchar2,
      p_accents in varchar2 default null
   ) is
   begin
      apex_util.prn(p_clob => suggestions_json(p_colours => p_colours, p_accents => p_accents), p_escape => false);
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
      put_key('hue-gap', ptl_env_pkg.co_logo_hue_gap);
      put_key('accent-saturation', ptl_env_pkg.co_logo_accent_saturation);
      put_key('accent-share', ptl_env_pkg.co_logo_accent_share);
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

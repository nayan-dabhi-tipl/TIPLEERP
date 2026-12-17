create or replace package body ptl_brand_pkg is
   co_module_name      constant varchar2(30 char)  := 'ptl_brand_pkg';
   co_yes              constant varchar2(1 char)   := 'Y';
   co_kind_brand       constant varchar2(1 char)   := 'B';
   co_kind_app         constant varchar2(1 char)   := 'A';
   co_param_layout     constant ptl_config_param.param_code%type := 'SIGNIN_LAYOUT_CODE';
   co_process_request  constant varchar2(40 char)  := 'APPLICATION_PROCESS=PTL_ASSET';
   co_code_pattern     constant varchar2(40 char)  := '^[A-Z][A-Z0-9_]{0,29}$';
   co_sep              constant varchar2(1 char)   := '.';
   co_key_pattern      constant varchar2(60 char)  := '^([AB])\.([A-Z0-9_]{1,50})\.([A-Z]{0,5})\.([0-9]{1,12})$';
   co_class_pattern    constant varchar2(40 char)  := '^[a-z0-9 _-]{0,100}$';
   co_max_side         constant pls_integer        := 20000;
   co_jpeg_max_markers constant pls_integer        := 200;
   co_svg_head_chars   constant pls_integer        := 8000;
   co_mask_14_bits     constant pls_integer        := 16383;
   co_shift_14_bits    constant pls_integer        := 16384;
   co_hdr_nosniff      constant varchar2(60 char)  := 'X-Content-Type-Options: nosniff';
   co_hdr_csp          constant varchar2(120 char) := 'Content-Security-Policy: default-src ''none''; '
                                                      || 'style-src ''unsafe-inline''; sandbox';
   co_hdr_length       constant varchar2(30 char)  := 'Content-Length: ';
   co_hdr_cache_long   constant varchar2(80 char)  := 'Cache-Control: private, max-age=31536000, immutable';
   co_hdr_cache_check  constant varchar2(60 char)  := 'Cache-Control: no-cache';
   co_hdr_cache_none   constant varchar2(60 char)  := 'Cache-Control: no-store';
   co_status_not_found constant pls_integer        := 404;
   co_png_magic        constant varchar2(16 char)  := '89504E470D0A1A0A';
   co_jpeg_magic       constant varchar2(6 char)   := 'FFD8FF';
   co_riff_magic       constant varchar2(8 char)   := '52494646';
   co_webp_magic       constant varchar2(8 char)   := '57454250';
   co_utf8_bom         constant varchar2(6 char)   := 'EFBBBF';

   type t_file is record (
      mime_type    varchar2(100 char),
      row_version  number,
      image_width  number,
      image_height number,
      has_file     boolean := false
   );

   procedure log_unexpected(p_routine in varchar2, p_context in varchar2 default null) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_routine || case when p_context is not null then ': ' || p_context end
      );
   end log_unexpected;

   -- ---------------------------------------------------------------- files
   function brand_file(p_asset_code in varchar2) return t_file is
      l_file t_file;
   begin
      for r in (
         select ba.mime_type, ba.row_version, ba.image_width, ba.image_height
           from ptl_brand_asset ba
          where ba.asset_code = p_asset_code
            and ba.mime_type is not null
            and dbms_lob.getlength(ba.content) > 0
      ) loop
         l_file.mime_type    := r.mime_type;
         l_file.row_version  := r.row_version;
         l_file.image_width  := r.image_width;
         l_file.image_height := r.image_height;
         l_file.has_file     := true;
      end loop;
      return l_file;
   end brand_file;

   function app_file(
      p_app_code     in varchar2,
      p_variant_code in varchar2
   ) return t_file is
      l_file t_file;
   begin
      for r in (
         select al.mime_type, al.row_version, al.image_width, al.image_height
           from ptl_app_logo al
          where al.app_code = p_app_code
            and al.variant_code = p_variant_code
      ) loop
         l_file.mime_type    := r.mime_type;
         l_file.row_version  := r.row_version;
         l_file.image_width  := r.image_width;
         l_file.image_height := r.image_height;
         l_file.has_file     := true;
      end loop;
      return l_file;
   end app_file;

   -- url of the application process PTL_ASSET of the current application; the codes are checked by the callers
   function asset_url(
      p_kind    in varchar2,
      p_code    in varchar2,
      p_variant in varchar2,
      p_version in number
   ) return varchar2 is
      l_base varchar2(4000 char);
   begin
      if sys_context('APEX$SESSION', 'APP_ID') is null then
         return null;
      end if;
      -- friendly urls pass only x01 through: kind, code, variant and version are packed into it, dot separated
      l_base := apex_page.get_url(p_request => co_process_request, p_plain_url => true);
      return l_base || case when instr(l_base, '?') > 0 then '&' else '?' end
             || 'x01=' || p_kind || co_sep || p_code || co_sep || p_variant || co_sep
             || to_char(p_version, 'FM999999999999');
   end asset_url;

   function img_html(
      p_url   in varchar2,
      p_file  in t_file,
      p_alt   in varchar2,
      p_class in varchar2,
      p_lazy  in boolean default false
   ) return varchar2 is
   begin
      -- the class names are checked by co_class_pattern (no character that needs an entity)
      return '<img class="' || apex_escape.html(p_class) || '" src="' || apex_escape.html_attribute(p_url)
             || '" alt="' || apex_escape.html_attribute(p_alt) || '"'
             || case when p_file.image_width between 1 and co_max_side and p_file.image_height between 1 and co_max_side
                     then ' width="' || p_file.image_width || '" height="' || p_file.image_height || '"' end
             || case when p_lazy then ' loading="lazy"' end
             || ' decoding="async">';
   end img_html;

   -- light picture and, when there is one, the dark picture; without a dark picture the light one gets the white
   -- plate in dark mode (ptl-plate-d), so a dark logo on a dark header stays visible
   function pair_html(
      p_light_url  in varchar2,
      p_light      in t_file,
      p_dark_url   in varchar2,
      p_dark       in t_file,
      p_alt        in varchar2,
      p_class      in varchar2,
      p_plate      in boolean
   ) return varchar2 is
      l_class varchar2(200 char) := case when regexp_like(p_class, co_class_pattern) then trim(p_class) end;
      l_html  varchar2(8000 char);
   begin
      if p_light_url is null then
         return null;
      end if;
      l_html := img_html(
                   p_url   => p_light_url,
                   p_file  => p_light,
                   p_alt   => p_alt,
                   p_class => trim(l_class || ' ptl-logo-l'
                                   || case when p_dark_url is not null then ' ptl-has-d' else ' ptl-plate-d' end
                                   || case when p_plate then ' ptl-plate' end)
                );
      if p_dark_url is not null then
         l_html := l_html || img_html(
                                p_url   => p_dark_url,
                                p_file  => p_dark,
                                p_alt   => p_alt,
                                p_class => trim(l_class || ' ptl-logo-d'),
                                p_lazy  => true
                             );
      end if;
      return l_html;
   end pair_html;

   -- ---------------------------------------------------------------- sign-in layout
   function get_signin_layout return varchar2 is
      l_code  varchar2(4000 char);
      l_found ptl_signin_layout.signin_layout_code%type;
   begin
      begin
         l_code := upper(trim(ptl_config_pkg.get_text(p_param_code => co_param_layout)));
      exception
         when ptl_config_pkg.e_config_param_missing then
            l_code := null; -- database older than 0012: the sign-in page as before
      end;
      select max(sl.signin_layout_code)
        into l_found
        from ptl_signin_layout sl
       where sl.signin_layout_code = substr(l_code, 1, 30)
         and sl.is_active = co_yes;
      return coalesce(l_found, co_layout_default);
   exception
      when others then
         log_unexpected(p_routine => 'get_signin_layout');
         raise;
   end get_signin_layout;

   function layout_uses_background(p_layout_code in varchar2) return varchar2 is
      l_uses ptl_signin_layout.uses_background%type;
   begin
      select max(sl.uses_background)
        into l_uses
        from ptl_signin_layout sl
       where sl.signin_layout_code = upper(substr(p_layout_code, 1, 30))
         and sl.is_active = co_yes;
      return coalesce(l_uses, 'N');
   exception
      when others then
         log_unexpected(p_routine => 'layout_uses_background', p_context => p_layout_code);
         raise;
   end layout_uses_background;

   -- ---------------------------------------------------------------- picture slot of each layout (D-164)
   function get_signin_bg_asset_code(p_layout_code in varchar2) return varchar2 is
      l_found ptl_signin_layout.signin_layout_code%type;
   begin
      select max(sl.signin_layout_code)
        into l_found
        from ptl_signin_layout sl
       where sl.signin_layout_code = upper(substr(trim(p_layout_code), 1, 30));
      return case when l_found is not null then co_asset_signin_bg_prefix || l_found end;
   exception
      when others then
         log_unexpected(p_routine => 'get_signin_bg_asset_code', p_context => p_layout_code);
         raise;
   end get_signin_bg_asset_code;

   function is_signin_bg_slot(p_asset_code in varchar2) return varchar2 is
      l_code varchar2(50 char) := upper(substr(p_asset_code, 1, 50));
   begin
      if l_code is null or substr(l_code, 1, length(co_asset_signin_bg_prefix)) <> co_asset_signin_bg_prefix then
         return 'N';
      end if;
      return case when get_signin_bg_asset_code(substr(l_code, length(co_asset_signin_bg_prefix) + 1)) = l_code
                  then co_yes else 'N' end;
   exception
      when others then
         log_unexpected(p_routine => 'is_signin_bg_slot', p_context => p_asset_code);
         raise;
   end is_signin_bg_slot;

   -- the brand slots that are served and may hold a file: the two logos and the picture of each sign-in layout
   function is_served_slot(p_asset_code in varchar2) return boolean is
   begin
      return p_asset_code in (co_asset_logo, co_asset_logo_dark) or is_signin_bg_slot(p_asset_code) = co_yes;
   end is_served_slot;

   -- ---------------------------------------------------------------- urls and markup
   function get_asset_url(p_asset_code in ptl_brand_asset.asset_code%type) return varchar2 is
      l_code ptl_brand_asset.asset_code%type := upper(substr(p_asset_code, 1, 50));
      l_file t_file;
   begin
      if not is_served_slot(l_code) then
         return null;
      end if;
      l_file := brand_file(l_code);
      if not l_file.has_file then
         return null;
      end if;
      return asset_url(p_kind => co_kind_brand, p_code => l_code, p_variant => null, p_version => l_file.row_version);
   exception
      when others then
         log_unexpected(p_routine => 'get_asset_url', p_context => p_asset_code);
         raise;
   end get_asset_url;

   function get_app_logo_url(
      p_app_code     in ptl_app_logo.app_code%type,
      p_variant_code in ptl_app_logo.variant_code%type default co_variant_light
   ) return varchar2 is
      l_code    varchar2(30 char) := upper(substr(p_app_code, 1, 30));
      l_variant varchar2(10 char) := upper(substr(p_variant_code, 1, 10));
      l_file    t_file;
   begin
      if not regexp_like(l_code, co_code_pattern) or l_variant not in (co_variant_light, co_variant_dark) then
         return null;
      end if;
      l_file := app_file(l_code, l_variant);
      if not l_file.has_file then
         return null;
      end if;
      return asset_url(p_kind => co_kind_app, p_code => l_code, p_variant => l_variant,
                       p_version => l_file.row_version);
   exception
      when others then
         log_unexpected(p_routine => 'get_app_logo_url', p_context => p_app_code);
         raise;
   end get_app_logo_url;

   function get_company_logo_html(p_alt in varchar2) return varchar2 is
      l_light t_file := brand_file(co_asset_logo);
      l_dark  t_file;
      l_plate ptl_brand_asset.show_on_plate%type;
   begin
      if not l_light.has_file then
         return null;
      end if;
      l_dark := brand_file(co_asset_logo_dark);
      select max(ba.show_on_plate) into l_plate from ptl_brand_asset ba where ba.asset_code = co_asset_logo;
      return pair_html(
                p_light_url => get_asset_url(co_asset_logo),
                p_light     => l_light,
                p_dark_url  => case when l_dark.has_file then get_asset_url(co_asset_logo_dark) end,
                p_dark      => l_dark,
                p_alt       => p_alt,
                p_class     => 'ptl-brand-logo',
                p_plate     => l_plate = co_yes
             );
   exception
      when others then
         log_unexpected(p_routine => 'get_company_logo_html');
         raise;
   end get_company_logo_html;

   function get_app_logo_html(
      p_app_code in ptl_app_logo.app_code%type,
      p_alt      in varchar2,
      p_class    in varchar2 default null
   ) return varchar2 is
      l_code  varchar2(30 char) := upper(substr(p_app_code, 1, 30));
      l_light t_file;
      l_dark  t_file;
   begin
      if not regexp_like(l_code, co_code_pattern) then
         return null;
      end if;
      l_light := app_file(l_code, co_variant_light);
      if not l_light.has_file then
         return null;
      end if;
      l_dark := app_file(l_code, co_variant_dark);
      return pair_html(
                p_light_url => get_app_logo_url(l_code, co_variant_light),
                p_light     => l_light,
                p_dark_url  => case when l_dark.has_file then get_app_logo_url(l_code, co_variant_dark) end,
                p_dark      => l_dark,
                p_alt       => p_alt,
                p_class     => 'ptl-app-logo ' || p_class,
                p_plate     => false
             );
   exception
      when others then
         log_unexpected(p_routine => 'get_app_logo_html', p_context => p_app_code);
         raise;
   end get_app_logo_html;

   function get_signin_background_html(p_layout_code in varchar2) return varchar2 is
      l_slot ptl_brand_asset.asset_code%type := get_signin_bg_asset_code(p_layout_code);
      l_file t_file;
      l_url  varchar2(4000 char);
   begin
      if l_slot is null or layout_uses_background(p_layout_code) <> co_yes then
         return null;
      end if;
      l_file := brand_file(l_slot);
      l_url := get_asset_url(l_slot);
      if l_url is null then
         return null;
      end if;
      return img_html(p_url => l_url, p_file => l_file, p_alt => null, p_class => 'lgbg');
   exception
      when others then
         log_unexpected(p_routine => 'get_signin_background_html', p_context => p_layout_code);
         raise;
   end get_signin_background_html;

   function get_app_logo_json(p_app_code in ptl_app_logo.app_code%type) return varchar2 is
      l_light varchar2(4000 char) := get_app_logo_url(p_app_code, co_variant_light);
   begin
      if l_light is null then
         return null;
      end if;
      return json_object(
                'light' value l_light,
                'dark'  value get_app_logo_url(p_app_code, co_variant_dark)
                null on null
             );
   exception
      when others then
         log_unexpected(p_routine => 'get_app_logo_json', p_context => p_app_code);
         raise;
   end get_app_logo_json;

   -- ---------------------------------------------------------------- file type and size
   function hex_at(p_content in blob, p_length in pls_integer, p_offset in pls_integer) return varchar2 is
   begin
      return rawtohex(dbms_lob.substr(p_content, p_length, p_offset));
   end hex_at;

   -- unsigned integer of p_length bytes at p_offset, big endian (p_little: little endian)
   function uint_at(
      p_content in blob,
      p_length  in pls_integer,
      p_offset  in pls_integer,
      p_little  in boolean default false
   ) return number is
      l_raw raw(8) := dbms_lob.substr(p_content, p_length, p_offset);
   begin
      if l_raw is null or utl_raw.length(l_raw) <> p_length then
         return null;
      end if;
      if p_little then
         l_raw := utl_raw.reverse(l_raw);
      end if;
      return to_number(rawtohex(l_raw), rpad('X', p_length * 2, 'X'));
   end uint_at;

   -- the first characters of a text file (UTF-8), without a byte order mark; null when the head holds a NUL byte
   function text_head(p_content in blob) return varchar2 is
      l_start pls_integer := case when hex_at(p_content, 3, 1) = co_utf8_bom then 4 else 1 end;
      l_raw   raw(8000);
      l_text  varchar2(32767);
   begin
      l_raw := dbms_lob.substr(p_content, co_svg_head_chars - 1, l_start);
      if l_raw is null then
         return null;
      end if;
      l_text := utl_raw.cast_to_varchar2(l_raw);
      if instr(l_text, chr(0)) > 0 then
         return null; -- a binary file is never taken for SVG text
      end if;
      return l_text;
   end text_head;

   function detect_mime_type(p_content in blob) return varchar2 is
      l_text varchar2(32767);
   begin
      if p_content is null or dbms_lob.getlength(p_content) < 12 then
         return null;
      end if;
      if hex_at(p_content, 8, 1) = co_png_magic then
         return co_mime_png;
      elsif hex_at(p_content, 3, 1) = co_jpeg_magic then
         return co_mime_jpeg;
      elsif hex_at(p_content, 4, 1) = co_riff_magic and hex_at(p_content, 4, 9) = co_webp_magic then
         return co_mime_webp;
      end if;
      l_text := text_head(p_content);
      if l_text is not null
         and regexp_like(l_text, '^[[:space:]]*<')
         and regexp_instr(l_text, '<svg[[:space:]>]', 1, 1, 0, 'i') > 0 then
         return co_mime_svg;
      end if;
      return null;
   exception
      when others then
         log_unexpected(p_routine => 'detect_mime_type');
         raise;
   end detect_mime_type;

   procedure read_image_size(
      p_mime_type in varchar2,
      p_content   in blob,
      o_width     out number,
      o_height    out number
   ) is
      l_len    number := coalesce(dbms_lob.getlength(p_content), 0);
      l_pos    number := 3;
      l_marker number;
      l_chunk  varchar2(4 char);
      l_bits   number;
      l_tag    varchar2(4000 char);
      l_box    varchar2(4000 char);
   begin
      o_width := null;
      o_height := null;
      if p_mime_type = co_mime_png and l_len >= 24 then
         o_width  := uint_at(p_content, 4, 17);
         o_height := uint_at(p_content, 4, 21);
      elsif p_mime_type = co_mime_jpeg then
         for i in 1 .. co_jpeg_max_markers loop
            exit when l_pos + 9 > l_len;
            exit when uint_at(p_content, 1, l_pos) <> 255;
            l_marker := uint_at(p_content, 1, l_pos + 1);
            if l_marker = 255 then
               l_pos := l_pos + 1;                              -- fill byte
            elsif l_marker in (1, 216) or l_marker between 208 and 215 then
               l_pos := l_pos + 2;                              -- markers without a length
            elsif l_marker between 192 and 207 and l_marker not in (196, 200, 204) then
               o_height := uint_at(p_content, 2, l_pos + 5);    -- start of frame
               o_width  := uint_at(p_content, 2, l_pos + 7);
               exit;
            else
               l_pos := l_pos + 2 + uint_at(p_content, 2, l_pos + 2);
            end if;
         end loop;
      elsif p_mime_type = co_mime_webp and l_len >= 30 then
         l_chunk := utl_raw.cast_to_varchar2(dbms_lob.substr(p_content, 4, 13));
         if l_chunk = 'VP8 ' then
            o_width  := bitand(uint_at(p_content, 2, 27, true), co_mask_14_bits);
            o_height := bitand(uint_at(p_content, 2, 29, true), co_mask_14_bits);
         elsif l_chunk = 'VP8L' then
            l_bits   := uint_at(p_content, 4, 22, true);
            o_width  := bitand(l_bits, co_mask_14_bits) + 1;
            o_height := bitand(trunc(l_bits / co_shift_14_bits), co_mask_14_bits) + 1;
         elsif l_chunk = 'VP8X' then
            o_width  := uint_at(p_content, 3, 25, true) + 1;
            o_height := uint_at(p_content, 3, 28, true) + 1;
         end if;
      elsif p_mime_type = co_mime_svg then
         l_tag := regexp_substr(text_head(p_content), '<svg[^>]*>', 1, 1, 'i');
         l_box := regexp_substr(l_tag, 'viewbox[[:space:]]*=[[:space:]]*["'']([^"'']*)["'']', 1, 1, 'i', 1);
         if l_box is not null then
            o_width  := to_number(regexp_substr(l_box, '[0-9]+', 1, 3));
            o_height := to_number(regexp_substr(l_box, '[0-9]+', 1, 4));
            if regexp_count(l_box, '[^[:space:],]+') <> 4 then
               o_width := null;
               o_height := null;
            end if;
         else
            o_width  := to_number(regexp_substr(l_tag, '[[:space:]]width[[:space:]]*=[[:space:]]*["'']?([0-9]+)', 1, 1,
                                                'i', 1));
            o_height := to_number(regexp_substr(l_tag, '[[:space:]]height[[:space:]]*=[[:space:]]*["'']?([0-9]+)', 1,
                                                1, 'i', 1));
         end if;
      end if;
      if not (o_width between 1 and co_max_side and o_height between 1 and co_max_side) then
         o_width := null;
         o_height := null;
      end if;
   exception
      when value_error or invalid_number then
         o_width := null;     -- a picture whose size cannot be read is shown without a reserved box
         o_height := null;
      when others then
         log_unexpected(p_routine => 'read_image_size', p_context => p_mime_type);
         raise;
   end read_image_size;

   -- ---------------------------------------------------------------- serving
   procedure not_found is
   begin
      owa_util.status_line(nstatus => co_status_not_found, creason => 'Not Found', bclose_header => false);
      htp.p(co_hdr_cache_none);
      htp.p(co_hdr_nosniff);
      owa_util.http_header_close;
   end not_found;

   procedure serve_asset is
      l_key     varchar2(200 char) := upper(substr(apex_application.g_x01, 1, 200));
      l_kind    varchar2(1 char)   := substr(regexp_substr(l_key, co_key_pattern, 1, 1, null, 1), 1, 1);
      l_code    varchar2(50 char)  := substr(regexp_substr(l_key, co_key_pattern, 1, 1, null, 2), 1, 50);
      l_variant varchar2(10 char)  := substr(regexp_substr(l_key, co_key_pattern, 1, 1, null, 3), 1, 10);
      l_version varchar2(20 char)  := substr(regexp_substr(l_key, co_key_pattern, 1, 1, null, 4), 1, 20);
      l_mime    varchar2(100 char);
      l_stored  number;
      l_content blob;
   begin
      if l_kind = co_kind_brand and is_served_slot(l_code) then
         select max(ba.mime_type), max(ba.row_version)
           into l_mime, l_stored
           from ptl_brand_asset ba
          where ba.asset_code = l_code;
         if l_mime is not null then
            select ba.content into l_content from ptl_brand_asset ba where ba.asset_code = l_code;
         end if;
      elsif l_kind = co_kind_app and regexp_like(l_code, co_code_pattern)
            and l_variant in (co_variant_light, co_variant_dark) then
         select max(al.mime_type), max(al.row_version)
           into l_mime, l_stored
           from ptl_app_logo al
          where al.app_code = l_code
            and al.variant_code = l_variant;
         if l_mime is not null then
            select al.content into l_content from ptl_app_logo al
             where al.app_code = l_code and al.variant_code = l_variant;
         end if;
      end if;
      -- only the four checked picture types are ever served; a sign-in background picture is never SVG
      if l_content is null or dbms_lob.getlength(l_content) = 0
         or l_mime not in (co_mime_png, co_mime_jpeg, co_mime_webp, co_mime_svg)
         or (l_kind = co_kind_brand and l_mime = co_mime_svg and is_signin_bg_slot(l_code) = co_yes) then
         not_found;
         return;
      end if;
      owa_util.mime_header(l_mime, false);
      htp.p(co_hdr_length || dbms_lob.getlength(l_content));
      htp.p(case when l_version = to_char(l_stored, 'FM999999999999') then co_hdr_cache_long
                 else co_hdr_cache_check end);
      htp.p(co_hdr_nosniff);
      htp.p(co_hdr_csp);
      owa_util.http_header_close;
      wpg_docload.download_file(l_content);
   exception
      when others then
         log_unexpected(p_routine => 'serve_asset', p_context => l_kind || ':' || l_code || ':' || l_variant);
         raise;
   end serve_asset;
end ptl_brand_pkg;
/

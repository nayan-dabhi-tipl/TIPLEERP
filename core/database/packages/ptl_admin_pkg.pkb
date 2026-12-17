create or replace package body ptl_admin_pkg is

   co_module_name        constant varchar2(30 char) := 'ptl_admin_pkg';
   co_yes                constant varchar2(1 char) := 'Y';
   co_no                 constant varchar2(1 char) := 'N';
   co_sep                constant varchar2(1 char) := ':';
   co_all                constant varchar2(3 char) := 'ALL';
   co_role_admin         constant ptl_role.role_code%type := 'ERP_ADMIN';
   co_asset_logo         constant ptl_brand_asset.asset_code%type := 'HEADER_LOGO';
   co_mode_light         constant ptl_theme_variant.mode_code%type := 'LIGHT';
   co_mode_dark          constant ptl_theme_variant.mode_code%type := 'DARK';
   co_mode_system        constant varchar2(10 char) := 'SYSTEM';
   co_param_company      constant ptl_config_param.param_code%type := 'COMPANY_NAME';
   co_param_short        constant ptl_config_param.param_code%type := 'COMPANY_SHORT_NAME';
   co_param_logo_kb      constant ptl_config_param.param_code%type := 'LOGO_MAX_SIZE_KB';
   co_param_logo_types   constant ptl_config_param.param_code%type := 'LOGO_ALLOWED_MIME_TYPES';
   co_param_def_theme    constant ptl_config_param.param_code%type := 'DEFAULT_THEME_CODE';
   co_param_def_mode     constant ptl_config_param.param_code%type := 'DEFAULT_THEME_MODE';
   co_param_allowed      constant ptl_config_param.param_code%type := 'THEME_ALLOWED_CODES';
   co_param_single_icon  constant ptl_config_param.param_code%type := 'APP_ICON_SINGLE_COLOUR';
   co_type_number        constant ptl_config_param.data_type%type := 'NUMBER';
   co_type_date          constant ptl_config_param.data_type%type := 'DATE';
   co_date_format        constant varchar2(10 char) := 'YYYY-MM-DD';
   co_bytes_per_kb       constant pls_integer := 1024;
   co_bytes_per_mb       constant pls_integer := 1048576;
   co_hex_pattern        constant varchar2(30 char) := '^#[0-9a-f]{6}$';
   co_design_item        constant varchar2(2 char) := 'D_';
   co_code_pattern       constant varchar2(40 char) := '^[A-Z][A-Z0-9_]{0,29}$';
   co_theme_code_pattern constant varchar2(40 char) := '^[A-Z][A-Z0-9_]{1,49}$';
   co_alias_pattern      constant varchar2(40 char) := '^[A-Z0-9][A-Z0-9_-]{0,254}$';
   co_icon_pattern       constant varchar2(40 char) := '^fa-[a-z0-9-]{1,96}$';
   co_user_pattern       constant varchar2(40 char) := '^[A-Z0-9][A-Z0-9_.@-]{1,254}$';
   co_email_pattern      constant varchar2(60 char) := '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$';
   co_core_alias_prefix  constant varchar2(4 char) := 'PTL-';
   co_home_page_id       constant pls_integer := 1;
   co_first_core_page    constant pls_integer := 9000;
   co_seq_step           constant pls_integer := 10;
   co_text_ratio         constant number := 4.5;
   co_icon_ratio         constant number := 3;
   co_pass               constant varchar2(4 char) := 'PASS';
   co_fail               constant varchar2(4 char) := 'FAIL';
   co_sync_new           constant varchar2(10 char) := 'NEW';
   co_sync_changed       constant varchar2(10 char) := 'CHANGED';
   co_sync_removed       constant varchar2(10 char) := 'REMOVED';
   co_sync_same          constant varchar2(10 char) := 'SAME';
   co_password_marker    constant varchar2(30 char) := '(reset by an administrator)';
   co_file_marker        constant varchar2(30 char) := '(file uploaded)';
   co_png_magic          constant raw(8) := hextoraw('89504E470D0A1A0A');
   co_jpeg_magic         constant raw(3) := hextoraw('FFD8FF');
   co_riff_magic         constant raw(4) := hextoraw('52494646');
   co_webp_magic         constant raw(4) := hextoraw('57454250');
   co_mime_png           constant varchar2(30 char) := 'image/png';
   co_mime_jpeg          constant varchar2(30 char) := 'image/jpeg';
   co_mime_webp          constant varchar2(30 char) := 'image/webp';
   co_mime_svg           constant varchar2(30 char) := 'image/svg+xml';
   -- SVG content that can run code or load another resource is refused (the logo is served from the same origin):
   -- scripts, foreignObject and other embedding elements, entities and doctype, style sheet instructions and @import,
   -- event handler attributes (on...), javascript: and vbscript:, any href or url() that is not a local #reference,
   -- data: urls and animations of href (module-v2b: stricter than module-v1, which allowed relative references)
   co_svg_forbidden      constant varchar2(1000 char) :=
      '<script|<foreignobject|<iframe|<embed|<object|<audio|<video|<!entity|<!doctype|<\?xml-stylesheet'
      || '|[[:space:]/"'']on[a-z]+[[:space:]]*=|javascript:|vbscript:|@import'
      || '|href[[:space:]]*=[[:space:]]*["'']?[[:space:]]*[^#"''[:space:]]'
      || '|url\([[:space:]]*["'']?[[:space:]]*[^#"''[:space:])]'
      || '|(^|[^a-z0-9_.-])data:'
      || '|attributename[[:space:]]*=[[:space:]]*["'']?[[:space:]]*(xlink:)?href';
   co_purpose_logo       constant varchar2(10 char) := 'LOGO';
   co_purpose_background constant varchar2(10 char) := 'BACKGROUND';
   co_param_bg_kb        constant ptl_config_param.param_code%type := 'SIGNIN_BG_MAX_SIZE_KB';
   co_param_bg_types     constant ptl_config_param.param_code%type := 'SIGNIN_BG_ALLOWED_MIME_TYPES';
   co_param_layout       constant ptl_config_param.param_code%type := 'SIGNIN_LAYOUT_CODE';

   -- ---------------------------------------------------------------- helpers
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
      raise_application_error(co_err_invalid_value, p_message);
   end refuse;

   procedure log_update(
      p_table  in varchar2,
      p_key    in varchar2,
      p_column in varchar2,
      p_old    in varchar2,
      p_new    in varchar2
   ) is
   begin
      ptl_change_pkg.log_change(
         p_table_name   => p_table,
         p_business_key => p_key,
         p_action_code  => ptl_change_pkg.co_action_update,
         p_column_name  => p_column,
         p_old_value    => p_old,
         p_new_value    => p_new
      );
   end log_update;

   procedure log_create(p_table in varchar2, p_key in varchar2, p_summary in varchar2 default null) is
   begin
      ptl_change_pkg.log_change(
         p_table_name   => p_table,
         p_business_key => p_key,
         p_action_code  => ptl_change_pkg.co_action_create,
         p_new_value    => p_summary
      );
   end log_create;

   procedure log_delete(p_table in varchar2, p_key in varchar2, p_summary in varchar2 default null) is
   begin
      ptl_change_pkg.log_change(
         p_table_name   => p_table,
         p_business_key => p_key,
         p_action_code  => ptl_change_pkg.co_action_delete,
         p_old_value    => p_summary
      );
   end log_delete;

   function yn(p_value in varchar2) return varchar2 is
   begin
      return case when upper(p_value) = co_yes then co_yes else co_no end;
   end yn;

   procedure check_version(p_stored in number, p_given in number, p_what in varchar2) is
   begin
      if p_given is null or p_stored <> p_given then
         raise_application_error(
            co_err_row_changed,
            p_what || ' was changed by someone else after you opened it. Close this page and open it again.'
         );
      end if;
   end check_version;

   procedure require_text(p_value in varchar2, p_label in varchar2, p_max in pls_integer) is
   begin
      if p_value is null or length(trim(p_value)) = 0 then
         refuse(p_label || ' is required.');
      end if;
      if length(p_value) > p_max then
         refuse(p_label || ' can have at most ' || p_max || ' characters.');
      end if;
   end require_text;

   procedure check_icon(p_icon_class in varchar2) is
   begin
      if p_icon_class is null or not regexp_like(p_icon_class, co_icon_pattern) then
         refuse('Icon must be a Font APEX class such as fa-folder.');
      end if;
   end check_icon;

   function list_has(p_list in varchar2, p_value in varchar2) return boolean is
   begin
      return instr(co_sep || p_list || co_sep, co_sep || p_value || co_sep) > 0;
   end list_has;

   -- the first entry of a colon separated list that is not a known application (ptl_app) or role (ptl_role) code;
   -- null when every entry is known. The multi-select items of the console allow only list values; this check keeps
   -- a typed entry from being dropped without a word (Small fix 1).
   function first_unknown_app(p_codes in varchar2) return varchar2 is
      l_code varchar2(4000 char);
   begin
      select min(upper(trim(l.column_value)))
        into l_code
        from table(apex_string.split(p_codes, co_sep)) l
       where trim(l.column_value) is not null
         and not exists (select 1 from ptl_app a where a.app_code = upper(trim(l.column_value)));
      return substr(l_code, 1, 60);
   end first_unknown_app;

   function first_unknown_role(p_codes in varchar2) return varchar2 is
      l_code varchar2(4000 char);
   begin
      select min(upper(trim(l.column_value)))
        into l_code
        from table(apex_string.split(p_codes, co_sep)) l
       where trim(l.column_value) is not null
         and not exists (select 1 from ptl_role r where r.role_code = upper(trim(l.column_value)));
      return substr(l_code, 1, 60);
   end first_unknown_role;

   -- active, unlocked users holding the active role ERP_ADMIN, without p_except_user
   function admin_count(p_except_user in ptl_user.user_name%type default null) return pls_integer is
      l_count pls_integer;
   begin
      select count(distinct u.id)
        into l_count
        from ptl_user u
        join ptl_user_role ur
          on ur.user_id = u.id
        join ptl_role r
          on r.id = ur.role_id
       where r.role_code = co_role_admin
         and r.is_active = co_yes
         and u.is_active = co_yes
         and u.is_locked = co_no
         and u.user_name <> coalesce(upper(p_except_user), '-');
      return l_count;
   end admin_count;

   function holds_admin(p_user_name in ptl_user.user_name%type) return boolean is
   begin
      return ptl_portal_pkg.is_admin(p_user_name => p_user_name) = co_yes;
   end holds_admin;

   -- the given user may not lose administrator access: not themself, not the last administrator
   procedure protect_admin(p_user_name in ptl_user.user_name%type, p_action in varchar2) is
   begin
      if upper(p_user_name) = ptl_session_pkg.get_user_name then
         raise_application_error(co_err_last_admin, 'You cannot ' || p_action || ' your own account.');
      end if;
      -- in PROD a demo user is no administrator who could help (Phase 10A, D-182)
      if holds_admin(p_user_name)
         and (admin_count(p_except_user => p_user_name) = 0
              or (ptl_env_pkg.is_prod = co_yes and ptl_env_pkg.real_admin_count(p_except_user => p_user_name) = 0)) then
         raise_application_error(
            co_err_last_admin,
            'You cannot ' || p_action || ' the last active administrator. Give another user ERP_ADMIN first.'
         );
      end if;
   end protect_admin;

   -- configuration parameter write with change log (no rule check: the callers check)
   procedure write_param(p_param_code in varchar2, p_param_value in varchar2) is
      l_old ptl_config_param.param_value%type;
   begin
      select cp.param_value
        into l_old
        from ptl_config_param cp
       where cp.param_code = p_param_code
         for update;
      if l_old <> p_param_value then
         update ptl_config_param cp
            set cp.param_value = p_param_value
          where cp.param_code = p_param_code;
         log_update('ptl_config_param', p_param_code, 'param_value', l_old, p_param_value);
         ptl_config_pkg.refresh_cache;
      end if;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'Parameter ' || p_param_code || ' does not exist.');
   end write_param;

   function app_id_of(p_app_code in varchar2) return ptl_app.id%type is
      l_id ptl_app.id%type;
   begin
      select a.id into l_id from ptl_app a where a.app_code = upper(p_app_code);
      return l_id;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'Application ' || p_app_code || ' does not exist.');
   end app_id_of;

   function role_id_of(p_role_code in varchar2) return ptl_role.id%type is
      l_id ptl_role.id%type;
   begin
      select r.id into l_id from ptl_role r where r.role_code = upper(p_role_code);
      return l_id;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'Role ' || p_role_code || ' does not exist.');
   end role_id_of;

   function user_id_of(p_user_name in varchar2) return ptl_user.id%type is
      l_id ptl_user.id%type;
   begin
      select u.id into l_id from ptl_user u where u.user_name = upper(p_user_name);
      return l_id;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'User ' || p_user_name || ' does not exist.');
   end user_id_of;

   -- ---------------------------------------------------------------- access
   function is_console_user return varchar2 is
      l_user ptl_user.user_name%type := ptl_session_pkg.find_user_name;
   begin
      if l_user is null then
         return co_no;
      end if;
      -- Phase C (D-166): the Module Admin, or an App Admin of at least one application
      return ptl_access_pkg.is_console_user(p_user_name => l_user);
   exception
      when others then
         log_unexpected(p_routine => 'is_console_user');
         raise;
   end is_console_user;

   -- configuration changes stay with the Module Admin (an App Admin also opens the console, Phase C)
   procedure assert_admin is
   begin
      if ptl_access_pkg.is_module_admin(p_user_name => ptl_session_pkg.find_user_name) = co_no then
         raise_application_error(co_err_not_admin, 'Only an ERP administrator may change the configuration.');
      end if;
   end assert_admin;

   -- the logo of an application is also the App Admin's (App settings, D-181)
   procedure assert_app_admin(p_app_code in varchar2) is
   begin
      if ptl_access_pkg.is_app_admin(p_user_name => ptl_session_pkg.find_user_name, p_app_code => p_app_code) = co_no
      then
         raise_application_error(co_err_not_admin,
            'Only the App Admin of this application or the Module Admin may change its logo.');
      end if;
   end assert_app_admin;

   -- ---------------------------------------------------------------- 5a branding
   procedure save_branding(
      p_company_name  in ptl_config_param.param_value%type,
      p_short_name    in ptl_config_param.param_value%type,
      p_show_on_plate in ptl_brand_asset.show_on_plate%type
   ) is
      l_plate_new varchar2(1 char) := yn(p_show_on_plate);
      l_reason varchar2(4000 char);
      l_plate  ptl_brand_asset.show_on_plate%type;
   begin
      assert_admin;
      l_reason := check_param(co_param_company, trim(p_company_name));
      if l_reason is not null then
         refuse('Company name: ' || l_reason);
      end if;
      l_reason := check_param(co_param_short, upper(trim(p_short_name)));
      if l_reason is not null then
         refuse('Short name: ' || l_reason);
      end if;
      write_param(co_param_company, trim(p_company_name));
      write_param(co_param_short, upper(trim(p_short_name)));
      select ba.show_on_plate into l_plate from ptl_brand_asset ba where ba.asset_code = co_asset_logo for update;
      if l_plate <> l_plate_new then
         update ptl_brand_asset ba set ba.show_on_plate = l_plate_new where ba.asset_code = co_asset_logo;
         log_update('ptl_brand_asset', co_asset_logo, 'show_on_plate', l_plate, l_plate_new);
      end if;
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when no_data_found then
         raise_application_error(co_err_not_found, 'The logo record ' || co_asset_logo || ' is missing.');
      when others then
         log_unexpected(p_routine => 'save_branding');
         raise;
   end save_branding;

   -- the reason a file is refused for p_purpose (LOGO: company and application logos; BACKGROUND: sign-in picture),
   -- null when it is accepted. The real type is read from the content (magic bytes, SVG text), never taken from the
   -- browser or the file name alone; the extension must match the real type (a renamed file is refused).
   function check_image(
      p_purpose   in varchar2,
      p_file_name in varchar2,
      p_mime_type in varchar2,
      p_content   in blob
   ) return varchar2 is
      l_logo    boolean := p_purpose = co_purpose_logo;
      l_types   varchar2(4000 char) := ',' || lower(regexp_replace(
                                          ptl_config_pkg.get_text(p_param_code => case when l_logo
                                                                     then co_param_logo_types else co_param_bg_types end),
                                          '[[:space:]]', '')) || ',';
      l_max     number := ptl_config_pkg.get_number(p_param_code => case when l_logo then co_param_logo_kb
                                                                     else co_param_bg_kb end) * co_bytes_per_kb;
      l_what    varchar2(30 char) := case when l_logo then 'The logo' else 'The picture' end;
      l_names   varchar2(30 char) := case when l_logo then 'PNG, SVG, JPG or WebP' else 'PNG, JPG or WebP' end;
      l_ext     varchar2(10 char) := lower(regexp_substr(p_file_name, '\.([a-z0-9]+)$', 1, 1, 'i', 1));
      l_len     number := coalesce(dbms_lob.getlength(p_content), 0);
      l_real    varchar2(30 char);
      l_text    clob;
      l_dest    integer := 1;
      l_src     integer := 1;
      l_ctx     integer := dbms_lob.default_lang_ctx;
      l_warn    integer;
   begin
      if l_len = 0 then
         return 'The file is empty.';
      end if;
      if l_len > l_max then
         -- a whole number of MB is shown in MB (2 MB), anything else in KB (500 KB)
         return l_what || ' is larger than '
                || case when mod(l_max, co_bytes_per_mb) = 0
                        then to_char(l_max / co_bytes_per_mb) || ' MB'
                        else to_char(round(l_max / co_bytes_per_kb)) || ' KB' end
                || '. Please use a smaller file.';
      end if;
      l_real := ptl_brand_pkg.detect_mime_type(p_content);
      if l_real is null then
         return 'The file is not a ' || l_names || ' picture.';
      end if;
      -- never an SVG background (it would cover the whole page); the parameter rule allows raster types only anyway
      if instr(l_types, ',' || l_real || ',') = 0 or (not l_logo and l_real = ptl_brand_pkg.co_mime_svg) then
         return 'Only ' || l_names || ' files can be used here.';
      end if;
      if not ((l_real = ptl_brand_pkg.co_mime_png and l_ext = 'png')
              or (l_real = ptl_brand_pkg.co_mime_jpeg and l_ext in ('jpg', 'jpeg'))
              or (l_real = ptl_brand_pkg.co_mime_webp and l_ext = 'webp')
              or (l_real = ptl_brand_pkg.co_mime_svg and l_ext = 'svg')) then
         return 'The file name extension does not match the content of the file.';
      end if;
      if p_mime_type is not null and lower(p_mime_type) not in (l_real, 'application/octet-stream')
         and not (l_real = ptl_brand_pkg.co_mime_jpeg and lower(p_mime_type) = 'image/jpg') then
         return 'The file type does not match the content of the file.';
      end if;
      if l_real = ptl_brand_pkg.co_mime_svg then
         dbms_lob.createtemporary(l_text, true);
         dbms_lob.converttoclob(l_text, p_content, dbms_lob.lobmaxsize, l_dest, l_src, nls_charset_id('AL32UTF8'),
                                l_ctx, l_warn);
         if regexp_instr(l_text, co_svg_forbidden, 1, 1, 0, 'i') > 0 then
            return 'The SVG file contains scripts, event handlers, embedded data or links to other files. Save it '
                   || 'as a plain SVG or use PNG.';
         end if;
      end if;
      return null;
   exception
      when others then
         log_unexpected(p_routine => 'check_image', p_context => p_purpose || ' ' || p_file_name);
         raise;
   end check_image;

   function check_logo(
      p_file_name in varchar2,
      p_mime_type in varchar2,
      p_content   in blob
   ) return varchar2 is
   begin
      return check_image(co_purpose_logo, p_file_name, p_mime_type, p_content);
   end check_logo;

   function check_background(
      p_file_name in varchar2,
      p_mime_type in varchar2,
      p_content   in blob
   ) return varchar2 is
   begin
      return check_image(co_purpose_background, p_file_name, p_mime_type, p_content);
   end check_background;

   -- the uploaded file of a File Browse item (apex_application_temp_files), checked for p_purpose
   procedure read_upload(
      p_upload_name in varchar2,
      p_purpose     in varchar2,
      o_file_name   out varchar2,
      o_mime_type   out varchar2,
      o_content     out blob,
      o_width       out number,
      o_height      out number
   ) is
      l_declared varchar2(255 char);
      l_reason   varchar2(4000 char);
   begin
      if p_upload_name is null then
         refuse('Choose a file first.');
      end if;
      begin
         select f.filename, f.mime_type, f.blob_content
           into o_file_name, l_declared, o_content
           from apex_application_temp_files f
          where f.name = p_upload_name;
      exception
         when no_data_found then
            refuse('The uploaded file was not found. Choose the file again.');
      end;
      l_reason := check_image(p_purpose, o_file_name, l_declared, o_content);
      if l_reason is not null then
         refuse(l_reason);
      end if;
      o_file_name := substr(o_file_name, 1, 400);
      o_mime_type := ptl_brand_pkg.detect_mime_type(o_content);
      ptl_brand_pkg.read_image_size(p_mime_type => o_mime_type, p_content => o_content, o_width => o_width,
                                    o_height => o_height);
   end read_upload;

   -- the brand slots the console may change: the two logos and the picture of each sign-in layout (D-164)
   function is_brand_slot(p_asset_code in varchar2) return boolean is
   begin
      return p_asset_code in (ptl_brand_pkg.co_asset_logo, ptl_brand_pkg.co_asset_logo_dark)
             or ptl_brand_pkg.is_signin_bg_slot(p_asset_code) = co_yes;
   end is_brand_slot;

   procedure save_brand_upload(
      p_asset_code  in ptl_brand_asset.asset_code%type,
      p_upload_name in varchar2
   ) is
      l_code      ptl_brand_asset.asset_code%type := upper(p_asset_code);
      l_file_name ptl_brand_asset.file_name%type;
      l_mime_type ptl_brand_asset.mime_type%type;
      l_content   blob;
      l_width     number;
      l_height    number;
      l_old_file  ptl_brand_asset.file_name%type;
   begin
      assert_admin;
      if not is_brand_slot(l_code) then
         refuse('Unknown brand file ' || p_asset_code || '.');
      end if;
      read_upload(
         p_upload_name => p_upload_name,
         p_purpose     => case when ptl_brand_pkg.is_signin_bg_slot(l_code) = co_yes then co_purpose_background
                               else co_purpose_logo end,
         o_file_name   => l_file_name,
         o_mime_type   => l_mime_type,
         o_content     => l_content,
         o_width       => l_width,
         o_height      => l_height
      );
      select ba.file_name into l_old_file from ptl_brand_asset ba where ba.asset_code = l_code for update;
      update ptl_brand_asset ba
         set ba.file_name    = l_file_name,
             ba.mime_type    = l_mime_type,
             ba.content      = l_content,
             ba.image_width  = l_width,
             ba.image_height = l_height
       where ba.asset_code = l_code;
      log_update('ptl_brand_asset', l_code, 'file_name', l_old_file, l_file_name);
      log_update('ptl_brand_asset', l_code, 'content', null,
                 co_file_marker || ' ' || l_mime_type || ' ' || l_width || 'x' || l_height);
   exception
      when e_not_admin or e_invalid_value then
         raise;
      when no_data_found then
         raise_application_error(co_err_not_found, 'The brand file record ' || l_code || ' is missing.');
      when others then
         log_unexpected(p_routine => 'save_brand_upload', p_context => p_asset_code);
         raise;
   end save_brand_upload;

   procedure save_logo_upload(p_upload_name in varchar2) is
   begin
      save_brand_upload(p_asset_code => ptl_brand_pkg.co_asset_logo, p_upload_name => p_upload_name);
   end save_logo_upload;

   procedure remove_brand_asset(p_asset_code in ptl_brand_asset.asset_code%type) is
      l_code     ptl_brand_asset.asset_code%type := upper(p_asset_code);
      l_old_file ptl_brand_asset.file_name%type;
   begin
      assert_admin;
      if not is_brand_slot(l_code) then
         refuse('Unknown brand file ' || p_asset_code || '.');
      end if;
      select ba.file_name into l_old_file from ptl_brand_asset ba where ba.asset_code = l_code for update;
      if l_old_file is null then
         return; -- nothing uploaded: nothing to remove, nothing to log
      end if;
      update ptl_brand_asset ba
         set ba.file_name    = null,
             ba.mime_type    = null,
             ba.content      = null,
             ba.image_width  = null,
             ba.image_height = null
       where ba.asset_code = l_code;
      log_update('ptl_brand_asset', l_code, 'file_name', l_old_file,
                 case l_code
                    when ptl_brand_pkg.co_asset_logo then '(no logo: short name badge)'
                    when ptl_brand_pkg.co_asset_logo_dark then '(no dark logo: light logo on the white plate)'
                    else '(no picture: theme gradient)'
                 end);
   exception
      when e_not_admin or e_invalid_value then
         raise;
      when no_data_found then
         raise_application_error(co_err_not_found, 'The brand file record ' || l_code || ' is missing.');
      when others then
         log_unexpected(p_routine => 'remove_brand_asset', p_context => p_asset_code);
         raise;
   end remove_brand_asset;

   procedure remove_logo is
   begin
      remove_brand_asset(p_asset_code => ptl_brand_pkg.co_asset_logo);
   end remove_logo;

   -- ---------------------------------------------------------------- module-v2b sign-in layout and application logos
   procedure set_signin_layout(p_layout_code in ptl_signin_layout.signin_layout_code%type) is
      l_code  ptl_signin_layout.signin_layout_code%type := upper(trim(substr(p_layout_code, 1, 30)));
      l_count pls_integer;
   begin
      assert_admin;
      select count(*)
        into l_count
        from ptl_signin_layout sl
       where sl.signin_layout_code = l_code
         and sl.is_active = co_yes;
      if l_count = 0 then
         refuse('Choose one of the sign-in layouts.');
      end if;
      write_param(co_param_layout, l_code);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_signin_layout', p_context => p_layout_code);
         raise;
   end set_signin_layout;

   -- the picture slot of a layout, or the refusal when the code names no layout
   function signin_bg_slot_of(p_layout_code in varchar2) return varchar2 is
      l_slot ptl_brand_asset.asset_code%type := ptl_brand_pkg.get_signin_bg_asset_code(p_layout_code);
   begin
      if l_slot is null then
         refuse('Choose one of the sign-in layouts.');
      end if;
      return l_slot;
   end signin_bg_slot_of;

   procedure save_signin_background(
      p_layout_code in ptl_signin_layout.signin_layout_code%type,
      p_upload_name in varchar2
   ) is
   begin
      assert_admin;
      save_brand_upload(p_asset_code => signin_bg_slot_of(p_layout_code), p_upload_name => p_upload_name);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'save_signin_background', p_context => p_layout_code);
         raise;
   end save_signin_background;

   procedure remove_signin_background(p_layout_code in ptl_signin_layout.signin_layout_code%type) is
   begin
      assert_admin;
      remove_brand_asset(p_asset_code => signin_bg_slot_of(p_layout_code));
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'remove_signin_background', p_context => p_layout_code);
         raise;
   end remove_signin_background;

   function app_logo_key(p_app_code in varchar2, p_variant_code in varchar2) return varchar2 is
   begin
      return upper(p_app_code) || '/' || upper(p_variant_code);
   end app_logo_key;

   procedure check_app_logo_target(p_app_code in varchar2, p_variant_code in varchar2) is
      l_count pls_integer;
   begin
      if upper(p_variant_code) not in (ptl_brand_pkg.co_variant_light, ptl_brand_pkg.co_variant_dark) then
         refuse('The logo variant must be LIGHT or DARK.');
      end if;
      select count(*) into l_count from ptl_app a where a.app_code = upper(p_app_code);
      if l_count = 0 then
         raise_application_error(co_err_not_found, 'Application ' || p_app_code || ' does not exist.');
      end if;
   end check_app_logo_target;

   procedure save_app_logo_upload(
      p_app_code     in ptl_app_logo.app_code%type,
      p_variant_code in ptl_app_logo.variant_code%type,
      p_upload_name  in varchar2
   ) is
      l_code      ptl_app_logo.app_code%type := upper(p_app_code);
      l_variant   ptl_app_logo.variant_code%type := upper(p_variant_code);
      l_file_name ptl_app_logo.file_name%type;
      l_mime_type ptl_app_logo.mime_type%type;
      l_content   blob;
      l_width     number;
      l_height    number;
      l_old_file  ptl_app_logo.file_name%type;
   begin
      assert_app_admin(p_app_code);
      check_app_logo_target(l_code, l_variant);
      if l_variant = ptl_brand_pkg.co_variant_dark then
         select count(*) into l_width from ptl_app_logo al
          where al.app_code = l_code and al.variant_code = ptl_brand_pkg.co_variant_light;
         if l_width = 0 then
            refuse('Upload the logo for light mode first; the dark logo is optional.');
         end if;
      end if;
      read_upload(
         p_upload_name => p_upload_name,
         p_purpose     => co_purpose_logo,
         o_file_name   => l_file_name,
         o_mime_type   => l_mime_type,
         o_content     => l_content,
         o_width       => l_width,
         o_height      => l_height
      );
      select max(al.file_name)
        into l_old_file
        from ptl_app_logo al
       where al.app_code = l_code
         and al.variant_code = l_variant;
      if l_old_file is null then
         insert into ptl_app_logo (app_code, variant_code, file_name, mime_type, content, image_width, image_height)
         values (l_code, l_variant, l_file_name, l_mime_type, l_content, l_width, l_height);
         log_create('ptl_app_logo', app_logo_key(l_code, l_variant),
                    l_file_name || ' ' || l_mime_type || ' ' || l_width || 'x' || l_height);
      else
         update ptl_app_logo al
            set al.file_name    = l_file_name,
                al.mime_type    = l_mime_type,
                al.content      = l_content,
                al.image_width  = l_width,
                al.image_height = l_height
          where al.app_code = l_code
            and al.variant_code = l_variant;
         log_update('ptl_app_logo', app_logo_key(l_code, l_variant), 'file_name', l_old_file, l_file_name);
         log_update('ptl_app_logo', app_logo_key(l_code, l_variant), 'content', null,
                    co_file_marker || ' ' || l_mime_type || ' ' || l_width || 'x' || l_height);
      end if;
      -- an application with its own schema keeps a copy of its logo in APP_SETTINGS (D-175, D-181)
      ptl_app_install_pkg.write_settings(p_app_code => l_code);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'save_app_logo_upload', p_context => p_app_code || ' ' || p_variant_code);
         raise;
   end save_app_logo_upload;

   procedure remove_app_logo(
      p_app_code     in ptl_app_logo.app_code%type,
      p_variant_code in ptl_app_logo.variant_code%type
   ) is
      l_code     ptl_app_logo.app_code%type := upper(p_app_code);
      l_variant  ptl_app_logo.variant_code%type := upper(p_variant_code);
   begin
      assert_app_admin(p_app_code);
      check_app_logo_target(l_code, l_variant);
      -- removing the light logo removes the dark one too (a dark logo alone is never shown)
      for r in (
         select al.variant_code, al.file_name
           from ptl_app_logo al
          where al.app_code = l_code
            and (al.variant_code = l_variant or l_variant = ptl_brand_pkg.co_variant_light)
          order by al.variant_code
      ) loop
         delete from ptl_app_logo al where al.app_code = l_code and al.variant_code = r.variant_code;
         log_delete('ptl_app_logo', app_logo_key(l_code, r.variant_code), r.file_name);
      end loop;
      ptl_app_install_pkg.write_settings(p_app_code => l_code);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'remove_app_logo', p_context => p_app_code || ' ' || p_variant_code);
         raise;
   end remove_app_logo;

   -- ---------------------------------------------------------------- 5b themes
   function theme_origin(p_theme_code in varchar2) return ptl_theme.theme_origin_code%type is
      l_origin ptl_theme.theme_origin_code%type;
   begin
      select t.theme_origin_code into l_origin from ptl_theme t where t.theme_code = upper(p_theme_code);
      return l_origin;
   exception
      when no_data_found then
         raise_application_error(co_err_not_found, 'Theme ' || p_theme_code || ' does not exist.');
   end theme_origin;

   -- the explicit allowed list (ALL expanded to every active theme with both variants), separated by ','
   function allowed_list return varchar2 is
      l_value varchar2(4000 char) := upper(regexp_replace(
                                        ptl_config_pkg.get_text(p_param_code => co_param_allowed), '[[:space:]]', ''));
      l_list  varchar2(4000 char);
   begin
      if l_value is null or l_value = co_all then
         select listagg(t.theme_code, ',') within group (order by t.display_seq, t.theme_code)
           into l_list
           from ptl_theme t
          where t.is_active = co_yes
            and t.app_id is null
            and 2 = (select count(*) from ptl_theme_variant tv where tv.theme_code = t.theme_code);
         return l_list;
      end if;
      return l_value;
   end allowed_list;

   procedure set_theme_allowed(
      p_theme_code in ptl_theme.theme_code%type,
      p_is_allowed in varchar2
   ) is
      l_allowed varchar2(1 char) := yn(p_is_allowed);
      l_code    ptl_theme.theme_code%type := upper(p_theme_code);
      l_current varchar2(4000 char) := allowed_list;
      l_new     varchar2(4000 char);
      l_count   pls_integer;
   begin
      assert_admin;
      select count(*) into l_count from ptl_theme t
       where t.theme_code = l_code and t.is_active = co_yes and t.app_id is null;
      if l_count = 0 then
         refuse('Theme ' || l_code || ' does not exist or is retired.');
      end if;
      if l_allowed = co_no and l_code = upper(ptl_config_pkg.get_text(p_param_code => co_param_def_theme)) then
         refuse('The company default theme must stay available. Choose another default theme first.');
      end if;
      select listagg(t.theme_code, ',') within group (order by t.display_seq, t.theme_code)
        into l_new
        from ptl_theme t
       where t.is_active = co_yes
         and t.app_id is null
         and ((instr(',' || l_current || ',', ',' || t.theme_code || ',') > 0 and t.theme_code <> l_code)
              or (t.theme_code = l_code and l_allowed = co_yes));
      if l_new is null then
         refuse('At least one theme must stay available to users.');
      end if;
      write_param(co_param_allowed, l_new);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_theme_allowed', p_context => p_theme_code);
         raise;
   end set_theme_allowed;

   procedure set_company_theme(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_config_param.param_value%type
   ) is
   begin
      assert_admin;
      if ptl_theme_pkg.is_available(p_theme_code => upper(p_theme_code)) = co_no then
         refuse('The company default theme must be an active theme that users may choose.');
      end if;
      if upper(p_mode_code) not in (co_mode_light, co_mode_dark, co_mode_system) then
         refuse('Mode must be Light, Dark or System.');
      end if;
      write_param(co_param_def_theme, upper(p_theme_code));
      write_param(co_param_def_mode, upper(p_mode_code));
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_company_theme', p_context => p_theme_code);
         raise;
   end set_company_theme;

   procedure set_single_icon_colour(p_is_single in varchar2) is
   begin
      assert_admin;
      write_param(co_param_single_icon, yn(p_is_single));
   exception
      when e_not_admin or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_single_icon_colour');
         raise;
   end set_single_icon_colour;

   procedure copy_theme(
      p_source_code in ptl_theme.theme_code%type,
      p_theme_code  in ptl_theme.theme_code%type,
      p_theme_name  in ptl_theme.theme_name%type
   ) is
      l_source ptl_theme.theme_code%type := upper(p_source_code);
      l_code   ptl_theme.theme_code%type := upper(trim(p_theme_code));
      l_name   ptl_theme.theme_name%type := trim(p_theme_name);
      l_count  pls_integer;
      l_seq    ptl_theme.display_seq%type;
   begin
      assert_admin;
      if theme_origin(l_source) is null then
         refuse('Choose the theme to copy.');
      end if;
      if l_code is null or not regexp_like(l_code, co_theme_code_pattern) then
         refuse('Theme code: 2 to 50 capital letters, digits or _, starting with a letter.');
      end if;
      require_text(l_name, 'Theme name', 200);
      select count(*) into l_count from ptl_theme t where t.theme_code = l_code;
      if l_count > 0 then
         raise_application_error(co_err_duplicate, 'A theme with code ' || l_code || ' already exists.');
      end if;
      select count(*) into l_count from ptl_theme t where upper(t.theme_name) = upper(l_name);
      if l_count > 0 then
         raise_application_error(co_err_duplicate, 'A theme named ' || l_name || ' already exists.');
      end if;
      select coalesce(max(t.display_seq), 0) + co_seq_step into l_seq from ptl_theme t;
      insert into ptl_theme (theme_code, theme_name, theme_origin_code, is_active, display_seq, design_profile_code)
      select l_code, l_name, co_origin_client, co_yes, l_seq, t.design_profile_code
        from ptl_theme t
       where t.theme_code = l_source;
      insert into ptl_theme_variant (theme_code, mode_code, logo_plate_code)
      select l_code, tv.mode_code, tv.logo_plate_code
        from ptl_theme_variant tv
       where tv.theme_code = l_source;
      insert into ptl_theme_variant_token (theme_code, mode_code, token_code, token_value)
      select l_code, vt.mode_code, vt.token_code, vt.token_value
        from ptl_theme_variant_token vt
       where vt.theme_code = l_source;
      insert into ptl_theme_design_token (theme_code, mode_code, token_code, token_value)
      select l_code, dt.mode_code, dt.token_code, dt.token_value
        from ptl_theme_design_token dt
       where dt.theme_code = l_source;
      log_create('ptl_theme', l_code, 'copy of ' || l_source || ': ' || l_name);
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate then
         raise;
      when others then
         log_unexpected(p_routine => 'copy_theme', p_context => p_theme_code);
         raise;
   end copy_theme;

   procedure rename_theme(
      p_theme_code in ptl_theme.theme_code%type,
      p_theme_name in ptl_theme.theme_name%type
   ) is
      l_old   ptl_theme.theme_name%type;
      l_count pls_integer;
   begin
      assert_admin;
      if theme_origin(p_theme_code) = co_origin_core then
         raise_application_error(co_err_core_theme, 'A shipped theme cannot be changed. Copy it into a client theme.');
      end if;
      require_text(trim(p_theme_name), 'Theme name', 200);
      select count(*) into l_count
        from ptl_theme t
       where upper(t.theme_name) = upper(trim(p_theme_name))
         and t.theme_code <> upper(p_theme_code);
      if l_count > 0 then
         raise_application_error(co_err_duplicate, 'A theme named ' || trim(p_theme_name) || ' already exists.');
      end if;
      select t.theme_name into l_old from ptl_theme t where t.theme_code = upper(p_theme_code) for update;
      update ptl_theme t set t.theme_name = trim(p_theme_name) where t.theme_code = upper(p_theme_code);
      log_update('ptl_theme', upper(p_theme_code), 'theme_name', l_old, trim(p_theme_name));
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_core_theme then
         raise;
      when others then
         log_unexpected(p_routine => 'rename_theme', p_context => p_theme_code);
         raise;
   end rename_theme;

   procedure save_theme_tokens(
      p_theme_code  in ptl_theme.theme_code%type,
      p_mode_code   in ptl_theme_variant.mode_code%type,
      p_tokens_json in clob
   ) is
      l_code  ptl_theme.theme_code%type := upper(p_theme_code);
      l_mode  ptl_theme_variant.mode_code%type := upper(p_mode_code);
      l_obj   json_object_t;
      l_value varchar2(100 char);
   begin
      assert_admin;
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_theme_customizer) = co_no then
         refuse('The theme customizer is switched off (feature THEME_CUSTOMIZER).');
      end if;
      if theme_origin(l_code) = co_origin_core then
         raise_application_error(co_err_core_theme, 'A shipped theme cannot be changed. Copy it into a client theme.');
      end if;
      if l_mode not in (co_mode_light, co_mode_dark) then
         refuse('Mode must be Light or Dark.');
      end if;
      begin
         l_obj := json_object_t.parse(p_tokens_json);
      exception
         when others then
            refuse('The colours could not be read. Reload the page.');
      end;
      -- validate all first, then write
      for t in (select tt.token_code, tt.token_name from ptl_theme_token tt order by tt.display_seq) loop
         l_value := lower(l_obj.get_string(t.token_code));
         if l_value is null or not regexp_like(l_value, co_hex_pattern) then
            refuse(t.token_name || ': give a colour as #rrggbb.');
         end if;
      end loop;
      for t in (
         select vt.token_code, vt.token_value
           from ptl_theme_variant_token vt
          where vt.theme_code = l_code
            and vt.mode_code = l_mode
            for update
      ) loop
         l_value := lower(l_obj.get_string(t.token_code));
         if lower(t.token_value) <> l_value then
            update ptl_theme_variant_token vt
               set vt.token_value = l_value
             where vt.theme_code = l_code
               and vt.mode_code = l_mode
               and vt.token_code = t.token_code;
            log_update('ptl_theme_variant_token', l_code || '/' || l_mode || '/' || t.token_code, 'token_value',
                       t.token_value, l_value);
         end if;
      end loop;
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_core_theme then
         raise;
      when others then
         log_unexpected(p_routine => 'save_theme_tokens', p_context => p_theme_code || '/' || p_mode_code);
         raise;
   end save_theme_tokens;

   procedure save_design_tokens(
      p_theme_code  in ptl_theme.theme_code%type,
      p_mode_code   in ptl_theme_variant.mode_code%type,
      p_tokens_json in clob
   ) is
      l_code  ptl_theme.theme_code%type := upper(p_theme_code);
      l_mode  ptl_theme_variant.mode_code%type := upper(p_mode_code);
      l_obj   json_object_t;
      l_value ptl_theme_design_token.token_value%type;
   begin
      assert_admin;
      if ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_theme_customizer) = co_no then
         refuse('The theme customizer is switched off (feature THEME_CUSTOMIZER).');
      end if;
      if theme_origin(l_code) = co_origin_core then
         raise_application_error(co_err_core_theme, 'A shipped theme cannot be changed. Copy it into a client theme.');
      end if;
      if l_mode not in (co_mode_light, co_mode_dark) then
         refuse('Mode must be Light or Dark.');
      end if;
      begin
         l_obj := json_object_t.parse(coalesce(p_tokens_json, '{}'));
      exception
         when others then
            refuse('The design values could not be read. Reload the page.');
      end;
      -- validate all first, then write (only the tokens the theme has)
      for t in (
         select dt.token_code, dt.token_name, dt.value_type_code
           from ptl_theme_design_token tdt
           join ptl_design_token dt
             on dt.token_code = tdt.token_code
          where tdt.theme_code = l_code
            and tdt.mode_code = l_mode
          order by dt.display_seq
      ) loop
         l_value := trim(l_obj.get_string(t.token_code));
         if ptl_theme_pkg.is_valid_design_value(t.value_type_code, l_value) = co_no then
            refuse(t.token_name || ': not a valid ' || lower(t.value_type_code) || ' value.');
         end if;
      end loop;
      for t in (
         select tdt.token_code, tdt.token_value
           from ptl_theme_design_token tdt
          where tdt.theme_code = l_code
            and tdt.mode_code = l_mode
            for update
      ) loop
         l_value := trim(l_obj.get_string(t.token_code));
         if t.token_value <> l_value then
            update ptl_theme_design_token tdt
               set tdt.token_value = l_value
             where tdt.theme_code = l_code
               and tdt.mode_code = l_mode
               and tdt.token_code = t.token_code;
            log_update('ptl_theme_design_token', l_code || '/' || l_mode || '/' || t.token_code, 'token_value',
                       t.token_value, l_value);
         end if;
      end loop;
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_core_theme then
         raise;
      when others then
         log_unexpected(p_routine => 'save_design_tokens', p_context => p_theme_code || '/' || p_mode_code);
         raise;
   end save_design_tokens;

   function get_theme_tokens_json(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_theme_variant.mode_code%type
   ) return clob is
      l_obj json_object_t := json_object_t();
   begin
      for t in (
         select vt.token_code, vt.token_value
           from ptl_theme_variant_token vt
           join ptl_theme_token tt
             on tt.token_code = vt.token_code
          where vt.theme_code = upper(p_theme_code)
            and vt.mode_code = upper(p_mode_code)
          order by tt.display_seq
      ) loop
         l_obj.put(t.token_code, lower(t.token_value));
      end loop;
      return l_obj.to_clob;
   exception
      when others then
         log_unexpected(p_routine => 'get_theme_tokens_json', p_context => p_theme_code || '/' || p_mode_code);
         raise;
   end get_theme_tokens_json;

   procedure set_allowed_themes(p_theme_codes in varchar2) is
      l_list  varchar2(4000 char);
      l_def   ptl_theme.theme_code%type := upper(ptl_config_pkg.get_text(p_param_code => co_param_def_theme));
   begin
      assert_admin;
      select listagg(t.theme_code, ',') within group (order by t.display_seq, t.theme_code)
        into l_list
        from ptl_theme t
       where t.is_active = co_yes
         and t.app_id is null
         and instr(co_sep || upper(p_theme_codes) || co_sep, co_sep || t.theme_code || co_sep) > 0;
      if l_list is null then
         refuse('At least one theme must stay available to users.');
      end if;
      if instr(',' || l_list || ',', ',' || l_def || ',') = 0 then
         refuse('The company default theme must stay available. Choose another default theme first.');
      end if;
      write_param(co_param_allowed, l_list);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_allowed_themes');
         raise;
   end set_allowed_themes;

   procedure load_theme_items(
      p_theme_code  in ptl_theme.theme_code%type,
      p_mode_code   in ptl_theme_variant.mode_code%type,
      p_item_prefix in varchar2
   ) is
   begin
      for t in (
         select vt.token_code, lower(vt.token_value) as token_value
           from ptl_theme_variant_token vt
          where vt.theme_code = upper(p_theme_code)
            and vt.mode_code = upper(p_mode_code)
      ) loop
         apex_util.set_session_state(p_name => upper(p_item_prefix) || t.token_code, p_value => t.token_value);
      end loop;
      for t in (
         select tdt.token_code, tdt.token_value
           from ptl_theme_design_token tdt
          where tdt.theme_code = upper(p_theme_code)
            and tdt.mode_code = upper(p_mode_code)
      ) loop
         apex_util.set_session_state(p_name => upper(p_item_prefix) || co_design_item || t.token_code,
                                     p_value => t.token_value);
      end loop;
   exception
      when others then
         log_unexpected(p_routine => 'load_theme_items', p_context => p_theme_code || '/' || p_mode_code);
         raise;
   end load_theme_items;

   function tokens_json_from_items(p_item_prefix in varchar2) return clob is
      l_obj json_object_t := json_object_t();
   begin
      for t in (select tt.token_code from ptl_theme_token tt order by tt.display_seq) loop
         l_obj.put(t.token_code, lower(trim(v(upper(p_item_prefix) || t.token_code))));
      end loop;
      return l_obj.to_clob;
   exception
      when others then
         log_unexpected(p_routine => 'tokens_json_from_items');
         raise;
   end tokens_json_from_items;

   function design_json_from_items(p_item_prefix in varchar2) return clob is
      l_obj json_object_t := json_object_t();
   begin
      for t in (select dt.token_code from ptl_design_token dt order by dt.display_seq) loop
         l_obj.put(t.token_code, trim(v(upper(p_item_prefix) || co_design_item || t.token_code)));
      end loop;
      return l_obj.to_clob;
   exception
      when others then
         log_unexpected(p_routine => 'design_json_from_items');
         raise;
   end design_json_from_items;

   procedure render_theme_preview(p_item_prefix in varchar2) is
      l_map json_object_t := json_object_t();
   begin
      for t in (select tt.token_code, tt.css_variable from ptl_theme_token tt order by tt.display_seq) loop
         l_map.put(upper(p_item_prefix) || t.token_code, t.css_variable);
      end loop;
      htp.p('<div class="ptl-tc-preview" id="ptl-tc-preview" data-ptl-map="'
            || apex_escape.html_attribute(l_map.to_string) || '" aria-label="Preview of the colours">');
      htp.p('<div class="ptl-tc-hd"><span class="ptl-tc-mark">' || apex_escape.html(
               ptl_config_pkg.get_text(p_param_code => co_param_short)) || '</span><span>'
            || apex_escape.html(ptl_config_pkg.get_text(p_param_code => co_param_company)) || '</span></div>');
      htp.p('<div class="ptl-tc-body"><div class="ptl-tc-side"><span class="ptl-tc-nav">Menu entry</span>'
            || '<span class="ptl-tc-nav ptl-tc-on">Active entry</span></div><div class="ptl-tc-main">');
      htp.p('<div class="ptl-tc-card"><p class="ptl-tc-ink">Main text on a card</p><p class="ptl-tc-mute">Secondary '
            || 'text</p><p class="ptl-tc-acc">A link</p><p><span class="ptl-tc-btn">Primary</span> '
            || '<span class="ptl-tc-btn2">Secondary</span></p><p><span class="ptl-tc-ok">Approved</span> '
            || '<span class="ptl-tc-warn">Pending</span> <span class="ptl-tc-bad">Rejected</span></p>'
            || '<p class="ptl-tc-th">Table header</p><p class="ptl-tc-bar"><i></i></p></div>');
      htp.p('<div class="ptl-tc-hero"><small>Continue where you left off</small><b>Continue card</b></div>');
      htp.p('</div></div></div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_theme_preview');
         raise;
   end render_theme_preview;

   procedure render_brand_preview(p_logo_url in varchar2) is
      l_header varchar2(32767);
   begin
      l_header := ptl_portal_pkg.get_header_html(p_logo_url => p_logo_url, p_env_badge => co_no);
      -- the same header markup twice: ptl-admin.css forces light mode in the first box and dark mode in the second
      htp.p('<div class="ptl-bp-pair">');
      htp.p('<figure class="ptl-bp ptl-bp--light"><div class="ptl-brand-preview">' || l_header || '</div>'
            || '<figcaption>Light mode</figcaption></figure>');
      htp.p('<figure class="ptl-bp ptl-bp--dark"><div class="ptl-brand-preview">' || l_header || '</div>'
            || '<figcaption>Dark mode</figcaption></figure>');
      htp.p('</div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_brand_preview');
         raise;
   end render_brand_preview;

   procedure render_signin_preview(p_layout_code in varchar2) is
      l_current ptl_signin_layout.signin_layout_code%type := upper(substr(p_layout_code, 1, 30));
      l_brand   varchar2(32767) := ptl_portal_pkg.get_header_html(p_logo_url => null, p_env_badge => co_no);
      l_bg_url  varchar2(4000 char);
   begin
      if l_current is null then
         l_current := ptl_brand_pkg.get_signin_layout;
      end if;
      htp.p('<div class="ptl-slp" data-ptl-slp>');
      for r in (
         select sl.signin_layout_code, sl.layout_name, sl.description, sl.uses_background
           from ptl_signin_layout sl
          where sl.is_active = co_yes
          order by sl.display_seq
      ) loop
         -- the own picture of the layout (D-164), null when none is uploaded
         l_bg_url := ptl_brand_pkg.get_asset_url(ptl_brand_pkg.get_signin_bg_asset_code(r.signin_layout_code));
         -- a miniature of the layout (decorative shapes in the colours of the theme in effect), the real brand markup
         htp.p('<figure class="ptl-slp-item" data-ptl-layout="' || apex_escape.html_attribute(r.signin_layout_code)
               || '"' || case when r.signin_layout_code <> l_current then ' hidden' end || '>');
         htp.p('<div class="ptl-slp-frame ptl-slp--' || lower(replace(r.signin_layout_code, '_', '-'))
               || '" aria-hidden="true">');
         if r.uses_background = co_yes and l_bg_url is not null then
            htp.p('<img class="ptl-slp-bg" src="' || apex_escape.html_attribute(l_bg_url) || '" alt="">');
         end if;
         htp.p('<div class="ptl-slp-brand">' || l_brand || '<span class="ptl-slp-h"></span><span class="ptl-slp-t">'
               || '</span><span class="ptl-slp-pic"></span></div>');
         htp.p('<div class="ptl-slp-form"><span class="ptl-slp-title"></span><span class="ptl-slp-in"></span>'
               || '<span class="ptl-slp-in"></span><span class="ptl-slp-btn"></span></div>');
         htp.p('</div><figcaption><strong>' || apex_escape.html(r.layout_name) || '</strong> '
               || apex_escape.html(r.description)
               || case when r.uses_background = co_yes then
                          case when l_bg_url is null then ' No picture yet: the theme gradient is used.'
                               else ' Its own uploaded picture is used.' end end
               || '</figcaption></figure>');
      end loop;
      htp.p('</div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_signin_preview', p_context => p_layout_code);
         raise;
   end render_signin_preview;

   procedure render_app_logo_preview(p_app_code in ptl_app.app_code%type) is
      l_name ptl_app.app_name%type;
      l_icon ptl_app.icon_class%type;
      l_logo varchar2(32767);
   begin
      select max(a.app_name), max(a.icon_class)
        into l_name, l_icon
        from ptl_app a
       where a.app_code = upper(p_app_code);
      if l_name is null then
         htp.p('<p class="ptl-alp-empty">Save the application first; then its logo can be uploaded.</p>');
         return;
      end if;
      l_logo := ptl_brand_pkg.get_app_logo_html(p_app_code => p_app_code, p_alt => l_name);
      htp.p('<div class="ptl-alp">');
      for m in (select 'light' as mode_code, 'Light mode' as mode_label from dual
                union all
                select 'dark', 'Dark mode' from dual) loop
         htp.p('<figure class="ptl-alp-tile ptl-bp--' || m.mode_code || '"><span class="ptl-alp-box">'
               || coalesce(l_logo, '<span class="fa ' || apex_escape.html_attribute(
                                      case when regexp_like(l_icon, co_icon_pattern) then l_icon else 'fa-cube' end)
                                   || '" aria-hidden="true"></span>')
               || '</span><span class="ptl-alp-name">' || apex_escape.html(l_name) || '</span><figcaption>'
               || m.mode_label || case when l_logo is null then ' (no logo: the icon is shown)' end
               || '</figcaption></figure>');
      end loop;
      htp.p('</div>');
   exception
      when others then
         log_unexpected(p_routine => 'render_app_logo_preview', p_context => p_app_code);
         raise;
   end render_app_logo_preview;

   function get_tokens_css(p_tokens_json in clob) return clob is
      l_obj json_object_t;
      l_css clob := ':root {' || chr(10);
      l_val varchar2(100 char);
   begin
      l_obj := json_object_t.parse(coalesce(p_tokens_json, '{}'));
      for t in (select tt.token_code, tt.css_variable from ptl_theme_token tt order by tt.display_seq) loop
         l_val := lower(l_obj.get_string(t.token_code));
         if l_val is not null and regexp_like(l_val, co_hex_pattern) then
            l_css := l_css || '   ' || t.css_variable || ': ' || l_val || ';' || chr(10);
         end if;
      end loop;
      return l_css || '}';
   exception
      when others then
         log_unexpected(p_routine => 'get_tokens_css');
         raise;
   end get_tokens_css;

   function contrast_report(p_tokens_json in clob) return t_contrast pipelined is
      type t_pair is record (label varchar2(200 char), fg varchar2(50 char), bg varchar2(50 char), need number);
      type t_pairs is table of t_pair;
      l_pairs t_pairs := t_pairs();
      l_obj   json_object_t;
      l_row   r_contrast;
      procedure add(p_label in varchar2, p_fg in varchar2, p_bg in varchar2, p_need in number) is
      begin
         l_pairs.extend;
         l_pairs(l_pairs.count).label := p_label;
         l_pairs(l_pairs.count).fg := p_fg;
         l_pairs(l_pairs.count).bg := p_bg;
         l_pairs(l_pairs.count).need := p_need;
      end add;
   begin
      add('Header text on the header', 'HEADER_TEXT', 'HEADER_BG', co_text_ratio);
      add('Logo badge text on the badge', 'LOGO_BADGE_TEXT', 'LOGO_BADGE_BG', co_text_ratio);
      add('Primary button text', 'BUTTON_PRIMARY_TEXT', 'BUTTON_PRIMARY_BG', co_text_ratio);
      add('Secondary button text', 'BUTTON_SECONDARY_TEXT', 'BUTTON_SECONDARY_BG', co_text_ratio);
      add('Main text on cards', 'TEXT_MAIN', 'CARD_BG', co_text_ratio);
      add('Main text on the page', 'TEXT_MAIN', 'PAGE_BG', co_text_ratio);
      add('Main text on soft panels', 'TEXT_MAIN', 'SOFT_PANEL_BG', co_text_ratio);
      add('Main text on table headers', 'TEXT_MAIN', 'TABLE_HEADER_BG', co_text_ratio);
      add('Secondary text on cards', 'TEXT_SECONDARY', 'CARD_BG', co_text_ratio);
      add('Links on cards', 'LINK_ACTIVE', 'CARD_BG', co_text_ratio);
      add('Active item on its background', 'LINK_ACTIVE', 'SELECTED_BG', co_text_ratio);
      add('Menu text on the menu bar', 'MENU_TEXT', 'MENU_BG', co_text_ratio);
      add('Continue card text', 'CONTINUE_CARD_TEXT', 'CONTINUE_CARD_BG', co_text_ratio);
      add('Success colour on cards', 'STATUS_SUCCESS', 'CARD_BG', co_text_ratio);
      add('Warning colour on cards', 'STATUS_WARNING', 'CARD_BG', co_text_ratio);
      add('Error colour on cards', 'STATUS_ERROR', 'CARD_BG', co_text_ratio);
      add('Icons on cards', 'ICON', 'CARD_BG', co_icon_ratio);
      add('Charts and bars on cards', 'CHART_BAR', 'CARD_BG', co_icon_ratio);
      l_obj := json_object_t.parse(coalesce(p_tokens_json, '{}'));
      for i in 1 .. l_pairs.count loop
         l_row.pair_label := l_pairs(i).label;
         l_row.text_token := l_pairs(i).fg;
         l_row.back_token := l_pairs(i).bg;
         l_row.text_colour := lower(l_obj.get_string(l_pairs(i).fg));
         l_row.back_colour := lower(l_obj.get_string(l_pairs(i).bg));
         l_row.contrast_ratio := round(ptl_theme_pkg.contrast_ratio(l_row.text_colour, l_row.back_colour), 2);
         l_row.required_ratio := l_pairs(i).need;
         l_row.result_code := case when l_row.contrast_ratio >= l_pairs(i).need then co_pass else co_fail end;
         pipe row (l_row);
      end loop;
      return;
   exception
      when no_data_needed then
         raise;
      when others then
         log_unexpected(p_routine => 'contrast_report');
         raise;
   end contrast_report;

   -- ---------------------------------------------------------------- 5c applications
   procedure save_app(
      p_app_code        in ptl_app.app_code%type,
      p_app_name        in ptl_app.app_name%type,
      p_description     in ptl_app.description%type,
      p_app_group_name  in ptl_app.app_group_name%type,
      p_apex_app_alias  in ptl_app.apex_app_alias%type,
      p_home_page_alias in ptl_app.home_page_alias%type,
      p_icon_class      in ptl_app.icon_class%type,
      p_color_hex       in ptl_app.color_hex%type,
      p_display_seq     in ptl_app.display_seq%type,
      p_is_active       in ptl_app.is_active%type,
      p_row_version     in ptl_app.row_version%type
   ) is
      l_active varchar2(1 char) := yn(p_is_active);
      l_code  ptl_app.app_code%type := upper(trim(p_app_code));
      l_alias ptl_app.apex_app_alias%type := upper(trim(p_apex_app_alias));
      l_home  ptl_app.home_page_alias%type := upper(coalesce(trim(p_home_page_alias), 'HOME'));
      l_color ptl_app.color_hex%type := lower(trim(p_color_hex));
      l_old   ptl_app%rowtype;
      l_count pls_integer;
      l_key   varchar2(100 char);
   begin
      assert_admin;
      if l_code is null or not regexp_like(l_code, co_code_pattern) then
         refuse('Application code: capital letters, digits and _, starting with a letter, at most 30.');
      end if;
      l_key := l_code;
      require_text(trim(p_app_name), 'Application name', 200);
      if length(p_description) > 1000 then
         refuse('Description can have at most 1000 characters.');
      end if;
      if length(p_app_group_name) > 100 then
         refuse('Group can have at most 100 characters.');
      end if;
      if l_alias is null or not regexp_like(l_alias, co_alias_pattern) then
         refuse('APEX application alias: capital letters, digits, _ and -.');
      end if;
      if l_alias like co_core_alias_prefix || '%' then
         refuse('An alias starting with PTL- belongs to the core applications.');
      end if;
      if not regexp_like(l_home, co_alias_pattern) then
         refuse('Home page alias: capital letters, digits, _ and -.');
      end if;
      check_icon(trim(p_icon_class));
      if l_color is null or not regexp_like(l_color, co_hex_pattern) then
         refuse('Colour must be given as #rrggbb.');
      end if;
      if p_display_seq is null or p_display_seq < 0 or p_display_seq > 99999
         or p_display_seq <> trunc(p_display_seq)
      then
         refuse('Order must be a whole number from 0 to 99999.');
      end if;
      select count(*) into l_count
        from ptl_app a
       where a.apex_app_alias = l_alias
         and a.app_code <> l_code;
      if l_count > 0 then
         raise_application_error(co_err_duplicate, 'Another application already uses the alias ' || l_alias || '.');
      end if;
      if p_row_version is null then
         -- Phase 6 (D-177): a new application comes only from ptl_registry_pkg (Register application); this
         -- procedure changes the details of an existing one
         refuse('A new application is created with Register application. Here only an existing application can '
                || 'be changed.');
      end if;
      begin
         select a.app_name, a.description, a.app_group_name, a.apex_app_alias, a.home_page_alias, a.icon_class,
                a.color_hex, a.display_seq, a.is_active, a.row_version
           into l_old.app_name, l_old.description, l_old.app_group_name, l_old.apex_app_alias,
                l_old.home_page_alias, l_old.icon_class, l_old.color_hex, l_old.display_seq, l_old.is_active,
                l_old.row_version
           from ptl_app a where a.app_code = l_code for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Application ' || l_code || ' does not exist.');
      end;
      check_version(l_old.row_version, p_row_version, 'This application');
      update ptl_app a
         set a.app_name        = trim(p_app_name),
             a.description     = trim(p_description),
             a.app_group_name  = trim(p_app_group_name),
             a.apex_app_alias  = l_alias,
             a.home_page_alias = l_home,
             a.icon_class      = trim(p_icon_class),
             a.color_hex       = l_color,
             a.display_seq     = p_display_seq,
             a.is_active       = l_active
       where a.app_code = l_code;
      log_update('ptl_app', l_key, 'app_name', l_old.app_name, trim(p_app_name));
      log_update('ptl_app', l_key, 'description', l_old.description, trim(p_description));
      log_update('ptl_app', l_key, 'app_group_name', l_old.app_group_name, trim(p_app_group_name));
      log_update('ptl_app', l_key, 'apex_app_alias', l_old.apex_app_alias, l_alias);
      log_update('ptl_app', l_key, 'home_page_alias', l_old.home_page_alias, l_home);
      log_update('ptl_app', l_key, 'icon_class', l_old.icon_class, trim(p_icon_class));
      log_update('ptl_app', l_key, 'color_hex', l_old.color_hex, l_color);
      log_update('ptl_app', l_key, 'display_seq', to_char(l_old.display_seq), to_char(p_display_seq));
      log_update('ptl_app', l_key, 'is_active', l_old.is_active, l_active);
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_row_changed then
         raise;
      when others then
         log_unexpected(p_routine => 'save_app', p_context => p_app_code);
         raise;
   end save_app;

   -- ---------------------------------------------------------------- 5d menus
   procedure save_menu(
      p_app_code        in ptl_app.app_code%type,
      p_menu_code       in ptl_menu.menu_code%type,
      p_menu_name       in ptl_menu.menu_name%type,
      p_category_code   in ptl_menu.category_code%type,
      p_apex_page_alias in ptl_menu.apex_page_alias%type,
      p_icon_class      in ptl_menu.icon_class%type,
      p_display_seq     in ptl_menu.display_seq%type,
      p_is_active       in ptl_menu.is_active%type,
      p_row_version     in ptl_menu.row_version%type
   ) is
      l_active varchar2(1 char) := yn(p_is_active);
      l_app_id ptl_app.id%type;
      l_code   ptl_menu.menu_code%type := upper(trim(p_menu_code));
      l_page   ptl_menu.apex_page_alias%type := upper(trim(p_apex_page_alias));
      l_key    varchar2(200 char);
      l_old    ptl_menu%rowtype;
      l_count  pls_integer;
   begin
      assert_admin;
      l_app_id := app_id_of(p_app_code);
      if l_code is null or not regexp_like(l_code, '^[A-Z][A-Z0-9_]{0,59}$') then
         refuse('Menu code: capital letters, digits and _, starting with a letter, at most 60.');
      end if;
      l_key := upper(p_app_code) || '/' || l_code;
      require_text(trim(p_menu_name), 'Menu name', 200);
      select count(*) into l_count from ptl_menu_category c where c.category_code = p_category_code;
      if l_count = 0 then
         refuse('Choose a category.');
      end if;
      if l_page is null or not regexp_like(l_page, co_alias_pattern) then
         refuse('Page alias: capital letters, digits, _ and -. A page that does not exist yet opens Coming soon.');
      end if;
      check_icon(trim(p_icon_class));
      if p_display_seq is null or p_display_seq < 0 or p_display_seq > 99999
         or p_display_seq <> trunc(p_display_seq)
      then
         refuse('Order must be a whole number from 0 to 99999.');
      end if;
      if p_row_version is null then
         select count(*) into l_count from ptl_menu m where m.app_id = l_app_id and m.menu_code = l_code;
         if l_count > 0 then
            raise_application_error(co_err_duplicate, 'This application already has a menu ' || l_code || '.');
         end if;
         insert into ptl_menu (app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class, display_seq,
                               is_active)
         values (l_app_id, l_code, trim(p_menu_name), p_category_code, l_page, trim(p_icon_class), p_display_seq,
                 l_active);
         log_create('ptl_menu', l_key, trim(p_menu_name) || ' (' || l_page || ')');
         return;
      end if;
      begin
         select m.menu_name, m.category_code, m.apex_page_alias, m.icon_class, m.display_seq, m.is_active, m.row_version
           into l_old.menu_name, l_old.category_code, l_old.apex_page_alias, l_old.icon_class, l_old.display_seq,
                l_old.is_active, l_old.row_version
           from ptl_menu m where m.app_id = l_app_id and m.menu_code = l_code for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Menu ' || l_key || ' does not exist.');
      end;
      check_version(l_old.row_version, p_row_version, 'This menu');
      update ptl_menu m
         set m.menu_name       = trim(p_menu_name),
             m.category_code   = p_category_code,
             m.apex_page_alias = l_page,
             m.icon_class      = trim(p_icon_class),
             m.display_seq     = p_display_seq,
             m.is_active       = l_active
       where m.app_id = l_app_id
         and m.menu_code = l_code;
      log_update('ptl_menu', l_key, 'menu_name', l_old.menu_name, trim(p_menu_name));
      log_update('ptl_menu', l_key, 'category_code', l_old.category_code, p_category_code);
      log_update('ptl_menu', l_key, 'apex_page_alias', l_old.apex_page_alias, l_page);
      log_update('ptl_menu', l_key, 'icon_class', l_old.icon_class, trim(p_icon_class));
      log_update('ptl_menu', l_key, 'display_seq', to_char(l_old.display_seq), to_char(p_display_seq));
      log_update('ptl_menu', l_key, 'is_active', l_old.is_active, l_active);
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_row_changed then
         raise;
      when others then
         log_unexpected(p_routine => 'save_menu', p_context => p_app_code || '/' || p_menu_code);
         raise;
   end save_menu;

   function sync_preview(p_app_code in ptl_app.app_code%type) return t_sync pipelined is
      l_app_id ptl_app.id%type;
      l_alias  ptl_app.apex_app_alias%type;
      l_row    r_sync;
   begin
      -- no application chosen yet (the sync page before a choice): no rows
      if p_app_code is null then
         return;
      end if;
      l_app_id := app_id_of(p_app_code);
      select a.apex_app_alias into l_alias from ptl_app a where a.id = l_app_id;
      for r in (
         with pages as (
            select upper(p.page_alias) as page_alias,
                   min(p.page_name) as page_name
              from apex_application_pages p
              join apex_applications ap
                on ap.application_id = p.application_id
             where upper(ap.alias) = upper(l_alias)
               and p.page_alias is not null
               and p.page_id not in (0, co_home_page_id)
               and p.page_id < co_first_core_page
             group by upper(p.page_alias)
         ),
         menus as (
            select m.menu_code, m.menu_name, m.apex_page_alias, m.is_active
              from ptl_menu m
             where m.app_id = l_app_id
         )
         select case
                   when mn.menu_code is null then co_sync_new
                   when pg.page_alias is null then co_sync_removed
                   when mn.menu_name <> pg.page_name then co_sync_changed
                   else co_sync_same
                end as change_code,
                coalesce(pg.page_alias, mn.apex_page_alias) as page_alias,
                pg.page_name,
                mn.menu_code,
                mn.menu_name,
                mn.is_active
           from pages pg
           full outer join menus mn
             on mn.apex_page_alias = pg.page_alias
          where not (pg.page_alias is null and mn.is_active = co_no)
          order by 1, 2
      ) loop
         l_row.change_code := r.change_code;
         l_row.apex_page_alias := r.page_alias;
         l_row.page_name := r.page_name;
         l_row.menu_code := r.menu_code;
         l_row.menu_name := r.menu_name;
         l_row.is_active := r.is_active;
         pipe row (l_row);
      end loop;
      return;
   exception
      when no_data_needed then
         raise;
      when e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'sync_preview', p_context => p_app_code);
         raise;
   end sync_preview;

   function sync_apply(
      p_app_code      in ptl_app.app_code%type,
      p_page_aliases  in varchar2,
      p_category_code in ptl_menu.category_code%type
   ) return pls_integer is
      l_app_id  ptl_app.id%type;
      l_changed pls_integer := 0;
      l_count   pls_integer;
      l_code    ptl_menu.menu_code%type;
      l_seq     ptl_menu.display_seq%type;
      l_icon    ptl_menu_category.icon_class%type;
   begin
      assert_admin;
      l_app_id := app_id_of(p_app_code);
      if p_page_aliases is null then
         refuse('Select at least one row to apply.');
      end if;
      for s in (select x.* from table(sync_preview(p_app_code)) x) loop
         if list_has(p_page_aliases, s.apex_page_alias) then
            if s.change_code = co_sync_new then
               begin
                  select c.icon_class into l_icon from ptl_menu_category c where c.category_code = p_category_code;
               exception
                  when no_data_found then
                     refuse('Choose the category for new menus.');
               end;
               l_code := substr(regexp_replace(s.apex_page_alias, '[^A-Z0-9_]', '_'), 1, 60);
               if not regexp_like(l_code, '^[A-Z]') then
                  l_code := substr('M_' || l_code, 1, 60);
               end if;
               select count(*) into l_count from ptl_menu m where m.app_id = l_app_id and m.menu_code = l_code;
               if l_count > 0 then
                  refuse('A menu with code ' || l_code || ' already exists; add page ' || s.apex_page_alias
                         || ' by hand.');
               end if;
               select coalesce(max(m.display_seq), 0) + co_seq_step into l_seq
                 from ptl_menu m
                where m.app_id = l_app_id;
               insert into ptl_menu (app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class,
                                     display_seq, is_active)
               values (l_app_id, l_code, substr(s.page_name, 1, 200), p_category_code, s.apex_page_alias, l_icon,
                       l_seq, co_yes);
               log_create('ptl_menu', upper(p_app_code) || '/' || l_code, 'menu sync: ' || s.page_name);
               l_changed := l_changed + 1;
            elsif s.change_code = co_sync_changed then
               update ptl_menu m
                  set m.menu_name = substr(s.page_name, 1, 200)
                where m.app_id = l_app_id
                  and m.menu_code = s.menu_code;
               log_update('ptl_menu', upper(p_app_code) || '/' || s.menu_code, 'menu_name', s.menu_name, s.page_name);
               l_changed := l_changed + 1;
            elsif s.change_code = co_sync_removed then
               update ptl_menu m
                  set m.is_active = co_no
                where m.app_id = l_app_id
                  and m.menu_code = s.menu_code;
               log_update('ptl_menu', upper(p_app_code) || '/' || s.menu_code, 'is_active', s.is_active, co_no);
               l_changed := l_changed + 1;
            end if;
         end if;
      end loop;
      return l_changed;
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'sync_apply', p_context => p_app_code);
         raise;
   end sync_apply;

   -- ---------------------------------------------------------------- 5e categories
   procedure save_category(
      p_category_code in ptl_menu_category.category_code%type,
      p_category_name in ptl_menu_category.category_name%type,
      p_icon_class    in ptl_menu_category.icon_class%type,
      p_display_seq   in ptl_menu_category.display_seq%type,
      p_row_version   in ptl_menu_category.row_version%type
   ) is
      l_code  ptl_menu_category.category_code%type := upper(trim(p_category_code));
      l_old   ptl_menu_category%rowtype;
      l_count pls_integer;
   begin
      assert_admin;
      if l_code is null or not regexp_like(l_code, co_code_pattern) then
         refuse('Category code: capital letters, digits and _, starting with a letter, at most 30.');
      end if;
      require_text(trim(p_category_name), 'Category name', 100);
      check_icon(trim(p_icon_class));
      if p_display_seq is null or p_display_seq < 0 or p_display_seq > 99999
         or p_display_seq <> trunc(p_display_seq)
      then
         refuse('Order must be a whole number from 0 to 99999.');
      end if;
      if p_row_version is null then
         select count(*) into l_count from ptl_menu_category c where c.category_code = l_code;
         if l_count > 0 then
            raise_application_error(co_err_duplicate, 'A category with code ' || l_code || ' already exists.');
         end if;
         insert into ptl_menu_category (category_code, category_name, icon_class, display_seq)
         values (l_code, trim(p_category_name), trim(p_icon_class), p_display_seq);
         log_create('ptl_menu_category', l_code, trim(p_category_name));
         return;
      end if;
      begin
         select c.category_name, c.icon_class, c.display_seq, c.row_version
           into l_old.category_name, l_old.icon_class, l_old.display_seq, l_old.row_version
           from ptl_menu_category c where c.category_code = l_code for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Category ' || l_code || ' does not exist.');
      end;
      check_version(l_old.row_version, p_row_version, 'This category');
      update ptl_menu_category c
         set c.category_name = trim(p_category_name),
             c.icon_class    = trim(p_icon_class),
             c.display_seq   = p_display_seq
       where c.category_code = l_code;
      log_update('ptl_menu_category', l_code, 'category_name', l_old.category_name, trim(p_category_name));
      log_update('ptl_menu_category', l_code, 'icon_class', l_old.icon_class, trim(p_icon_class));
      log_update('ptl_menu_category', l_code, 'display_seq', to_char(l_old.display_seq), to_char(p_display_seq));
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_row_changed then
         raise;
      when others then
         log_unexpected(p_routine => 'save_category', p_context => p_category_code);
         raise;
   end save_category;

   procedure delete_category(p_category_code in ptl_menu_category.category_code%type) is
      l_name  ptl_menu_category.category_name%type;
      l_count pls_integer;
   begin
      assert_admin;
      select count(*) into l_count from ptl_menu m where m.category_code = upper(p_category_code);
      if l_count > 0 then
         raise_application_error(co_err_in_use, 'This category is used by ' || l_count
                                 || ' menu(s). Move them to another category first.');
      end if;
      begin
         select c.category_name into l_name
           from ptl_menu_category c
          where c.category_code = upper(p_category_code)
            for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Category ' || p_category_code || ' does not exist.');
      end;
      delete from ptl_menu_category c where c.category_code = upper(p_category_code);
      log_delete('ptl_menu_category', upper(p_category_code), l_name);
   exception
      when e_not_admin or e_in_use or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'delete_category', p_context => p_category_code);
         raise;
   end delete_category;

   -- ---------------------------------------------------------------- 5e roles
   procedure save_role(
      p_role_code   in ptl_role.role_code%type,
      p_role_name   in ptl_role.role_name%type,
      p_description in ptl_role.description%type,
      p_is_active   in ptl_role.is_active%type,
      p_row_version in ptl_role.row_version%type
   ) is
      l_active varchar2(1 char) := yn(p_is_active);
      l_code  ptl_role.role_code%type := upper(trim(p_role_code));
      l_old   ptl_role%rowtype;
      l_count pls_integer;
   begin
      assert_admin;
      if l_code is null or not regexp_like(l_code, '^[A-Z][A-Z0-9_]{0,59}$') then
         refuse('Role code: capital letters, digits and _, starting with a letter, at most 60.');
      end if;
      require_text(trim(p_role_name), 'Role name', 200);
      if length(p_description) > 1000 then
         refuse('Description can have at most 1000 characters.');
      end if;
      if l_code = co_role_admin and l_active = co_no then
         raise_application_error(co_err_last_admin, 'The role ERP_ADMIN cannot be deactivated.');
      end if;
      if p_row_version is null then
         select count(*) into l_count from ptl_role r where r.role_code = l_code;
         if l_count > 0 then
            raise_application_error(co_err_duplicate, 'A role with code ' || l_code || ' already exists.');
         end if;
         insert into ptl_role (role_code, role_name, description, is_active)
         values (l_code, trim(p_role_name), trim(p_description), l_active);
         log_create('ptl_role', l_code, trim(p_role_name));
         return;
      end if;
      begin
         select r.role_name, r.description, r.is_active, r.row_version
           into l_old.role_name, l_old.description, l_old.is_active, l_old.row_version
           from ptl_role r where r.role_code = l_code for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Role ' || l_code || ' does not exist.');
      end;
      check_version(l_old.row_version, p_row_version, 'This role');
      update ptl_role r
         set r.role_name   = trim(p_role_name),
             r.description = trim(p_description),
             r.is_active   = l_active
       where r.role_code = l_code;
      log_update('ptl_role', l_code, 'role_name', l_old.role_name, trim(p_role_name));
      log_update('ptl_role', l_code, 'description', l_old.description, trim(p_description));
      log_update('ptl_role', l_code, 'is_active', l_old.is_active, l_active);
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_row_changed or e_last_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'save_role', p_context => p_role_code);
         raise;
   end save_role;

   procedure set_role_apps(
      p_role_code in ptl_role.role_code%type,
      p_app_codes in varchar2
   ) is
      l_role_id ptl_role.id%type;
      l_code    ptl_role.role_code%type := upper(p_role_code);
      l_unknown varchar2(60 char);
   begin
      assert_admin;
      l_role_id := role_id_of(l_code);
      l_unknown := first_unknown_app(p_app_codes);
      if l_unknown is not null then
         refuse('Choose applications from the list only: ' || l_unknown || ' is not a registered application.');
      end if;
      for r in (
         select ra.id, a.app_code
           from ptl_role_app ra
           join ptl_app a
             on a.id = ra.app_id
          where ra.role_id = l_role_id
      ) loop
         if not list_has(upper(p_app_codes), r.app_code) then
            delete from ptl_role_app ra where ra.id = r.id;
            log_delete('ptl_role_app', l_code || '/' || r.app_code);
         end if;
      end loop;
      for a in (
         select a.id, a.app_code
           from ptl_app a
          where instr(co_sep || upper(p_app_codes) || co_sep, co_sep || a.app_code || co_sep) > 0
            and not exists (select 1 from ptl_role_app ra where ra.role_id = l_role_id and ra.app_id = a.id)
      ) loop
         insert into ptl_role_app (role_id, app_id) values (l_role_id, a.id);
         log_create('ptl_role_app', l_code || '/' || a.app_code);
      end loop;
   exception
      when e_not_admin or e_not_found or e_invalid_value then
         raise;
      when others then
         log_unexpected(p_routine => 'set_role_apps', p_context => p_role_code);
         raise;
   end set_role_apps;

   -- ---------------------------------------------------------------- 5e users
   procedure save_user(
      p_user_name   in ptl_user.user_name%type,
      p_full_name   in ptl_user.full_name%type,
      p_email       in ptl_user.email%type,
      p_designation in ptl_user.designation%type,
      p_unit_name   in ptl_user.unit_name%type,
      p_is_active   in ptl_user.is_active%type,
      p_row_version in ptl_user.row_version%type,
      p_is_demo     in ptl_user.is_demo%type default null
   ) is
      l_active varchar2(1 char) := yn(p_is_active);
      l_demo  ptl_user.is_demo%type := case when p_is_demo is not null then yn(p_is_demo) end;
      l_name  ptl_user.user_name%type := upper(trim(p_user_name));
      l_email ptl_user.email%type := lower(trim(p_email));
      l_old   ptl_user%rowtype;
      l_count pls_integer;
   begin
      assert_admin;
      if l_name is null or not regexp_like(l_name, co_user_pattern) then
         refuse('User name: 2 or more capital letters, digits, _ . @ or -.');
      end if;
      require_text(trim(p_full_name), 'Full name', 200);
      if l_email is not null and (length(l_email) > 320 or not regexp_like(l_email, co_email_pattern)) then
         refuse('E-mail address is not valid.');
      end if;
      if length(p_designation) > 200 or length(p_unit_name) > 200 then
         refuse('Designation and unit can have at most 200 characters.');
      end if;
      if p_row_version is null then
         select count(*) into l_count from ptl_user u where u.user_name = l_name;
         if l_count > 0 then
            raise_application_error(co_err_duplicate, 'A user ' || l_name || ' already exists.');
         end if;
         insert into ptl_user (user_name, full_name, email, designation, unit_name, is_active, is_demo)
         values (l_name, trim(p_full_name), l_email, trim(p_designation), trim(p_unit_name), l_active,
                 coalesce(l_demo, co_no));
         log_create('ptl_user', l_name, trim(p_full_name));
         return;
      end if;
      begin
         select u.full_name, u.email, u.designation, u.unit_name, u.is_active, u.row_version, u.is_demo
           into l_old.full_name, l_old.email, l_old.designation, l_old.unit_name, l_old.is_active, l_old.row_version,
                l_old.is_demo
           from ptl_user u where u.user_name = l_name for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'User ' || l_name || ' does not exist.');
      end;
      check_version(l_old.row_version, p_row_version, 'This user');
      if l_old.is_active = co_yes and l_active = co_no then
         protect_admin(l_name, 'deactivate');
      end if;
      l_demo := coalesce(l_demo, l_old.is_demo);
      if l_demo = co_yes and l_old.is_demo = co_no and ptl_env_pkg.is_prod = co_yes then
         protect_admin(l_name, 'block (demo user in PROD)');
      end if;
      update ptl_user u
         set u.full_name   = trim(p_full_name),
             u.email       = l_email,
             u.designation = trim(p_designation),
             u.unit_name   = trim(p_unit_name),
             u.is_active   = l_active,
             u.is_demo     = l_demo
       where u.user_name = l_name;
      log_update('ptl_user', l_name, 'full_name', l_old.full_name, trim(p_full_name));
      log_update('ptl_user', l_name, 'email', l_old.email, l_email);
      log_update('ptl_user', l_name, 'designation', l_old.designation, trim(p_designation));
      log_update('ptl_user', l_name, 'unit_name', l_old.unit_name, trim(p_unit_name));
      log_update('ptl_user', l_name, 'is_active', l_old.is_active, l_active);
      log_update('ptl_user', l_name, 'is_demo', l_old.is_demo, l_demo);
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_row_changed or e_last_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'save_user', p_context => p_user_name);
         raise;
   end save_user;

   -- ---------------------------------------------------------------- sign-in state of the users (Phase 10A, D-182)
   procedure render_user_status(p_user_name in ptl_user.user_name%type) is
      co_sep_html constant varchar2(20 char) := ' &middot; ';
   begin
      assert_admin;
      for r in (
         select v.status_code,
                v.status_text,
                v.failed_login_count,
                v.is_locked,
                v.locked_until,
                v.hash_format,
                v.is_demo_user,
                v.password_changed_at
           from ptl_admin_user_v v
          where v.user_name = upper(p_user_name)
      ) loop
         htp.p('<p class="ptl-note"><span class="ptl-badge ptl-badge--' || r.status_code || '">'
               || apex_escape.html(r.status_text) || '</span> '
               || case
                     when r.locked_until is not null then
                        'until ' || to_char(r.locked_until, 'YYYY-MM-DD HH24:MI') || co_sep_html
                     when r.is_locked = co_yes then 'until an administrator unlocks' || co_sep_html
                  end
               || 'Failed sign-ins: ' || r.failed_login_count
               || case when r.password_changed_at is not null then
                          co_sep_html || 'Password set ' || to_char(r.password_changed_at, 'YYYY-MM-DD') end
               || case when r.hash_format = 'OLD' then
                          co_sep_html || 'Password in the old format (renewed at the next sign-in)' end
               || case when r.is_demo_user = co_yes then co_sep_html || 'Demo user: no sign-in in PROD' end
               || '</p>');
      end loop;
   exception
      when e_not_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'render_user_status', p_context => p_user_name);
         raise;
   end render_user_status;

   procedure render_user_security is
      l_locked pls_integer;
      l_old    pls_integer;
      l_total  pls_integer;
      l_demo   pls_integer;
   begin
      assert_admin;
      select count(case when s.is_locked = 'Y' then 1 end),
             count(case when s.hash_format = 'OLD' then 1 end),
             count(case when s.hash_format <> 'NONE' then 1 end),
             count(case when s.is_demo_user = 'Y' then 1 end)
        into l_locked, l_old, l_total, l_demo
        from ptl_user_security_v s;
      htp.p('<p class="ptl-note"><span class="ptl-badge ptl-badge--'
            || case when l_locked > 0 then 'LOCKED' else 'ACTIVE' end || '">Locked: ' || l_locked || '</span> Passwords in the old format: ' || l_old || ' of ' || l_total
            || ' (each is renewed when its user signs in). Demo users: ' || l_demo
            || '. To unlock a user, open the user and press Unlock.</p>');
   exception
      when e_not_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'render_user_security');
         raise;
   end render_user_security;

   procedure set_user_roles(
      p_user_name  in ptl_user.user_name%type,
      p_role_codes in varchar2
   ) is
      l_user_id ptl_user.id%type;
      l_name    ptl_user.user_name%type := upper(p_user_name);
      l_unknown varchar2(60 char);
   begin
      assert_admin;
      l_user_id := user_id_of(l_name);
      l_unknown := first_unknown_role(p_role_codes);
      if l_unknown is not null then
         refuse('Choose roles from the list only: ' || l_unknown || ' is not a role.');
      end if;
      if not list_has(upper(p_role_codes), co_role_admin) and holds_admin(l_name) then
         protect_admin(l_name, 'take ERP_ADMIN away from');
      end if;
      for r in (
         select ur.id, ro.role_code
           from ptl_user_role ur
           join ptl_role ro
             on ro.id = ur.role_id
          where ur.user_id = l_user_id
      ) loop
         if not list_has(upper(p_role_codes), r.role_code) then
            delete from ptl_user_role ur where ur.id = r.id;
            log_delete('ptl_user_role', l_name || '/' || r.role_code);
         end if;
      end loop;
      for r in (
         select ro.id, ro.role_code
           from ptl_role ro
          where instr(co_sep || upper(p_role_codes) || co_sep, co_sep || ro.role_code || co_sep) > 0
            and not exists (select 1 from ptl_user_role ur where ur.user_id = l_user_id and ur.role_id = ro.id)
      ) loop
         insert into ptl_user_role (user_id, role_id) values (l_user_id, r.id);
         log_create('ptl_user_role', l_name || '/' || r.role_code);
      end loop;
   exception
      when e_not_admin or e_not_found or e_last_admin or e_invalid_value then
         raise;
      when others then
         log_unexpected(p_routine => 'set_user_roles', p_context => p_user_name);
         raise;
   end set_user_roles;

   procedure lock_user(p_user_name in ptl_user.user_name%type) is
      l_name   ptl_user.user_name%type := upper(p_user_name);
      l_locked ptl_user.is_locked%type;
   begin
      assert_admin;
      begin
         select u.is_locked into l_locked from ptl_user u where u.user_name = l_name for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'User ' || l_name || ' does not exist.');
      end;
      protect_admin(l_name, 'lock');
      -- locked_at null: no automatic unlock after SECURITY_LOCK_MINUTES (ptl_auth_pkg unlocks only a dated lock)
      update ptl_user u set u.is_locked = co_yes, u.locked_at = null where u.user_name = l_name;
      log_update('ptl_user', l_name, 'is_locked', l_locked, co_yes);
   exception
      when e_not_admin or e_not_found or e_last_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'lock_user', p_context => p_user_name);
         raise;
   end lock_user;

   procedure unlock_user(p_user_name in ptl_user.user_name%type) is
      l_name   ptl_user.user_name%type := upper(p_user_name);
      l_locked ptl_user.is_locked%type;
   begin
      assert_admin;
      begin
         select u.is_locked into l_locked from ptl_user u where u.user_name = l_name for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'User ' || l_name || ' does not exist.');
      end;
      ptl_auth_pkg.unlock_user(p_username => l_name);
      log_update('ptl_user', l_name, 'is_locked', l_locked, co_no);
   exception
      when e_not_admin or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'unlock_user', p_context => p_user_name);
         raise;
   end unlock_user;

   procedure reset_password(
      p_user_name    in ptl_user.user_name%type,
      p_new_password in varchar2,
      p_confirmation in varchar2
   ) is
      l_name ptl_user.user_name%type := upper(p_user_name);
      l_id   ptl_user.id%type;
   begin
      assert_admin;
      l_id := user_id_of(l_name);
      if p_new_password is null then
         refuse('Type the new password.');
      end if;
      if p_confirmation is null or p_new_password <> p_confirmation then
         refuse('The two passwords are not the same.');
      end if;
      -- the rules are checked by ptl_auth_pkg (its message is shown as it is); the user must change it at sign-in
      ptl_auth_pkg.set_password(p_username => l_name, p_new_password => p_new_password);
      log_update('ptl_user', l_name, 'password', null, co_password_marker);
   exception
      when e_not_admin or e_invalid_value or e_not_found or ptl_auth_pkg.e_password_rule_violated then
         raise;
      when others then
         log_unexpected(p_routine => 'reset_password', p_context => p_user_name);
         raise;
   end reset_password;

   -- ---------------------------------------------------------------- 5f parameters
   function check_param(
      p_param_code  in ptl_config_param.param_code%type,
      p_param_value in ptl_config_param.param_value%type
   ) return varchar2 is
      l_type  ptl_config_param.data_type%type;
      l_rule  ptl_config_param_rule%rowtype;
      l_found boolean := true;
      l_num   number;
      l_date  date;
   begin
      begin
         select cp.data_type into l_type from ptl_config_param cp where cp.param_code = upper(p_param_code);
      exception
         when no_data_found then
            return 'Parameter ' || p_param_code || ' does not exist.';
      end;
      if p_param_value is null then
         return 'A value is required.';
      end if;
      if length(p_param_value) > 4000 then
         return 'The value can have at most 4000 characters.';
      end if;
      if l_type = co_type_number then
         begin
            l_num := to_number(p_param_value);
         exception
            when value_error or invalid_number then
               return 'The value must be a number.';
         end;
      elsif l_type = co_type_date then
         begin
            l_date := to_date(p_param_value, co_date_format);
         exception
            when others then
               return 'The value must be a date as YYYY-MM-DD.';
         end;
      end if;
      begin
         select r.min_value, r.max_value, r.allowed_values, r.value_pattern, r.default_value, r.is_editable
           into l_rule.min_value, l_rule.max_value, l_rule.allowed_values, l_rule.value_pattern, l_rule.default_value,
                l_rule.is_editable
           from ptl_config_param_rule r where r.param_code = upper(p_param_code);
      exception
         when no_data_found then
            l_found := false;
      end;
      if l_found then
         if l_rule.min_value is not null and l_num < l_rule.min_value then
            return 'The value must be at least ' || l_rule.min_value || '.';
         end if;
         if l_rule.max_value is not null and l_num > l_rule.max_value then
            return 'The value must be at most ' || l_rule.max_value || '.';
         end if;
         if l_rule.allowed_values is not null
            and instr(',' || l_rule.allowed_values || ',', ',' || p_param_value || ',') = 0 then
            return 'Allowed values: ' || replace(l_rule.allowed_values, ',', ', ') || '.';
         end if;
         if l_rule.value_pattern is not null and not regexp_like(p_param_value, l_rule.value_pattern) then
            return 'The value does not have the required form (' || l_rule.value_pattern || ').';
         end if;
      end if;
      return null;
   exception
      when others then
         log_unexpected(p_routine => 'check_param', p_context => p_param_code);
         raise;
   end check_param;

   procedure set_param(
      p_param_code  in ptl_config_param.param_code%type,
      p_param_value in ptl_config_param.param_value%type
   ) is
      l_code     ptl_config_param.param_code%type := upper(p_param_code);
      l_reason   varchar2(4000 char);
      l_editable ptl_config_param_rule.is_editable%type;
   begin
      assert_admin;
      begin
         select r.is_editable into l_editable from ptl_config_param_rule r where r.param_code = l_code;
      exception
         when no_data_found then
            l_editable := co_yes;
      end;
      if l_editable = co_no then
         refuse('Parameter ' || l_code || ' is changed on its own screen or by an install tool.');
      end if;
      l_reason := check_param(l_code, p_param_value);
      if l_reason is not null then
         refuse(l_code || ': ' || l_reason);
      end if;
      write_param(l_code, p_param_value);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_param', p_context => p_param_code);
         raise;
   end set_param;

   procedure restore_param_default(p_param_code in ptl_config_param.param_code%type) is
      l_default ptl_config_param_rule.default_value%type;
   begin
      assert_admin;
      begin
         select r.default_value into l_default from ptl_config_param_rule r where r.param_code = upper(p_param_code);
      exception
         when no_data_found then
            l_default := null;
      end;
      if l_default is null then
         refuse('Parameter ' || p_param_code || ' has no core default.');
      end if;
      set_param(p_param_code, l_default);
   exception
      when e_not_admin or e_invalid_value or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'restore_param_default', p_context => p_param_code);
         raise;
   end restore_param_default;

   procedure set_feature(
      p_feature_code in ptl_feature.feature_code%type,
      p_is_enabled   in ptl_feature.is_enabled%type
   ) is
      l_enabled varchar2(1 char) := yn(p_is_enabled);
      l_old ptl_feature.is_enabled%type;
   begin
      assert_admin;
      begin
         select f.is_enabled into l_old from ptl_feature f where f.feature_code = upper(p_feature_code) for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Feature ' || p_feature_code || ' does not exist.');
      end;
      if l_old <> l_enabled then
         ptl_feature_pkg.set_enabled(p_feature_code => upper(p_feature_code), p_is_enabled => l_enabled);
         log_update('ptl_feature', upper(p_feature_code), 'is_enabled', l_old, l_enabled);
      end if;
   exception
      when e_not_admin or e_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_feature', p_context => p_feature_code);
         raise;
   end set_feature;

   -- ---------------------------------------------------------------- 5f hooks
   procedure save_hook(
      p_hook_point_code in ptl_hook.hook_point_code%type,
      p_procedure_name  in ptl_hook.procedure_name%type,
      p_run_seq         in ptl_hook.run_seq%type,
      p_is_enabled      in ptl_hook.is_enabled%type,
      p_on_error_code   in ptl_hook.on_error_code%type,
      p_row_version     in ptl_hook.row_version%type
   ) is
      l_enabled varchar2(1 char) := yn(p_is_enabled);
      l_point  ptl_hook.hook_point_code%type := upper(p_hook_point_code);
      l_proc   ptl_hook.procedure_name%type := lower(trim(p_procedure_name));
      l_key    varchar2(300 char) := upper(p_hook_point_code) || '/' || lower(trim(p_procedure_name));
      l_onerr  ptl_hook.on_error_code%type := upper(coalesce(p_on_error_code, ptl_hook_pkg.co_on_error_continue));
      l_old    ptl_hook%rowtype;
      l_count  pls_integer;
      l_reason varchar2(4000 char);
   begin
      assert_admin;
      select count(*) into l_count from ptl_hook_point hp where hp.hook_point_code = l_point;
      if l_count = 0 then
         refuse('Choose a hook point.');
      end if;
      if l_proc is null then
         refuse('Give the procedure as package.procedure.');
      end if;
      if l_onerr not in (ptl_hook_pkg.co_on_error_continue, ptl_hook_pkg.co_on_error_deny)
         or (l_onerr = ptl_hook_pkg.co_on_error_deny and l_point <> ptl_hook_pkg.co_point_post_auth) then
         refuse('On error: Continue, or Deny sign-in (only for the point After sign-in).');
      end if;
      if p_run_seq is null or p_run_seq < 0 or p_run_seq > 99999 or p_run_seq <> trunc(p_run_seq) then
         refuse('Order must be a whole number from 0 to 99999.');
      end if;
      if l_enabled = co_yes then
         l_reason := ptl_hook_pkg.validate_procedure(l_proc);
         if l_reason is not null then
            refuse('The hook cannot be enabled: ' || l_reason);
         end if;
      end if;
      if p_row_version is null then
         select count(*) into l_count from ptl_hook h where h.hook_point_code = l_point and h.procedure_name = l_proc;
         if l_count > 0 then
            raise_application_error(co_err_duplicate, 'This hook is already registered for this point.');
         end if;
         insert into ptl_hook (hook_point_code, procedure_name, run_seq, is_enabled, on_error_code)
         values (l_point, l_proc, p_run_seq, l_enabled, l_onerr);
         log_create('ptl_hook', l_key, 'enabled ' || l_enabled);
         return;
      end if;
      begin
         select h.run_seq, h.is_enabled, h.on_error_code, h.row_version
           into l_old.run_seq, l_old.is_enabled, l_old.on_error_code, l_old.row_version
           from ptl_hook h where h.hook_point_code = l_point and h.procedure_name = l_proc for update;
      exception
         when no_data_found then
            raise_application_error(co_err_not_found, 'Hook ' || l_key || ' does not exist.');
      end;
      check_version(l_old.row_version, p_row_version, 'This hook');
      update ptl_hook h
         set h.run_seq       = p_run_seq,
             h.is_enabled    = l_enabled,
             h.on_error_code = l_onerr,
             h.failure_count = case when l_enabled = co_yes and l_old.is_enabled = co_no then 0
                                    else h.failure_count end
       where h.hook_point_code = l_point
         and h.procedure_name = l_proc;
      log_update('ptl_hook', l_key, 'run_seq', to_char(l_old.run_seq), to_char(p_run_seq));
      log_update('ptl_hook', l_key, 'is_enabled', l_old.is_enabled, l_enabled);
      log_update('ptl_hook', l_key, 'on_error_code', l_old.on_error_code, l_onerr);
   exception
      when e_not_admin or e_invalid_value or e_not_found or e_duplicate or e_row_changed then
         raise;
      when others then
         log_unexpected(p_routine => 'save_hook', p_context => p_procedure_name);
         raise;
   end save_hook;

   function test_hook(
      p_hook_point_code in ptl_hook.hook_point_code%type,
      p_procedure_name  in ptl_hook.procedure_name%type
   ) return varchar2 is
   begin
      assert_admin;
      return ptl_hook_pkg.test_call(p_hook_point_code => upper(p_hook_point_code),
                                    p_procedure_name  => p_procedure_name);
   exception
      when e_not_admin then
         raise;
      when others then
         log_unexpected(p_routine => 'test_hook', p_context => p_procedure_name);
         raise;
   end test_hook;

end ptl_admin_pkg;
/

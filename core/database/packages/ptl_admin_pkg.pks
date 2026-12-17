create or replace package ptl_admin_pkg is
   -- =================================================================================================
   -- ptl_admin_pkg - the API of the Admin Console PTL-ADMIN (module-v1 STEP 5, D-148 to D-152).
   -- Rules of every procedure:
   --   - the signed-in portal user (ptl_session_pkg) must hold ERP_ADMIN (assert_admin), else -20601;
   --   - every value is validated here (the pages only call this package); a refused value raises -206xx with a
   --     message for the administrator (shown by ptl_error_pkg as it is);
   --   - every change is written to ptl_change_log (ptl_change_pkg), one row per changed column;
   --   - optimistic locking: p_row_version must equal the stored row_version, else -20605 (someone else changed it);
   --   - nothing that history needs is deleted: applications, menus, roles and users are deactivated;
   --   - the last active administrator can never lose ERP_ADMIN, be deactivated or be locked;
   --   - passwords are never returned, logged or written to the change log;
   --   - no commit (APEX commits the page request).
   -- =================================================================================================
   co_err_not_admin        constant pls_integer := -20601;
   co_err_invalid_value    constant pls_integer := -20602;
   co_err_not_found        constant pls_integer := -20603;
   co_err_duplicate        constant pls_integer := -20604;
   co_err_row_changed      constant pls_integer := -20605;
   co_err_last_admin       constant pls_integer := -20606;
   co_err_core_theme       constant pls_integer := -20607;
   co_err_in_use           constant pls_integer := -20608;

   e_not_admin exception;
   pragma exception_init(e_not_admin, -20601);
   e_invalid_value exception;
   pragma exception_init(e_invalid_value, -20602);
   e_not_found exception;
   pragma exception_init(e_not_found, -20603);
   e_duplicate exception;
   pragma exception_init(e_duplicate, -20604);
   e_row_changed exception;
   pragma exception_init(e_row_changed, -20605);
   e_last_admin exception;
   pragma exception_init(e_last_admin, -20606);
   e_core_theme exception;
   pragma exception_init(e_core_theme, -20607);
   e_in_use exception;
   pragma exception_init(e_in_use, -20608);

   co_origin_core   constant ptl_theme.theme_origin_code%type := 'CORE';
   co_origin_client constant ptl_theme.theme_origin_code%type := 'CLIENT';

   -- 'Y' when the signed-in portal user may use the Admin Console (authorization scheme of PTL-ADMIN)
   function is_console_user return varchar2;

   -- raises -20601 unless the signed-in portal user holds ERP_ADMIN
   procedure assert_admin;

   -- ---------------------------------------------------------------- 5a branding
   procedure save_branding(
      p_company_name  in ptl_config_param.param_value%type,
      p_short_name    in ptl_config_param.param_value%type,
      p_show_on_plate in ptl_brand_asset.show_on_plate%type
   );

   -- p_upload_name: the name of the uploaded file in apex_application_temp_files (File Browse item value)
   procedure save_logo_upload(p_upload_name in varchar2);

   -- the checks of save_logo_upload without saving (used by the tests): null when the file is accepted
   function check_logo(
      p_file_name in varchar2,
      p_mime_type in varchar2,
      p_content   in blob
   ) return varchar2;

   procedure remove_logo;

   -- module-v2b: the brand slots HEADER_LOGO, HEADER_LOGO_DARK (logo rules: PNG, SVG, JPG, WebP up to
   -- LOGO_MAX_SIZE_KB) and, since Phase A (D-164), the picture slot of each sign-in layout SIGNIN_BG_<layout code>
   -- (PNG, JPG, WebP up to SIGNIN_BG_MAX_SIZE_KB, never SVG). The real type is read from the content; the size in
   -- pixels is stored for the page (no layout shift).
   procedure save_brand_upload(
      p_asset_code  in ptl_brand_asset.asset_code%type,
      p_upload_name in varchar2
   );
   procedure remove_brand_asset(p_asset_code in ptl_brand_asset.asset_code%type);

   -- the checks of a sign-in background picture without saving (used by the tests): null when it is accepted
   function check_background(
      p_file_name in varchar2,
      p_mime_type in varchar2,
      p_content   in blob
   ) return varchar2;

   -- module-v2b: layout of the sign-in page of every application (an active code of ptl_signin_layout)
   procedure set_signin_layout(p_layout_code in ptl_signin_layout.signin_layout_code%type);

   -- Phase A (D-164): the own background picture of one sign-in layout (upload or replace, remove); the checks of
   -- save_brand_upload; every change in the change log
   procedure save_signin_background(
      p_layout_code in ptl_signin_layout.signin_layout_code%type,
      p_upload_name in varchar2
   );
   procedure remove_signin_background(p_layout_code in ptl_signin_layout.signin_layout_code%type);

   -- module-v2b: logo of an application, variant LIGHT or DARK (the logo rules; DARK only when LIGHT exists);
   -- removing LIGHT removes DARK too
   procedure save_app_logo_upload(
      p_app_code     in ptl_app_logo.app_code%type,
      p_variant_code in ptl_app_logo.variant_code%type,
      p_upload_name  in varchar2
   );
   procedure remove_app_logo(
      p_app_code     in ptl_app_logo.app_code%type,
      p_variant_code in ptl_app_logo.variant_code%type
   );

   -- ---------------------------------------------------------------- 5b themes
   procedure set_theme_allowed(
      p_theme_code in ptl_theme.theme_code%type,
      p_is_allowed in varchar2
   );

   procedure set_company_theme(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_config_param.param_value%type
   );

   procedure set_single_icon_colour(p_is_single in varchar2);

   -- copies both variants and all tokens of a theme (shipped or client) into a new client theme; a premium theme keeps
   -- its design profile and its design tokens (module-v2), so the copy can change for example the accent
   procedure copy_theme(
      p_source_code in ptl_theme.theme_code%type,
      p_theme_code  in ptl_theme.theme_code%type,
      p_theme_name  in ptl_theme.theme_name%type
   );

   procedure rename_theme(
      p_theme_code in ptl_theme.theme_code%type,
      p_theme_name in ptl_theme.theme_name%type
   );

   -- p_tokens_json: {"HEADER_BG":"#rrggbb", ...} with all 26 tokens; client themes only
   procedure save_theme_tokens(
      p_theme_code  in ptl_theme.theme_code%type,
      p_mode_code   in ptl_theme_variant.mode_code%type,
      p_tokens_json in clob
   );

   -- module-v2: p_tokens_json {"ACCENT_START":"<colour>", "RADIUS_PANEL":"22px", ...} with the design tokens of a client
   -- theme that has a design profile; every value is checked by its type (ptl_theme_pkg.is_valid_design_value). A theme
   -- without design tokens: nothing to do.
   procedure save_design_tokens(
      p_theme_code  in ptl_theme.theme_code%type,
      p_mode_code   in ptl_theme_variant.mode_code%type,
      p_tokens_json in clob
   );

   -- the 26 tokens of a variant as JSON {"HEADER_BG":"#rrggbb", ...} (presets, Reset, Cancel)
   function get_theme_tokens_json(
      p_theme_code in ptl_theme.theme_code%type,
      p_mode_code  in ptl_theme_variant.mode_code%type
   ) return clob;

   -- the allowed themes at once: theme codes separated by ':' (checkbox group value)
   procedure set_allowed_themes(p_theme_codes in varchar2);

   -- page helpers of the customizer: the 26 colour items are named <p_item_prefix><TOKEN_CODE>,
   -- for example P21_HEADER_BG; the design token items (module-v2) <p_item_prefix>D_<TOKEN_CODE>, for example
   -- P21_D_ACCENT_START (loaded only for a theme with design tokens)
   procedure load_theme_items(
      p_theme_code  in ptl_theme.theme_code%type,
      p_mode_code   in ptl_theme_variant.mode_code%type,
      p_item_prefix in varchar2
   );
   function tokens_json_from_items(p_item_prefix in varchar2) return clob;
   function design_json_from_items(p_item_prefix in varchar2) return clob;

   -- live preview markup (header, card, buttons, status, menu) whose colours ptl-admin.js sets from the colour items;
   -- data-ptl-map holds item name -> CSS variable
   procedure render_theme_preview(p_item_prefix in varchar2);

   -- header preview of the branding page: the real header markup of every page, once on a light and once on a dark
   -- header (module-v2b: the dark logo, or the light logo on the white plate)
   procedure render_brand_preview(p_logo_url in varchar2);

   -- module-v2b: the five sign-in layouts as miniatures in the colours of the theme in effect; p_layout_code is shown,
   -- ptl-admin.js shows the one of the chosen radio button at once (live preview)
   procedure render_signin_preview(p_layout_code in varchar2);

   -- module-v2b: the logo of an application on a light and a dark tile, or its icon when it has no logo
   procedure render_app_logo_preview(p_app_code in ptl_app.app_code%type);

   -- Copy CSS: the variables of the given token values (JSON as above) as a :root block
   function get_tokens_css(p_tokens_json in clob) return clob;

   -- contrast check of the listed token pairs for the given token values (JSON as above)
   type r_contrast is record (
      pair_label     varchar2(200 char),
      text_token     varchar2(50 char),
      text_colour    varchar2(7 char),
      back_token     varchar2(50 char),
      back_colour    varchar2(7 char),
      contrast_ratio number,
      required_ratio number,
      result_code    varchar2(4 char)
   );
   type t_contrast is table of r_contrast;
   function contrast_report(p_tokens_json in clob) return t_contrast pipelined;

   -- ---------------------------------------------------------------- 5c applications
   -- changes the details of an existing application; p_row_version null (create) is refused since Phase 6: a new
   -- application comes only from ptl_registry_pkg (D-177)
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
   );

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
   );

   -- menu sync from the APEX application of p_app_code: one row per page or menu with change NEW (a page with an
   -- alias and no menu), CHANGED (menu name differs from the page name), REMOVED (an active menu whose page is not in
   -- the application), SAME. Core pages (0, 1 and 9000 or more) are left out.
   type r_sync is record (
      change_code     varchar2(10 char),
      apex_page_alias varchar2(255 char),
      page_name       varchar2(255 char),
      menu_code       varchar2(60 char),
      menu_name       varchar2(200 char),
      is_active       varchar2(1 char)
   );
   type t_sync is table of r_sync;
   function sync_preview(p_app_code in ptl_app.app_code%type) return t_sync pipelined;

   -- applies the chosen rows of the preview (page aliases separated by ':'): NEW inserts a menu in p_category_code,
   -- CHANGED takes the page name, REMOVED deactivates the menu (never deletes). Returns the number of changed menus.
   function sync_apply(
      p_app_code      in ptl_app.app_code%type,
      p_page_aliases  in varchar2,
      p_category_code in ptl_menu.category_code%type
   ) return pls_integer;

   -- ---------------------------------------------------------------- 5e categories, roles, users
   procedure save_category(
      p_category_code in ptl_menu_category.category_code%type,
      p_category_name in ptl_menu_category.category_name%type,
      p_icon_class    in ptl_menu_category.icon_class%type,
      p_display_seq   in ptl_menu_category.display_seq%type,
      p_row_version   in ptl_menu_category.row_version%type
   );

   -- only a category that no menu uses
   procedure delete_category(p_category_code in ptl_menu_category.category_code%type);

   procedure save_role(
      p_role_code   in ptl_role.role_code%type,
      p_role_name   in ptl_role.role_name%type,
      p_description in ptl_role.description%type,
      p_is_active   in ptl_role.is_active%type,
      p_row_version in ptl_role.row_version%type
   );

   -- the applications the role grants, as application codes separated by ':' (shuttle value)
   procedure set_role_apps(
      p_role_code in ptl_role.role_code%type,
      p_app_codes in varchar2
   );

   procedure save_user(
      p_user_name   in ptl_user.user_name%type,
      p_full_name   in ptl_user.full_name%type,
      p_email       in ptl_user.email%type,
      p_designation in ptl_user.designation%type,
      p_unit_name   in ptl_user.unit_name%type,
      p_is_active   in ptl_user.is_active%type,
      p_row_version in ptl_user.row_version%type,
      p_is_demo     in ptl_user.is_demo%type default null   -- Phase 10A (D-182); null = leave as it is
   );

   -- status line of one user (escaped markup, route R3, D-063): badge, failed sign-ins, end of the lock, password
   -- format, demo user (Phase 10A, D-182)
   procedure render_user_status(p_user_name in ptl_user.user_name%type);

   -- note above the users: how many are locked, on the old password format, demo users (Phase 10A, D-182)
   procedure render_user_security;

   -- the roles of the user, as role codes separated by ':' (shuttle value)
   procedure set_user_roles(
      p_user_name  in ptl_user.user_name%type,
      p_role_codes in varchar2
   );

   -- an administrator lock stays until an administrator unlocks (locked_at null: no automatic unlock)
   procedure lock_user(p_user_name in ptl_user.user_name%type);
   procedure unlock_user(p_user_name in ptl_user.user_name%type);

   -- sets a new password typed twice by the administrator; the user must change it at the next sign-in
   procedure reset_password(
      p_user_name    in ptl_user.user_name%type,
      p_new_password in varchar2,
      p_confirmation in varchar2
   );

   -- ---------------------------------------------------------------- 5f parameters, switches, hooks
   procedure set_param(
      p_param_code  in ptl_config_param.param_code%type,
      p_param_value in ptl_config_param.param_value%type
   );

   -- null when the value is valid for the parameter, else the reason
   function check_param(
      p_param_code  in ptl_config_param.param_code%type,
      p_param_value in ptl_config_param.param_value%type
   ) return varchar2;

   procedure restore_param_default(p_param_code in ptl_config_param.param_code%type);

   procedure set_feature(
      p_feature_code in ptl_feature.feature_code%type,
      p_is_enabled   in ptl_feature.is_enabled%type
   );

   -- p_row_version null = register
   procedure save_hook(
      p_hook_point_code in ptl_hook.hook_point_code%type,
      p_procedure_name  in ptl_hook.procedure_name%type,
      p_run_seq         in ptl_hook.run_seq%type,
      p_is_enabled      in ptl_hook.is_enabled%type,
      p_on_error_code   in ptl_hook.on_error_code%type,
      p_row_version     in ptl_hook.row_version%type
   );

   -- runs one hook once with a test context (inside a savepoint that is rolled back); returns a message for the
   -- administrator: the result JSON or the error
   function test_hook(
      p_hook_point_code in ptl_hook.hook_point_code%type,
      p_procedure_name  in ptl_hook.procedure_name%type
   ) return varchar2;
end ptl_admin_pkg;
/

create or replace package ptl_brand_pkg is
   -- =================================================================================================
   -- ptl_brand_pkg - logos and the sign-in page (module-v2b, D-160 to D-163): the read side.
   --   - the company logo (HEADER_LOGO, optional HEADER_LOGO_DARK) and the logo of each application (ptl_app_logo,
   --     LIGHT and optional DARK) as escaped <img> markup with the url of the master application process PTL_ASSET;
   --   - the sign-in layout in effect (parameter SIGNIN_LAYOUT_CODE, checked against ptl_signin_layout) and its
   --     background picture (SIGNIN_BACKGROUND);
   --   - serve_asset writes a file to the http response with its checked Content-Type, nosniff, a sandbox CSP and a
   --     cache rule bound to the version in the url (a new upload changes the url, so it shows at once);
   --   - read_image_size and detect_mime_type are used by ptl_admin_pkg when a file is uploaded.
   -- Uploads, validation and removal are in ptl_admin_pkg (Admin Console). Nothing here commits.
   -- =================================================================================================
   co_asset_logo      constant ptl_brand_asset.asset_code%type := 'HEADER_LOGO';
   co_asset_logo_dark constant ptl_brand_asset.asset_code%type := 'HEADER_LOGO_DARK';
   co_asset_signin_bg constant ptl_brand_asset.asset_code%type := 'SIGNIN_BACKGROUND';
   co_variant_light   constant ptl_app_logo.variant_code%type := 'LIGHT';
   co_variant_dark    constant ptl_app_logo.variant_code%type := 'DARK';
   co_layout_default  constant ptl_signin_layout.signin_layout_code%type := 'SPLIT';

   co_mime_png  constant varchar2(30 char) := 'image/png';
   co_mime_jpeg constant varchar2(30 char) := 'image/jpeg';
   co_mime_webp constant varchar2(30 char) := 'image/webp';
   co_mime_svg  constant varchar2(30 char) := 'image/svg+xml';

   -- the code of the sign-in layout in effect: the parameter SIGNIN_LAYOUT_CODE when it names an active layout,
   -- otherwise SPLIT (the sign-in page as before module-v2b)
   function get_signin_layout return varchar2;

   -- 'Y' when the layout shows the background picture (ptl_signin_layout.uses_background)
   function layout_uses_background(p_layout_code in varchar2) return varchar2;

   -- url of a brand asset file (HEADER_LOGO, HEADER_LOGO_DARK, SIGNIN_BACKGROUND) with its version; null when the slot
   -- has no file or when there is no APEX session
   function get_asset_url(p_asset_code in ptl_brand_asset.asset_code%type) return varchar2;

   -- url of an application logo with its version; null when there is none or no APEX session
   function get_app_logo_url(
      p_app_code     in ptl_app_logo.app_code%type,
      p_variant_code in ptl_app_logo.variant_code%type default co_variant_light
   ) return varchar2;

   -- markup of the company logo: <img class="ptl-brand-logo ptl-logo-l ..."> and, when a dark logo exists, a second
   -- <img class="ptl-brand-logo ptl-logo-d"> (ptl-ut.css shows the one of the mode in effect; without a dark logo the
   -- light logo gets a white plate in dark mode). p_alt is escaped here. Null when no logo is uploaded.
   function get_company_logo_html(p_alt in varchar2) return varchar2;

   -- markup of an application logo, the same rules, with the css class p_class (for example ptl-app-logo s);
   -- p_alt null = decorative (alt="" when the name is written next to it, WCAG H2). Null when the application has
   -- no logo: the caller shows the icon as before.
   function get_app_logo_html(
      p_app_code in ptl_app_logo.app_code%type,
      p_alt      in varchar2,
      p_class    in varchar2 default null
   ) return varchar2;

   -- markup of the background picture of the sign-in page for the given layout (decorative, alt=""), null when the
   -- layout uses none or no picture is uploaded
   function get_signin_background_html(p_layout_code in varchar2) return varchar2;

   -- JSON {"light":"<url>","dark":"<url>|null"} of an application logo for the scripts of the portal and the
   -- application menu; null when the application has no logo
   function get_app_logo_json(p_app_code in ptl_app_logo.app_code%type) return varchar2;

   -- the real type of a file from its first bytes (PNG, JPEG, WebP) or its text (SVG): one of the co_mime_ values,
   -- null when the content is none of them
   function detect_mime_type(p_content in blob) return varchar2;

   -- the size in pixels of a PNG, JPEG, WebP or SVG picture; null values when it cannot be read
   procedure read_image_size(
      p_mime_type in varchar2,
      p_content   in blob,
      o_width     out number,
      o_height    out number
   );

   -- Ajax entry point of the master application process PTL_ASSET (GET, also on the public sign-in page):
   -- x01 = kind.code.variant.version (friendly urls pass only x01): kind B brand asset or A application logo, code
   -- asset code or application code, variant LIGHT/DARK (A only, else empty), version the row_version. An unknown, empty or not allowed file answers 404. Never raises for a missing file.
   procedure serve_asset;
end ptl_brand_pkg;
/

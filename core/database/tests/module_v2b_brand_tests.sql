-- ====================================================================================================
-- module_v2b_brand_tests.sql - tests of the sign-in layouts and logos (module-v2b, BR-01 to BR-20): ptl_brand_pkg and
-- the module-v2b part of ptl_admin_pkg. Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @module_v2b_brand_tests.sql < /dev/null
-- Needs two temporary users (ZZBRT_ADMIN with ERP_ADMIN, ZZBRT_USER without a role) and an APEX session of the Admin
-- Console (apex_session.create_session commits, so the users are committed first). Everything the tests write after
-- the sign-in is rolled back BEFORE apex_session.detach (detach commits); BR-20 proves that no brand or parameter row
-- changed. The users are removed at the end, also after an error.
-- Row-count rule: run inside tools/test/counts.sh snapshot / compare. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off

declare
   co_admin constant ptl_user.user_name%type := 'ZZBRT_ADMIN';
   co_user  constant ptl_user.user_name%type := 'ZZBRT_USER';
   co_app   constant ptl_app.app_code%type := 'ZZBRT_APP';

   l_app_id  number;
   l_raised  pls_integer;
   l_n       pls_integer;
   l_w       number;
   l_h       number;
   l_ok      boolean;
   l_text    varchar2(32767);
   l_png     blob;
   l_jpeg    blob;
   l_webp_x  blob;
   l_webp_l  blob;
   l_webp_8  blob;
   l_svg     blob;
   l_big     blob;
   l_bg_ok   blob;
   l_bg_big  blob;
   type t_list is table of varchar2(4000 char);
   l_bad_svg t_list;
   l_before  varchar2(4000 char);
   l_after   varchar2(4000 char);

   -- row versions of the rows the tests change (they must be equal before and after)
   function versions return varchar2 is
      l_v varchar2(4000 char);
   begin
      select listagg(ba.asset_code || ':' || ba.row_version, ',') within group (order by ba.asset_code)
        into l_v
        from ptl_brand_asset ba;
      select l_v || ',' || listagg(cp.param_code || ':' || cp.row_version, ',') within group (order by cp.param_code)
        into l_v
        from ptl_config_param cp
       where cp.param_code like 'SIGNIN%';
      return l_v;
   end versions;


   procedure report(
      p_test_id     in varchar2,
      p_passed      in boolean,
      p_description in varchar2
   ) is
   begin
      dbms_output.put_line(
         p_test_id || '  ' || case when coalesce(p_passed, false) then 'PASS' else 'FAIL' end || '  ' || p_description
      );
   end report;

   procedure clean_up is
   begin
      delete from ptl_change_log l
       where l.business_key like 'ZZBRT%'
          or l.changed_by like 'ZZBRT%';
      delete from ptl_app_logo al where al.app_code like 'ZZBRT%';
      delete from ptl_app a where a.app_code like 'ZZBRT%';
      delete from ptl_user_role ur
       where ur.user_id in (select u.id from ptl_user u where u.user_name like 'ZZBRT%');
      delete from ptl_activity_log l where l.user_id in (select u.id from ptl_user u where u.user_name like 'ZZBRT%');
      delete from ptl_user u where u.user_name like 'ZZBRT%';
      commit;
   end clean_up;

   function bin(p_hex in varchar2, p_pad in pls_integer default 64) return blob is
      l_blob blob;
   begin
      dbms_lob.createtemporary(l_blob, true);
      dbms_lob.append(l_blob, hextoraw(p_hex));
      if p_pad > 0 then
         dbms_lob.append(l_blob, utl_raw.copies(hextoraw('00'), p_pad));
      end if;
      return l_blob;
   end bin;

   function txt(p_text in varchar2) return blob is
      l_blob blob;
   begin
      dbms_lob.createtemporary(l_blob, true);
      dbms_lob.append(l_blob, utl_raw.cast_to_raw(p_text));
      return l_blob;
   end txt;

   -- a PNG header followed by p_kb kilobytes of zero bytes
   function big_png(p_kb in pls_integer) return blob is
      l_blob blob := bin('89504E470D0A1A0A0000000D49484452000000780000002808060000', 0);
   begin
      for i in 1 .. p_kb loop
         dbms_lob.append(l_blob, utl_raw.copies(hextoraw('00'), 1024));
      end loop;
      return l_blob;
   end big_png;
begin
   clean_up;
   l_before := versions;
   select a.application_id
     into l_app_id
     from apex_applications a
    where a.alias = 'PTL-ADMIN'
      and a.owner = sys_context('USERENV', 'CURRENT_SCHEMA');

   -- test pictures: PNG 120x40, JPEG 300x100 (APP0 then SOF0), WebP VP8X 640x480, VP8L 200x50, VP8 320x160, SVG 240x80
   l_png    := bin('89504E470D0A1A0A0000000D49484452000000780000002808060000');
   l_jpeg   := bin('FFD8FFE000104A46494600010100000100010000FFC00011080064012C03012200021101031101');
   l_webp_x := bin('52494646240000005745425056503858' || '0A000000000000007F0200DF0100');
   l_webp_l := bin('5249464624000000574542505650384C' || '0A0000002FC7400C00');
   l_webp_8 := bin('52494646240000005745425056503820' || '0A0000000000009D012A4001A000');
   l_svg    := txt('<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg" '
                   || 'xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 240 80"><defs><g id="a"><rect '
                   || 'width="240" height="80" fill="red" style="opacity:.9"/></g></defs><use href="#a"/>'
                   || '<use xlink:href="#a"/></svg>');

   -- BR-01: the real type comes from the content
   report('BR-01', ptl_brand_pkg.detect_mime_type(l_png) = 'image/png'
                   and ptl_brand_pkg.detect_mime_type(l_jpeg) = 'image/jpeg'
                   and ptl_brand_pkg.detect_mime_type(l_webp_x) = 'image/webp'
                   and ptl_brand_pkg.detect_mime_type(l_svg) = 'image/svg+xml'
                   and ptl_brand_pkg.detect_mime_type(txt('<html><body>not a picture</body></html>')) is null
                   and ptl_brand_pkg.detect_mime_type(bin('47494638396101000100', 8)) is null,
          'detect_mime_type: PNG, JPEG, WebP and SVG by content; HTML and GIF are none of them');

   -- BR-02: picture sizes
   ptl_brand_pkg.read_image_size('image/png', l_png, l_w, l_h);
   l_ok := l_w = 120 and l_h = 40;
   ptl_brand_pkg.read_image_size('image/jpeg', l_jpeg, l_w, l_h);
   l_ok := l_ok and l_w = 300 and l_h = 100;
   ptl_brand_pkg.read_image_size('image/webp', l_webp_x, l_w, l_h);
   l_ok := l_ok and l_w = 640 and l_h = 480;
   ptl_brand_pkg.read_image_size('image/webp', l_webp_l, l_w, l_h);
   l_ok := l_ok and l_w = 200 and l_h = 50;
   ptl_brand_pkg.read_image_size('image/webp', l_webp_8, l_w, l_h);
   l_ok := l_ok and l_w = 320 and l_h = 160;
   ptl_brand_pkg.read_image_size('image/svg+xml', l_svg, l_w, l_h);
   l_ok := l_ok and l_w = 240 and l_h = 80;
   report('BR-02', l_ok, 'read_image_size: PNG 120x40, JPEG 300x100, WebP VP8X/VP8L/VP8, SVG viewBox 240x80');

   -- BR-03: every allowed logo type is accepted
   report('BR-03', ptl_admin_pkg.check_logo('logo.png', 'image/png', l_png) is null
                   and ptl_admin_pkg.check_logo('logo.JPG', 'image/jpeg', l_jpeg) is null
                   and ptl_admin_pkg.check_logo('logo.jpeg', 'image/jpg', l_jpeg) is null
                   and ptl_admin_pkg.check_logo('logo.webp', 'image/webp', l_webp_x) is null
                   and ptl_admin_pkg.check_logo('logo.svg', 'image/svg+xml', l_svg) is null,
          'logo: PNG, JPG, WebP and a plain SVG with local references are accepted');

   -- BR-04: size limits (logo 500 KB, background 1024 KB)
   l_big := big_png(501);
   l_bg_ok := big_png(900);
   l_bg_big := big_png(1025);
   report('BR-04', ptl_admin_pkg.check_logo('logo.png', 'image/png', l_big) like '%larger than 500 KB%'
                   and ptl_admin_pkg.check_background('bg.png', 'image/png', l_bg_ok) is null
                   and ptl_admin_pkg.check_background('bg.png', 'image/png', l_bg_big) like '%larger than 1024 KB%'
                   and ptl_admin_pkg.check_logo('logo.png', 'image/png', empty_blob()) = 'The file is empty.',
          'size: a logo over 500 KB and a background over 1 MB are refused, 900 KB background accepted, empty refused');

   -- BR-05: a fake extension or a false type is refused (magic bytes, not the name)
   report('BR-05', ptl_admin_pkg.check_logo('logo.jpg', 'image/jpeg', l_png) like '%extension does not match%'
                   and ptl_admin_pkg.check_logo('page.png', 'image/png', txt('<html><script>x()</script></html>'))
                       like '%not a PNG, SVG, JPG or WebP picture%'
                   and ptl_admin_pkg.check_logo('logo.png', 'image/png', l_svg) like '%extension does not match%'
                   and ptl_admin_pkg.check_logo('logo.svg', 'image/svg+xml', l_png) like '%extension does not match%'
                   and ptl_admin_pkg.check_logo('logo.png', 'image/jpeg', l_png) like '%type does not match%'
                   and ptl_admin_pkg.check_logo('logo.gif', 'image/gif', bin('47494638396101000100', 8)) is not null,
          'fake extension: PNG named .jpg, HTML named .png, SVG named .png, PNG named .svg, false type, GIF refused');

   -- BR-06: malicious SVG is refused
   l_bad_svg := t_list(
      '<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><foreignObject><div>x</div></foreignObject></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg" onload="alert(1)"></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><rect ONCLICK = "x()"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><rect/onmouseover="x()"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><image href="https://example.org/a.png"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><use xlink:href="other.svg#a"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><image href="data:image/png;base64,AAAA"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><rect style="fill:url(data:x)"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><rect fill="url(http://example.org/p.svg#g)"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><a href="javascript:alert(1)"><rect/></a></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><style>@import "x.css";</style></svg>',
      '<?xml-stylesheet href="x.css"?><svg xmlns="http://www.w3.org/2000/svg"></svg>',
      '<!DOCTYPE svg [<!ENTITY a "b">]><svg xmlns="http://www.w3.org/2000/svg"></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><a><set attributeName="href" to="#x"/></a></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><iframe src="x"/></svg>',
      '<svg xmlns="http://www.w3.org/2000/svg"><embed src="x"/></svg>'
   );
   l_n := 0;
   for i in 1 .. l_bad_svg.count loop
      if ptl_admin_pkg.check_logo('logo.svg', 'image/svg+xml', txt(l_bad_svg(i))) is null then
         l_n := l_n + 1;
         dbms_output.put_line('   accepted by mistake: ' || substr(l_bad_svg(i), 1, 120));
      end if;
   end loop;
   report('BR-06', l_n = 0, 'malicious SVG refused: ' || l_bad_svg.count || ' cases (script, foreignObject, on*, '
                            || 'external and relative href, data urls, url(), javascript:, @import, xml-stylesheet, '
                            || 'doctype and entity, href animation, iframe, embed)');

   -- BR-07: the background is never SVG, GIF or WebP disguised
   report('BR-07', ptl_admin_pkg.check_background('bg.svg', 'image/svg+xml', l_svg) like 'Only PNG, JPG or WebP%'
                   and ptl_admin_pkg.check_background('bg.webp', 'image/webp', l_webp_x) is null
                   and ptl_admin_pkg.check_background('bg.jpg', 'image/jpeg', l_jpeg) is null,
          'background: SVG refused, WebP and JPG accepted');

   -- BR-08: the layouts are core reference data; the default keeps the old sign-in page
   select count(*) into l_n from ptl_signin_layout sl where sl.is_active = 'Y'
      and sl.signin_layout_code in ('SPLIT', 'CENTERED_CARD', 'HERO', 'SIDE_PANEL', 'MINIMAL_CORPORATE');
   report('BR-08', l_n = 5 and ptl_brand_pkg.co_layout_default = 'SPLIT'
                   and ptl_brand_pkg.layout_uses_background('HERO') = 'Y'
                   and ptl_brand_pkg.layout_uses_background('SIDE_PANEL') = 'Y'
                   and ptl_brand_pkg.layout_uses_background('SPLIT') = 'N'
                   and ptl_brand_pkg.layout_uses_background('NOPE') = 'N',
          'five active layouts; only HERO and SIDE_PANEL use the picture; default SPLIT');

   insert into ptl_user (user_name, full_name) values (co_admin, 'Temporary administrator');
   insert into ptl_user (user_name, full_name) values (co_user, 'Temporary user');
   insert into ptl_user_role (user_id, role_id)
   select u.id, r.id
     from ptl_user u
    cross join ptl_role r
    where u.user_name = co_admin
      and r.role_code = ptl_portal_pkg.co_role_admin;
   commit;

   -- BR-09: a user without ERP_ADMIN can not change the layout or a logo
   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => co_user);
   l_raised := 0;
   begin
      ptl_admin_pkg.set_signin_layout('HERO');
   exception
      when ptl_admin_pkg.e_not_admin then
         l_raised := l_raised + 1;
   end;
   begin
      ptl_admin_pkg.remove_brand_asset('HEADER_LOGO_DARK');
   exception
      when ptl_admin_pkg.e_not_admin then
         l_raised := l_raised + 1;
   end;
   begin
      ptl_admin_pkg.save_app_logo_upload('FIN', 'LIGHT', 'x');
   exception
      when ptl_admin_pkg.e_not_admin then
         l_raised := l_raised + 1;
   end;
   report('BR-09', l_raised = 3, 'set_signin_layout, remove_brand_asset and save_app_logo_upload need ERP_ADMIN');
   apex_session.detach;

   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => co_admin);

   -- BR-10: the administrator sets a layout: parameter, change log, layout in effect
   ptl_admin_pkg.set_signin_layout('hero');
   select count(*) into l_n from ptl_change_log l
    where l.table_name = 'ptl_config_param' and l.business_key = 'SIGNIN_LAYOUT_CODE' and l.new_value = 'HERO'
      and l.changed_by = co_admin;
   report('BR-10', ptl_config_pkg.get_text('SIGNIN_LAYOUT_CODE') = 'HERO' and ptl_brand_pkg.get_signin_layout = 'HERO'
                   and l_n = 1,
          'set_signin_layout: value HERO saved, layout in effect HERO, one change log row');

   -- BR-11: an unknown layout is refused
   l_raised := 0;
   begin
      ptl_admin_pkg.set_signin_layout('NOT_A_LAYOUT');
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   report('BR-11', l_raised = 1 and ptl_brand_pkg.get_signin_layout = 'HERO',
          'an unknown layout is refused (-20602) and the layout stays');

   -- BR-12: a retired or wrong stored value falls back to SPLIT (the page never breaks)
   update ptl_config_param cp set cp.param_value = 'BROKEN' where cp.param_code = 'SIGNIN_LAYOUT_CODE';
   ptl_config_pkg.refresh_cache;
   report('BR-12', ptl_brand_pkg.get_signin_layout = 'SPLIT', 'a value that names no active layout gives SPLIT');

   -- BR-13: the sign-in panel names the layout; the picture only for HERO and SIDE_PANEL and only with a file
   update ptl_config_param cp set cp.param_value = 'SIDE_PANEL' where cp.param_code = 'SIGNIN_LAYOUT_CODE';
   update ptl_brand_asset ba set ba.content = l_bg_ok, ba.mime_type = 'image/png', ba.file_name = 'bg.png',
          ba.image_width = 120, ba.image_height = 40
    where ba.asset_code = 'SIGNIN_BACKGROUND';
   ptl_config_pkg.refresh_cache;
   l_text := utl_i18n.unescape_reference(
                 dbms_lob.substr(ptl_portal_ui_pkg.get_login_brand_html(p_brand_html => 'B', p_subtitle => 'S'), 32000, 1));
   l_ok := instr(l_text, 'class="lgb ptl-sl ptl-sl--side-panel" data-ptl-signin="SIDE_PANEL"') > 0
           and instr(l_text, '<img class="lgbg"') > 0 and instr(l_text, 'alt=""') > 0
           and instr(l_text, 'x01=B.SIGNIN_BACKGROUND..') > 0 and instr(l_text, 'width="120" height="40"') > 0;
   update ptl_config_param cp set cp.param_value = 'MINIMAL_CORPORATE' where cp.param_code = 'SIGNIN_LAYOUT_CODE';
   ptl_config_pkg.refresh_cache;
   l_text := utl_i18n.unescape_reference(
                 dbms_lob.substr(ptl_portal_ui_pkg.get_login_brand_html(p_brand_html => 'B', p_subtitle => 'S'), 32000, 1));
   report('BR-13', l_ok and instr(l_text, 'ptl-sl--minimal-corporate') > 0 and instr(l_text, 'lgbg') = 0,
          'sign-in panel: layout class, decorative picture with size for SIDE_PANEL, no picture for MINIMAL_CORPORATE');

   -- BR-14: the company logo: light and dark pictures with versioned urls, white plate without a dark logo
   update ptl_brand_asset ba set ba.content = l_png, ba.mime_type = 'image/png', ba.file_name = 'l.png',
          ba.image_width = 120, ba.image_height = 40
    where ba.asset_code = 'HEADER_LOGO';
   l_text := utl_i18n.unescape_reference(ptl_brand_pkg.get_company_logo_html(p_alt => 'Company <&>'));
   l_ok := instr(ptl_brand_pkg.get_company_logo_html(p_alt => 'Company <&>'), '<&>') = 0
           and instr(l_text, 'ptl-logo-l ptl-plate-d') > 0 and instr(l_text, 'ptl-logo-d') = 0
           and instr(l_text, 'alt="Company <&>"') > 0 and instr(l_text, 'x01=B.HEADER_LOGO..') > 0;
   update ptl_brand_asset ba set ba.content = l_svg, ba.mime_type = 'image/svg+xml', ba.file_name = 'd.svg'
    where ba.asset_code = 'HEADER_LOGO_DARK';
   l_text := utl_i18n.unescape_reference(ptl_brand_pkg.get_company_logo_html(p_alt => 'Company'));
   report('BR-14', l_ok and instr(l_text, 'ptl-logo-l ptl-has-d') > 0 and instr(l_text, 'ptl-logo-d"') > 0
                   and instr(l_text, 'loading="lazy"') > 0 and instr(l_text, 'x01=B.HEADER_LOGO_DARK..') > 0,
          'company logo: escaped alt, versioned url, white plate without a dark logo, dark picture when uploaded');

   -- BR-15: removing the dark logo and the background logs and clears the slot
   ptl_admin_pkg.remove_brand_asset('HEADER_LOGO_DARK');
   ptl_admin_pkg.remove_brand_asset('SIGNIN_BACKGROUND');
   select count(*) into l_n from ptl_change_log l
    where l.table_name = 'ptl_brand_asset' and l.business_key in ('HEADER_LOGO_DARK', 'SIGNIN_BACKGROUND')
      and l.changed_by = co_admin;
   report('BR-15', l_n = 2 and ptl_brand_pkg.get_asset_url('HEADER_LOGO_DARK') is null
                   and ptl_brand_pkg.get_asset_url('SIGNIN_BACKGROUND') is null
                   and instr(ptl_brand_pkg.get_company_logo_html('C'), 'ptl-plate-d') > 0,
          'remove: two change log rows, slots empty, the light logo falls back to the white plate');

   -- BR-16: removing the company logo gives the short-name badge in the header
   ptl_admin_pkg.remove_logo;
   l_text := ptl_portal_pkg.get_header_html(p_logo_url => null);
   report('BR-16', ptl_brand_pkg.get_company_logo_html('C') is null and instr(l_text, 'ptl-brand-badge') > 0
                   and instr(l_text, '<img') = 0,
          'remove logo: no picture, the header shows the short-name badge');

   -- BR-17: an application logo replaces the icon; without one nothing is returned (the icon stays)
   -- Phase 6 (D-177): a ptl_app row is created only through ptl_registry_pkg (trigger ptl_app_entry_bi)
   l_app_id := ptl_registry_pkg.add_repo_app(
      p_app_code        => co_app,
      p_app_name        => 'ZZ test app',
      p_apex_app_alias  => 'ZZBRT-APP',
      p_icon_class      => 'fa-cube',
      p_color_hex       => '#000000',
      p_display_seq     => 999,
      p_home_page_alias => 'HOME',
      p_is_active       => 'N'
   );
   l_ok := ptl_brand_pkg.get_app_logo_html(co_app, null) is null and ptl_brand_pkg.get_app_logo_json(co_app) is null;
   insert into ptl_app_logo (app_code, variant_code, file_name, mime_type, content, image_width, image_height)
   values (co_app, 'LIGHT', 'a.png', 'image/png', l_png, 120, 40);
   l_text := utl_i18n.unescape_reference(ptl_brand_pkg.get_app_logo_html(co_app, null, 'i s'));
   l_ok := l_ok and instr(l_text, 'class="ptl-app-logo i s ptl-logo-l ptl-plate-d"') > 0 and instr(l_text, 'alt=""') > 0
           and instr(l_text, 'x01=A.ZZBRT_APP.LIGHT.') > 0;
   insert into ptl_app_logo (app_code, variant_code, file_name, mime_type, content)
   values (co_app, 'DARK', 'a.svg', 'image/svg+xml', l_svg);
   l_text := utl_i18n.unescape_reference(ptl_brand_pkg.get_app_logo_html(co_app, 'ZZ test app'));
   report('BR-17', l_ok and instr(l_text, 'ptl-has-d') > 0 and instr(l_text, '.DARK.') > 0
                   and instr(l_text, 'alt="ZZ test app"') > 0
                   and json_value(ptl_brand_pkg.get_app_logo_json(co_app), '$.dark') like '%.DARK.%',
          'application logo: none -> icon; light picture (decorative alt); dark picture and JSON urls');

   -- BR-18: a dark logo needs the light logo; removing the light logo removes both, with change log rows
   ptl_admin_pkg.remove_app_logo(co_app, 'LIGHT');
   select count(*) into l_n from ptl_change_log l
    where l.table_name = 'ptl_app_logo' and l.business_key like co_app || '/%' and l.action_code = 'DELETE';
   l_raised := 0;
   begin
      ptl_admin_pkg.save_app_logo_upload(co_app, 'DARK', 'no-such-upload');
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   select count(*) into l_w from ptl_app_logo al where al.app_code = co_app;
   report('BR-18', l_n = 2 and l_w = 0 and l_raised = 1,
          'remove light logo: both variants deleted with two change log rows; a dark logo alone is refused');

   -- BR-19: wrong variant and unknown application are refused
   l_raised := 0;
   begin
      ptl_admin_pkg.remove_app_logo(co_app, 'PINK');
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := l_raised + 1;
   end;
   begin
      ptl_admin_pkg.remove_app_logo('ZZBRT_NONE', 'LIGHT');
   exception
      when ptl_admin_pkg.e_not_found then
         l_raised := l_raised + 1;
   end;
   report('BR-19', l_raised = 2, 'variant other than LIGHT/DARK refused; unknown application refused');

   rollback;
   apex_session.detach;
   ptl_config_pkg.refresh_cache;
   clean_up;
   l_after := versions;
   select count(*) into l_n from ptl_user u where u.user_name like 'ZZ%';
   select count(*) + l_n into l_n from ptl_app_logo al where al.app_code like 'ZZ%';
   select max(cp.param_value) into l_text from ptl_config_param cp where cp.param_code = 'SIGNIN_LAYOUT_CODE';
   report('BR-20', l_n = 0 and ptl_brand_pkg.get_signin_layout = coalesce(l_text, 'SPLIT') and l_before = l_after,
          'temporary users and rows removed; brand and sign-in parameter rows unchanged (row versions equal)');
exception
   when others then
      dbms_output.put_line('BR-ERR  FAIL  unexpected error: ' || sqlerrm);
      dbms_output.put_line(dbms_utility.format_error_backtrace);
      rollback;
      begin
         apex_session.detach;
      exception
         when others then
            dbms_output.put_line('BR-ERR  detach: ' || sqlerrm);
      end;
      rollback;
      ptl_config_pkg.refresh_cache;
      clean_up;
end;
/

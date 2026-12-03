-- ====================================================================================================
-- phase_03_db_tests.sql
-- Automated checks for Phase 03 (landing page data and markup). Run as WKSP_TIPLERP after install_phase_03_db.sql:
--    @phase_03_db_tests.sql
-- Expected: every line PASS. Ids match docs/phases/phase-03-portal/test-plan.md (PO-01 to PO-06).
-- The views read the APEX user, so each check runs inside an APEX session (apex_session.create_session of
-- the sample finance application, found by its alias; no password involved). Part B changes data inside a transaction that is rolled back.
-- ====================================================================================================
set serveroutput on size unlimited
set define off
set feedback off

prompt === part A: structure, colours, parameters ===
declare
   l_n pls_integer;
   procedure t(p_id in varchar2, p_ok in boolean, p_text in varchar2) is
   begin
      dbms_output.put_line(rpad(p_id, 9) || case when p_ok then 'PASS' else 'FAIL' end || '  ' || p_text);
   end t;
begin
   select count(*) into l_n from user_views uv
    where uv.view_name in ('PTL_USER_APP_V', 'PTL_USER_MENU_V', 'PTL_RECENT_PAGE_V', 'PTL_MOST_USED_APP_V');
   t('PO-01a', l_n = 4, 'the 4 views exist');
   select count(*) into l_n from user_objects uo where uo.object_name like 'PTL%' and uo.status <> 'VALID';
   t('PO-05a', l_n = 0, 'no invalid PTL objects');
   select count(*) into l_n from ptl_config_param cp
    where cp.param_code in (
             'GREETING_AFTERNOON_HOUR', 'GREETING_EVENING_HOUR', 'SEARCH_MAX_RESULTS', 'SEARCH_MIN_CHARS'
          )
      and cp.data_type = 'NUMBER';
   t('PO-02a', l_n = 4, 'the 4 phase 03 parameters exist (NUMBER)');
   select count(*) into l_n from ptl_theme_token tt
    where (tt.token_code, tt.default_value) in (
             ('BUTTON_PRIMARY_BG', '#007bb0'), ('LOGO_BADGE_BG', '#007bb0'), ('CONTINUE_CARD_BG', '#007bb0'),
             ('LINK_ACTIVE', '#00749f'), ('TEXT_SECONDARY', '#676b71'),
             ('ICON', '#0090c9'), ('CHART_BAR', '#0090c9'), ('HEADER_BG', '#1c1f24')
          );
   t('PO-18a', l_n = 8, 'AA colour defaults (D-049) set; icon, bar and header keep their values');
   select count(*) into l_n from ptl_theme_token tt
    where tt.token_code in ('BUTTON_PRIMARY_BG', 'LOGO_BADGE_BG', 'CONTINUE_CARD_BG', 'LINK_ACTIVE', 'TEXT_SECONDARY')
      and tt.token_value = tt.default_value;
   t('PO-18b', l_n = 5, 'the 5 colour tokens use the new default as current value');
   select count(*) into l_n from user_source us
    where us.name = 'PTL_PORTAL_UI_PKG' and us.type = 'PACKAGE BODY'
      and (regexp_like(us.text, 'select +\*', 'i') or regexp_like(us.text, '\mcommit\M', 'i')
           or regexp_like(us.text, 'dbms_output|nvl\(', 'i') or regexp_like(us.text, 'style *=', 'i')
           or regexp_like(us.text, '<script|onclick|onerror', 'i'));
   t('PO-05b', l_n = 0, 'ui package: no select *, commit, dbms_output, nvl, style attribute, script or event handler');
end;
/

prompt === part B: views per user, texts, markup (APEX sessions) ===
declare
   type t_names is table of varchar2(30 char);
   l_users   t_names := t_names('RAHUL', 'PRIYA', 'AMIT', 'ADMIN');
   l_apps    t_names := t_names('10', '5', '20', '30');
   l_n       pls_integer;
   l_json    clob;
   l_html    clob;
   l_hdr     clob;
   l_app_id  number;
   l_text    varchar2(200 char);
   l_all_ok  boolean := true;
   l_max_err number;
   type t_lines is table of varchar2(400 char);
   l_lines t_lines := t_lines();
   -- results are collected and printed at the end: dbms_session.reset_package clears the output buffer
   procedure t(p_id in varchar2, p_ok in boolean, p_text in varchar2) is
   begin
      l_lines.extend;
      l_lines(l_lines.count) := rpad(p_id, 9) || case when p_ok then 'PASS' else 'FAIL' end || '  ' || p_text;
   end t;
   procedure start_session(p_user in varchar2) is
   begin
      apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => p_user);
   end start_session;
   procedure end_session is
   begin
      apex_session.detach;
   end end_session;
begin
   -- PO-01: no APEX user, no rows
   select coalesce(max(e.id), 0) into l_max_err from ptl_error_log e;
   begin
      select count(*) into l_n from ptl_user_app_v;
      l_n := -1;
   exception
      when others then
         l_n := sqlcode;
   end;
   t('PO-01b', l_n = -20201, 'without an APEX user the view fails closed (-20201), it shows no rows');
   delete from ptl_error_log e where e.id > l_max_err;
   commit;
   -- the application id is never written in a test: it is read from the dictionary by the alias in ptl_app
   select a.application_id
     into l_app_id
     from apex_applications a
     join ptl_app pa on pa.apex_app_alias = a.alias
    where pa.app_code = 'FIN'
      and a.owner = sys_context('USERENV', 'CURRENT_SCHEMA');
   select u.user_name
     into l_users(4)
     from ptl_user u
     join ptl_user_role ur on ur.user_id = u.id
     join ptl_role r on r.id = ur.role_id
    where r.role_code = 'ERP_ADMIN'
      and rownum = 1;
   for i in 1 .. l_users.count loop
      start_session(l_users(i));
      select count(*) into l_n from ptl_user_app_v;
      l_all_ok := l_all_ok and l_n = to_number(l_apps(i));
      l_json := ptl_portal_pkg.get_user_apps_json(l_users(i));
      select count(*) into l_n
        from json_table(l_json, '$[*]' columns (app_code varchar2(30 char) path '$.appCode'));
      select case when l_n = (select count(*) from ptl_user_app_v) then 1 else 0 end into l_n from dual;
      l_all_ok := l_all_ok and l_n = 1;
      select count(*) into l_n
        from json_table(l_json, '$[*]' columns (nested path '$.categories[*]' columns (
                nested path '$.menus[*]' columns (menu_code varchar2(60 char) path '$.code'))));
      select case when l_n = (select count(*) from ptl_user_menu_v) then 1 else 0 end into l_n from dual;
      l_all_ok := l_all_ok and l_n = 1;
      end_session;
   end loop;
   t('PO-01c', l_all_ok, 'app counts 10 / 5 / 20 / 30; views equal the package JSON (apps and menus) for the 4 users');
   start_session('PRIYA');
   select count(*) into l_n from ptl_user_menu_v where app_code = 'FIN';
   t('PO-01d', l_n = 0, 'PRIYA sees no FIN menu in the menu view');
   select count(*) into l_n from ptl_user_app_v where menu_count > 0 and category_count > 0;
   t('PO-01e', l_n = 5, 'menu and category counts are filled for every application of PRIYA');
   end_session;
   -- PO-02: greeting and relative time
   t('PO-02b', ptl_portal_ui_pkg.get_greeting_text('RAHUL', 5) = 'Good morning, Rahul'
               and ptl_portal_ui_pkg.get_greeting_text('RAHUL', 11) = 'Good morning, Rahul'
               and ptl_portal_ui_pkg.get_greeting_text('RAHUL', 12) = 'Good afternoon, Rahul'
               and ptl_portal_ui_pkg.get_greeting_text('RAHUL', 16) = 'Good afternoon, Rahul'
               and ptl_portal_ui_pkg.get_greeting_text('RAHUL', 17) = 'Good evening, Rahul'
               and ptl_portal_ui_pkg.get_greeting_text('RAHUL', 23) = 'Good evening, Rahul',
      'greeting at hours 5, 11, 12, 16, 17, 23');
   declare
      l_now constant timestamp with time zone := timestamp '2026-12-03 12:00:00 +00:00';
      function iso(p_seconds in number) return varchar2 is
         l_text varchar2(30 char);
      begin
         select to_char(
                   (l_now - numtodsinterval(p_seconds, 'SECOND')) at time zone 'UTC',
                   'YYYY-MM-DD"T"HH24:MI:SS"Z"'
                )
           into l_text
           from dual;
         return l_text;
      end iso;
   begin
      t('PO-02c',
        ptl_portal_ui_pkg.get_relative_time_text(iso(0), l_now) = 'just now'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(30), l_now) = 'just now'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(300), l_now) = '5 min ago'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(59 * 60), l_now) = '59 min ago'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(61 * 60), l_now) = '1 hour ago'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(5 * 3600), l_now) = '5 hours ago'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(25 * 3600), l_now) = 'yesterday'
        and ptl_portal_ui_pkg.get_relative_time_text(iso(72 * 3600), l_now) = '3 days ago',
        'relative time: just now, 5 min, 59 min, 1 hour, 5 hours, yesterday, 3 days');
   end;
   -- PO-03: colour css
   l_html := ptl_portal_ui_pkg.get_app_colour_css;
   select count(*) into l_n from ptl_app a where a.is_active = 'Y';
   t('PO-03a', l_n = 30 and regexp_count(l_html, '\.ptl-app-[A-Z]+\{--c:#[0-9a-fA-F]{6}\}') = l_n
               and instr(l_html, '.ptl-w-100{width:100%}') > 0 and instr(l_html, '.ptl-w-5{width:5%}') > 0,
      'colour css: one rule per active application (30), colours are #rrggbb, bar width classes 5 to 100');
   -- PO-04: search JSON
   start_session('PRIYA');
   l_json := ptl_portal_pkg.get_user_apps_json('PRIYA');
   t('PO-04a', instr(l_json, '"appCode":"FIN"') = 0 and instr(l_json, '"appCode":"INV"') > 0,
      'menu search JSON of PRIYA holds INV and no FIN');
   end_session;
   -- PO-05: markup of the landing page
   start_session('RAHUL');
   l_html := ptl_portal_ui_pkg.get_greeting_html('RAHUL') || ptl_portal_ui_pkg.get_strip_html
             || ptl_portal_ui_pkg.get_quick_access_html || ptl_portal_ui_pkg.get_panels_html;
   t('PO-05c', regexp_count(l_html, 'class="tile ') = 10 and regexp_count(l_html, 'class="mpb ') = 10
               and regexp_count(l_html, '<h1>') = 1 and instr(l_html, 'Quick access') > 0
               and instr(l_html, 'Most used applications') > 0 and instr(l_html, 'My applications') > 0,
      'RAHUL: 10 tiles, 10 menu panels, one h1, Quick access and Most used blocks');
   t('PO-05d', not regexp_like(l_html, ' style *=', 'i') and not regexp_like(l_html, '<script', 'i')
               and not regexp_like(l_html, ' on[a-z]+ *=', 'i') and not regexp_like(l_html, 'javascript:', 'i')
               and not regexp_like(l_html, '<style', 'i'),
      'landing markup: no style attribute, style tag, script, event handler or javascript: url');
   t('PO-05e', regexp_count(l_html, 'class="mpb [^"]*" data-app="[A-Z]+" hidden') = 9
               and regexp_count(l_html, 'class="mpb [^"]*" data-app="[A-Z]+"><') = 1,
      'exactly one panel is visible, the other 9 are hidden');
   t('PO-05f', not regexp_like(l_html, 'href="[^"]*(application_id|f\?p=1[0-9]{3}:)'),
      'links use aliases, no application id');
   -- PO-05l: no fragment-only link (it would resolve against the APEX base url and open the ORDS page, DEF-03-08)
   t('PO-05l', not regexp_like(l_html, 'href="#')
               and regexp_count(l_html, '<a href="[^#"][^"]*" class="ptl-app-[A-Z]+" data-prev="') =
                   regexp_count(l_html, 'data-prev="'),
      'Most used rows are links to the application home, no href="#..."');
   -- PO-05j: one function per region, each small and independent
   t('PO-05j', instr(ptl_portal_ui_pkg.get_greeting_html('RAHUL'), '<h1>') > 0
               and regexp_count(ptl_portal_ui_pkg.get_strip_html, 'class="tile ') = 10
               and instr(ptl_portal_ui_pkg.get_quick_access_html, 'Quick access') > 0
               and regexp_count(ptl_portal_ui_pkg.get_panels_html, 'class="mpb ') = 10
               and instr(ptl_portal_ui_pkg.get_strip_html, '<h1>') = 0,
      'region functions: greeting (h1), strip (10 tiles), quick access, menus (10 panels), no overlap');
   l_lines.extend;
   l_lines(l_lines.count) := 'INFO     sample menu link: ' || regexp_substr(l_html, 'class="mi" href="[^"]*"');
   end_session;
   -- PO-05k: sign-in brand panel (public data only, escaped, no inline code)
   l_html := ptl_portal_ui_pkg.get_login_brand_html('<span class="b">ERP</span>', 'Fin <&> "x"');
   t('PO-05k', instr(l_html, ptl_config_pkg.get_text(p_param_code => 'LOGIN_HEADLINE')) > 0
               and regexp_count(l_html, '<span( class="k")?><span class="fa ') = 18
               and regexp_count(l_html, 'class="k"') = 4 and instr(l_html, 'Fin &lt;&amp;&gt;') > 0
               and not regexp_like(l_html, ' style *=| on[a-z]+ *=|<script|<style', 'i'),
      'sign-in brand panel: headline, 18 application icons (4 accents), subtitle escaped, no inline code');
   -- PO-05n: the sign-in headline and text are read from the parameters and escaped (H-03); the changes are rolled back
   ptl_config_pkg.set_value(p_param_code => 'LOGIN_HEADLINE', p_param_value => '<b>"head" & x</b>');
   ptl_config_pkg.set_value(p_param_code => 'LOGIN_TEXT', p_param_value => '<script>alert(1)</script> text');
   l_html := ptl_portal_ui_pkg.get_login_brand_html(
                '<span class="b">ERP</span>',
                ptl_config_pkg.get_text(p_param_code => 'PORTAL_TITLE')
             );
   t('PO-05n', instr(l_html, '<b>') = 0 and instr(l_html, '<script>') = 0 and instr(l_html, '&lt;b&gt;') > 0
               and instr(l_html, '&lt;script&gt;') > 0 and instr(l_html, '<h1>') > 0,
      'sign-in headline and text from the parameters, hostile values shown escaped');
   rollback;
   ptl_config_pkg.refresh_cache;
   select cp.param_value into l_text from ptl_config_param cp where cp.param_code = 'LOGIN_HEADLINE';
   t('PO-05o', ptl_config_pkg.get_text(p_param_code => 'LOGIN_HEADLINE') = l_text and instr(l_text, '<b>') = 0,
      'sign-in parameter changes rolled back');
   -- PO-05g: values are escaped. The session is created first (create_session commits); the changes are then made
   -- and rolled back before the session ends.
   start_session('RAHUL');
   update ptl_menu m set m.menu_name = '<img src=x onerror=alert(1)> & "q"'
    where m.menu_code = 'CHART_OF_ACCOUNTS';
   update ptl_app a set a.app_name = '<b>FIN</b>' where a.app_code = 'FIN';
   update ptl_user u set u.unit_name = '"><script>alert(1)</script>' where u.user_name = 'RAHUL';
   l_html := ptl_portal_ui_pkg.get_greeting_html('RAHUL') || ptl_portal_ui_pkg.get_strip_html
             || ptl_portal_ui_pkg.get_quick_access_html || ptl_portal_ui_pkg.get_panels_html;
   l_hdr := ptl_portal_ui_pkg.get_header_html('RAHUL', '<span>brand</span>', '/s?a=1&b=2', '/r', '/l');
   t('PO-05g', instr(l_html, '<img src=x') = 0 and instr(l_html, '<b>FIN</b>') = 0
               and instr(l_html, '<script>') = 0 and instr(l_html, '&lt;img') > 0
               and instr(l_html, '&lt;b&gt;FIN') > 0 and instr(l_hdr, '&lt;script&gt;') > 0
               and instr(l_hdr, '/s?a=1&b=2') = 0,
      'menu name, application name and unit with html and quotes are shown escaped');
   t('PO-05h', not regexp_like(l_hdr, ' style *=', 'i') and not regexp_like(l_hdr, ' on[a-z]+ *=', 'i')
               and not regexp_like(l_hdr, '<script', 'i'),
      'header markup: no style attribute or event handler');
   t('PO-05m', regexp_like(l_hdr, 'aria-label="([^",]+), user menu">\1</button>'),
      'avatar button: the accessible name starts with the visible initials (label in name)');
   rollback;
   end_session;
   select count(*) into l_n from ptl_menu m where m.menu_name like '<img%';
   t('PO-05i', l_n = 0, 'escape test changes rolled back');
   -- PO-06
   t('PO-06', ptl_portal_pkg.is_active_user('RAHUL') = 'Y' and ptl_portal_pkg.is_active_user('NOBODY_X') = 'N',
      'is_active_user: active Y, unknown N');
   for i in 1 .. l_lines.count loop
      dbms_output.put_line(l_lines(i));
   end loop;
exception
   when others then
      rollback;
         for i in 1 .. l_lines.count loop
         dbms_output.put_line(l_lines(i));
      end loop;
      raise;
end;
/
-- the APEX session state of this connection is cleared so that an import in the same connection is not refused
begin
   dbms_session.reset_package;
end;
/
prompt === end of phase 03 database tests ===

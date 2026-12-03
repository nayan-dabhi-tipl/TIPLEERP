-- ====================================================================================================
-- phase_02_db_tests.sql
-- Automated checks for Phase 02 part 1 (database addendum: login, header html, cache, page visit).
-- Run as the portal schema after install_phase_02_db.sql:
--    @phase_02_db_tests.sql
-- Expected result: every row and every line shows PASS. Test ids match docs/phases/phase-02-master-app/test-plan.md
-- (MA-23 is split into MA-23.1 to MA-23.8); ids DB2-nn are structure checks.
--
-- Transactions: part B changes are rolled back. Part C tests the login package, whose failed-login counter
-- uses an autonomous transaction (D-031) that cannot see uncommitted rows. So part C inserts temporary users
-- named ZZTEST_*, commits them, and deletes them again at the end (and at the start, in case an earlier run
-- stopped). The final check proves that nothing is left behind. Passwords are random, are made inside the test
-- and are never printed or written to a file.
-- ====================================================================================================
set serveroutput on size unlimited
set define off
set feedback off

prompt === part A: structure ===

select tc.test_id,
       case when tc.passed = 1 then 'PASS' else 'FAIL' end as result,
       tc.description
  from (
         select 'DB2-01' as test_id,
                case when (select count(utc.column_name) from user_tab_columns utc
                            where utc.table_name = 'PTL_USER'
                              and utc.column_name in ('PASSWORD_HASH', 'PASSWORD_SALT', 'PASSWORD_SCHEME',
                                                      'PASSWORD_ROUNDS', 'PASSWORD_CHANGED_AT', 'FAILED_LOGIN_COUNT',
                                                      'IS_LOCKED', 'LOCKED_AT', 'MUST_CHANGE_PASSWORD')) = 9
                     then 1 else 0 end as passed,
                'ptl_user has the 9 login columns' as description
           from dual
         union all
         select 'DB2-02',
                case when (select count(uc.constraint_name) from user_constraints uc
                            where uc.constraint_name in ('PTL_CK_USER_IS_LOCKED', 'PTL_CK_USER_MUST_CHANGE_PASSWORD',
                                                         'PTL_CK_USER_FAILED_LOGIN_COUNT', 'PTL_CK_USER_PASSWORD_SET')
                              and uc.status = 'ENABLED' and uc.validated = 'VALIDATED') = 4
                     then 1 else 0 end,
                'The 4 login check constraints exist, are enabled and validated'
           from dual
         union all
         select 'DB2-03',
                case when (select count(cp.param_code) from ptl_config_param cp
                            where (cp.param_code, cp.data_type) in (
                                     ('MAX_FAILED_LOGINS', 'NUMBER'), ('LOGIN_LOCK_MINUTES', 'NUMBER'),
                                     ('PASSWORD_MIN_LENGTH', 'NUMBER'), ('PASSWORD_REQUIRE_LETTER', 'VARCHAR2'),
                                     ('PASSWORD_REQUIRE_DIGIT', 'VARCHAR2'), ('PASSWORD_HASH_ROUNDS', 'NUMBER'),
                                     ('CONFIG_CACHE_SECONDS', 'NUMBER'))) = 7
                     then 1 else 0 end,
                'The 7 phase 02 configuration parameters exist with the right data type'
           from dual
         union all
         select 'DB2-04',
                case when (select count(uo.object_name) from user_objects uo
                            where uo.object_name in ('PTL_AUTH_PKG', 'PTL_PORTAL_PKG', 'PTL_CONFIG_PKG', 'PTL_LOG_PKG')
                              and uo.status = 'VALID') = 8
                     then 1 else 0 end,
                'The 4 packages (spec and body) are valid'
           from dual
         union all
         select 'DB2-05',
                case when not exists (
                   select null
                     from user_col_comments ucc
                    where ucc.table_name = 'PTL_USER'
                      and ucc.comments is null
                ) then 1 else 0 end,
                'Every ptl_user column has a comment'
           from dual
         union all
         select 'DB2-06',
                case when not exists (select null from user_objects uo
                                       where uo.status = 'INVALID'
                                         and uo.object_name like 'PTL\_%' escape '\') then 1 else 0 end,
                'No invalid PTL objects'
           from dual
       ) tc
 order by tc.test_id;

prompt === part B: header html, brand asset, menu lookup, cache, page visit (rolled back) ===

declare
   l_html      varchar2(32000 char);
   l_count     pls_integer;
   l_errors    pls_integer;
   l_menu_code ptl_menu.menu_code%type;
   l_menu_alias ptl_menu.apex_page_alias%type;
   l_menu_id   ptl_activity_log.menu_id%type;
   l_name      varchar2(4000 char);
   l_raised    boolean;
   l_total_before pls_integer;
   l_url       varchar2(200 char);

   -- the error log row written by ptl_log_pkg is committed autonomously; remove only the marker row of this test
   procedure purge_marker is
      pragma autonomous_transaction;
   begin
      delete from ptl_error_log el where el.context_info like 'ZZTEST_NOBODY%';
      commit;
   end purge_marker;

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
begin
   -- MA-23.1: no logo uploaded -> badge with the short name, then the company name
   l_html := ptl_portal_pkg.get_header_html(p_logo_url => 'f?p=1:2');
   report('MA-23.1', instr(l_html, 'ptl-brand-badge">' || ptl_config_pkg.get_text(p_param_code => 'COMPANY_SHORT_NAME') || '<') > 0
                     and instr(l_html, 'ptl-brand-name">' || ptl_config_pkg.get_text(p_param_code => 'COMPANY_NAME') || '<') > 0
                     and instr(l_html, '<img') = 0,
          'get_header_html with no logo shows the badge (short name) and the company name, no image');

   -- MA-23.2: values are escaped (D-027)
   ptl_config_pkg.set_value(p_param_code => 'COMPANY_NAME', p_param_value => 'A<b>&"''x');
   ptl_config_pkg.set_value(p_param_code => 'COMPANY_SHORT_NAME', p_param_value => '<i>');
   l_html := ptl_portal_pkg.get_header_html(p_logo_url => null);
   report('MA-23.2', instr(l_html, '<b>') = 0 and instr(l_html, '<i>') = 0
                     and instr(l_html, 'A&lt;b&gt;&amp;&quot;') > 0 and instr(l_html, '&lt;i&gt;') > 0,
          'get_header_html escapes <, >, & and quotes in company name and short name');

   -- MA-23.3: a logo exists -> image with the escaped url and alt text; unsafe or missing url -> badge
   ptl_portal_pkg.save_brand_asset(
      p_asset_code    => 'HEADER_LOGO',
      p_file_name     => 'test.png',
      p_mime_type     => 'image/png',
      p_content       => hextoraw('89504E470D0A1A0A'),
      p_show_on_plate => 'Y'
   );
   l_url  := 'f?p=1:2&x="y"';
   l_html := ptl_portal_pkg.get_header_html(p_logo_url => l_url);
   report('MA-23.3', instr(l_html, '<img class="ptl-brand-logo" src="' || apex_escape.html_attribute(l_url) || '"') > 0
                     and instr(l_html, 'x="y"') = 0 and instr(l_html, '<b>') = 0
                     and instr(l_html, 'ptl-brand-badge') = 0
                     and instr(l_html, 'alt="' || apex_escape.html_attribute('A<b>&"''x') || '"') > 0,
          'get_header_html with a logo shows the image; url and alt text are escaped (no raw quote or <)');
   l_html := ptl_portal_pkg.get_header_html(p_logo_url => 'javascript:alert(1)');
   l_name := ptl_portal_pkg.get_header_html(p_logo_url => 'https://x.example/a.png');
   report('MA-23.4', instr(l_html, '<img') = 0 and instr(l_html, 'ptl-brand-badge') > 0
                     and instr(l_html, 'javascript') = 0 and instr(l_name, '<img') > 0,
          'a javascript: url is ignored (badge), an https url is accepted');

   -- MA-23.5: serve_brand_asset writes the file; no content or unknown code raises -20206
   begin
      owa.init_cgi_env(0, owa.vc_arr(), owa.vc_arr());   -- what a web request has already done
      htp.init;
      ptl_portal_pkg.serve_brand_asset(p_asset_code => 'HEADER_LOGO');
      l_raised := false;
   exception
      when others then
         l_raised := true;
         dbms_output.put_line('   serve_brand_asset error: ' || sqlerrm);
   end;
   report('MA-23.5', not l_raised, 'serve_brand_asset runs for an asset with content');
   ptl_portal_pkg.save_brand_asset(
      p_asset_code => 'HEADER_LOGO', p_file_name => null, p_mime_type => null, p_content => null,
      p_show_on_plate => 'Y'
   );
   l_raised := false;
   begin
      ptl_portal_pkg.serve_brand_asset(p_asset_code => 'HEADER_LOGO');
   exception
      when ptl_portal_pkg.e_brand_asset_not_found then
         l_raised := true;
   end;
   begin
      ptl_portal_pkg.serve_brand_asset(p_asset_code => 'NO_SUCH_ASSET');
      l_raised := false;
   exception
      when ptl_portal_pkg.e_brand_asset_not_found then
         null;
   end;
   report('MA-23.6', l_raised, 'serve_brand_asset raises -20206 for an asset without file and for an unknown code');

   -- MA-23.12: the theme css procedure runs (headers and body are written by the web gateway at run time)
   begin
      owa.init_cgi_env(0, owa.vc_arr(), owa.vc_arr());
      htp.init;
      ptl_portal_pkg.serve_theme_css;
      l_raised := false;
   exception
      when others then
         l_raised := true;
         dbms_output.put_line('   serve_theme_css error: ' || sqlerrm);
   end;
   report('MA-23.12', not l_raised, 'serve_theme_css runs');

   -- MA-23.7: menu code found from the page alias (also lower case); unknown page logged without menu
   select m.menu_code,
          m.apex_page_alias
     into l_menu_code,
          l_menu_alias
     from ptl_menu m
     join ptl_app a
       on a.id = m.app_id
    where a.app_code = 'FIN'
      and m.is_active = 'Y'
    order by m.display_seq,
             m.menu_code
    fetch first 1 row only;
   ptl_portal_pkg.log_page_visit(
      p_user_name => 'RAHUL', p_app_code => 'FIN', p_page_alias => lower(l_menu_alias), p_page_title => 'Menu page'
   );
   select m.menu_code
     into l_name
     from ptl_activity_log al
     join ptl_menu m
       on m.id = al.menu_id
    where al.page_title = 'Menu page'
      and al.user_id = (select u.id from ptl_user u where u.user_name = 'RAHUL');
   ptl_portal_pkg.log_page_visit(
      p_user_name => 'RAHUL', p_app_code => 'FIN', p_page_alias => 'NO_SUCH_PAGE', p_page_title => 'Page outside menu'
   );
   select al.menu_id
     into l_menu_id
     from ptl_activity_log al
    where al.page_title = 'Page outside menu';
   report('MA-23.7', l_name = l_menu_code and l_menu_id is null,
          'log_page_visit finds the menu from the page alias (' || l_menu_code || '); a page in no menu has none');

   -- MA-23.8: record_page_visit never raises and writes the failure to ptl_error_log
   select count(el.module_name) into l_total_before from ptl_error_log el;
   ptl_portal_pkg.record_page_visit(
      p_user_name => 'ZZTEST_NOBODY', p_app_code => 'FIN', p_page_alias => 'HOME', p_page_title => 'x'
   );
   select count(el.module_name) into l_count from ptl_error_log el;
   select count(el.module_name)
     into l_errors
     from ptl_error_log el
    where el.module_name = 'ptl_portal_pkg.record_page_visit'
      and el.context_info like 'ZZTEST_NOBODY%';
   report('MA-23.8', l_count = l_total_before + 1 and l_errors = 1,
          'record_page_visit with an unknown user does not raise and logs one error row');
   ptl_portal_pkg.record_page_visit(
      p_user_name => 'RAHUL', p_app_code => 'FIN', p_page_alias => 'HOME', p_page_title => 'Recorded visit'
   );
   select count(al.page_title) into l_count from ptl_activity_log al where al.page_title = 'Recorded visit';
   report('MA-23.9', l_count = 1, 'record_page_visit with a valid user writes the visit');
   purge_marker;

   -- MA-23.10: the cache reloads after CONFIG_CACHE_SECONDS (D-025)
   ptl_config_pkg.set_value(p_param_code => 'CONFIG_CACHE_SECONDS', p_param_value => '3');
   update ptl_config_param cp set cp.param_value = 'Changed elsewhere' where cp.param_code = 'COMPANY_NAME';
   l_name := ptl_config_pkg.get_text(p_param_code => 'COMPANY_NAME');
   dbms_session.sleep(4);
   report('MA-23.10', l_name <> 'Changed elsewhere'
                      and ptl_config_pkg.get_text(p_param_code => 'COMPANY_NAME') = 'Changed elsewhere',
          'a change made outside the cache is not seen at once but is seen after CONFIG_CACHE_SECONDS');

   rollback;
   ptl_config_pkg.refresh_cache;
   select cp.param_value into l_name from ptl_config_param cp where cp.param_code = 'COMPANY_NAME';
   report('MA-23.11', ptl_config_pkg.get_text(p_param_code => 'COMPANY_NAME') = l_name
                      and ptl_config_pkg.get_number(p_param_code => 'CONFIG_CACHE_SECONDS') = 60,
          'part B changes rolled back (company name and cache seconds are back)');
exception
   when others then
      rollback;
      ptl_config_pkg.refresh_cache;
      dbms_output.put_line('Part B stopped with an error: ' || sqlerrm);
      raise;
end;
/

prompt === part C: login package (temporary users ZZTEST_*, removed at the end) ===

declare
   co_user_a constant ptl_user.user_name%type := 'ZZTEST_A';
   co_user_b constant ptl_user.user_name%type := 'ZZTEST_B';
   co_user_c constant ptl_user.user_name%type := 'ZZTEST_C';
   co_user_d constant ptl_user.user_name%type := 'ZZTEST_D';
   co_user_e constant ptl_user.user_name%type := 'ZZTEST_E';

   l_pw_a   varchar2(40 char);
   l_pw_a2  varchar2(40 char);
   l_pw_b   varchar2(40 char);
   l_pw_d   varchar2(40 char);
   l_pw_e   varchar2(40 char);
   l_pw_e2  varchar2(40 char);

   l_max          pls_integer;
   l_lock_minutes pls_integer;
   l_users_before pls_integer;
   l_version_sum  number;
   l_errors_start pls_integer;
   l_errors_now   pls_integer;
   l_ok           boolean;
   l_raised       boolean;
   l_failed       ptl_user.failed_login_count%type;
   l_locked       ptl_user.is_locked%type;
   l_locked_at    ptl_user.locked_at%type;
   l_changed_at   ptl_user.password_changed_at%type;
   l_changed_at2  ptl_user.password_changed_at%type;
   l_must         ptl_user.must_change_password%type;
   l_salt_b       ptl_user.password_salt%type;
   l_salt_c       ptl_user.password_salt%type;
   l_hash_b       ptl_user.password_hash%type;
   l_hash_c       ptl_user.password_hash%type;
   l_hits         pls_integer;
   l_total        pls_integer;
   l_start        timestamp with time zone;
   l_seconds      number;
   l_bind         varchar2(40 char);
   l_version_now  number;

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

   function random_password return varchar2 is
   begin
      return 'Tp' || to_char(trunc(dbms_random.value(100000, 999999))) || dbms_random.string('a', 12);
   end random_password;

   procedure add_user(p_user_name in varchar2) is
   begin
      insert into ptl_user (user_name, full_name) values (p_user_name, 'Temporary test user');
      commit;
   end add_user;

   procedure read_user(p_user_name in varchar2) is
   begin
      select u.failed_login_count, u.is_locked, u.locked_at, u.password_changed_at, u.must_change_password
        into l_failed, l_locked, l_locked_at, l_changed_at, l_must
        from ptl_user u
       where u.user_name = p_user_name;
   end read_user;

   -- the lock is released by the test only: moves locked_at back (committed, no autonomous call is running)
   procedure age_lock(
      p_user_name in varchar2,
      p_minutes   in number
   ) is
   begin
      update ptl_user u
         set u.locked_at = u.locked_at - numtodsinterval(p_minutes, 'MINUTE')
       where u.user_name = p_user_name;
      commit;
   end age_lock;

   procedure wrong_logins(
      p_user_name in varchar2,
      p_times     in pls_integer
   ) is
   begin
      for i in 1 .. p_times loop
         l_ok := ptl_auth_pkg.authenticate(p_username => p_user_name, p_password => 'Wrong' || i || 'Password');
      end loop;
   end wrong_logins;

   procedure remove_test_users is
   begin
      delete from ptl_user u where u.user_name like 'ZZTEST\_%' escape '\';
      commit;
   end remove_test_users;
begin
   remove_test_users;
   select count(u.id), sum(u.row_version) into l_users_before, l_version_sum from ptl_user u;
   select count(el.module_name) into l_errors_start from ptl_error_log el;
   l_max          := ptl_config_pkg.get_number(p_param_code => 'MAX_FAILED_LOGINS');
   l_lock_minutes := ptl_config_pkg.get_number(p_param_code => 'LOGIN_LOCK_MINUTES');
   l_pw_a  := random_password;
   l_pw_a2 := random_password;
   l_pw_b  := random_password;
   l_pw_d  := random_password;
   l_pw_e  := random_password;
   l_pw_e2 := random_password;

   add_user(co_user_a);
   add_user(co_user_b);
   add_user(co_user_c);
   add_user(co_user_d);
   add_user(co_user_e);

   -- MA-34 (first half): a user with no password cannot log in
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_d, p_password => l_pw_d);
   read_user(co_user_d);
   report('MA-34a', not l_ok and l_failed = 0, 'no password set: authenticate is false and nothing is counted');

   -- MA-25: correct password
   ptl_auth_pkg.set_password(p_username => co_user_a, p_new_password => l_pw_a);
   commit;
   l_start := systimestamp;
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a);
   l_seconds := extract(second from (systimestamp - l_start))
                + 60 * extract(minute from (systimestamp - l_start));
   read_user(co_user_a);
   report('MA-25', l_ok and l_failed = 0 and l_locked = 'N', 'correct password: true, count 0, not locked');
   dbms_output.put_line('INFO  one login check takes ' || to_char(l_seconds, 'FM990.000') || ' s with '
                        || ptl_config_pkg.get_number(p_param_code => 'PASSWORD_HASH_ROUNDS') || ' rounds');
   l_ok := ptl_auth_pkg.authenticate(p_username => ' ' || lower(co_user_a) || ' ', p_password => l_pw_a);
   report('MA-25b', l_ok, 'user name is trimmed and case-insensitive');

   -- MA-26: wrong password counts, survives a rollback, no error row
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a2);
   rollback;
   read_user(co_user_a);
   select count(el.module_name) into l_errors_now from ptl_error_log el;
   report('MA-26', not l_ok and l_failed = 1 and l_errors_now = l_errors_start,
          'wrong password: false, count 1 and still 1 after rollback, no error log row');

   -- MA-27: lock after MAX_FAILED_LOGINS; the correct password is then refused too
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a);   -- back to 0
   wrong_logins(co_user_a, l_max - 1);
   read_user(co_user_a);
   l_raised := l_locked = 'N' and l_failed = l_max - 1;
   wrong_logins(co_user_a, 1);
   read_user(co_user_a);
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a);
   report('MA-27', l_raised and l_locked = 'Y' and l_locked_at is not null and not l_ok,
          'lock after ' || l_max || ' wrong passwords; correct password refused while locked');

   -- MA-28: administrator reset
   read_user(co_user_a);
   dbms_session.sleep(1);
   ptl_auth_pkg.set_password(p_username => co_user_a, p_new_password => l_pw_a2);
   commit;
   l_changed_at2 := l_changed_at;
   read_user(co_user_a);
   l_raised := l_locked = 'N' and l_failed = 0 and l_locked_at is null and l_changed_at > l_changed_at2;
   report('MA-28', l_raised
                   and not ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a)
                   and ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a2),
          'set_password clears the lock and count, updates the date; old password refused, new works');
   read_user(co_user_a);

   -- MA-29: inactive user
   ptl_auth_pkg.set_password(p_username => co_user_c, p_new_password => l_pw_b);
   ptl_auth_pkg.set_password(p_username => co_user_b, p_new_password => l_pw_b);
   update ptl_user u set u.is_active = 'N' where u.user_name = co_user_c;
   commit;
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_c, p_password => l_pw_b);
   read_user(co_user_c);
   report('MA-29', not l_ok and l_failed = 0, 'inactive user with the correct password: false, count not increased');

   -- MA-30: unknown user
   select count(u.id) into l_total from ptl_user u;
   l_ok := ptl_auth_pkg.authenticate(p_username => 'ZZTEST_NOT_THERE', p_password => l_pw_b);
   l_raised := ptl_auth_pkg.authenticate(p_username => null, p_password => null);
   select count(u.id) into l_hits from ptl_user u;
   report('MA-30', not l_ok and not l_raised and l_hits = l_total,
          'unknown user and null input: false, no exception, no row created');

   -- MA-31: two wrong, then correct
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_b, p_password => l_pw_a);
   read_user(co_user_b);
   l_total := l_failed;
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_b, p_password => l_pw_a);
   read_user(co_user_b);
   l_hits := l_failed;
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_b, p_password => l_pw_b);
   read_user(co_user_b);
   report('MA-31', l_total = 1 and l_hits = 2 and l_ok and l_failed = 0 and l_locked = 'N',
          'count goes 1, 2 and back to 0; user not locked');

   -- MA-33: same password, different salt and hash
   select u.password_salt, u.password_hash into l_salt_b, l_hash_b from ptl_user u where u.user_name = co_user_b;
   select u.password_salt, u.password_hash into l_salt_c, l_hash_c from ptl_user u where u.user_name = co_user_c;
   report('MA-33', l_salt_b <> l_salt_c and l_hash_b <> l_hash_c,
          'same password for two users: different salt and hash');

   -- MA-34 (second half): set_password, then login works
   ptl_auth_pkg.set_password(p_username => co_user_d, p_new_password => l_pw_d);
   commit;
   report('MA-34', ptl_auth_pkg.authenticate(p_username => co_user_d, p_password => l_pw_d),
          'after set_password the user can log in (before it, false: MA-34a)');

   -- MA-35: password rules
   declare
      l_rejected pls_integer := 0;
      procedure try_rule(p_password in varchar2) is
      begin
         ptl_auth_pkg.set_password(p_username => co_user_d, p_new_password => p_password);
      exception
         when ptl_auth_pkg.e_password_rule_violated then
            l_rejected := l_rejected + 1;
      end try_rule;
   begin
      try_rule('Abcdefg12');                               -- 9 characters
      try_rule(dbms_random.string('a', 14));               -- no digit
      try_rule(to_char(trunc(dbms_random.value(10000000000000, 99999999999999))));  -- no letter
      try_rule(null);
      report('MA-35a', l_rejected = 4 and ptl_auth_pkg.authenticate(p_username => co_user_d, p_password => l_pw_d),
             'too short, no digit, no letter and null are rejected; the old password still works');
      l_raised := true;
      begin
         ptl_auth_pkg.set_password(
            p_username     => co_user_d,
            p_new_password => 'Qz' || to_char(trunc(dbms_random.value(10000000, 99999999)))
         );
         l_raised := false;
      exception
         when others then
            null;
      end;
      report('MA-35c', not l_raised, 'a password of 10 characters with a letter and a digit is accepted');
      rollback;
      -- the rule follows ptl_config_param without a deployment
      l_rejected := 0;
      ptl_config_pkg.set_value(p_param_code => 'PASSWORD_MIN_LENGTH', p_param_value => '40');
      try_rule(l_pw_a2);
      ptl_config_pkg.set_value(p_param_code => 'PASSWORD_MIN_LENGTH', p_param_value => '10');
      rollback;
      ptl_config_pkg.refresh_cache;
      report('MA-35b', l_rejected = 1 and ptl_config_pkg.get_number(p_param_code => 'PASSWORD_MIN_LENGTH') = 10,
             'a password valid at length 10 is rejected after PASSWORD_MIN_LENGTH is set to 40 (then restored)');
   end;

   -- MA-35d: the rules text follows the parameters
   report('MA-35d', ptl_auth_pkg.get_password_rules_text like 'At least 10 characters, one letter, one digit.%',
          'get_password_rules_text builds the sentence from the parameters');

   -- MA-37: automatic unlock after LOGIN_LOCK_MINUTES
   wrong_logins(co_user_a, l_max);
   age_lock(co_user_a, l_lock_minutes - 1);
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a2);
   report('MA-37a', not l_ok, 'locked, one minute before the end of the lock: still refused');
   age_lock(co_user_a, 2);
   l_ok := ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a2);
   read_user(co_user_a);
   report('MA-37', l_ok and l_locked = 'N' and l_failed = 0 and l_locked_at is null,
          'lock older than ' || l_lock_minutes || ' minutes: released, login true, count 0, locked_at null');

   -- MA-38: unlock_user keeps the password
   wrong_logins(co_user_a, l_max);
   read_user(co_user_a);
   l_raised := l_locked = 'Y';
   ptl_auth_pkg.unlock_user(p_username => co_user_a);
   commit;
   read_user(co_user_a);
   report('MA-38', l_raised and l_locked = 'N' and l_failed = 0 and l_locked_at is null
                   and ptl_auth_pkg.authenticate(p_username => co_user_a, p_password => l_pw_a2),
          'unlock_user clears the lock and the count; the old password still works');

   -- MA-39: forced change and change_password
   ptl_auth_pkg.set_password(p_username => co_user_e, p_new_password => l_pw_e);
   commit;
   report('MA-39a', ptl_auth_pkg.needs_password_change(p_username => co_user_e) = 'Y'
                    and ptl_auth_pkg.needs_password_change(p_username => co_user_a) = 'Y',
          'set_password sets must_change_password to Y (needs_password_change = Y)');
   l_raised := false;
   begin
      ptl_auth_pkg.change_password(p_username => co_user_e, p_old_password => l_pw_a, p_new_password => l_pw_e2);
   exception
      when ptl_auth_pkg.e_wrong_old_password then
         l_raised := true;
   end;
   read_user(co_user_e);
   report('MA-39b', l_raised and l_failed = 1, 'wrong old password raises -20303 and counts as a failed attempt');
   l_raised := false;
   begin
      ptl_auth_pkg.change_password(p_username => co_user_e, p_old_password => l_pw_e, p_new_password => l_pw_e);
   exception
      when ptl_auth_pkg.e_same_password then
         l_raised := true;
   end;
   report('MA-39c', l_raised, 'a new password equal to the old one raises -20304');
   l_raised := false;
   begin
      ptl_auth_pkg.change_password(p_username => co_user_e, p_old_password => l_pw_e, p_new_password => 'short1');
   exception
      when ptl_auth_pkg.e_password_rule_violated then
         l_raised := true;
   end;
   report('MA-39d', l_raised, 'change_password applies the password rules');
   read_user(co_user_e);
   dbms_session.sleep(1);
   ptl_auth_pkg.change_password(p_username => co_user_e, p_old_password => l_pw_e, p_new_password => l_pw_e2);
   commit;
   l_changed_at2 := l_changed_at;
   read_user(co_user_e);
   report('MA-39', l_must = 'N' and l_changed_at > l_changed_at2
                   and ptl_auth_pkg.needs_password_change(p_username => co_user_e) = 'N'
                   and not ptl_auth_pkg.authenticate(p_username => co_user_e, p_password => l_pw_e)
                   and ptl_auth_pkg.authenticate(p_username => co_user_e, p_password => l_pw_e2),
          'valid change: flag N, date updated, old password refused, new password works');

   -- MA-36 (database part): is_active_user
   report('MA-36', ptl_portal_pkg.is_active_user(p_user_name => 'RAHUL') = 'Y'
                   and ptl_portal_pkg.is_active_user(p_user_name => co_user_c) = 'N'
                   and ptl_portal_pkg.is_active_user(p_user_name => 'ZZTEST_NOT_THERE') = 'N'
                   and ptl_auth_pkg.is_active_user(p_username => 'rahul') = 'Y',
          'is_active_user: active Y, inactive N, unknown N (portal and auth package agree)');

   -- MA-32: no plain-text password anywhere
   l_hits := 0;
   for c in (select utc.table_name, utc.column_name, utc.data_type
               from user_tab_columns utc
               join user_tables ut
                 on ut.table_name = utc.table_name
              where utc.table_name like 'PTL\_%' escape '\'
                and utc.data_type in ('VARCHAR2', 'CHAR', 'CLOB', 'NVARCHAR2')) loop
      for p in 1 .. 6 loop
         l_bind := case p when 1 then l_pw_a when 2 then l_pw_a2 when 3 then l_pw_b when 4 then l_pw_d
                          when 5 then l_pw_e else l_pw_e2 end;
         execute immediate 'select count(*) from ' || c.table_name || ' where dbms_lob.instr(to_clob("'
            || c.column_name || '"), :pw) > 0'
            into l_total
            using l_bind;
         l_hits := l_hits + l_total;
      end loop;
   end loop;
   report('MA-32a', l_hits = 0, 'none of the 6 test passwords appears in any character column of any PTL table');
   select count(u.id)
     into l_total
     from ptl_user u
    where u.user_name like 'ZZTEST\_%' escape '\'
      and u.password_hash is not null
      and (u.password_hash = rawtohex(standard_hash(l_pw_a2, 'SHA512'))
        or u.password_hash = rawtohex(standard_hash(l_pw_e2, 'SHA512'))
        or u.password_hash = rawtohex(standard_hash(l_pw_b, 'SHA512'))
        or u.password_hash in (l_pw_a, l_pw_a2, l_pw_b, l_pw_e, l_pw_e2));
   report('MA-32b', l_total = 0, 'a stored hash is neither the password nor its unsalted SHA-512');
   select count(us.line)
     into l_total
     from user_source us
    where us.type = 'PACKAGE BODY'
      and us.name in ('PTL_AUTH_PKG', 'PTL_PORTAL_PKG', 'PTL_CONFIG_PKG', 'PTL_LOG_PKG')
      and regexp_like(us.text, 'p_(old_|new_)?password', 'i')
      and regexp_like(us.text, 'dbms_output|log_error|p_context|p_message|insert', 'i');
   report('MA-32c', l_total = 0, 'no source line that names a password parameter also logs, prints or inserts');
   select count(us.line)
     into l_total
     from user_source us
    where us.type in ('PACKAGE BODY', 'PACKAGE')
      and us.name like 'PTL\_%' escape '\'
      and regexp_like(us.text, 'dbms_output', 'i');
   report('MA-32d', l_total = 0, 'no dbms_output in any PTL package');
   select count(us.line)
     into l_total
     from user_source us
    where us.type = 'PACKAGE BODY'
      and us.name in ('PTL_PORTAL_PKG', 'PTL_CONFIG_PKG')
      and regexp_like(us.text, '(^|[^a-z_])commit[^a-z_]', 'i')
      and not regexp_like(us.text, '^\s*--');
   select count(us.line)
     into l_hits
     from user_source us
    where us.type = 'PACKAGE BODY'
      and us.name = 'PTL_AUTH_PKG'
      and regexp_like(us.text, '(^|[^a-z_])commit[^a-z_]', 'i')
      and not regexp_like(us.text, '^\s*--');
   report('MA-32e', l_total = 0 and l_hits = 2,
          'no commit in the portal and config packages; only the 2 autonomous procedures of the auth package commit');

   -- clean up and prove nothing is left
   remove_test_users;
   select count(u.id) into l_total from ptl_user u;
   select count(el.module_name) into l_errors_now from ptl_error_log el;
   select sum(u.row_version) into l_version_now from ptl_user u;
   select count(u.id) into l_hits from ptl_user u where u.user_name like 'ZZTEST\_%' escape '\';
   report('MA-CLEAN', l_total = l_users_before and l_version_now = l_version_sum
                      and l_errors_now = l_errors_start and l_hits = 0,
          'temporary users removed; sample users unchanged; no new error log rows');
exception
   when others then
      rollback;
      dbms_output.put_line('Part C stopped with an error: ' || sqlerrm);
      dbms_output.put_line(dbms_utility.format_error_backtrace);
      remove_test_users;
      raise;
end;
/

prompt === end of phase 02 database tests ===

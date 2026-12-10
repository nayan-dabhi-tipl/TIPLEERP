-- ====================================================================================================
-- module_v2_theme_tests.sql - tests of the design profiles and the premium themes (module-v2 PART B, DP-01 to DP-14).
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @module_v2_theme_tests.sql < /dev/null
-- Needs a temporary administrator ZZDPT_ADMIN (ERP_ADMIN) and an APEX session of the Admin Console
-- (apex_session.create_session commits, so the user is committed first). The copied theme ZZDPT_ADVANCE, its rows and
-- the change log rows are removed at the end, also after an error.
-- Row-count rule: run inside tools/test/counts.sh snapshot / compare. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off

declare
   co_admin constant ptl_user.user_name%type := 'ZZDPT_ADMIN';
   co_copy  constant ptl_theme.theme_code%type := 'ZZDPT_ADVANCE';

   l_app_id  number;
   l_raised  pls_integer;
   l_n       pls_integer;
   l_text    varchar2(4000 char);
   l_css     clob;
   l_json    json_object_t;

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
       where l.business_key like 'ZZDPT%'
          or l.changed_by like 'ZZDPT%';
      delete from ptl_theme_design_token t where t.theme_code like 'ZZDPT%';
      delete from ptl_theme_variant_token t where t.theme_code like 'ZZDPT%';
      delete from ptl_theme_variant t where t.theme_code like 'ZZDPT%';
      delete from ptl_theme t where t.theme_code like 'ZZDPT%';
      delete from ptl_user_role ur
       where ur.user_id in (select u.id from ptl_user u where u.user_name like 'ZZDPT%');
      delete from ptl_activity_log l where l.user_id in (select u.id from ptl_user u where u.user_name like 'ZZDPT%');
      delete from ptl_user u where u.user_name like 'ZZDPT%';
      commit;
   end clean_up;

   function valid(p_type in varchar2, p_value in varchar2) return boolean is
   begin
      return ptl_theme_pkg.is_valid_design_value(p_type, p_value) = 'Y';
   end valid;
begin
   clean_up;

   -- the catalogue
   select count(*) into l_n
     from ptl_theme t
    where t.theme_code in ('ADVANCE', 'LIQUID_GLASS')
      and t.theme_origin_code = 'CORE'
      and t.design_profile_code = t.theme_code;
   report('DP-01', l_n = 2, 'the core themes ADVANCE and LIQUID_GLASS exist with their design profile');
   select count(*) into l_n
     from ptl_theme_design_token tdt
    where tdt.theme_code in ('ADVANCE', 'LIQUID_GLASS');
   report('DP-02', l_n = 4 * 34, 'each of the 4 premium variants has the 34 design tokens');
   select count(*) into l_n
     from ptl_theme_design_token tdt
     join ptl_design_token dt
       on dt.token_code = tdt.token_code
    where ptl_theme_pkg.is_valid_design_value(dt.value_type_code, tdt.token_value) = 'N';
   report('DP-03', l_n = 0, 'every shipped design token value passes its type check');
   select count(*) into l_n
     from ptl_theme t
    where t.theme_code not in ('ADVANCE', 'LIQUID_GLASS')
      and t.design_profile_code is not null;
   report('DP-04', l_n = 0, 'the classic themes keep no design profile (CLASSIC)');

   -- the type check refuses anything that could leave the CSS declaration
   report('DP-05', valid('COLOR', 'rgba(255,69,58,0.15)') and valid('COLOR', '#ff453a') and valid('LENGTH', '22px')
                   and valid('SHADOW', '0 20px 50px rgba(0,0,0,0.45)') and valid('FILTER', 'blur(24px) saturate(160%)')
                   and valid('EASING', 'cubic-bezier(0.32,0.72,0,1)') and valid('DURATION', '250ms')
                   and valid('FONT', '-apple-system, "SF Pro Text", Inter, sans-serif'),
          'valid values of every type pass');
   report('DP-06', not valid('COLOR', 'red;}body{x:y') and not valid('GRADIENT', 'url(https://x)')
                   and not valid('FONT', 'a</style><script>') and not valid('SHADOW', 'expression(alert(1))')
                   and not valid('LENGTH', '1px/**/') and not valid('COLOR', 'red')
                   and not valid('FILTER', 'blur(2px) url(#a)')
                   and not valid('NUMBER', '1;') and not valid('EASING', 'steps(2)') and not valid('COLOR', null),
          'injection attempts and unknown words are refused');

   -- the style sheet
   l_css := ptl_theme_pkg.get_theme_css(null);
   report('DP-07', dbms_lob.instr(l_css, '--ptl-profile:CLASSIC') > 0
                   and dbms_lob.instr(l_css, '--ptl-theme-code:') > 0,
          'the style sheet names the theme and the profile of the default theme (CLASSIC)');

   select a.application_id
     into l_app_id
     from apex_applications a
    where a.alias = 'PTL-ADMIN'
      and a.owner = sys_context('USERENV', 'CURRENT_SCHEMA');
   insert into ptl_user (user_name, full_name) values (co_admin, 'Temporary administrator');
   insert into ptl_user_role (user_id, role_id)
   select u.id, r.id
     from ptl_user u
    cross join ptl_role r
    where u.user_name = co_admin
      and r.role_code = ptl_portal_pkg.co_role_admin;
   commit;
   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => co_admin);

   -- a copy of a premium theme keeps its profile and design tokens
   ptl_admin_pkg.copy_theme('ADVANCE', co_copy, 'ZZDPT Advance copy');
   select count(*) into l_n
     from ptl_theme t
    where t.theme_code = co_copy
      and t.design_profile_code = 'ADVANCE'
      and t.theme_origin_code = 'CLIENT';
   select l_n + count(*) into l_n from ptl_theme_design_token tdt where tdt.theme_code = co_copy;
   report('DP-08', l_n = 1 + 68, 'copy_theme of ADVANCE keeps the design profile and copies the 68 design tokens');

   -- the customizer changes the accent of the copy
   l_json := json_object_t();
   for t in (select tdt.token_code, tdt.token_value from ptl_theme_design_token tdt
              where tdt.theme_code = co_copy and tdt.mode_code = 'DARK') loop
      l_json.put(t.token_code, case t.token_code when 'ACCENT_START' then '#0a84ff' else t.token_value end);
   end loop;
   ptl_admin_pkg.save_design_tokens(co_copy, 'DARK', l_json.to_clob);
   select max(tdt.token_value) into l_text
     from ptl_theme_design_token tdt
    where tdt.theme_code = co_copy and tdt.mode_code = 'DARK' and tdt.token_code = 'ACCENT_START';
   select count(*) into l_n
     from ptl_change_log l
    where l.table_name = 'ptl_theme_design_token'
      and l.business_key = co_copy || '/DARK/ACCENT_START'
      and l.new_value = '#0a84ff';
   report('DP-09', l_text = '#0a84ff' and l_n = 1, 'save_design_tokens changes the accent and writes the change log');

   l_json.put('RADIUS_PANEL', '22px;}html{display:none');
   l_raised := 0;
   begin
      ptl_admin_pkg.save_design_tokens(co_copy, 'DARK', l_json.to_clob);
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   select max(tdt.token_value) into l_text
     from ptl_theme_design_token tdt
    where tdt.theme_code = co_copy and tdt.mode_code = 'DARK' and tdt.token_code = 'RADIUS_PANEL';
   report('DP-10', l_raised = 1 and l_text = '22px', 'an invalid design value is refused and nothing is written');

   l_raised := 0;
   begin
      ptl_admin_pkg.save_design_tokens('ADVANCE', 'DARK', l_json.to_clob);
   exception
      when ptl_admin_pkg.e_core_theme then
         l_raised := 1;
   end;
   report('DP-11', l_raised = 1, 'the design tokens of a shipped theme can not be changed (-20607)');

   -- a client theme without a design profile: nothing to save, no error
   ptl_admin_pkg.copy_theme('ORIGINAL_WIREFRAME', 'ZZDPT_CLASSIC', 'ZZDPT classic copy');
   l_raised := 0;
   begin
      ptl_admin_pkg.save_design_tokens('ZZDPT_CLASSIC', 'LIGHT', '{}');
   exception
      when others then
         l_raised := 1;
   end;
   select count(*) into l_n from ptl_theme_design_token tdt where tdt.theme_code = 'ZZDPT_CLASSIC';
   report('DP-12', l_raised = 0 and l_n = 0,
          'a theme without a design profile has no design token; saving them does nothing');

   -- the switcher style sheet of a premium theme (only when the client offers it: THEME_ALLOWED_CODES)
   if ptl_theme_pkg.is_switcher_enabled = 'Y' and ptl_theme_pkg.is_available('ADVANCE') = 'Y' then
      l_css := ptl_theme_pkg.get_theme_css(null);
      report('DP-13', dbms_lob.instr(l_css, 'html[data-ptl-theme="ADVANCE"][data-ptl-mode="dark"]{') > 0
                      and dbms_lob.instr(l_css, '--ptl-profile:ADVANCE;--ptl-p-surface:GLASS;') > 0
                      and dbms_lob.instr(l_css, '--ptl-d-glass:rgba(28,30,36,0.55);') > 0
                      and dbms_lob.instr(l_css, '.ptl-theme-swatch--ADVANCE{') > 0,
             'the switcher style sheet holds the ADVANCE variants with profile, design tokens and swatch');
   else
      dbms_output.put_line('DP-13  N/A   ADVANCE is not offered by THEME_ALLOWED_CODES or the switcher is off');
   end if;

   apex_session.detach;
   rollback;
   clean_up;
   select count(*) into l_n from ptl_theme t where t.theme_code like 'ZZDPT%';
   select l_n + count(*) into l_n from ptl_user u where u.user_name like 'ZZDPT%';
   report('DP-14', l_n = 0, 'temporary themes and users removed');
exception
   when others then
      dbms_output.put_line('DP-ERR  FAIL  unexpected error: ' || sqlerrm);
      dbms_output.put_line(dbms_utility.format_error_backtrace);
      begin
         apex_session.detach;
      exception
         when others then
            dbms_output.put_line('DP-ERR  detach: ' || sqlerrm);
      end;
      rollback;
      clean_up;
end;
/

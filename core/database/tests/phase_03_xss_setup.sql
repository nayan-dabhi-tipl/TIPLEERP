-- ====================================================================================================
-- phase_03_xss_setup.sql  (DEV ONLY, browser test PO-47)
-- Puts three test strings into 4 display values: app name PUR, menu FIN/BALANCE_SHEET, unit of RAHUL, company name.
-- Run as WKSP_TIPLERP in SQLcl: @phase_03_xss_setup.sql   (note the printed original company name)
-- Undo with phase_03_xss_cleanup.sql '<original company name>' when the PO-47 step is finished. Do not leave the setup in place.
-- Safety: every change is guarded. A row is changed only if it still holds the expected value; otherwise
-- the script stops and rolls back. It changes 4 rows and commits once at the end.
-- ====================================================================================================
set serveroutput on size unlimited
set define off
set feedback off
declare
   l_xss_1 constant varchar2(100 char) := '<img src=x onerror=alert(1)>';
   l_xss_2 constant varchar2(100 char) := '"><script>alert(1)</script>';
   l_xss_3 constant varchar2(100 char) := 'a&b "q" ''x''';
   l_xss_4 constant varchar2(100 char) := '<img src=x onerror=alert(1)>';

   procedure check_one(p_what in varchar2, p_rows in pls_integer) is
   begin
      if p_rows <> 1 then
         raise_application_error(
            -20999,
            'phase_03_xss_setup: ' || p_what || ' was not in the expected state. Nothing changed.'
         );
      end if;
   end check_one;
begin
   -- application name (tile, panel, search) : Purchase -> xss 1
   update ptl_app set app_name = l_xss_1 where app_code = 'PUR' and app_name = 'Purchase';
   check_one('application PUR', sql%rowcount);
   -- menu name (panel, search, recent pages) : Balance Sheet -> xss 2
   update ptl_menu m set m.menu_name = l_xss_2
    where m.menu_code = 'BALANCE_SHEET' and m.menu_name = 'Balance Sheet'
      and m.app_id = (select a.id from ptl_app a where a.app_code = 'FIN');
   check_one('menu FIN / BALANCE_SHEET', sql%rowcount);
   -- unit of RAHUL (header user menu, greeting line) : Corporate Office, New Delhi -> xss 3
   update ptl_user set unit_name = l_xss_3 where user_name = 'RAHUL' and unit_name = 'Corporate Office, New Delhi';
   check_one('user RAHUL', sql%rowcount);
   -- company name (header brand text) -> xss 4, through the package so the cache is refreshed.
   -- The original value is printed: phase_03_xss_cleanup.sql needs it as its argument.
   dbms_output.put_line('phase_03_xss_setup: original COMPANY_NAME = ' || ptl_config_pkg.get_text('COMPANY_NAME'));
   ptl_config_pkg.set_value('COMPANY_NAME', l_xss_4);
   commit;
   dbms_output.put_line('phase_03_xss_setup: done. Reload the portal page.');
exception
   when others then
      rollback;
      raise;
end;
/

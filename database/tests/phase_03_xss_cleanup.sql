-- ====================================================================================================
-- phase_03_xss_cleanup.sql  (DEV ONLY, browser test PO-47)
-- Restores the 4 values changed by phase_03_xss_setup.sql to their normal DEV values.
-- Run as WKSP_TIPLERP in SQLcl: @phase_03_xss_cleanup.sql
-- Run it when the PO-47 step of the browser run sheet is finished.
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
            'phase_03_xss_cleanup: ' || p_what || ' was not in the expected state. Nothing changed.'
         );
      end if;
   end check_one;
begin
   update dcm_app set app_name = 'Purchase' where app_code = 'PUR' and app_name = l_xss_1;
   check_one('application PUR', sql%rowcount);
   update dcm_menu m set m.menu_name = 'Balance Sheet'
    where m.menu_code = 'BALANCE_SHEET' and m.menu_name = l_xss_2
      and m.app_id = (select a.id from dcm_app a where a.app_code = 'FIN');
   check_one('menu FIN / BALANCE_SHEET', sql%rowcount);
   update dcm_user set unit_name = 'Corporate Office, New Delhi' where user_name = 'RAHUL' and unit_name = l_xss_3;
   check_one('user RAHUL', sql%rowcount);
   if dcm_config_pkg.get_text('COMPANY_NAME') <> l_xss_4 then
      check_one('parameter COMPANY_NAME', 0);
   end if;
   dcm_config_pkg.set_value('COMPANY_NAME', 'DCM Shriram');
   commit;
   dbms_output.put_line('phase_03_xss_cleanup: done. Reload the portal page.');
exception
   when others then
      rollback;
      raise;
end;
/

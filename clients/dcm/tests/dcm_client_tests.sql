-- ====================================================================================================
-- dcm_client_tests.sql - checks of the DCM Shriram client data (run after core/database/install/install_core.sql and
-- clients/dcm/install_client.sql). Run as the portal schema in SQLcl, from this folder, stdin closed:
--    sql -S -name <connection> @dcm_client_tests.sql < /dev/null
-- Moved here from the core test phase_03_db_tests.sql (PO-18a, PO-18b) in Phase 03b T30: the colours of the DCM theme are
-- client data, the core tests must not know them. Read only. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off
declare
   l_n pls_integer;

   procedure t(
      p_id in varchar2,
      p_ok in boolean,
      p_text in varchar2
   ) is
   begin
      dbms_output.put_line(rpad(p_id, 9) || case when p_ok then 'PASS' else 'FAIL' end || '  ' || p_text);
   end t;
begin
   select count(*) into l_n from ptl_theme_token tt
    where (tt.token_code, tt.default_value) in (
             ('BUTTON_PRIMARY_BG', '#007bb0'), ('LOGO_BADGE_BG', '#007bb0'), ('CONTINUE_CARD_BG', '#007bb0'),
             ('LINK_ACTIVE', '#00749f'), ('TEXT_SECONDARY', '#676b71'),
             ('ICON', '#0090c9'), ('CHART_BAR', '#0090c9'), ('HEADER_BG', '#1c1f24')
          );
   t('DCM-01', l_n = 8, 'DCM colour defaults (D-049) set; icon, bar and header keep their values');
   select count(*) into l_n from ptl_theme_token tt
    where tt.token_code in ('BUTTON_PRIMARY_BG', 'LOGO_BADGE_BG', 'CONTINUE_CARD_BG', 'LINK_ACTIVE', 'TEXT_SECONDARY')
      and tt.token_value = tt.default_value;
   t('DCM-02', l_n = 5, 'the 5 colour tokens use the new default as current value');
   select count(*) into l_n from ptl_config_param cp
    where (cp.param_code, cp.param_value) in (('COMPANY_NAME', 'DCM Shriram'), ('COMPANY_SHORT_NAME', 'DCM'));
   t('DCM-03', l_n = 2, 'company name and short name are the DCM brand');
end;
/
exit

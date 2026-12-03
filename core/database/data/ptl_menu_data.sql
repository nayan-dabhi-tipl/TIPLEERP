-- ====================================================================================================
-- data : ptl_menu
-- SAMPLE: 280 menus of the wireframe. Replace with the client list.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into ptl_menu t
using (
   select a.id as app_id,
          'CHART_OF_ACCOUNTS' as menu_code,
          'Chart of Accounts' as menu_name,
          'MASTER' as category_code,
          'CHART-OF-ACCOUNTS' as apex_page_alias,
          'fa-book' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'COST_CENTRES' as menu_code,
          'Cost Centres' as menu_name,
          'MASTER' as category_code,
          'COST-CENTRES' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BANK_ACCOUNTS' as menu_code,
          'Bank Accounts' as menu_name,
          'MASTER' as category_code,
          'BANK-ACCOUNTS' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PARTY_LEDGERS' as menu_code,
          'Party Ledgers' as menu_name,
          'MASTER' as category_code,
          'PARTY-LEDGERS' as apex_page_alias,
          'fa-list' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'JOURNAL_VOUCHER' as menu_code,
          'Journal Voucher' as menu_name,
          'TRANSACTION' as category_code,
          'JOURNAL-VOUCHER' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PAYMENT_VOUCHER' as menu_code,
          'Payment Voucher' as menu_name,
          'TRANSACTION' as category_code,
          'PAYMENT-VOUCHER' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'RECEIPT_VOUCHER' as menu_code,
          'Receipt Voucher' as menu_name,
          'TRANSACTION' as category_code,
          'RECEIPT-VOUCHER' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEBIT_CREDIT_NOTE' as menu_code,
          'Debit / Credit Note' as menu_name,
          'TRANSACTION' as category_code,
          'DEBIT-CREDIT-NOTE' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BANK_RECONCILIATION' as menu_code,
          'Bank Reconciliation' as menu_name,
          'TRANSACTION' as category_code,
          'BANK-RECONCILIATION' as apex_page_alias,
          'fa-inr' as icon_class,
          50 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRIAL_BALANCE' as menu_code,
          'Trial Balance' as menu_name,
          'REPORT' as category_code,
          'TRIAL-BALANCE' as apex_page_alias,
          'fa-book' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PROFIT_AND_LOSS' as menu_code,
          'Profit & Loss' as menu_name,
          'REPORT' as category_code,
          'PROFIT-AND-LOSS' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BALANCE_SHEET' as menu_code,
          'Balance Sheet' as menu_name,
          'REPORT' as category_code,
          'BALANCE-SHEET' as apex_page_alias,
          'fa-book' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'AGEING_ANALYSIS' as menu_code,
          'Ageing Analysis' as menu_name,
          'REPORT' as category_code,
          'AGEING-ANALYSIS' as apex_page_alias,
          'fa-bar-chart' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FINANCIAL_YEAR' as menu_code,
          'Financial Year' as menu_name,
          'SETUP' as category_code,
          'FINANCIAL-YEAR' as apex_page_alias,
          'fa-book' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VOUCHER_SERIES' as menu_code,
          'Voucher Series' as menu_name,
          'SETUP' as category_code,
          'VOUCHER-SERIES' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FIN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ITEM_MASTER' as menu_code,
          'Item Master' as menu_name,
          'MASTER' as category_code,
          'ITEM-MASTER' as apex_page_alias,
          'fa-cubes' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VENDOR_MASTER' as menu_code,
          'Vendor Master' as menu_name,
          'MASTER' as category_code,
          'VENDOR-MASTER' as apex_page_alias,
          'fa-shopping-bag' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'RATE_CONTRACTS' as menu_code,
          'Rate Contracts' as menu_name,
          'MASTER' as category_code,
          'RATE-CONTRACTS' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PURCHASE_REQUISITION' as menu_code,
          'Purchase Requisition' as menu_name,
          'TRANSACTION' as category_code,
          'PURCHASE-REQUISITION' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'REQUEST_FOR_QUOTATION' as menu_code,
          'Request for Quotation' as menu_name,
          'TRANSACTION' as category_code,
          'REQUEST-FOR-QUOTATION' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PURCHASE_ORDER' as menu_code,
          'Purchase Order' as menu_name,
          'TRANSACTION' as category_code,
          'PURCHASE-ORDER' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PO_AMENDMENT' as menu_code,
          'PO Amendment' as menu_name,
          'TRANSACTION' as category_code,
          'PO-AMENDMENT' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PO_APPROVAL' as menu_code,
          'PO Approval' as menu_name,
          'APPROVAL' as category_code,
          'PO-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'INDENT_APPROVAL' as menu_code,
          'Indent Approval' as menu_name,
          'APPROVAL' as category_code,
          'INDENT-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PENDING_PO_REPORT' as menu_code,
          'Pending PO Report' as menu_name,
          'REPORT' as category_code,
          'PENDING-PO-REPORT' as apex_page_alias,
          'fa-bar-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VENDOR_PERFORMANCE' as menu_code,
          'Vendor Performance' as menu_name,
          'REPORT' as category_code,
          'VENDOR-PERFORMANCE' as apex_page_alias,
          'fa-line-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PURCHASE_REGISTER' as menu_code,
          'Purchase Register' as menu_name,
          'REPORT' as category_code,
          'PURCHASE-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PUR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STORE_LOCATIONS' as menu_code,
          'Store Locations' as menu_name,
          'MASTER' as category_code,
          'STORE-LOCATIONS' as apex_page_alias,
          'fa-map-marker' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ITEM_CATEGORIES' as menu_code,
          'Item Categories' as menu_name,
          'MASTER' as category_code,
          'ITEM-CATEGORIES' as apex_page_alias,
          'fa-cubes' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BIN_MASTER' as menu_code,
          'Bin Master' as menu_name,
          'MASTER' as category_code,
          'BIN-MASTER' as apex_page_alias,
          'fa-cubes' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GOODS_RECEIPT_NOTE' as menu_code,
          'Goods Receipt Note' as menu_name,
          'TRANSACTION' as category_code,
          'GOODS-RECEIPT-NOTE' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MATERIAL_ISSUE' as menu_code,
          'Material Issue' as menu_name,
          'TRANSACTION' as category_code,
          'MATERIAL-ISSUE' as apex_page_alias,
          'fa-cubes' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STOCK_TRANSFER' as menu_code,
          'Stock Transfer' as menu_name,
          'TRANSACTION' as category_code,
          'STOCK-TRANSFER' as apex_page_alias,
          'fa-cubes' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PHYSICAL_STOCK_COUNT' as menu_code,
          'Physical Stock Count' as menu_name,
          'TRANSACTION' as category_code,
          'PHYSICAL-STOCK-COUNT' as apex_page_alias,
          'fa-cubes' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STOCK_LEDGER' as menu_code,
          'Stock Ledger' as menu_name,
          'REPORT' as category_code,
          'STOCK-LEDGER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STOCK_VALUATION' as menu_code,
          'Stock Valuation' as menu_name,
          'REPORT' as category_code,
          'STOCK-VALUATION' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'NON_MOVING_ITEMS' as menu_code,
          'Non-moving Items' as menu_name,
          'REPORT' as category_code,
          'NON-MOVING-ITEMS' as apex_page_alias,
          'fa-cubes' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'REORDER_LEVEL_REPORT' as menu_code,
          'Reorder Level Report' as menu_name,
          'REPORT' as category_code,
          'REORDER-LEVEL-REPORT' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'INV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CUSTOMER_MASTER' as menu_code,
          'Customer Master' as menu_name,
          'MASTER' as category_code,
          'CUSTOMER-MASTER' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PRICE_LIST' as menu_code,
          'Price List' as menu_name,
          'MASTER' as category_code,
          'PRICE-LIST' as apex_page_alias,
          'fa-tag' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEALER_NETWORK' as menu_code,
          'Dealer Network' as menu_name,
          'MASTER' as category_code,
          'DEALER-NETWORK' as apex_page_alias,
          'fa-users' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALES_ORDER' as menu_code,
          'Sales Order' as menu_name,
          'TRANSACTION' as category_code,
          'SALES-ORDER' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DELIVERY_ORDER' as menu_code,
          'Delivery Order' as menu_name,
          'TRANSACTION' as category_code,
          'DELIVERY-ORDER' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALES_INVOICE' as menu_code,
          'Sales Invoice' as menu_name,
          'TRANSACTION' as category_code,
          'SALES-INVOICE' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALES_RETURN' as menu_code,
          'Sales Return' as menu_name,
          'TRANSACTION' as category_code,
          'SALES-RETURN' as apex_page_alias,
          'fa-tag' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CREDIT_LIMIT_APPROVAL' as menu_code,
          'Credit Limit Approval' as menu_name,
          'APPROVAL' as category_code,
          'CREDIT-LIMIT-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DISCOUNT_APPROVAL' as menu_code,
          'Discount Approval' as menu_name,
          'APPROVAL' as category_code,
          'DISCOUNT-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALES_REGISTER' as menu_code,
          'Sales Register' as menu_name,
          'REPORT' as category_code,
          'SALES-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEALER_WISE_SALES' as menu_code,
          'Dealer-wise Sales' as menu_name,
          'REPORT' as category_code,
          'DEALER-WISE-SALES' as apex_page_alias,
          'fa-users' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'OUTSTANDING_RECEIVABLES' as menu_code,
          'Outstanding Receivables' as menu_name,
          'REPORT' as category_code,
          'OUTSTANDING-RECEIVABLES' as apex_page_alias,
          'fa-bar-chart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'SAL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EMPLOYEE_MASTER' as menu_code,
          'Employee Master' as menu_name,
          'MASTER' as category_code,
          'EMPLOYEE-MASTER' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEPARTMENTS' as menu_code,
          'Departments' as menu_name,
          'MASTER' as category_code,
          'DEPARTMENTS' as apex_page_alias,
          'fa-users' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DESIGNATIONS' as menu_code,
          'Designations' as menu_name,
          'MASTER' as category_code,
          'DESIGNATIONS' as apex_page_alias,
          'fa-users' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GRADE_STRUCTURE' as menu_code,
          'Grade Structure' as menu_name,
          'MASTER' as category_code,
          'GRADE-STRUCTURE' as apex_page_alias,
          'fa-sliders' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'JOINING' as menu_code,
          'Joining' as menu_name,
          'TRANSACTION' as category_code,
          'JOINING' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRANSFER_AND_PROMOTION' as menu_code,
          'Transfer & Promotion' as menu_name,
          'TRANSACTION' as category_code,
          'TRANSFER-AND-PROMOTION' as apex_page_alias,
          'fa-users' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SEPARATION' as menu_code,
          'Separation' as menu_name,
          'TRANSACTION' as category_code,
          'SEPARATION' as apex_page_alias,
          'fa-users' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'HEADCOUNT_REPORT' as menu_code,
          'Headcount Report' as menu_name,
          'REPORT' as category_code,
          'HEADCOUNT-REPORT' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ATTRITION_REPORT' as menu_code,
          'Attrition Report' as menu_name,
          'REPORT' as category_code,
          'ATTRITION-REPORT' as apex_page_alias,
          'fa-users' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EMPLOYEE_DIRECTORY' as menu_code,
          'Employee Directory' as menu_name,
          'REPORT' as category_code,
          'EMPLOYEE-DIRECTORY' as apex_page_alias,
          'fa-list' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'HRM'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALARY_COMPONENTS' as menu_code,
          'Salary Components' as menu_name,
          'MASTER' as category_code,
          'SALARY-COMPONENTS' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PAY_STRUCTURE' as menu_code,
          'Pay Structure' as menu_name,
          'MASTER' as category_code,
          'PAY-STRUCTURE' as apex_page_alias,
          'fa-sliders' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STATUTORY_SETTINGS' as menu_code,
          'Statutory Settings' as menu_name,
          'MASTER' as category_code,
          'STATUTORY-SETTINGS' as apex_page_alias,
          'fa-sliders' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MONTHLY_PAYROLL_RUN' as menu_code,
          'Monthly Payroll Run' as menu_name,
          'TRANSACTION' as category_code,
          'MONTHLY-PAYROLL-RUN' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ARREARS_PROCESSING' as menu_code,
          'Arrears Processing' as menu_name,
          'TRANSACTION' as category_code,
          'ARREARS-PROCESSING' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LOANS_AND_ADVANCES' as menu_code,
          'Loans & Advances' as menu_name,
          'TRANSACTION' as category_code,
          'LOANS-AND-ADVANCES' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FULL_AND_FINAL_SETTLEMENT' as menu_code,
          'Full & Final Settlement' as menu_name,
          'TRANSACTION' as category_code,
          'FULL-AND-FINAL-SETTLEMENT' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALARY_REGISTER' as menu_code,
          'Salary Register' as menu_name,
          'REPORT' as category_code,
          'SALARY-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PF_ESI_REPORT' as menu_code,
          'PF / ESI Report' as menu_name,
          'REPORT' as category_code,
          'PF-ESI-REPORT' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BANK_TRANSFER_STATEMENT' as menu_code,
          'Bank Transfer Statement' as menu_name,
          'REPORT' as category_code,
          'BANK-TRANSFER-STATEMENT' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FORM_16' as menu_code,
          'Form 16' as menu_name,
          'REPORT' as category_code,
          'FORM-16' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'PAY'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ATTENDANCE_MARKING' as menu_code,
          'Attendance Marking' as menu_name,
          'TRANSACTION' as category_code,
          'ATTENDANCE-MARKING' as apex_page_alias,
          'fa-clock-o' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LEAVE_APPLICATION' as menu_code,
          'Leave Application' as menu_name,
          'TRANSACTION' as category_code,
          'LEAVE-APPLICATION' as apex_page_alias,
          'fa-clock-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SHIFT_ROSTER' as menu_code,
          'Shift Roster' as menu_name,
          'TRANSACTION' as category_code,
          'SHIFT-ROSTER' as apex_page_alias,
          'fa-clock-o' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'OUTDOOR_DUTY' as menu_code,
          'Outdoor Duty' as menu_name,
          'TRANSACTION' as category_code,
          'OUTDOOR-DUTY' as apex_page_alias,
          'fa-clock-o' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LEAVE_APPROVAL' as menu_code,
          'Leave Approval' as menu_name,
          'APPROVAL' as category_code,
          'LEAVE-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'REGULARISATION_APPROVAL' as menu_code,
          'Regularisation Approval' as menu_name,
          'APPROVAL' as category_code,
          'REGULARISATION-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MONTHLY_ATTENDANCE' as menu_code,
          'Monthly Attendance' as menu_name,
          'REPORT' as category_code,
          'MONTHLY-ATTENDANCE' as apex_page_alias,
          'fa-clock-o' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LEAVE_BALANCE' as menu_code,
          'Leave Balance' as menu_name,
          'REPORT' as category_code,
          'LEAVE-BALANCE' as apex_page_alias,
          'fa-clock-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LATE_COMING_REPORT' as menu_code,
          'Late Coming Report' as menu_name,
          'REPORT' as category_code,
          'LATE-COMING-REPORT' as apex_page_alias,
          'fa-clock-o' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'HOLIDAY_CALENDAR' as menu_code,
          'Holiday Calendar' as menu_name,
          'SETUP' as category_code,
          'HOLIDAY-CALENDAR' as apex_page_alias,
          'fa-clock-o' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SHIFT_MASTER' as menu_code,
          'Shift Master' as menu_name,
          'SETUP' as category_code,
          'SHIFT-MASTER' as apex_page_alias,
          'fa-clock-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'ATT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BILL_OF_MATERIALS' as menu_code,
          'Bill of Materials' as menu_name,
          'MASTER' as category_code,
          'BILL-OF-MATERIALS' as apex_page_alias,
          'fa-cubes' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ROUTING' as menu_code,
          'Routing' as menu_name,
          'MASTER' as category_code,
          'ROUTING' as apex_page_alias,
          'fa-industry' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'WORK_CENTRES' as menu_code,
          'Work Centres' as menu_name,
          'MASTER' as category_code,
          'WORK-CENTRES' as apex_page_alias,
          'fa-map-marker' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PRODUCTION_PLAN' as menu_code,
          'Production Plan' as menu_name,
          'TRANSACTION' as category_code,
          'PRODUCTION-PLAN' as apex_page_alias,
          'fa-industry' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'WORK_ORDER' as menu_code,
          'Work Order' as menu_name,
          'TRANSACTION' as category_code,
          'WORK-ORDER' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PRODUCTION_ENTRY' as menu_code,
          'Production Entry' as menu_name,
          'TRANSACTION' as category_code,
          'PRODUCTION-ENTRY' as apex_page_alias,
          'fa-industry' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SHIFT_LOG' as menu_code,
          'Shift Log' as menu_name,
          'TRANSACTION' as category_code,
          'SHIFT-LOG' as apex_page_alias,
          'fa-list' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DAILY_PRODUCTION_REPORT' as menu_code,
          'Daily Production Report' as menu_name,
          'REPORT' as category_code,
          'DAILY-PRODUCTION-REPORT' as apex_page_alias,
          'fa-industry' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CAPACITY_UTILISATION' as menu_code,
          'Capacity Utilisation' as menu_name,
          'REPORT' as category_code,
          'CAPACITY-UTILISATION' as apex_page_alias,
          'fa-line-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PLAN_VS_ACTUAL' as menu_code,
          'Plan vs Actual' as menu_name,
          'REPORT' as category_code,
          'PLAN-VS-ACTUAL' as apex_page_alias,
          'fa-line-chart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PRD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TEST_PARAMETERS' as menu_code,
          'Test Parameters' as menu_name,
          'MASTER' as category_code,
          'TEST-PARAMETERS' as apex_page_alias,
          'fa-flask' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SPECIFICATIONS' as menu_code,
          'Specifications' as menu_name,
          'MASTER' as category_code,
          'SPECIFICATIONS' as apex_page_alias,
          'fa-flask' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SAMPLING_PLAN' as menu_code,
          'Sampling Plan' as menu_name,
          'MASTER' as category_code,
          'SAMPLING-PLAN' as apex_page_alias,
          'fa-industry' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SAMPLE_REGISTRATION' as menu_code,
          'Sample Registration' as menu_name,
          'TRANSACTION' as category_code,
          'SAMPLE-REGISTRATION' as apex_page_alias,
          'fa-flask' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LAB_TEST_ENTRY' as menu_code,
          'Lab Test Entry' as menu_name,
          'TRANSACTION' as category_code,
          'LAB-TEST-ENTRY' as apex_page_alias,
          'fa-flask' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CERTIFICATE_OF_ANALYSIS' as menu_code,
          'Certificate of Analysis' as menu_name,
          'TRANSACTION' as category_code,
          'CERTIFICATE-OF-ANALYSIS' as apex_page_alias,
          'fa-flask' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BATCH_RELEASE_APPROVAL' as menu_code,
          'Batch Release Approval' as menu_name,
          'APPROVAL' as category_code,
          'BATCH-RELEASE-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'QUALITY_TREND' as menu_code,
          'Quality Trend' as menu_name,
          'REPORT' as category_code,
          'QUALITY-TREND' as apex_page_alias,
          'fa-line-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'REJECTION_ANALYSIS' as menu_code,
          'Rejection Analysis' as menu_name,
          'REPORT' as category_code,
          'REJECTION-ANALYSIS' as apex_page_alias,
          'fa-bar-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'QC'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EQUIPMENT_MASTER' as menu_code,
          'Equipment Master' as menu_name,
          'MASTER' as category_code,
          'EQUIPMENT-MASTER' as apex_page_alias,
          'fa-wrench' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SPARE_PARTS' as menu_code,
          'Spare Parts' as menu_name,
          'MASTER' as category_code,
          'SPARE-PARTS' as apex_page_alias,
          'fa-wrench' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MAINTENANCE_TEAMS' as menu_code,
          'Maintenance Teams' as menu_name,
          'MASTER' as category_code,
          'MAINTENANCE-TEAMS' as apex_page_alias,
          'fa-users' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BREAKDOWN_REQUEST' as menu_code,
          'Breakdown Request' as menu_name,
          'TRANSACTION' as category_code,
          'BREAKDOWN-REQUEST' as apex_page_alias,
          'fa-wrench' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MAINTENANCE_WORK_ORDER' as menu_code,
          'Maintenance Work Order' as menu_name,
          'TRANSACTION' as category_code,
          'MAINTENANCE-WORK-ORDER' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PREVENTIVE_SCHEDULE' as menu_code,
          'Preventive Schedule' as menu_name,
          'TRANSACTION' as category_code,
          'PREVENTIVE-SCHEDULE' as apex_page_alias,
          'fa-file-text-o' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'JOB_COMPLETION' as menu_code,
          'Job Completion' as menu_name,
          'TRANSACTION' as category_code,
          'JOB-COMPLETION' as apex_page_alias,
          'fa-flag-checkered' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DOWNTIME_ANALYSIS' as menu_code,
          'Downtime Analysis' as menu_name,
          'REPORT' as category_code,
          'DOWNTIME-ANALYSIS' as apex_page_alias,
          'fa-wrench' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MTBF_MTTR' as menu_code,
          'MTBF / MTTR' as menu_name,
          'REPORT' as category_code,
          'MTBF-MTTR' as apex_page_alias,
          'fa-wrench' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PM_COMPLIANCE' as menu_code,
          'PM Compliance' as menu_name,
          'REPORT' as category_code,
          'PM-COMPLIANCE' as apex_page_alias,
          'fa-wrench' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'MNT'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GROWER_MASTER' as menu_code,
          'Grower Master' as menu_name,
          'MASTER' as category_code,
          'GROWER-MASTER' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VILLAGE_AND_CENTRE' as menu_code,
          'Village & Centre' as menu_name,
          'MASTER' as category_code,
          'VILLAGE-AND-CENTRE' as apex_page_alias,
          'fa-map-marker' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CANE_VARIETY' as menu_code,
          'Cane Variety' as menu_name,
          'MASTER' as category_code,
          'CANE-VARIETY' as apex_page_alias,
          'fa-leaf' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SURVEY_ENTRY' as menu_code,
          'Survey Entry' as menu_name,
          'TRANSACTION' as category_code,
          'SURVEY-ENTRY' as apex_page_alias,
          'fa-leaf' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CALENDAR_AND_INDENT' as menu_code,
          'Calendar & Indent' as menu_name,
          'TRANSACTION' as category_code,
          'CALENDAR-AND-INDENT' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PURCHASE_SLIP' as menu_code,
          'Purchase Slip' as menu_name,
          'TRANSACTION' as category_code,
          'PURCHASE-SLIP' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CANE_PAYMENT' as menu_code,
          'Cane Payment' as menu_name,
          'TRANSACTION' as category_code,
          'CANE-PAYMENT' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CENTRE_WISE_SUPPLY' as menu_code,
          'Centre-wise Supply' as menu_name,
          'REPORT' as category_code,
          'CENTRE-WISE-SUPPLY' as apex_page_alias,
          'fa-map-marker' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GROWER_PAYMENT_STATUS' as menu_code,
          'Grower Payment Status' as menu_name,
          'REPORT' as category_code,
          'GROWER-PAYMENT-STATUS' as apex_page_alias,
          'fa-users' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VARIETY_WISE_YIELD' as menu_code,
          'Variety-wise Yield' as menu_name,
          'REPORT' as category_code,
          'VARIETY-WISE-YIELD' as apex_page_alias,
          'fa-line-chart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CANE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CRUSHING_ENTRY' as menu_code,
          'Crushing Entry' as menu_name,
          'TRANSACTION' as category_code,
          'CRUSHING-ENTRY' as apex_page_alias,
          'fa-industry' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BOILING_HOUSE_LOG' as menu_code,
          'Boiling House Log' as menu_name,
          'TRANSACTION' as category_code,
          'BOILING-HOUSE-LOG' as apex_page_alias,
          'fa-list' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BAGGING_ENTRY' as menu_code,
          'Bagging Entry' as menu_name,
          'TRANSACTION' as category_code,
          'BAGGING-ENTRY' as apex_page_alias,
          'fa-cubes' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MOLASSES_DISPATCH' as menu_code,
          'Molasses Dispatch' as menu_name,
          'TRANSACTION' as category_code,
          'MOLASSES-DISPATCH' as apex_page_alias,
          'fa-truck' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DAILY_MANUFACTURING_REPORT' as menu_code,
          'Daily Manufacturing Report' as menu_name,
          'REPORT' as category_code,
          'DAILY-MANUFACTURING-REPORT' as apex_page_alias,
          'fa-industry' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'RECOVERY_ANALYSIS' as menu_code,
          'Recovery Analysis' as menu_name,
          'REPORT' as category_code,
          'RECOVERY-ANALYSIS' as apex_page_alias,
          'fa-line-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SEASON_SUMMARY' as menu_code,
          'Season Summary' as menu_name,
          'REPORT' as category_code,
          'SEASON-SUMMARY' as apex_page_alias,
          'fa-industry' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SEASON_SETUP' as menu_code,
          'Season Setup' as menu_name,
          'SETUP' as category_code,
          'SEASON-SETUP' as apex_page_alias,
          'fa-industry' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MILL_PARAMETERS' as menu_code,
          'Mill Parameters' as menu_name,
          'SETUP' as category_code,
          'MILL-PARAMETERS' as apex_page_alias,
          'fa-industry' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'SUG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PRODUCT_MASTER' as menu_code,
          'Product Master' as menu_name,
          'MASTER' as category_code,
          'PRODUCT-MASTER' as apex_page_alias,
          'fa-tag' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEALER_MASTER' as menu_code,
          'Dealer Master' as menu_name,
          'MASTER' as category_code,
          'DEALER-MASTER' as apex_page_alias,
          'fa-users' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GODOWN_MASTER' as menu_code,
          'Godown Master' as menu_name,
          'MASTER' as category_code,
          'GODOWN-MASTER' as apex_page_alias,
          'fa-map-marker' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ALLOCATION_PLAN' as menu_code,
          'Allocation Plan' as menu_name,
          'TRANSACTION' as category_code,
          'ALLOCATION-PLAN' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DISPATCH_ORDER' as menu_code,
          'Dispatch Order' as menu_name,
          'TRANSACTION' as category_code,
          'DISPATCH-ORDER' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SUBSIDY_CLAIM' as menu_code,
          'Subsidy Claim' as menu_name,
          'TRANSACTION' as category_code,
          'SUBSIDY-CLAIM' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STATE_WISE_SALES' as menu_code,
          'State-wise Sales' as menu_name,
          'REPORT' as category_code,
          'STATE-WISE-SALES' as apex_page_alias,
          'fa-tag' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'STOCK_AT_GODOWNS' as menu_code,
          'Stock at Godowns' as menu_name,
          'REPORT' as category_code,
          'STOCK-AT-GODOWNS' as apex_page_alias,
          'fa-cubes' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SUBSIDY_STATUS' as menu_code,
          'Subsidy Status' as menu_name,
          'REPORT' as category_code,
          'SUBSIDY-STATUS' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FER'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CELL_HOUSE_LOG' as menu_code,
          'Cell House Log' as menu_name,
          'TRANSACTION' as category_code,
          'CELL-HOUSE-LOG' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CAUSTIC_SODA_PRODUCTION' as menu_code,
          'Caustic Soda Production' as menu_name,
          'TRANSACTION' as category_code,
          'CAUSTIC-SODA-PRODUCTION' as apex_page_alias,
          'fa-industry' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CHLORINE_FILLING' as menu_code,
          'Chlorine Filling' as menu_name,
          'TRANSACTION' as category_code,
          'CHLORINE-FILLING' as apex_page_alias,
          'fa-industry' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PVC_BATCH_ENTRY' as menu_code,
          'PVC Batch Entry' as menu_name,
          'TRANSACTION' as category_code,
          'PVC-BATCH-ENTRY' as apex_page_alias,
          'fa-industry' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'POWER_PER_TONNE' as menu_code,
          'Power per Tonne' as menu_name,
          'REPORT' as category_code,
          'POWER-PER-TONNE' as apex_page_alias,
          'fa-bolt' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PRODUCTION_SUMMARY' as menu_code,
          'Production Summary' as menu_name,
          'REPORT' as category_code,
          'PRODUCTION-SUMMARY' as apex_page_alias,
          'fa-industry' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'YIELD_REPORT' as menu_code,
          'Yield Report' as menu_name,
          'REPORT' as category_code,
          'YIELD-REPORT' as apex_page_alias,
          'fa-line-chart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PLANT_PARAMETERS' as menu_code,
          'Plant Parameters' as menu_name,
          'SETUP' as category_code,
          'PLANT-PARAMETERS' as apex_page_alias,
          'fa-industry' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CHL'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GENERATION_LOG' as menu_code,
          'Generation Log' as menu_name,
          'TRANSACTION' as category_code,
          'GENERATION-LOG' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FUEL_RECEIPT' as menu_code,
          'Fuel Receipt' as menu_name,
          'TRANSACTION' as category_code,
          'FUEL-RECEIPT' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GRID_EXPORT_ENTRY' as menu_code,
          'Grid Export Entry' as menu_name,
          'TRANSACTION' as category_code,
          'GRID-EXPORT-ENTRY' as apex_page_alias,
          'fa-bolt' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GENERATION_REPORT' as menu_code,
          'Generation Report' as menu_name,
          'REPORT' as category_code,
          'GENERATION-REPORT' as apex_page_alias,
          'fa-bolt' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'HEAT_RATE_ANALYSIS' as menu_code,
          'Heat Rate Analysis' as menu_name,
          'REPORT' as category_code,
          'HEAT-RATE-ANALYSIS' as apex_page_alias,
          'fa-line-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FUEL_CONSUMPTION' as menu_code,
          'Fuel Consumption' as menu_name,
          'REPORT' as category_code,
          'FUEL-CONSUMPTION' as apex_page_alias,
          'fa-bolt' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TURBINE_MASTER' as menu_code,
          'Turbine Master' as menu_name,
          'SETUP' as category_code,
          'TURBINE-MASTER' as apex_page_alias,
          'fa-cubes' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TARIFF_SETUP' as menu_code,
          'Tariff Setup' as menu_name,
          'SETUP' as category_code,
          'TARIFF-SETUP' as apex_page_alias,
          'fa-bolt' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PWR'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRANSPORTER_MASTER' as menu_code,
          'Transporter Master' as menu_name,
          'MASTER' as category_code,
          'TRANSPORTER-MASTER' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ROUTE_MASTER' as menu_code,
          'Route Master' as menu_name,
          'MASTER' as category_code,
          'ROUTE-MASTER' as apex_page_alias,
          'fa-map-marker' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VEHICLE_TYPES' as menu_code,
          'Vehicle Types' as menu_name,
          'MASTER' as category_code,
          'VEHICLE-TYPES' as apex_page_alias,
          'fa-truck' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FREIGHT_BOOKING' as menu_code,
          'Freight Booking' as menu_name,
          'TRANSACTION' as category_code,
          'FREIGHT-BOOKING' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LOADING_SLIP' as menu_code,
          'Loading Slip' as menu_name,
          'TRANSACTION' as category_code,
          'LOADING-SLIP' as apex_page_alias,
          'fa-cubes' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRIP_CLOSURE' as menu_code,
          'Trip Closure' as menu_name,
          'TRANSACTION' as category_code,
          'TRIP-CLOSURE' as apex_page_alias,
          'fa-flag-checkered' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FREIGHT_BILL' as menu_code,
          'Freight Bill' as menu_name,
          'TRANSACTION' as category_code,
          'FREIGHT-BILL' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DISPATCH_REGISTER' as menu_code,
          'Dispatch Register' as menu_name,
          'REPORT' as category_code,
          'DISPATCH-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRANSPORTER_PERFORMANCE' as menu_code,
          'Transporter Performance' as menu_name,
          'REPORT' as category_code,
          'TRANSPORTER-PERFORMANCE' as apex_page_alias,
          'fa-line-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FREIGHT_COST_ANALYSIS' as menu_code,
          'Freight Cost Analysis' as menu_name,
          'REPORT' as category_code,
          'FREIGHT-COST-ANALYSIS' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'LOG'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FIRST_WEIGHMENT' as menu_code,
          'First Weighment' as menu_name,
          'TRANSACTION' as category_code,
          'FIRST-WEIGHMENT' as apex_page_alias,
          'fa-balance-scale' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SECOND_WEIGHMENT' as menu_code,
          'Second Weighment' as menu_name,
          'TRANSACTION' as category_code,
          'SECOND-WEIGHMENT' as apex_page_alias,
          'fa-balance-scale' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MANUAL_OVERRIDE' as menu_code,
          'Manual Override' as menu_name,
          'TRANSACTION' as category_code,
          'MANUAL-OVERRIDE' as apex_page_alias,
          'fa-file-text-o' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'OVERRIDE_APPROVAL' as menu_code,
          'Override Approval' as menu_name,
          'APPROVAL' as category_code,
          'OVERRIDE-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'WEIGHMENT_REGISTER' as menu_code,
          'Weighment Register' as menu_name,
          'REPORT' as category_code,
          'WEIGHMENT-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VEHICLE_WISE_SUMMARY' as menu_code,
          'Vehicle-wise Summary' as menu_name,
          'REPORT' as category_code,
          'VEHICLE-WISE-SUMMARY' as apex_page_alias,
          'fa-truck' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'WEIGHBRIDGE_CALIBRATION' as menu_code,
          'Weighbridge Calibration' as menu_name,
          'SETUP' as category_code,
          'WEIGHBRIDGE-CALIBRATION' as apex_page_alias,
          'fa-balance-scale' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'WB'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VISITOR_ENTRY' as menu_code,
          'Visitor Entry' as menu_name,
          'TRANSACTION' as category_code,
          'VISITOR-ENTRY' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MATERIAL_INWARD' as menu_code,
          'Material Inward' as menu_name,
          'TRANSACTION' as category_code,
          'MATERIAL-INWARD' as apex_page_alias,
          'fa-cubes' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MATERIAL_OUTWARD' as menu_code,
          'Material Outward' as menu_name,
          'TRANSACTION' as category_code,
          'MATERIAL-OUTWARD' as apex_page_alias,
          'fa-cubes' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'RETURNABLE_GATE_PASS' as menu_code,
          'Returnable Gate Pass' as menu_name,
          'TRANSACTION' as category_code,
          'RETURNABLE-GATE-PASS' as apex_page_alias,
          'fa-cubes' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GATE_REGISTER' as menu_code,
          'Gate Register' as menu_name,
          'REPORT' as category_code,
          'GATE-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PENDING_RETURNABLES' as menu_code,
          'Pending Returnables' as menu_name,
          'REPORT' as category_code,
          'PENDING-RETURNABLES' as apex_page_alias,
          'fa-cubes' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VISITOR_LOG' as menu_code,
          'Visitor Log' as menu_name,
          'REPORT' as category_code,
          'VISITOR-LOG' as apex_page_alias,
          'fa-list' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SECURITY_POSTS' as menu_code,
          'Security Posts' as menu_name,
          'SETUP' as category_code,
          'SECURITY-POSTS' as apex_page_alias,
          'fa-map-marker' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'GATE'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VENDOR_REGISTRATION' as menu_code,
          'Vendor Registration' as menu_name,
          'MASTER' as category_code,
          'VENDOR-REGISTRATION' as apex_page_alias,
          'fa-users' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VENDOR_DOCUMENTS' as menu_code,
          'Vendor Documents' as menu_name,
          'MASTER' as category_code,
          'VENDOR-DOCUMENTS' as apex_page_alias,
          'fa-folder-open' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'QUOTATION_SUBMISSION' as menu_code,
          'Quotation Submission' as menu_name,
          'TRANSACTION' as category_code,
          'QUOTATION-SUBMISSION' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'INVOICE_UPLOAD' as menu_code,
          'Invoice Upload' as menu_name,
          'TRANSACTION' as category_code,
          'INVOICE-UPLOAD' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASN_CREATION' as menu_code,
          'ASN Creation' as menu_name,
          'TRANSACTION' as category_code,
          'ASN-CREATION' as apex_page_alias,
          'fa-truck' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PAYMENT_STATUS' as menu_code,
          'Payment Status' as menu_name,
          'REPORT' as category_code,
          'PAYMENT-STATUS' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PO_ACKNOWLEDGEMENT' as menu_code,
          'PO Acknowledgement' as menu_name,
          'REPORT' as category_code,
          'PO-ACKNOWLEDGEMENT' as apex_page_alias,
          'fa-flag-checkered' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'VEN'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ORDER_BOOKING' as menu_code,
          'Order Booking' as menu_name,
          'TRANSACTION' as category_code,
          'ORDER-BOOKING' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CUS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'COMPLAINT_REGISTRATION' as menu_code,
          'Complaint Registration' as menu_name,
          'TRANSACTION' as category_code,
          'COMPLAINT-REGISTRATION' as apex_page_alias,
          'fa-file-text-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CUS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PAYMENT_ADVICE' as menu_code,
          'Payment Advice' as menu_name,
          'TRANSACTION' as category_code,
          'PAYMENT-ADVICE' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CUS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ACCOUNT_STATEMENT' as menu_code,
          'Account Statement' as menu_name,
          'REPORT' as category_code,
          'ACCOUNT-STATEMENT' as apex_page_alias,
          'fa-book' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CUS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ORDER_TRACKING' as menu_code,
          'Order Tracking' as menu_name,
          'REPORT' as category_code,
          'ORDER-TRACKING' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CUS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SCHEME_BENEFITS' as menu_code,
          'Scheme Benefits' as menu_name,
          'REPORT' as category_code,
          'SCHEME-BENEFITS' as apex_page_alias,
          'fa-tag' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CUS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASSET_CATEGORIES' as menu_code,
          'Asset Categories' as menu_name,
          'MASTER' as category_code,
          'ASSET-CATEGORIES' as apex_page_alias,
          'fa-building' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASSET_REGISTER' as menu_code,
          'Asset Register' as menu_name,
          'MASTER' as category_code,
          'ASSET-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASSET_LOCATIONS' as menu_code,
          'Asset Locations' as menu_name,
          'MASTER' as category_code,
          'ASSET-LOCATIONS' as apex_page_alias,
          'fa-map-marker' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASSET_CAPITALISATION' as menu_code,
          'Asset Capitalisation' as menu_name,
          'TRANSACTION' as category_code,
          'ASSET-CAPITALISATION' as apex_page_alias,
          'fa-building' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASSET_TRANSFER' as menu_code,
          'Asset Transfer' as menu_name,
          'TRANSACTION' as category_code,
          'ASSET-TRANSFER' as apex_page_alias,
          'fa-building' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ASSET_DISPOSAL' as menu_code,
          'Asset Disposal' as menu_name,
          'TRANSACTION' as category_code,
          'ASSET-DISPOSAL' as apex_page_alias,
          'fa-building' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEPRECIATION_RUN' as menu_code,
          'Depreciation Run' as menu_name,
          'TRANSACTION' as category_code,
          'DEPRECIATION-RUN' as apex_page_alias,
          'fa-building' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FIXED_ASSET_REGISTER' as menu_code,
          'Fixed Asset Register' as menu_name,
          'REPORT' as category_code,
          'FIXED-ASSET-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DEPRECIATION_SCHEDULE' as menu_code,
          'Depreciation Schedule' as menu_name,
          'REPORT' as category_code,
          'DEPRECIATION-SCHEDULE' as apex_page_alias,
          'fa-building' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PHYSICAL_VERIFICATION' as menu_code,
          'Physical Verification' as menu_name,
          'REPORT' as category_code,
          'PHYSICAL-VERIFICATION' as apex_page_alias,
          'fa-building' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'FA'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GST_INVOICE_UPLOAD' as menu_code,
          'GST Invoice Upload' as menu_name,
          'TRANSACTION' as category_code,
          'GST-INVOICE-UPLOAD' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'E_WAY_BILL' as menu_code,
          'E-way Bill' as menu_name,
          'TRANSACTION' as category_code,
          'E-WAY-BILL' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'E_INVOICE_IRN' as menu_code,
          'E-invoice (IRN)' as menu_name,
          'TRANSACTION' as category_code,
          'E-INVOICE-IRN' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TDS_ENTRY' as menu_code,
          'TDS Entry' as menu_name,
          'TRANSACTION' as category_code,
          'TDS-ENTRY' as apex_page_alias,
          'fa-percent' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GSTR_1_SUMMARY' as menu_code,
          'GSTR-1 Summary' as menu_name,
          'REPORT' as category_code,
          'GSTR-1-SUMMARY' as apex_page_alias,
          'fa-percent' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GSTR_3B_WORKING' as menu_code,
          'GSTR-3B Working' as menu_name,
          'REPORT' as category_code,
          'GSTR-3B-WORKING' as apex_page_alias,
          'fa-percent' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ITC_RECONCILIATION' as menu_code,
          'ITC Reconciliation' as menu_name,
          'REPORT' as category_code,
          'ITC-RECONCILIATION' as apex_page_alias,
          'fa-percent' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TDS_RETURN' as menu_code,
          'TDS Return' as menu_name,
          'REPORT' as category_code,
          'TDS-RETURN' as apex_page_alias,
          'fa-percent' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'GSTIN_SETUP' as menu_code,
          'GSTIN Setup' as menu_name,
          'SETUP' as category_code,
          'GSTIN-SETUP' as apex_page_alias,
          'fa-percent' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'HSN_MASTER' as menu_code,
          'HSN Master' as menu_name,
          'SETUP' as category_code,
          'HSN-MASTER' as apex_page_alias,
          'fa-percent' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'GST'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BUDGET_HEADS' as menu_code,
          'Budget Heads' as menu_name,
          'MASTER' as category_code,
          'BUDGET-HEADS' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'COST_CENTRE_MAPPING' as menu_code,
          'Cost Centre Mapping' as menu_name,
          'MASTER' as category_code,
          'COST-CENTRE-MAPPING' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BUDGET_PREPARATION' as menu_code,
          'Budget Preparation' as menu_name,
          'TRANSACTION' as category_code,
          'BUDGET-PREPARATION' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BUDGET_REVISION' as menu_code,
          'Budget Revision' as menu_name,
          'TRANSACTION' as category_code,
          'BUDGET-REVISION' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BUDGET_TRANSFER' as menu_code,
          'Budget Transfer' as menu_name,
          'TRANSACTION' as category_code,
          'BUDGET-TRANSFER' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BUDGET_APPROVAL' as menu_code,
          'Budget Approval' as menu_name,
          'APPROVAL' as category_code,
          'BUDGET-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BUDGET_VS_ACTUAL' as menu_code,
          'Budget vs Actual' as menu_name,
          'REPORT' as category_code,
          'BUDGET-VS-ACTUAL' as apex_page_alias,
          'fa-line-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'VARIANCE_REPORT' as menu_code,
          'Variance Report' as menu_name,
          'REPORT' as category_code,
          'VARIANCE-REPORT' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'BUD'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BANK_MASTER' as menu_code,
          'Bank Master' as menu_name,
          'MASTER' as category_code,
          'BANK-MASTER' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FACILITY_LIMITS' as menu_code,
          'Facility Limits' as menu_name,
          'MASTER' as category_code,
          'FACILITY-LIMITS' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FUND_TRANSFER' as menu_code,
          'Fund Transfer' as menu_name,
          'TRANSACTION' as category_code,
          'FUND-TRANSFER' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FIXED_DEPOSIT' as menu_code,
          'Fixed Deposit' as menu_name,
          'TRANSACTION' as category_code,
          'FIXED-DEPOSIT' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LC_OPENING' as menu_code,
          'LC Opening' as menu_name,
          'TRANSACTION' as category_code,
          'LC-OPENING' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'BANK_GUARANTEE' as menu_code,
          'Bank Guarantee' as menu_name,
          'TRANSACTION' as category_code,
          'BANK-GUARANTEE' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DAILY_CASH_POSITION' as menu_code,
          'Daily Cash Position' as menu_name,
          'REPORT' as category_code,
          'DAILY-CASH-POSITION' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FUND_FLOW' as menu_code,
          'Fund Flow' as menu_name,
          'REPORT' as category_code,
          'FUND-FLOW' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'LC_BG_REGISTER' as menu_code,
          'LC / BG Register' as menu_name,
          'REPORT' as category_code,
          'LC-BG-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'TRS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'INCIDENT_REPORT' as menu_code,
          'Incident Report' as menu_name,
          'TRANSACTION' as category_code,
          'INCIDENT-REPORT' as apex_page_alias,
          'fa-shield' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'NEAR_MISS' as menu_code,
          'Near Miss' as menu_name,
          'TRANSACTION' as category_code,
          'NEAR-MISS' as apex_page_alias,
          'fa-shield' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'WORK_PERMIT' as menu_code,
          'Work Permit' as menu_name,
          'TRANSACTION' as category_code,
          'WORK-PERMIT' as apex_page_alias,
          'fa-shield' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SAFETY_AUDIT' as menu_code,
          'Safety Audit' as menu_name,
          'TRANSACTION' as category_code,
          'SAFETY-AUDIT' as apex_page_alias,
          'fa-shield' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PERMIT_APPROVAL' as menu_code,
          'Permit Approval' as menu_name,
          'APPROVAL' as category_code,
          'PERMIT-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'INCIDENT_STATISTICS' as menu_code,
          'Incident Statistics' as menu_name,
          'REPORT' as category_code,
          'INCIDENT-STATISTICS' as apex_page_alias,
          'fa-line-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EMISSION_REPORT' as menu_code,
          'Emission Report' as menu_name,
          'REPORT' as category_code,
          'EMISSION-REPORT' as apex_page_alias,
          'fa-bar-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'AUDIT_FINDINGS' as menu_code,
          'Audit Findings' as menu_name,
          'REPORT' as category_code,
          'AUDIT-FINDINGS' as apex_page_alias,
          'fa-shield' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'HAZARD_REGISTER' as menu_code,
          'Hazard Register' as menu_name,
          'SETUP' as category_code,
          'HAZARD-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'EHS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PROJECT_MASTER' as menu_code,
          'Project Master' as menu_name,
          'MASTER' as category_code,
          'PROJECT-MASTER' as apex_page_alias,
          'fa-tasks' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'WBS_TEMPLATE' as menu_code,
          'WBS Template' as menu_name,
          'MASTER' as category_code,
          'WBS-TEMPLATE' as apex_page_alias,
          'fa-clock-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PROJECT_PLAN' as menu_code,
          'Project Plan' as menu_name,
          'TRANSACTION' as category_code,
          'PROJECT-PLAN' as apex_page_alias,
          'fa-tasks' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PROGRESS_UPDATE' as menu_code,
          'Progress Update' as menu_name,
          'TRANSACTION' as category_code,
          'PROGRESS-UPDATE' as apex_page_alias,
          'fa-tasks' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MATERIAL_REQUEST' as menu_code,
          'Material Request' as menu_name,
          'TRANSACTION' as category_code,
          'MATERIAL-REQUEST' as apex_page_alias,
          'fa-cubes' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CONTRACTOR_BILL' as menu_code,
          'Contractor Bill' as menu_name,
          'TRANSACTION' as category_code,
          'CONTRACTOR-BILL' as apex_page_alias,
          'fa-inr' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PROJECT_STATUS' as menu_code,
          'Project Status' as menu_name,
          'REPORT' as category_code,
          'PROJECT-STATUS' as apex_page_alias,
          'fa-tasks' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'COST_VS_BUDGET' as menu_code,
          'Cost vs Budget' as menu_name,
          'REPORT' as category_code,
          'COST-VS-BUDGET' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MILESTONE_TRACKER' as menu_code,
          'Milestone Tracker' as menu_name,
          'REPORT' as category_code,
          'MILESTONE-TRACKER' as apex_page_alias,
          'fa-tasks' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'PRJ'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CONTRACT_TYPES' as menu_code,
          'Contract Types' as menu_name,
          'MASTER' as category_code,
          'CONTRACT-TYPES' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CLAUSE_LIBRARY' as menu_code,
          'Clause Library' as menu_name,
          'MASTER' as category_code,
          'CLAUSE-LIBRARY' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'NEW_CONTRACT' as menu_code,
          'New Contract' as menu_name,
          'TRANSACTION' as category_code,
          'NEW-CONTRACT' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'AMENDMENT' as menu_code,
          'Amendment' as menu_name,
          'TRANSACTION' as category_code,
          'AMENDMENT' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'RENEWAL' as menu_code,
          'Renewal' as menu_name,
          'TRANSACTION' as category_code,
          'RENEWAL' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CONTRACT_APPROVAL' as menu_code,
          'Contract Approval' as menu_name,
          'APPROVAL' as category_code,
          'CONTRACT-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EXPIRING_CONTRACTS' as menu_code,
          'Expiring Contracts' as menu_name,
          'REPORT' as category_code,
          'EXPIRING-CONTRACTS' as apex_page_alias,
          'fa-pencil-square-o' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CONTRACT_REGISTER' as menu_code,
          'Contract Register' as menu_name,
          'REPORT' as category_code,
          'CONTRACT-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'CON'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'UPLOAD_DOCUMENT' as menu_code,
          'Upload Document' as menu_name,
          'TRANSACTION' as category_code,
          'UPLOAD-DOCUMENT' as apex_page_alias,
          'fa-folder-open' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DOCUMENT_SEARCH' as menu_code,
          'Document Search' as menu_name,
          'TRANSACTION' as category_code,
          'DOCUMENT-SEARCH' as apex_page_alias,
          'fa-folder-open' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CHECK_IN_CHECK_OUT' as menu_code,
          'Check-in / Check-out' as menu_name,
          'TRANSACTION' as category_code,
          'CHECK-IN-CHECK-OUT' as apex_page_alias,
          'fa-flag-checkered' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DOCUMENT_APPROVAL' as menu_code,
          'Document Approval' as menu_name,
          'APPROVAL' as category_code,
          'DOCUMENT-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'DOCUMENT_REGISTER' as menu_code,
          'Document Register' as menu_name,
          'REPORT' as category_code,
          'DOCUMENT-REGISTER' as apex_page_alias,
          'fa-list' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ACCESS_LOG' as menu_code,
          'Access Log' as menu_name,
          'REPORT' as category_code,
          'ACCESS-LOG' as apex_page_alias,
          'fa-list' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'FOLDER_STRUCTURE' as menu_code,
          'Folder Structure' as menu_name,
          'SETUP' as category_code,
          'FOLDER-STRUCTURE' as apex_page_alias,
          'fa-folder-open' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'RETENTION_RULES' as menu_code,
          'Retention Rules' as menu_name,
          'SETUP' as category_code,
          'RETENTION-RULES' as apex_page_alias,
          'fa-folder-open' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'DMS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRAVEL_REQUEST' as menu_code,
          'Travel Request' as menu_name,
          'TRANSACTION' as category_code,
          'TRAVEL-REQUEST' as apex_page_alias,
          'fa-plane' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'ADVANCE_REQUEST' as menu_code,
          'Advance Request' as menu_name,
          'TRANSACTION' as category_code,
          'ADVANCE-REQUEST' as apex_page_alias,
          'fa-inr' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EXPENSE_CLAIM' as menu_code,
          'Expense Claim' as menu_name,
          'TRANSACTION' as category_code,
          'EXPENSE-CLAIM' as apex_page_alias,
          'fa-inr' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'HOTEL_BOOKING' as menu_code,
          'Hotel Booking' as menu_name,
          'TRANSACTION' as category_code,
          'HOTEL-BOOKING' as apex_page_alias,
          'fa-shopping-cart' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRAVEL_APPROVAL' as menu_code,
          'Travel Approval' as menu_name,
          'APPROVAL' as category_code,
          'TRAVEL-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CLAIM_APPROVAL' as menu_code,
          'Claim Approval' as menu_name,
          'APPROVAL' as category_code,
          'CLAIM-APPROVAL' as apex_page_alias,
          'fa-check-circle' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'MY_CLAIMS' as menu_code,
          'My Claims' as menu_name,
          'REPORT' as category_code,
          'MY-CLAIMS' as apex_page_alias,
          'fa-inr' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRAVEL_SPEND_REPORT' as menu_code,
          'Travel Spend Report' as menu_name,
          'REPORT' as category_code,
          'TRAVEL-SPEND-REPORT' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'TRAVEL_POLICY' as menu_code,
          'Travel Policy' as menu_name,
          'SETUP' as category_code,
          'TRAVEL-POLICY' as apex_page_alias,
          'fa-plane' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'TRV'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'EXECUTIVE_DASHBOARD' as menu_code,
          'Executive Dashboard' as menu_name,
          'REPORT' as category_code,
          'EXECUTIVE-DASHBOARD' as apex_page_alias,
          'fa-dashboard' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'UNIT_WISE_PANDL' as menu_code,
          'Unit-wise P&L' as menu_name,
          'REPORT' as category_code,
          'UNIT-WISE-PANDL' as apex_page_alias,
          'fa-pie-chart' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'PRODUCTION_MIS' as menu_code,
          'Production MIS' as menu_name,
          'REPORT' as category_code,
          'PRODUCTION-MIS' as apex_page_alias,
          'fa-industry' as icon_class,
          30 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'SALES_MIS' as menu_code,
          'Sales MIS' as menu_name,
          'REPORT' as category_code,
          'SALES-MIS' as apex_page_alias,
          'fa-tag' as icon_class,
          40 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'CASH_FLOW_MIS' as menu_code,
          'Cash Flow MIS' as menu_name,
          'REPORT' as category_code,
          'CASH-FLOW-MIS' as apex_page_alias,
          'fa-inr' as icon_class,
          50 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'REPORT_SCHEDULER' as menu_code,
          'Report Scheduler' as menu_name,
          'SETUP' as category_code,
          'REPORT-SCHEDULER' as apex_page_alias,
          'fa-bar-chart' as icon_class,
          10 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

merge into ptl_menu t
using (
   select a.id as app_id,
          'KPI_DEFINITIONS' as menu_code,
          'KPI Definitions' as menu_name,
          'SETUP' as category_code,
          'KPI-DEFINITIONS' as apex_page_alias,
          'fa-sliders' as icon_class,
          20 as display_seq
     from ptl_app a
    where a.app_code = 'MIS'
) s
   on (t.app_id = s.app_id and t.menu_code = s.menu_code)
 when matched then
   update
      set t.menu_name = s.menu_name,
          t.category_code = s.category_code,
          t.apex_page_alias = s.apex_page_alias,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.menu_name, s.menu_name, 0, 1) = 1
       or decode(t.category_code, s.category_code, 0, 1) = 1
       or decode(t.apex_page_alias, s.apex_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_id,
      menu_code,
      menu_name,
      category_code,
      apex_page_alias,
      icon_class,
      display_seq
   ) values (
      s.app_id,
      s.menu_code,
      s.menu_name,
      s.category_code,
      s.apex_page_alias,
      s.icon_class,
      s.display_seq
   );

commit;

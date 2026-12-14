-- ====================================================================================================
-- data : ptl_app
-- SAMPLE: the 30 applications of the wireframe. Replace with the client list.
-- Re-runnable: insert only. A row that exists is never updated (D-010, D-087).
-- Phase 6 (D-177): a ptl_app row is created only through ptl_registry_pkg (trigger ptl_app_entry_bi); the sample
-- applications are kept in the repository, so they use ptl_registry_pkg.add_repo_app, which returns an existing row
-- unchanged. Ids are never written or compared.
-- ====================================================================================================
declare
   l_id ptl_app.id%type;

   procedure add_app(
      p_code        in varchar2,
      p_name        in varchar2,
      p_description in varchar2,
      p_alias       in varchar2,
      p_home        in varchar2,
      p_icon        in varchar2,
      p_color       in varchar2,
      p_seq         in number
   ) is
   begin
      l_id := ptl_registry_pkg.add_repo_app(
         p_app_code        => p_code,
         p_app_name        => p_name,
         p_apex_app_alias  => p_alias,
         p_icon_class      => p_icon,
         p_color_hex       => p_color,
         p_display_seq     => p_seq,
         p_description     => p_description,
         p_home_page_alias => p_home
      );
   end add_app;
begin
   add_app('FIN', 'Finance & Accounts',
           'General ledger, vouchers and financial statements',
           'DEMO-FIN', 'HOME', 'fa-inr', '#0090c9', 10);
   add_app('PUR', 'Purchase',
           'Requisition to purchase order',
           'DEMO-PUR', 'HOME', 'fa-shopping-cart', '#d9822b', 20);
   add_app('INV', 'Inventory & Stores',
           'Receipts, issues and stock across stores',
           'DEMO-INV', 'HOME', 'fa-cubes', '#1f8a4c', 30);
   add_app('SAL', 'Sales & Distribution',
           'Orders, invoicing and dealer sales',
           'DEMO-SAL', 'HOME', 'fa-tag', '#7a4fd1', 40);
   add_app('HRM', 'HR Management',
           'Employee lifecycle and organisation',
           'DEMO-HRM', 'HOME', 'fa-users', '#c2410c', 50);
   add_app('PAY', 'Payroll',
           'Monthly salary, statutory and settlements',
           'DEMO-PAY', 'HOME', 'fa-bank', '#0e7490', 60);
   add_app('ATT', 'Attendance & Leave',
           'Attendance, shifts and leave',
           'DEMO-ATT', 'HOME', 'fa-clock-o', '#b8325a', 70);
   add_app('PRD', 'Production Planning',
           'Plans, work orders and daily output',
           'DEMO-PRD', 'HOME', 'fa-industry', '#5b7a12', 80);
   add_app('QC', 'Quality Control',
           'Sampling, lab tests and batch release',
           'DEMO-QC', 'HOME', 'fa-flask', '#0090c9', 90);
   add_app('MNT', 'Plant Maintenance',
           'Breakdowns, preventive jobs and spares',
           'DEMO-MNT', 'HOME', 'fa-wrench', '#d9822b', 100);
   add_app('CANE', 'Cane Management',
           'Growers, survey, supply and cane payment',
           'DEMO-CANE', 'HOME', 'fa-leaf', '#1f8a4c', 110);
   add_app('SUG', 'Sugar Mill Operations',
           'Crushing, boiling house and bagging',
           'DEMO-SUG', 'HOME', 'fa-cube', '#7a4fd1', 120);
   add_app('FER', 'Fertiliser Distribution',
           'Allocation, dispatch and subsidy',
           'DEMO-FER', 'HOME', 'fa-shopping-bag', '#c2410c', 130);
   add_app('CHL', 'Chlor-Vinyl Operations',
           'Caustic soda, chlorine and PVC',
           'DEMO-CHL', 'HOME', 'fa-tint', '#0e7490', 140);
   add_app('PWR', 'Power Plant',
           'Generation, fuel and grid export',
           'DEMO-PWR', 'HOME', 'fa-bolt', '#b8325a', 150);
   add_app('LOG', 'Logistics & Dispatch',
           'Freight, loading and trip closure',
           'DEMO-LOG', 'HOME', 'fa-truck', '#5b7a12', 160);
   add_app('WB', 'Weighbridge',
           'Vehicle weighment in and out',
           'DEMO-WB', 'HOME', 'fa-balance-scale', '#0090c9', 170);
   add_app('GATE', 'Gate Entry & Security',
           'Visitors and material movement at gate',
           'DEMO-GATE', 'HOME', 'fa-shield', '#d9822b', 180);
   add_app('VEN', 'Vendor Portal',
           'Supplier self-service',
           'DEMO-VEN', 'HOME', 'fa-shopping-bag', '#1f8a4c', 190);
   add_app('CUS', 'Dealer Portal',
           'Dealer orders, statements and schemes',
           'DEMO-CUS', 'HOME', 'fa-handshake-o', '#7a4fd1', 200);
   add_app('FA', 'Fixed Assets',
           'Asset register and depreciation',
           'DEMO-FA', 'HOME', 'fa-building', '#c2410c', 210);
   add_app('GST', 'Taxation & GST',
           'GST, e-invoice, e-way bill and TDS',
           'DEMO-GST', 'HOME', 'fa-percent', '#0e7490', 220);
   add_app('BUD', 'Budgeting',
           'Budget preparation and control',
           'DEMO-BUD', 'HOME', 'fa-pie-chart', '#b8325a', 230);
   add_app('TRS', 'Treasury',
           'Funds, deposits, LC and bank guarantees',
           'DEMO-TRS', 'HOME', 'fa-bank', '#5b7a12', 240);
   add_app('EHS', 'Safety & Environment',
           'Incidents, permits and audits',
           'DEMO-EHS', 'HOME', 'fa-exclamation-triangle', '#0090c9', 250);
   add_app('PRJ', 'Projects',
           'Capex projects, progress and bills',
           'DEMO-PRJ', 'HOME', 'fa-tasks', '#d9822b', 260);
   add_app('CON', 'Contract Management',
           'Contracts, renewals and approvals',
           'DEMO-CON', 'HOME', 'fa-pencil-square-o', '#1f8a4c', 270);
   add_app('DMS', 'Document Management',
           'Central documents with access control',
           'DEMO-DMS', 'HOME', 'fa-folder-open', '#7a4fd1', 280);
   add_app('TRV', 'Travel & Expense',
           'Travel requests and expense claims',
           'DEMO-TRV', 'HOME', 'fa-plane', '#c2410c', 290);
   add_app('MIS', 'Management Reports',
           'Business-wide MIS for leadership',
           'DEMO-MIS', 'HOME', 'fa-line-chart', '#0e7490', 300);
end;
/

commit;

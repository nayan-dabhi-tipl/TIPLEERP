-- ====================================================================================================
-- client data : icons of the DCM Shriram applications (ptl_app.icon_class), chosen by the project lead (demo-ready T10,
-- D-135). Font APEX classes; all 24 exist in Font APEX 2.5.1 (APEX 26.1.5). Run after the list load
-- (core/tools/load_client_lists.py --client dcm --apply); an application that is not loaded yet is skipped. A second load
-- keeps these icons (the loader sets the icon only for a new application). Re-runnable: a row changes only when its icon
-- differs. The caller commits.
-- ====================================================================================================
merge into ptl_app t
using (
   select 'DCM_VMS' as app_code, 'fa-id-badge' as icon_class from dual
   union all
   select 'DCM_VEHMS' as app_code, 'fa-truck' as icon_class from dual
   union all
   select 'DCM_TPMS' as app_code, 'fa-plug' as icon_class from dual
   union all
   select 'DCM_CANTEEN' as app_code, 'fa-cutlery' as icon_class from dual
   union all
   select 'DCM_PAMA' as app_code, 'fa-briefcase' as icon_class from dual
   union all
   select 'DCM_DPID' as app_code, 'fa-sitemap' as icon_class from dual
   union all
   select 'DCM_DCS' as app_code, 'fa-file-text-o' as icon_class from dual
   union all
   select 'DCM_HWD' as app_code, 'fa-recycle' as icon_class from dual
   union all
   select 'DCM_ENVMON' as app_code, 'fa-leaf' as icon_class from dual
   union all
   select 'DCM_INCIDENT' as app_code, 'fa-exclamation-triangle' as icon_class from dual
   union all
   select 'DCM_IDEA' as app_code, 'fa-lightbulb-o' as icon_class from dual
   union all
   select 'DCM_RNRSS' as app_code, 'fa-trophy' as icon_class from dual
   union all
   select 'DCM_RNRAPP' as app_code, 'fa-star' as icon_class from dual
   union all
   select 'DCM_SHIFTLOG' as app_code, 'fa-book' as icon_class from dual
   union all
   select 'DCM_PMS' as app_code, 'fa-calendar-check-o' as icon_class from dual
   union all
   select 'DCM_WOM' as app_code, 'fa-wrench' as icon_class from dual
   union all
   select 'DCM_CMA' as app_code, 'fa-gavel' as icon_class from dual
   union all
   select 'DCM_ILMS' as app_code, 'fa-lock' as icon_class from dual
   union all
   select 'DCM_PTW' as app_code, 'fa-id-card-o' as icon_class from dual
   union all
   select 'DCM_SIA' as app_code, 'fa-search' as icon_class from dual
   union all
   select 'DCM_PPE' as app_code, 'fa-shield' as icon_class from dual
   union all
   select 'DCM_TRAIN' as app_code, 'fa-graduation-cap' as icon_class from dual
   union all
   select 'DCM_CLM' as app_code, 'fa-users' as icon_class from dual
   union all
   select 'DCM_PRP' as app_code, 'fa-shopping-cart' as icon_class from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.icon_class = s.icon_class
    where t.icon_class <> s.icon_class;

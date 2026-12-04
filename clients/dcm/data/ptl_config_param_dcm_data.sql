-- ====================================================================================================
-- client data : DCM Shriram brand parameters (ptl_config_param).
-- Re-runnable: a value is set only while it still holds the neutral core default ('Your company', 'ERP'), so a value
-- that an administrator changed is never overwritten and a system that already holds these values does not change.
-- The caller commits.
-- ====================================================================================================
merge into ptl_config_param t
using (
   select 'COMPANY_NAME' as param_code, 'DCM Shriram' as param_value, 'Your company' as core_default from dual
   union all
   select 'COMPANY_SHORT_NAME', 'DCM', 'ERP' from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.param_value = s.param_value
    where t.param_value = s.core_default;

commit;

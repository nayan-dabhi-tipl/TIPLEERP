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

merge into ptl_config_param t
using (
   select
          'DEFAULT_THEME_CODE' as param_code,
          'DCM' as param_value,
          'ORIGINAL_WIREFRAME' as core_default,
          'VARCHAR2' as data_type,
          'Company default theme code.' as description
     from dual
   union all
   select
          'DEFAULT_THEME_MODE',
          'LIGHT',
          'LIGHT',
          'VARCHAR2',
          'Company default theme mode: LIGHT or DARK.'
     from dual
   union all
   select
          'THEME_ALLOWED_CODES',
          'DCM,ORIGINAL_WIREFRAME,MIDNIGHT_INDIGO,MOCHA_MOUSSE,CRIMSON_CHARCOAL,NAVY_GOLD,OLIVE_SAGE',
          'ALL',
          'VARCHAR2',
          'Comma-separated theme codes available in the DCM user switcher.'
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.param_value = s.param_value
    where t.param_value = s.core_default
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);

-- DCM's APEX application id range for new applications (D-171). Since D-176 it is an environment value of
-- ptl_env_config (APP_ID_RANGE). Set only while it still holds a default (an administrator's value is never
-- overwritten); the row exists once the core upgrade 0017 ran.
update ptl_env_config e
   set e.config_value = '1110-1199'
 where e.config_key = 'APP_ID_RANGE'
   and e.source_code = 'DEFAULT';

commit;

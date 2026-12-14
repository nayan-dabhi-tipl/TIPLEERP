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

commit;

-- DCM's APEX application id range for new applications (D-171). Inserted only when missing: the core installer
-- derives it from its app_id_base parameter, and an administrator's value is never overwritten.
merge into ptl_config_param t
using (
   select 'APP_ID_RANGE' as param_code, '1110-1199' as param_value, 'VARCHAR2' as data_type,
          'APEX application ids reserved for new applications at registration, as first-last (D-171).'
             as description
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);

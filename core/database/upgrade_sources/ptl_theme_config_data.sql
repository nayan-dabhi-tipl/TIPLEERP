-- ====================================================================================================
-- data : theme default parameters
-- The neutral defaults are inserted only when missing; a client installer overrides the theme only while this
-- generic default is still present.
-- ====================================================================================================
merge into ptl_config_param t
using (
   select
          'DEFAULT_THEME_CODE' as param_code,
          'ORIGINAL_WIREFRAME' as param_value,
          'VARCHAR2' as data_type,
          'Company default theme code.' as description
     from dual
   union all
   select
          'DEFAULT_THEME_MODE',
          'LIGHT',
          'VARCHAR2',
          'Company default theme mode: LIGHT or DARK.'
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);

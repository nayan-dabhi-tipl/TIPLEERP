-- Add the generic theme allow-list setting only when it is missing.
merge into ptl_config_param t
using (
   select
          'THEME_ALLOWED_CODES' as param_code,
          'ALL' as param_value,
          'VARCHAR2' as data_type,
          'Comma-separated theme codes available to users; ALL enables every active theme.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);

-- ====================================================================================================
-- data : ptl_config_param (phase 03 parameters: landing page and sign-in texts)
-- Re-runnable: merge on the business key. Values an administrator can change are only inserted.
-- ====================================================================================================
merge into ptl_config_param t
using (
   select 'GREETING_AFTERNOON_HOUR' as param_code, '12' as param_value, 'NUMBER' as data_type,
          'Hour of the day (0-23) from which the greeting is Good afternoon.' as description
     from dual
   union all
   select 'GREETING_EVENING_HOUR', '17', 'NUMBER',
          'Hour of the day (0-23) from which the greeting is Good evening.'
     from dual
   union all
   select 'SEARCH_MAX_RESULTS', '9', 'NUMBER', 'Maximum number of results of the global menu search.'
     from dual
   union all
   select 'SEARCH_MIN_CHARS', '1', 'NUMBER', 'Minimum characters typed before the global menu search shows results.'
     from dual
   union all
   select 'PORTAL_TITLE', 'ERP Portal', 'VARCHAR2', 'Subtitle under the brand on the sign-in page of the portal.'
     from dual
   union all
   select 'LOGIN_HEADLINE', 'All your applications, one sign-in.', 'VARCHAR2',
          'Headline of the brand panel on the sign-in pages.'
     from dual
   union all
   select 'LOGIN_TEXT',
          'After login, each user sees only the applications they are authorised for, the pages they worked on last, '
          || 'and a clean menu for one application at a time.',
          'VARCHAR2', 'Text under the headline of the brand panel on the sign-in pages.'
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

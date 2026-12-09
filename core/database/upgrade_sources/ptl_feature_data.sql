-- ====================================================================================================
-- data : ptl_feature
-- Theme switching is deliberately disabled until client browser validation is complete.
-- Re-runnable: merge on the business key, insert only; an existing feature setting is never overwritten.
-- ====================================================================================================
merge into ptl_feature t
using (
   select
          'THEME_SWITCHER' as feature_code,
          'Theme switcher' as feature_name,
          'N' as is_enabled,
          'Allows each user to choose a theme and light, dark or system mode.' as description
     from dual
) s
   on (t.feature_code = s.feature_code)
 when not matched then
   insert (feature_code, feature_name, is_enabled, description)
   values (s.feature_code, s.feature_name, s.is_enabled, s.description);

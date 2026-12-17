-- module_version: 1.14.1
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0023_logo_theme_accent.sql - Phase 5 fix 5-1 (D-181): suggestions follow the base and accent colours of the logo.
-- Four more tuning values as editable keys of ptl_env_config (source DEFAULT), validated by ptl_env_pkg.set_value.
-- Rows are inserted only when missing; no existing row is changed (D-087 rule 5.2).
-- ====================================================================================================
merge into ptl_env_config t
using (
   select 'LOGO_THEME_HUE_GAP_DEG' as config_key, '25' as config_value,
          'Theme from the logo: colours whose hues are further apart than this are never grouped together, in degrees '
          || 'of the colour circle (10 to 90).' as description
     from dual
   union all
   select 'LOGO_THEME_ACCENT_SATURATION_PCT', '60',
          'Theme from the logo: how vivid a colour must be to be an accent, in percent (20 to 100).'
     from dual
   union all
   select 'LOGO_THEME_ACCENT_SHARE_PCT', '0.5',
          'Theme from the logo: an accent colour must cover at least this part of the visible logo, in percent '
          || '(0.1 to 20).'
     from dual
   union all
   select 'LOGO_THEME_MIN_DIFFERENCE_DEG', '25',
          'Theme from the logo: two suggestions differ in the hue of the base or of the accent by at least this, and '
          || 'so do the base and the accent of one suggestion, in degrees of the colour circle (10 to 90).'
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, 'NUMBER', 'PROVISIONING', 'DEFAULT', 'Y', s.description);

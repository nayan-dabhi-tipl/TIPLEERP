-- module_version: 1.15.0
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0024_logo_theme_material.sql - Phase 5 fix 5-2 (D-181): the colours of a logo are read and the themes are made with
-- Google's Material Color Utilities in the browser.
-- 1. The tuning values of the library as editable keys (source DEFAULT), inserted only when missing.
-- 2. The 11 keys of the own colour grouping that nothing reads any more are removed (project lead, fix 5-2; reviewed in
--    c07_expected.txt and core/tools/c06_allowlist.txt).
-- ====================================================================================================
merge into ptl_env_config t
using (
   select 'LOGO_THEME_MAX_COLOURS' as config_key, '128' as config_value, 'NUMBER' as value_type,
          'Theme from the logo: the largest number of colours the logo is reduced to before they '
          || 'are ranked (16 to 256).' as description
     from dual
   union all
   select 'LOGO_THEME_SOURCE_COLOURS', '12', 'NUMBER',
          'Theme from the logo: how many ranked colours of the logo are considered, the most '
          || 'different hues first (2 to 20).'
     from dual
   union all
   select 'LOGO_THEME_SCHEME_STYLE', 'FIDELITY', 'TEXT',
          'Theme from the logo: the Material scheme: FIDELITY or CONTENT stay closest to the logo, '
          || 'TONAL_SPOT is calm, VIBRANT is strong.'
     from dual
   union all
   select 'LOGO_THEME_CONTRAST_LEVEL', '0', 'NUMBER',
          'Theme from the logo: the contrast level of the Material scheme for surfaces and neutral '
          || 'texts (0 = normal to 1 = highest).'
     from dual
   union all
   select 'LOGO_THEME_MIN_CHROMA_PCT', '35', 'NUMBER',
          'Theme from the logo: a colour must be at least so vivid, in percent of the most vivid '
          || 'colour of the logo (0 to 90).'
     from dual
   union all
   select 'LOGO_THEME_REUSE_PENALTY_DEG', '20', 'NUMBER',
          'Theme from the logo: a colour that an earlier suggestion shows is taken again only when '
          || 'it is this much more different, in degrees (0 to 90).'
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, s.value_type, 'PROVISIONING', 'DEFAULT', 'Y', s.description);

-- c06-allow: block D-181 fix 5-2 (project lead 2026-12-16): the keys of the own colour grouping, which nothing reads any
-- more, are removed; exactly these 11 rows (c07_expected.txt)
begin
   delete from ptl_env_config e
    where e.config_key in ('LOGO_THEME_COLOUR_COUNT', 'LOGO_THEME_CLUSTER_ROUNDS', 'LOGO_THEME_COLOUR_DISTANCE',
                           'LOGO_THEME_MIN_SATURATION_PCT', 'LOGO_THEME_MIN_LIGHTNESS_PCT', 'LOGO_THEME_MAX_LIGHTNESS_PCT',
                           'LOGO_THEME_MIN_SHARE_PCT', 'LOGO_THEME_SATURATION_WEIGHT_PCT', 'LOGO_THEME_HUE_GAP_DEG',
                           'LOGO_THEME_ACCENT_SATURATION_PCT', 'LOGO_THEME_ACCENT_SHARE_PCT');
end;
/

-- module_version: 1.14.0
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0022_logo_theme.sql - Phase 5 (D-181): theme suggestion from the logo.
-- 1. ptl_theme.app_id: the application a theme belongs to; null = a theme of the whole portal, as before. A theme of
--    an application is offered only in that application (ptl_theme_pkg.is_available_in), whatever the list of
--    allowed themes says. One theme per application: applying another suggestion replaces its colours.
-- 2. The tuning values of the suggestion as editable keys of ptl_env_config (source DEFAULT), validated by
--    ptl_env_pkg.set_value. Rows are inserted only when missing; no existing row is changed (D-087 rule 5.2).
-- ====================================================================================================
-- index map: ptl_uk_theme_app (app_id) also serves the foreign key to ptl_app
alter table ptl_theme add app_id number;

alter table ptl_theme add constraint ptl_uk_theme_app unique (app_id);

alter table ptl_theme add constraint ptl_fk_theme_app foreign key (app_id) references ptl_app (id);

comment on column ptl_theme.app_id is
   'Application the theme belongs to (theme from the logo, D-181); null = a theme of the whole portal.';

merge into ptl_env_config t
using (
   select 'LOGO_THEME_SUGGESTIONS' as config_key, '3' as config_value,
          'Theme from the logo: the largest number of suggestions shown (1 to 6).' as description
     from dual
   union all
   select 'LOGO_THEME_MIN_CONTRAST', '4.5',
          'Theme from the logo: the contrast every text of a suggestion must have on its background, in light and '
          || 'dark (4.5 to 7; 4.5 is WCAG AA, 7 is AAA).'
     from dual
   union all
   select 'LOGO_THEME_MAX_IMAGE_KB', '500',
          'Theme from the logo: largest file in KB whose colours the browser reads (10 to 10000). The upload limit '
          || 'itself is the parameter LOGO_MAX_SIZE_KB.'
     from dual
   union all
   select 'LOGO_THEME_SAMPLE_PX', '160',
          'Theme from the logo: the logo is drawn this many pixels long before its colours are read (32 to 512).'
     from dual
   union all
   select 'LOGO_THEME_COLOUR_COUNT', '6',
          'Theme from the logo: number of colour groups the logo is divided into (2 to 12).'
     from dual
   union all
   select 'LOGO_THEME_CLUSTER_ROUNDS', '12',
          'Theme from the logo: largest number of rounds of the colour grouping (1 to 50).'
     from dual
   union all
   select 'LOGO_THEME_COLOUR_DISTANCE', '18',
          'Theme from the logo: two colour groups closer than this count as one colour (CIE Lab distance, 0 to 60).'
     from dual
   union all
   select 'LOGO_THEME_MIN_SATURATION_PCT', '15',
          'Theme from the logo: pixels with a lower saturation are grey and ignored, in percent (0 to 60).'
     from dual
   union all
   select 'LOGO_THEME_MIN_LIGHTNESS_PCT', '8',
          'Theme from the logo: darker pixels are near black and ignored, in percent (0 to 40).'
     from dual
   union all
   select 'LOGO_THEME_MAX_LIGHTNESS_PCT', '92',
          'Theme from the logo: lighter pixels are near white and ignored, in percent (60 to 100).'
     from dual
   union all
   select 'LOGO_THEME_MIN_ALPHA_PCT', '50',
          'Theme from the logo: more transparent pixels are ignored, in percent of opacity (1 to 100).'
     from dual
   union all
   select 'LOGO_THEME_MIN_SHARE_PCT', '2',
          'Theme from the logo: a colour must cover at least this part of the visible logo, in percent (0 to 50).'
     from dual
   union all
   select 'LOGO_THEME_SATURATION_WEIGHT_PCT', '40',
          'Theme from the logo: weight of the saturation against the area when the colours are ranked, in percent '
          || '(0 = only the area, 100 = only the saturation).'
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, 'NUMBER', 'PROVISIONING', 'DEFAULT', 'Y', s.description);

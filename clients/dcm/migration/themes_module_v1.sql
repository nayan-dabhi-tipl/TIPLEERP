-- ====================================================================================================
-- themes_module_v1.sql - DCM client migration of module-v1 STEP 4 (D-147): exactly 7 themes.
-- Run AFTER the core upgrade 0008 (which adds the five new shipped themes and switches off the retired core themes).
--   1. every user preference for a theme that is no longer offered moves to the company default theme DCM; the chosen
--      mode (Light, Dark, System) is kept;
--   2. the 12 extra DCM client themes (the other agent's catalogue) are deleted with their variants and tokens;
--   3. the theme allow-list THEME_ALLOWED_CODES holds the 7 themes;
--   4. the DCM Light status colours are corrected for 4.5:1 as text, only while they still hold the old values.
-- Client configuration only (CLAUDE.md 5.1): no core object is created or changed. Re-runnable: a second run changes
-- nothing. One transaction: the script commits at the end and rolls back on any error.
-- Run from clients/dcm, stdin closed:   sql -S -name <connection> @migration/themes_module_v1.sql < /dev/null
-- ====================================================================================================
whenever sqlerror exit failure rollback
set define off
set verify off
set feedback on

prompt 1. preferences for themes that are no longer offered -> DCM (mode kept)
update ptl_user_theme_pref p
   set p.theme_code = 'DCM'
 where p.theme_code not in ('DCM', 'ORIGINAL_WIREFRAME', 'MIDNIGHT_INDIGO', 'MOCHA_MOUSSE', 'CRIMSON_CHARCOAL',
                            'NAVY_GOLD', 'OLIVE_SAGE');

prompt 2. the 12 extra DCM client themes are deleted (tokens, variants, themes)
delete from ptl_theme_variant_token vt
 where vt.theme_code in (select t.theme_code
                           from ptl_theme t
                          where t.theme_origin_code = 'CLIENT'
                            and t.theme_code <> 'DCM');

delete from ptl_theme_variant v
 where v.theme_code in (select t.theme_code
                          from ptl_theme t
                         where t.theme_origin_code = 'CLIENT'
                           and t.theme_code <> 'DCM');

delete from ptl_theme t
 where t.theme_origin_code = 'CLIENT'
   and t.theme_code <> 'DCM';

prompt 3. theme allow-list = the 7 themes
update ptl_config_param c
   set c.param_value = 'DCM,ORIGINAL_WIREFRAME,MIDNIGHT_INDIGO,MOCHA_MOUSSE,CRIMSON_CHARCOAL,NAVY_GOLD,OLIVE_SAGE'
 where c.param_code = 'THEME_ALLOWED_CODES'
   and c.param_value <> 'DCM,ORIGINAL_WIREFRAME,MIDNIGHT_INDIGO,MOCHA_MOUSSE,CRIMSON_CHARCOAL,NAVY_GOLD,OLIVE_SAGE';

prompt 4. DCM Light status colours (only while they hold the old values)
update ptl_theme_variant_token vt
   set vt.token_value = case vt.token_code when 'STATUS_SUCCESS' then '#1c7e45' else '#9e5f00' end
 where vt.theme_code = 'DCM'
   and vt.mode_code = 'LIGHT'
   and ((vt.token_code = 'STATUS_SUCCESS' and vt.token_value = '#1f8a4c')
     or (vt.token_code = 'STATUS_WARNING' and vt.token_value = '#b86e00'));

update ptl_theme_token tt
   set tt.token_value = case when tt.token_value = tt.default_value
                             then case tt.token_code when 'STATUS_SUCCESS' then '#1c7e45' else '#9e5f00' end
                             else tt.token_value
                        end,
       tt.default_value = case tt.token_code when 'STATUS_SUCCESS' then '#1c7e45' else '#9e5f00' end
 where (tt.token_code = 'STATUS_SUCCESS' and tt.default_value = '#1f8a4c')
    or (tt.token_code = 'STATUS_WARNING' and tt.default_value = '#b86e00');

commit;
prompt ===== themes_module_v1 finished =====

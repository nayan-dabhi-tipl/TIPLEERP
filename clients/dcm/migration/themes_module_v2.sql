-- ====================================================================================================
-- themes_module_v2.sql - DCM client migration of module-v2 PART B: the premium themes Advance and Liquid Glass are
-- offered to the DCM users (the theme switcher lists them). The company default theme stays DCM; no user preference
-- is changed (a user picks a premium theme in the switcher, the choice is saved per user).
-- Run AFTER the core upgrade 0010 (which adds the core themes ADVANCE and LIQUID_GLASS) and after the applications
-- carry the static files 1.6.0 (ptl-design.css, ptl-theme-boot.js).
-- Client configuration only (CLAUDE.md 5.1): no core object is created or changed. Re-runnable: the list is changed
-- only while it is exactly the module-v1 list. One transaction: commits at the end, rolls back on any error.
-- Undo: set THEME_ALLOWED_CODES back to the 7 codes (a saved premium choice then falls back to DCM, mode kept).
-- Run from clients/dcm, stdin closed:   sql -S -name <connection> @migration/themes_module_v2.sql < /dev/null
-- ====================================================================================================
whenever sqlerror exit failure rollback
set define off
set verify off
set feedback on

prompt theme allow-list = the 7 themes + ADVANCE + LIQUID_GLASS
update ptl_config_param c
   set c.param_value = 'DCM,ORIGINAL_WIREFRAME,MIDNIGHT_INDIGO,MOCHA_MOUSSE,CRIMSON_CHARCOAL,NAVY_GOLD,OLIVE_SAGE,'
                       || 'ADVANCE,LIQUID_GLASS'
 where c.param_code = 'THEME_ALLOWED_CODES'
   and c.param_value = 'DCM,ORIGINAL_WIREFRAME,MIDNIGHT_INDIGO,MOCHA_MOUSSE,CRIMSON_CHARCOAL,NAVY_GOLD,OLIVE_SAGE';

commit;
exit

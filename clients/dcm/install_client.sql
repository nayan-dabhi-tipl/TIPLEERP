-- ====================================================================================================
-- install_client.sql - DCM Shriram client data on top of an installed core (and, in DEV, the demo data):
-- company name, short name, theme defaults, theme variants and brand colours. Run from this folder, stdin closed:
--    sql -S -name <connection> @install_client.sql < /dev/null
-- Re-runnable and safe on a configured system: a value is set only while it still holds the core default.
-- ====================================================================================================
set define off
set verify off
set feedback on
prompt brand parameters
@@data/ptl_config_param_dcm_data.sql
prompt theme colours
@@data/ptl_theme_token_dcm_data.sql
prompt DCM company theme (Light and Dark)
@@data/ptl_theme_variant_dcm_data.sql
prompt the 7 themes of module-v1 (allow-list, retired themes, status colours); commits
@@migration/themes_module_v1.sql
prompt application icons (skips applications that are not loaded yet)
@@data/ptl_app_icon_dcm_data.sql
prompt ===== install_client finished =====

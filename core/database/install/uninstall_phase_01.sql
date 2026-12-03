-- ====================================================================================================
-- uninstall_phase_01.sql
-- DEVELOPMENT ONLY. Drops every phase 01 object and all its data. Never run in TEST or PROD.
-- ====================================================================================================
whenever sqlerror continue

drop package ptl_portal_pkg;
drop package ptl_config_pkg;
drop package ptl_log_pkg;
drop table ptl_activity_log cascade constraints purge;
drop sequence ptl_activity_log_seq;
drop table ptl_user_pref cascade constraints purge;
drop sequence ptl_user_pref_seq;
drop table ptl_user_role cascade constraints purge;
drop sequence ptl_user_role_seq;
drop table ptl_user cascade constraints purge;
drop sequence ptl_user_seq;
drop table ptl_role_app cascade constraints purge;
drop sequence ptl_role_app_seq;
drop table ptl_role cascade constraints purge;
drop sequence ptl_role_seq;
drop table ptl_menu cascade constraints purge;
drop sequence ptl_menu_seq;
drop table ptl_app cascade constraints purge;
drop sequence ptl_app_seq;
drop table ptl_menu_display cascade constraints purge;
drop sequence ptl_menu_display_seq;
drop table ptl_menu_position cascade constraints purge;
drop sequence ptl_menu_position_seq;
drop table ptl_menu_category cascade constraints purge;
drop sequence ptl_menu_category_seq;
drop table ptl_theme_token cascade constraints purge;
drop sequence ptl_theme_token_seq;
drop table ptl_brand_asset cascade constraints purge;
drop sequence ptl_brand_asset_seq;
drop table ptl_error_log cascade constraints purge;
drop sequence ptl_error_log_seq;
drop table ptl_config_param cascade constraints purge;
drop sequence ptl_config_param_seq;

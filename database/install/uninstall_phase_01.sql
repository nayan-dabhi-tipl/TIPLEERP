-- ====================================================================================================
-- uninstall_phase_01.sql
-- DEVELOPMENT ONLY. Drops every phase 01 object and all its data. Never run in TEST or PROD.
-- ====================================================================================================
whenever sqlerror continue

drop package dcm_portal_pkg;
drop package dcm_config_pkg;
drop package dcm_log_pkg;
drop table dcm_activity_log cascade constraints purge;
drop sequence dcm_activity_log_seq;
drop table dcm_user_pref cascade constraints purge;
drop sequence dcm_user_pref_seq;
drop table dcm_user_role cascade constraints purge;
drop sequence dcm_user_role_seq;
drop table dcm_user cascade constraints purge;
drop sequence dcm_user_seq;
drop table dcm_role_app cascade constraints purge;
drop sequence dcm_role_app_seq;
drop table dcm_role cascade constraints purge;
drop sequence dcm_role_seq;
drop table dcm_menu cascade constraints purge;
drop sequence dcm_menu_seq;
drop table dcm_app cascade constraints purge;
drop sequence dcm_app_seq;
drop table dcm_menu_display cascade constraints purge;
drop sequence dcm_menu_display_seq;
drop table dcm_menu_position cascade constraints purge;
drop sequence dcm_menu_position_seq;
drop table dcm_menu_category cascade constraints purge;
drop sequence dcm_menu_category_seq;
drop table dcm_theme_token cascade constraints purge;
drop sequence dcm_theme_token_seq;
drop table dcm_brand_asset cascade constraints purge;
drop sequence dcm_brand_asset_seq;
drop table dcm_error_log cascade constraints purge;
drop sequence dcm_error_log_seq;
drop table dcm_config_param cascade constraints purge;
drop sequence dcm_config_param_seq;

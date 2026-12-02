-- ====================================================================================================
-- constraint : dcm_ck_app_home_page_alias
-- table      : dcm_app
-- The home page alias must be upper case (D-018).
-- APEXlang writes application and page aliases in upper case. Added after the table was first created
-- (phase 01 follow-up), so it is a separate file. Run once, after the table and before the seed data.
-- ====================================================================================================
alter table dcm_app
   add constraint dcm_ck_app_home_page_alias check (home_page_alias = upper(home_page_alias));

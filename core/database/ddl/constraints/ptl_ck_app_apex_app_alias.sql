-- ====================================================================================================
-- constraint : ptl_ck_app_apex_app_alias
-- table      : ptl_app
-- The APEX application alias must be upper case (D-017).
-- APEXlang writes application and page aliases in upper case. Added after the table was first created
-- (phase 01 follow-up), so it is a separate file. Run once, after the table and before the seed data.
-- ====================================================================================================
alter table ptl_app
   add constraint ptl_ck_app_apex_app_alias check (apex_app_alias = upper(apex_app_alias));

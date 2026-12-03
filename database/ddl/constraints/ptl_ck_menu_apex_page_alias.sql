-- ====================================================================================================
-- constraint : ptl_ck_menu_apex_page_alias
-- table      : ptl_menu
-- The menu page alias must be upper case (D-018).
-- APEXlang writes application and page aliases in upper case. Added after the table was first created
-- (phase 01 follow-up), so it is a separate file. Run once, after the table and before the seed data.
-- ====================================================================================================
alter table ptl_menu
   add constraint ptl_ck_menu_apex_page_alias check (apex_page_alias = upper(apex_page_alias));

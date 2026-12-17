-- ====================================================================================================
-- view : ptl_admin_category_v
-- Menu categories with the number of menus that use them.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_category_v as
select c.category_code,
       c.category_name,
       c.icon_class,
       c.display_seq,
       c.row_version,
       (select count(*) from ptl_menu m where m.category_code = c.category_code) as menu_count
  from ptl_menu_category c;

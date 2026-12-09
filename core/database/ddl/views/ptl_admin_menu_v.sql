-- ====================================================================================================
-- view : ptl_admin_menu_v
-- Menus with their application, category and whether the page exists (else Coming soon).
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_menu_v as
select a.app_code,
       a.app_name,
       m.menu_code,
       m.menu_name,
       m.category_code,
       c.category_name,
       m.apex_page_alias,
       m.icon_class,
       m.display_seq,
       m.is_active,
       m.row_version,
       case
          when exists (select 1
                         from apex_application_pages p
                         join apex_applications x
                           on x.application_id = p.application_id
                        where upper(x.alias) = a.apex_app_alias
                          and upper(p.page_alias) = m.apex_page_alias) then 'Page'
          else 'Coming soon'
       end as page_status,
       m.updated_by,
       m.updated_at
  from ptl_menu m
  join ptl_app a
    on a.id = m.app_id
  join ptl_menu_category c
    on c.category_code = m.category_code;

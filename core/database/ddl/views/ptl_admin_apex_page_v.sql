-- ====================================================================================================
-- view : ptl_admin_apex_page_v
-- Pages with an alias of the APEX applications linked to a business application.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_apex_page_v as
select a.app_code,
       upper(p.page_alias) as apex_page_alias,
       p.page_id,
       p.page_name
  from ptl_app a
  join apex_applications x
    on upper(x.alias) = a.apex_app_alias
  join apex_application_pages p
    on p.application_id = x.application_id
 where p.page_alias is not null
   and p.page_id <> 0;

-- ====================================================================================================
-- view : ptl_admin_signin_layout_v
-- The active sign-in layouts with their own background picture (Phase A, D-164): one card per layout on the Admin
-- Console page "Sign-in page". picture_url is the versioned PTL_ASSET url; it needs an APEX session (null without).
-- Read only; changes go through ptl_admin_pkg (set_signin_layout, save_signin_background, remove_signin_background).
-- ====================================================================================================
create or replace view ptl_admin_signin_layout_v as
with cur as (
   select ptl_brand_pkg.get_signin_layout as layout_code
     from dual
), lay as (
   select sl.signin_layout_code,
          sl.layout_name,
          sl.description,
          sl.display_seq,
          ptl_brand_pkg.get_signin_bg_asset_code(sl.signin_layout_code) as asset_code
     from ptl_signin_layout sl
    where sl.is_active = 'Y'
)
select l.signin_layout_code,
       l.layout_name,
       l.description,
       l.display_seq,
       lower(replace(l.signin_layout_code, '_', '-'))                                  as layout_class,
       case when l.signin_layout_code = c.layout_code then 'Y' else 'N' end            as is_current,
       case when l.signin_layout_code = c.layout_code then 'Active layout' end         as active_badge,
       case when coalesce(dbms_lob.getlength(ba.content), 0) > 0 then 'Y' else 'N' end as has_picture,
       ba.file_name,
       ba.image_width,
       ba.image_height,
       ptl_brand_pkg.get_asset_url(l.asset_code)                                       as picture_url,
       case when coalesce(dbms_lob.getlength(ba.content), 0) > 0
            then ba.file_name
                 || case when ba.image_width is not null
                         then ' (' || ba.image_width || ' x ' || ba.image_height || ' px)' end
            else 'No picture yet: the theme gradient is used.'
       end                                                                             as picture_text,
       case when coalesce(dbms_lob.getlength(ba.content), 0) > 0
            then 'Replace or remove picture'
            else 'Upload picture'
       end                                                                             as action_label
  from lay l
  cross join cur c
  left join ptl_brand_asset ba
    on ba.asset_code = l.asset_code;

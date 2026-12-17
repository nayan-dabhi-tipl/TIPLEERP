-- module_version: 1.6.0
-- adds-rows: ptl_brand_asset
-- ====================================================================================================
-- 0013_signin_background_per_layout.sql - Phase A (D-164): one background picture per sign-in layout.
-- 1. ptl_signin_layout (core reference): every layout shows its own picture (uses_background = Y), and the
--    descriptions name the placement of the picture (core-owned columns, ptl_table_owner.csv).
-- 2. ptl_brand_asset: one picture slot per layout, asset code SIGNIN_BG_<layout code>, inserted only when missing.
-- 3. ptl_config_param_rule: SIGNIN_BG_MAX_SIZE_KB may go up to 2048 KB, default 2048 (core-owned columns).
-- 4. Data migration (reviewed block, D-164):
--    - the picture of the old shared slot SIGNIN_BACKGROUND is copied to SIGNIN_BG_HERO when that slot is still
--      empty (HERO is the layout that showed it full screen);
--    - the old row is removed only after the copy is proven equal, or when the old slot holds no picture; in any
--      other case (the HERO slot already holds another picture) the old row stays untouched;
--    - SIGNIN_BG_MAX_SIZE_KB moves from the shipped 1024 to 2048 only when it still holds the shipped value; a value
--      the client chose is kept.
-- Nothing else of the client is changed; no table is dropped (D-087 rule 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- every layout uses its own picture
update ptl_signin_layout
   set uses_background = 'Y'
 where uses_background <> 'Y';

update ptl_signin_layout
   set description = case signin_layout_code
                        when 'SPLIT' then
                           'Two panels: the brand panel with its own picture (or the theme gradient), the form '
                           || 'on the other side.'
                        when 'CENTERED_CARD' then
                           'One card in the middle of the page; the picture fills the page behind it under a soft '
                           || 'overlay.'
                        when 'HERO' then
                           'Full-screen picture or theme gradient with the form on a glass card.'
                        when 'SIDE_PANEL' then
                           'A form panel on one side; the brand and the picture fill the other side.'
                        when 'MINIMAL_CORPORATE' then
                           'A picture band across the top of the page, the logo and a simple form below it.'
                     end
 where signin_layout_code in ('SPLIT', 'CENTERED_CARD', 'HERO', 'SIDE_PANEL', 'MINIMAL_CORPORATE');

comment on column ptl_signin_layout.uses_background is
   'Y when the layout shows its own picture (ptl_brand_asset SIGNIN_BG_<code>); since 0013 every layout does.';

-- ---------------------------------------------------------------- one picture slot per layout (insert only)
merge into ptl_brand_asset t
using (
   select 'SIGNIN_BG_' || sl.signin_layout_code as asset_code,
          'Sign-in picture: ' || sl.layout_name as asset_name,
          'N' as show_on_plate
     from ptl_signin_layout sl
) s
   on (t.asset_code = s.asset_code)
 when not matched then
   insert (asset_code, asset_name, show_on_plate)
   values (s.asset_code, s.asset_name, s.show_on_plate);

-- ---------------------------------------------------------------- background size limit up to 2 MB
update ptl_config_param_rule
   set max_value = 2048,
       default_value = '2048'
 where param_code = 'SIGNIN_BG_MAX_SIZE_KB';

-- ---------------------------------------------------------------- data migration of the shared picture
-- c06-allow: block data migration of D-164: copy SIGNIN_BACKGROUND to SIGNIN_BG_HERO, retire the old slot after a
-- proven copy, raise the shipped 1 MB limit to 2 MB (only when the client kept the shipped value)
declare
   co_old_slot   constant ptl_brand_asset.asset_code%type    := 'SIGNIN_BACKGROUND';
   co_new_slot   constant ptl_brand_asset.asset_code%type    := 'SIGNIN_BG_HERO';
   co_param_kb   constant ptl_config_param.param_code%type   := 'SIGNIN_BG_MAX_SIZE_KB';
   co_shipped_kb constant ptl_config_param.param_value%type  := '1024';
   co_new_kb     constant ptl_config_param.param_value%type  := '2048';
   l_remove      boolean := false;
begin
   -- 1. copy only into an empty HERO slot: a picture uploaded there is never overwritten
   update ptl_brand_asset t
      set (t.file_name, t.mime_type, t.content, t.image_width, t.image_height) = (
             select o.file_name, o.mime_type, o.content, o.image_width, o.image_height
               from ptl_brand_asset o
              where o.asset_code = co_old_slot
          )
    where t.asset_code = co_new_slot
      and coalesce(dbms_lob.getlength(t.content), 0) = 0
      and exists (
             select 1
               from ptl_brand_asset o
              where o.asset_code = co_old_slot
                and o.mime_type is not null
                and coalesce(dbms_lob.getlength(o.content), 0) > 0
          );

   -- 2. retire the old slot only when nothing would be lost
   for r in (
      select o.content as old_content,
             n.content as new_content
        from ptl_brand_asset o
        join ptl_brand_asset n
          on n.asset_code = co_new_slot
       where o.asset_code = co_old_slot
   ) loop
      if coalesce(dbms_lob.getlength(r.old_content), 0) = 0 then
         l_remove := true;
      elsif coalesce(dbms_lob.getlength(r.new_content), 0) = dbms_lob.getlength(r.old_content)
            and dbms_lob.compare(r.old_content, r.new_content) = 0 then
         l_remove := true;
      end if;
   end loop;
   if l_remove then
      delete from ptl_brand_asset ba
       where ba.asset_code = co_old_slot;
   end if;

   -- 3. the shipped limit of 1 MB becomes 2 MB; a value the client set stays
   update ptl_config_param cp
      set cp.param_value = co_new_kb
    where cp.param_code = co_param_kb
      and cp.param_value = co_shipped_kb;
end;
/

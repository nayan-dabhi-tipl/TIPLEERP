-- ====================================================================================================
-- data : dcm_brand_asset
-- Header logo slot. The client uploads the file.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into dcm_brand_asset t
using (
   select
          'HEADER_LOGO' as asset_code,
          'Header logo' as asset_name,
          'Y' as show_on_plate
     from dual
) s
   on (t.asset_code = s.asset_code)
 when matched then
   update
      set t.asset_name = s.asset_name
    where decode(t.asset_name, s.asset_name, 0, 1) = 1
 when not matched then
   insert (
      asset_code,
      asset_name,
      show_on_plate
   ) values (
      s.asset_code,
      s.asset_name,
      s.show_on_plate
   );

commit;

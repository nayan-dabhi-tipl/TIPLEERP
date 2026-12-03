-- ====================================================================================================
-- dev_remove_test_logo.sql  (DEV ONLY, for the browser test MA-17)
-- Removes the header logo again (null content), so the short-name badge shows. Run as the portal schema in SQLcl:
--    @dev_remove_test_logo.sql
-- ====================================================================================================
begin
   ptl_portal_pkg.save_brand_asset(
      p_asset_code    => ptl_portal_pkg.co_asset_header_logo,
      p_file_name     => null,
      p_mime_type     => null,
      p_content       => null,
      p_show_on_plate => 'Y'
   );
   commit;
end;
/
prompt Logo removed. Reload a page: the badge shows again.

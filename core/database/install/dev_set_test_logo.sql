-- ====================================================================================================
-- dev_set_test_logo.sql  (DEV ONLY, for the browser tests MA-16 and MA-17)
-- Uploads a small generated test picture (120 x 36 px PNG, orange and blue with white stripes) as HEADER_LOGO.
-- Run as the portal schema in SQLcl, from this folder: @dev_set_test_logo.sql
-- Then reload a page of DEMO-FIN or DEMO-INV: the picture replaces the text badge. Undo with dev_remove_test_logo.sql.
-- ====================================================================================================
set define off
declare
   l_b64 clob;
begin
   l_b64 := l_b64 || 'iVBORw0KGgoAAAANSUhEUgAAAHgAAAAkCAIAAADNSmkJAAAA00lEQVR42u3ZSwqEQAwA0dzbS3ituYU3UWFgGP9ZxR';
   l_b64 := l_b64 || 'SUuBKyeaB2d8W8vaYh8neT2Rg/+fut2VC5ZjZUrpkNlWtmQ+Wa2VC5aBanvD7hKa8Pccp56F7vAU45Cd3ua4NTzkB3';
   l_b64 := l_b64 || '/KbjlB+hm/45ccr30H3XJzjlG+jWq0Cc8hV097U2TvkUGrCjwSkfoRn7RpzyDhqzO8cp/0OTzkBwyj9o2EkTTvkLzT';
   l_b64 := l_b64 || 'vPsxnaDG2GKtsMbYY2Q5VthjZDm6HN0GZoM7QZ2gxthjZDm6HN0GZoMyyYXQDkE7gcHWLMRQAAAABJRU5ErkJggg==';
   ptl_portal_pkg.save_brand_asset(
      p_asset_code    => ptl_portal_pkg.co_asset_header_logo,
      p_file_name     => 'dev-test-logo.png',
      p_mime_type     => 'image/png',
      p_content       => apex_web_service.clobbase642blob(p_clob => l_b64),
      p_show_on_plate => 'Y'
   );
   commit;
end;
/
prompt Test logo uploaded. Reload a page of DEMO-FIN or DEMO-INV.

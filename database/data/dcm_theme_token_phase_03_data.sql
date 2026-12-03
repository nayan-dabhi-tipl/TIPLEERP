-- ====================================================================================================
-- data : dcm_theme_token (phase 03 colour changes, D-049)
-- Text on a colour must pass WCAG AA (4.5:1). Moves five tokens from the wireframe values to the AA values.
-- A token is moved only when its current value is still the old default, so a value an administrator
-- changed is never overwritten. The default value is set by dcm_theme_token_data.sql (also changed).
-- Re-runnable: after the first run no row matches. The caller commits.
-- ====================================================================================================
update dcm_theme_token t
   set t.token_value = '#007bb0'
 where t.token_code in ('BUTTON_PRIMARY_BG', 'LOGO_BADGE_BG', 'CONTINUE_CARD_BG')
   and t.token_value = '#0090c9';

update dcm_theme_token t
   set t.token_value = '#00749f'
 where t.token_code = 'LINK_ACTIVE'
   and t.token_value = '#007bb0';

update dcm_theme_token t
   set t.token_value = '#676b71'
 where t.token_code = 'TEXT_SECONDARY'
   and t.token_value = '#6b6f75';

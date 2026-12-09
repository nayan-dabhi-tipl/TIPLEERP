-- Move preferences for themes hidden from the DCM selector to its existing company default.
-- Mode preferences are intentionally preserved. Re-running this update has no further effect.
update ptl_user_theme_pref up
   set up.theme_code = 'DCM'
 where up.theme_code in ('SLATE', 'OCEAN', 'FOREST', 'ROYAL', 'SUNSET', 'HIGH_CONTRAST');

create or replace package ptl_feature_pkg is
   -- =================================================================================================
   -- ptl_feature_pkg - feature switches ptl_feature (Phase 03c T15, moved to the Admin Console by D-127;
   -- module-v1 STEP 5).
   -- is_enabled is read on every page, so the switches are cached for CONFIG_CACHE_SECONDS like the parameters.
   -- An unknown code is logged and treated as off (fail closed for a feature, never an error on a page).
   -- =================================================================================================
   co_quick_access          constant ptl_feature.feature_code%type := 'QUICK_ACCESS';
   co_recent_pages          constant ptl_feature.feature_code%type := 'RECENT_PAGES';
   co_most_used             constant ptl_feature.feature_code%type := 'MOST_USED';
   co_global_search         constant ptl_feature.feature_code%type := 'GLOBAL_SEARCH';
   co_notifications         constant ptl_feature.feature_code%type := 'NOTIFICATIONS';
   co_theme_customizer      constant ptl_feature.feature_code%type := 'THEME_CUSTOMIZER';
   co_theme_switcher        constant ptl_feature.feature_code%type := 'THEME_SWITCHER';
   co_menu_customize_dialog constant ptl_feature.feature_code%type := 'MENU_CUSTOMIZE_DIALOG';
   co_hooks_enabled         constant ptl_feature.feature_code%type := 'HOOKS_ENABLED';

   co_err_feature_not_found constant pls_integer := -20501;
   e_feature_not_found exception;
   pragma exception_init(e_feature_not_found, -20501);

   -- 'Y' or 'N'
   function is_enabled(p_feature_code in ptl_feature.feature_code%type) return varchar2;

   -- for the Admin Console (through ptl_admin_pkg, which checks the administrator and writes the change log)
   procedure set_enabled(
      p_feature_code in ptl_feature.feature_code%type,
      p_is_enabled   in ptl_feature.is_enabled%type
   );

   procedure refresh_cache;
end ptl_feature_pkg;
/

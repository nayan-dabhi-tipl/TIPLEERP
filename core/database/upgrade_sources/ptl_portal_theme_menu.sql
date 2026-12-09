      if ptl_theme_pkg.is_switcher_enabled = 'Y' then
         put(l_html, '<button class="umi" type="button" data-ptl-theme-open aria-haspopup="dialog">');
         put(l_html, icon('fa-adjust', ' s') || 'Theme</button>');
      end if;

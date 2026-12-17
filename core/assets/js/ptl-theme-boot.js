/* ==================================================================================================
   ptl-theme-boot.js  (module-v2 PART B, design profiles)
   Loaded in the <head> (application attribute "Favicon HTML", a same-origin script: CSP 'self', no inline code) after
   the theme style sheet, so it runs before the body is painted. It copies the names the style sheet declares for the
   theme in effect (ptl_theme_pkg.get_theme_css: --ptl-theme-code, --ptl-mode, --ptl-profile, --ptl-p-surface,
   --ptl-p-header, --ptl-p-nav, --ptl-p-shape, --ptl-p-dialog, --ptl-p-toast) into attributes of <html>:
      data-ptl-theme, data-ptl-mode            the theme and mode (the switcher sets the same two)
      data-ptl-profile                         the design profile (CLASSIC, ADVANCE, LIQUID_GLASS ...)
      data-ptl-surface, -header, -nav, -shape, -dialog, -toast   the properties of the profile
      data-ptl-src="apex"                      Phase D (D-167): an APEX Universal Theme style is in effect (--ptl-src)
   ptl-design.css styles every component from these attributes; a CLASSIC profile gets no rule (the 7 colour themes look
   exactly as before). window.ptlThemeBoot.sync() reads the names again: the switcher calls it after a change, so a
   premium theme applies at once. When the user's mode is SYSTEM (--ptl-mode-choice: SYSTEM in the style sheet, or
   data-ptl-mode-choice="SYSTEM" set by the switcher) a change of the system colour scheme is followed. Only codes
   matching [A-Z][A-Z0-9_]* and light/dark are ever written. No eval, CSP clean.
   ================================================================================================== */
(function () {
  'use strict';

  var root = document.documentElement;
  var CODE_RE = /^[A-Z][A-Z0-9_]{0,29}$/;
  var PROPERTIES = ['surface', 'header', 'nav', 'shape', 'dialog', 'toast'];
  var darkQuery = window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)') : null;

  function read(name) {
    return window.getComputedStyle(root).getPropertyValue(name).trim().replace(/^"|"$/g, '');
  }

  function setCode(attribute, value) {
    if (CODE_RE.test(value)) {
      root.setAttribute(attribute, value);
    } else {
      root.removeAttribute(attribute);
    }
  }

  // the design profile of the variant in effect (after the theme or mode attributes changed)
  function syncProfile() {
    var profile = read('--ptl-profile');
    setCode('data-ptl-profile', CODE_RE.test(profile) ? profile : 'CLASSIC');
    PROPERTIES.forEach(function (property) {
      setCode('data-ptl-' + property, read('--ptl-p-' + property));
    });
  }

  // first paint: theme and mode from :root, then the profile; later calls keep the attributes the switcher set
  function sync() {
    // Phase D (D-167): an APEX style in effect switches the colour rules of ptl-ut.css off
    if (!root.hasAttribute('data-ptl-theme') && read('--ptl-src') === 'APEX') {
      root.setAttribute('data-ptl-src', 'apex');
    }
    if (!root.hasAttribute('data-ptl-theme')) {
      var theme = read('--ptl-theme-code');
      var mode = read('--ptl-mode');
      if (CODE_RE.test(theme) && (mode === 'light' || mode === 'dark')) {
        root.setAttribute('data-ptl-theme', theme);
        root.setAttribute('data-ptl-mode', mode);
      }
    }
    syncProfile();
  }

  function onSystemChange() {
    // the switcher writes the user's new choice into data-ptl-mode-choice; before that the style sheet tells it
    var choice = root.getAttribute('data-ptl-mode-choice') || read('--ptl-mode-choice');
    if (choice === 'SYSTEM') {
      root.setAttribute('data-ptl-mode', darkQuery.matches ? 'dark' : 'light');
      syncProfile();
    }
  }

  window.ptlThemeBoot = { sync: sync, syncProfile: syncProfile };
  sync();
  if (darkQuery) {
    if (typeof darkQuery.addEventListener === 'function') {
      darkQuery.addEventListener('change', onSystemChange);
    } else if (typeof darkQuery.addListener === 'function') {
      darkQuery.addListener(onSystemChange);
    }
  }
}());

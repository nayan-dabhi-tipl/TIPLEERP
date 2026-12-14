/* ptl-admin.js - Admin Console PTL-ADMIN (module-v1 STEP 5, D-148). No inline code: loaded as a static file.
   1. Theme customizer live preview: #ptl-tc-preview carries data-ptl-map {item name: CSS variable}; a change of a colour
      item sets that variable on the preview only (nothing is saved until Save).
   2. Copy CSS: the button with static id ptl-copy-css copies the text of the item P21_CSS to the clipboard.
   3. Sign-in page (module-v2b): choosing a layout in the radio group shows its miniature in .ptl-slp at once (one
      figure per layout, data-ptl-layout = layout code); nothing is saved until Save.
   4. UI fix 1: options of a Combobox or Popup LOV list are shown on one line with an ellipsis; the full text is set as
      the tooltip (title) of every option when the list opens.
   5. Phase 7 step 2b (D-175): Register application with Create automatically - when the page is really submitted
      (after the validations of the browser), the progress panel #ptl-register-progress (markup of ptl_registry_pkg)
      is shown and the Register button is disabled, so the run of one to two minutes is visible and not started twice. */
(function () {
   'use strict';
   var HEX = /^#[0-9a-fA-F]{6}$/;

   function preview() { return document.getElementById('ptl-tc-preview'); }

   function readMap(el) {
      try { return JSON.parse(el.getAttribute('data-ptl-map') || '{}'); } catch (e) { return {}; }
   }

   function applyAll() {
      var el = preview();
      if (!el) { return; }
      var map = readMap(el);
      Object.keys(map).forEach(function (item) {
         var input = document.getElementById(item);
         if (input && HEX.test(input.value)) { el.style.setProperty(map[item], input.value); }
      });
   }

   function onChange(ev) {
      var el = preview();
      var t = ev.target;
      if (!el || !t || !t.id) { return; }
      var map = readMap(el);
      var item = map[t.id] ? t.id : (t.id.replace(/_input$/, ''));
      if (map[item] && HEX.test(t.value)) { el.style.setProperty(map[item], t.value); }
   }

   function onLayout(ev) {
      var t = ev.target;
      var box = document.querySelector('.ptl-slp[data-ptl-slp]');
      if (!box || !t || t.type !== 'radio' || !t.checked) { return; }
      var items = box.querySelectorAll('.ptl-slp-item[data-ptl-layout]');
      var known = Array.prototype.some.call(items, function (f) { return f.getAttribute('data-ptl-layout') === t.value; });
      if (!known) { return; }
      Array.prototype.forEach.call(items, function (f) { f.hidden = f.getAttribute('data-ptl-layout') !== t.value; });
   }

   function message(text) {
      if (window.apex && apex.message) {
         apex.message.showPageSuccess(text);
      }
   }

   function copyCss(ev) {
      var btn = ev.target.closest ? ev.target.closest('#ptl-copy-css') : null;
      if (!btn) { return; }
      ev.preventDefault();
      var src = document.getElementById('P21_CSS');
      var text = src ? (src.value || src.textContent || '') : '';
      if (navigator.clipboard && text) {
         navigator.clipboard.writeText(text).then(function () {
            message('Theme CSS copied.');
         }, function () { message('The browser blocked the copy: select the text and copy it.'); });
      } else {
         message('Select the CSS text and copy it.');
      }
   }

   // 4. tooltips of the one-line list options (Combobox and Popup LOV lists are built when they open)
   var OPTION = '.a-ComboSelect-label, .a-IconList-item, .a-PopupLOV-results .a-TMV-label';
   function titles(root) {
      if (!root || !root.querySelectorAll) { return; }
      root.querySelectorAll(OPTION).forEach(function (o) {
         if (!o.title) { o.title = o.textContent.replace(/\s+/g, ' ').trim(); }
      });
   }
   if (window.MutationObserver) {
      new MutationObserver(function (records) {
         records.forEach(function (r) { r.addedNodes.forEach(function (n) { if (n.nodeType === 1) { titles(n.parentNode || n); } }); });
      }).observe(document.documentElement, { childList: true, subtree: true });
   }

   // 5. progress of Register application (the panel is rendered hidden; apexpagesubmit fires right before the submit)
   function onSubmit(ev, request) {
      var req = request || (document.querySelector('input[name="p_request"]') || {}).value || '';
      var panel = document.getElementById('ptl-register-progress');
      if (!panel || req !== 'REGISTER') { return; }
      panel.hidden = false;
      var button = document.getElementById('ptl-register');
      if (button) { button.disabled = true; }
      if (panel.scrollIntoView) { panel.scrollIntoView({ block: 'center' }); }
   }
   if (window.apex && apex.jQuery) {
      apex.jQuery(document).on('apexpagesubmit', onSubmit);
   }

   document.addEventListener('input', onChange);
   document.addEventListener('change', onChange);
   document.addEventListener('change', onLayout);
   document.addEventListener('click', copyCss);
   if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', applyAll);
   } else {
      applyAll();
   }
   window.addEventListener('load', applyAll);
})();

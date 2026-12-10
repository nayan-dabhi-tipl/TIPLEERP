/* ==================================================================================================
   ptl-theme-switcher.js  (module-v1 STEP 4, D-147)
   The "Theme" entry of the user menu (any element with data-ptl-theme-open) opens a dialog with the available themes
   (name and swatch) and the mode (Light, Dark, System). A choice is applied at once, without a reload, by setting
   data-ptl-theme and data-ptl-mode on <html>: the theme stylesheet (application process PTL_THEME_CSS,
   ptl_theme_pkg.get_theme_css) holds one variable block per theme and mode for these attributes. The choice is then saved
   for the user (PTL_THEME_SAVE); if saving fails the previous look comes back and an error is shown.
   The first paint needs no script: the same stylesheet resolves the saved choice in :root (no flash on load);
   ptl-theme-boot.js (in the head) adds the design profile attributes, and is asked again after every change.
   No inline style, no eval, CSP clean.
   ================================================================================================== */
(function () {
  'use strict';

  var MODES = [
    { code: 'LIGHT', label: 'Light' },
    { code: 'DARK', label: 'Dark' },
    { code: 'SYSTEM', label: 'System' }
  ];
  var CODE_RE = /^[A-Z][A-Z0-9_]{0,29}$/;
  var darkQuery = window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)') : null;
  var systemListening = false;
  var current = null;

  function root() {
    return document.documentElement;
  }

  function effectiveMode(modeCode) {
    if (modeCode === 'SYSTEM') {
      return darkQuery && darkQuery.matches ? 'dark' : 'light';
    }
    return modeCode === 'DARK' ? 'dark' : 'light';
  }

  // the design profile of the new theme (ptl-theme-boot.js copies it into the data-ptl-profile ... attributes)
  function syncProfile() {
    if (window.ptlThemeBoot && typeof window.ptlThemeBoot.syncProfile === 'function') {
      window.ptlThemeBoot.syncProfile();
    }
  }

  function onSystemChange() {
    if (current && current.modeCode === 'SYSTEM') {
      root().setAttribute('data-ptl-mode', effectiveMode('SYSTEM'));
      syncProfile();
    }
  }

  function apply(themeCode, modeCode) {
    current = { themeCode: themeCode, modeCode: modeCode };
    root().setAttribute('data-ptl-theme', themeCode);
    root().setAttribute('data-ptl-mode', effectiveMode(modeCode));
    root().setAttribute('data-ptl-mode-choice', modeCode);
    syncProfile();
    if (modeCode === 'SYSTEM' && darkQuery && !systemListening) {
      if (typeof darkQuery.addEventListener === 'function') {
        darkQuery.addEventListener('change', onSystemChange);
      } else if (typeof darkQuery.addListener === 'function') {
        darkQuery.addListener(onSystemChange);
      }
      systemListening = true;
    }
  }

  function restore(previous) {
    if (previous.attrTheme === null) {
      root().removeAttribute('data-ptl-theme');
      root().removeAttribute('data-ptl-mode');
      current = null;
    } else {
      root().setAttribute('data-ptl-theme', previous.attrTheme);
      root().setAttribute('data-ptl-mode', previous.attrMode);
      current = { themeCode: previous.themeCode, modeCode: previous.modeCode };
    }
    if (previous.attrChoice === null) {
      root().removeAttribute('data-ptl-mode-choice');
    } else {
      root().setAttribute('data-ptl-mode-choice', previous.attrChoice);
    }
    syncProfile();
  }

  function pageMessage(text) {
    var box = document.getElementById('ptl-theme-status');
    if (!box) {
      box = document.createElement('div');
      box.id = 'ptl-theme-status';
      box.className = 'ptl-theme-status';
      box.setAttribute('role', 'alert');
      document.body.appendChild(box);
    }
    box.textContent = text;
    box.hidden = false;
  }

  function radio(name, value, checked, labelClass, contentNodes) {
    var label = document.createElement('label');
    label.className = labelClass;
    var input = document.createElement('input');
    input.type = 'radio';
    input.name = name;
    input.value = value;
    input.checked = checked;
    label.appendChild(input);
    contentNodes.forEach(function (node) { label.appendChild(node); });
    return { label: label, input: input };
  }

  function textNode(tag, cls, text) {
    var el = document.createElement(tag);
    if (cls) {
      el.className = cls;
    }
    el.textContent = text;
    return el;
  }

  function buildDialog(data, trigger) {
    var saved = { themeCode: data.themeCode, modeCode: data.modeCode };
    var dialog = document.createElement('dialog');
    dialog.className = 'ptl-theme-dialog';
    dialog.setAttribute('aria-labelledby', 'ptl-theme-title');
    dialog.setAttribute('aria-describedby', 'ptl-theme-hint');

    var head = document.createElement('div');
    head.className = 'ptl-theme-head';
    head.appendChild(textNode('h2', null, 'Theme'));
    head.firstChild.id = 'ptl-theme-title';
    var close = textNode('button', 'ptl-theme-button', 'Close');
    close.type = 'button';
    head.appendChild(close);
    dialog.appendChild(head);

    var hint = textNode('p', 'ptl-theme-hint', 'Your choice applies at once and is saved for your user.');
    hint.id = 'ptl-theme-hint';
    dialog.appendChild(hint);

    var themes = document.createElement('fieldset');
    themes.className = 'ptl-theme-themes';
    themes.appendChild(textNode('legend', null, 'Colours'));
    data.themes.forEach(function (theme) {
      if (!CODE_RE.test(theme.code) || typeof theme.name !== 'string') {
        throw new Error('invalid theme data');
      }
      var swatch = document.createElement('span');
      swatch.className = 'ptl-theme-swatch ptl-theme-swatch--' + theme.code;
      swatch.setAttribute('aria-hidden', 'true');
      themes.appendChild(radio('ptlThemeChoice', theme.code, theme.code === saved.themeCode, 'ptl-theme-choice',
        [swatch, textNode('span', 'ptl-theme-name', theme.name)]).label);
    });
    dialog.appendChild(themes);

    var modes = document.createElement('fieldset');
    modes.className = 'ptl-theme-modes';
    modes.appendChild(textNode('legend', null, 'Mode'));
    MODES.forEach(function (mode) {
      modes.appendChild(radio('ptlThemeMode', mode.code, mode.code === saved.modeCode, 'ptl-theme-mode',
        [textNode('span', null, mode.label)]).label);
    });
    dialog.appendChild(modes);

    var status = textNode('p', 'ptl-theme-dialog-status', '');
    status.setAttribute('role', 'status');
    status.setAttribute('aria-live', 'polite');
    dialog.appendChild(status);

    var pending = null;

    function choose() {
      var theme = themes.querySelector('input:checked');
      var mode = modes.querySelector('input:checked');
      if (!theme || !mode) {
        return;
      }
      var previous = {
        attrTheme: root().getAttribute('data-ptl-theme'),
        attrMode: root().getAttribute('data-ptl-mode'),
        attrChoice: root().getAttribute('data-ptl-mode-choice'),
        themeCode: saved.themeCode,
        modeCode: saved.modeCode
      };
      apply(theme.value, mode.value);
      status.classList.remove('is-error');
      status.textContent = 'Saving...';
      var request = window.apex.server.process('PTL_THEME_SAVE', { x01: theme.value, x02: mode.value },
        { dataType: 'json' });
      pending = request;
      request.done(function (reply) {
        if (pending !== request) {
          return;
        }
        if (reply && reply.saved === true) {
          saved = { themeCode: theme.value, modeCode: mode.value };
          status.textContent = 'Saved.';
        } else {
          restore(previous);
          status.classList.add('is-error');
          status.textContent = 'Your choice was not saved. Try again.';
        }
      }).fail(function () {
        if (pending !== request) {
          return;
        }
        restore(previous);
        status.classList.add('is-error');
        status.textContent = 'Your choice was not saved. Try again.';
      });
    }

    themes.addEventListener('change', choose);
    modes.addEventListener('change', choose);
    close.addEventListener('click', function () { dialog.close(); });
    dialog.addEventListener('close', function () {
      dialog.remove();
      if (trigger && document.contains(trigger)) {
        trigger.focus();
      }
    }, { once: true });

    document.body.appendChild(dialog);
    dialog.showModal();
    (themes.querySelector('input:checked') || themes.querySelector('input')).focus();
  }

  function open(trigger) {
    if (!window.apex || !window.apex.server || typeof HTMLDialogElement !== 'function') {
      pageMessage('Theme settings are not available in this browser. Reload the page and try again.');
      return;
    }
    window.apex.server.process('PTL_THEME_DATA', {}, { dataType: 'json' }).done(function (data) {
      if (!data || data.enabled !== 'Y' || !Array.isArray(data.themes)) {
        pageMessage('Theme settings are switched off.');
        return;
      }
      try {
        buildDialog(data, trigger);
      } catch (e) {
        pageMessage('Theme settings could not be loaded. Contact your administrator.');
      }
    }).fail(function () {
      pageMessage('Theme settings could not be loaded. Try again.');
    });
  }

  // The portal's own user menu has a button with data-ptl-theme-open. The navigation bar menu of the applications
  // (an APEX list) cannot carry a data attribute: its "Theme" entry links to #ptl-theme, which opens the dialog on click
  // or, when the APEX menu widget follows the link, through the hash change.
  var HASH = '#ptl-theme';

  function clearHash() {
    if (window.location.hash === HASH && window.history && window.history.replaceState) {
      window.history.replaceState(null, '', window.location.pathname + window.location.search);
    }
  }

  document.addEventListener('click', function (event) {
    var trigger = event.target.closest ? event.target.closest('[data-ptl-theme-open], a[href$="' + HASH + '"]') : null;
    if (!trigger) {
      return;
    }
    event.preventDefault();
    open(trigger);
  });

  window.addEventListener('hashchange', function () {
    if (window.location.hash === HASH) {
      clearHash();
      open(document.activeElement);
    }
  });

  if (window.location.hash === HASH) {
    clearHash();
  }
}());

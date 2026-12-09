(function () {
  'use strict';

  function showError(message) {
    var status = document.getElementById('ptl-theme-status');
    if (!status) {
      status = document.createElement('div');
      status.id = 'ptl-theme-status';
      status.className = 'ptl-theme-status';
      status.setAttribute('role', 'alert');
      status.setAttribute('aria-live', 'assertive');
      document.body.appendChild(status);
    }
    status.textContent = message;
    status.hidden = false;
  }

  function closeDialog(dialog) {
    dialog.close();
  }

  function appendRadio(group, name, value, labelText, checked, extraClass) {
    var label = document.createElement('label');
    label.className = extraClass || 'ptl-theme-choice';
    var input = document.createElement('input');
    input.type = 'radio';
    input.name = name;
    input.value = value;
    input.checked = checked;
    var text = document.createElement('span');
    text.textContent = labelText;
    label.appendChild(input);
    label.appendChild(text);
    group.appendChild(label);
    return input;
  }

  function refreshThemeCss(onComplete) {
    var oldLink = Array.prototype.slice.call(document.querySelectorAll('link[rel="stylesheet"]'))
      .filter(function (link) {
        return /APPLICATION_PROCESS(?:=|%3D)PTL_THEME_CSS/i.test(link.href);
      })[0];
    if (!oldLink || !oldLink.parentNode) {
      onComplete(false);
      return;
    }

    var newLink = document.createElement('link');
    newLink.rel = 'stylesheet';
    newLink.type = 'text/css';
    newLink.media = 'print';
    newLink.href = oldLink.href;
    newLink.onload = function () {
      newLink.media = 'all';
      oldLink.parentNode.removeChild(oldLink);
      onComplete(true);
    };
    newLink.onerror = function () {
      newLink.parentNode.removeChild(newLink);
      onComplete(false);
    };
    document.head.appendChild(newLink);
  }

  function buildDialog(data, trigger) {
    var dialog = document.createElement('dialog');
    dialog.className = 'ptl-theme-dialog';
    dialog.setAttribute('aria-labelledby', 'ptl-theme-title');
    dialog.addEventListener('close', function () {
      dialog.remove();
      if (trigger && document.contains(trigger)) {
        trigger.focus();
      }
    }, { once: true });

    var heading = document.createElement('h2');
    heading.id = 'ptl-theme-title';
    heading.textContent = 'Theme';
    dialog.appendChild(heading);

    var themes = document.createElement('fieldset');
    themes.className = 'ptl-theme-themes';
    var themeLegend = document.createElement('legend');
    themeLegend.textContent = 'Choose a theme';
    themes.appendChild(themeLegend);
    var themeOptions = [];
    data.themes.forEach(function (theme) {
      if (!/^[A-Z][A-Z0-9_]*$/.test(theme.code) || typeof theme.name !== 'string') {
        throw new Error('Invalid theme option data.');
      }
      var label = document.createElement('label');
      label.className = 'ptl-theme-choice';
      var input = document.createElement('input');
      input.type = 'radio';
      input.name = 'ptlThemeChoice';
      input.value = theme.code;
      input.checked = theme.code === data.themeCode;
      var swatch = document.createElement('span');
      swatch.className = 'ptl-theme-swatch ptl-theme-swatch--' + theme.code;
      swatch.setAttribute('aria-hidden', 'true');
      var text = document.createElement('span');
      text.textContent = theme.name;
      label.appendChild(input);
      label.appendChild(swatch);
      label.appendChild(text);
      themes.appendChild(label);
      themeOptions.push(input);
    });
    dialog.appendChild(themes);

    var modes = document.createElement('fieldset');
    modes.className = 'ptl-theme-modes';
    var modeLegend = document.createElement('legend');
    modeLegend.textContent = 'Mode';
    modes.appendChild(modeLegend);
    var selectedMode = data.modeCode;
    if (['LIGHT', 'DARK', 'SYSTEM'].indexOf(selectedMode) === -1) {
      selectedMode = 'LIGHT';
    }
    appendRadio(modes, 'ptlThemeMode', 'LIGHT', 'Light', selectedMode === 'LIGHT');
    appendRadio(modes, 'ptlThemeMode', 'DARK', 'Dark', selectedMode === 'DARK');
    appendRadio(modes, 'ptlThemeMode', 'SYSTEM', 'System', selectedMode === 'SYSTEM');
    dialog.appendChild(modes);

    var error = document.createElement('p');
    error.className = 'ptl-theme-dialog-error';
    error.setAttribute('role', 'alert');
    error.hidden = true;
    dialog.appendChild(error);

    var actions = document.createElement('div');
    actions.className = 'ptl-theme-actions';
    var cancel = document.createElement('button');
    cancel.type = 'button';
    cancel.className = 'ptl-theme-button';
    cancel.textContent = 'Cancel';
    cancel.addEventListener('click', function () { closeDialog(dialog); });
    var apply = document.createElement('button');
    apply.type = 'button';
    apply.className = 'ptl-theme-button ptl-theme-button-primary';
    apply.textContent = 'Apply';
    actions.appendChild(cancel);
    actions.appendChild(apply);
    dialog.appendChild(actions);

    apply.addEventListener('click', function () {
      var theme = themes.querySelector('input[name="ptlThemeChoice"]:checked');
      var mode = modes.querySelector('input[name="ptlThemeMode"]:checked');
      if (!theme || !mode) {
        error.textContent = 'Choose a theme and mode before applying.';
        error.hidden = false;
        return;
      }
      apply.disabled = true;
      dialog.setAttribute('aria-busy', 'true');
      window.apex.server.process('PTL_THEME_SAVE', {
        x01: theme.value,
        x02: mode.value
      }, { dataType: 'json' }).done(function (response) {
        if (!response || response.saved !== true) {
          error.textContent = 'The preference was not saved. Try again.';
          error.hidden = false;
          apply.disabled = false;
          dialog.removeAttribute('aria-busy');
          return;
        }
        refreshThemeCss(function (loaded) {
          if (loaded) {
            closeDialog(dialog);
            return;
          }
          error.textContent = 'Your choice was saved, but could not be applied. Reload the page to apply it.';
          error.hidden = false;
          apply.disabled = false;
          dialog.removeAttribute('aria-busy');
        });
      }).fail(function () {
        error.textContent = 'Unable to save the theme preference. Try again.';
        error.hidden = false;
        apply.disabled = false;
        dialog.removeAttribute('aria-busy');
      });
    });

    document.body.appendChild(dialog);
    if (typeof dialog.showModal === 'function') {
      dialog.showModal();
    } else {
      dialog.setAttribute('open', '');
    }
    if (themeOptions.length) {
      (themes.querySelector('input[name="ptlThemeChoice"]:checked') || themeOptions[0]).focus();
    }
  }

  function openDialog(trigger) {
    if (!window.apex || !window.apex.server) {
      showError('Theme settings are unavailable. Reload the page and try again.');
      return;
    }
    window.apex.server.process('PTL_THEME_DATA', {}, { dataType: 'json' }).done(function (data) {
      if (!data || data.enabled !== 'Y') {
        showError('Theme settings are currently unavailable.');
        return;
      }
      try {
        buildDialog(data, trigger);
      } catch (error) {
        showError('Theme settings could not be loaded. Contact your administrator.');
      }
    }).fail(function () {
      showError('Unable to load theme settings. Try again.');
    });
  }

  document.addEventListener('click', function (event) {
    var trigger = event.target.closest ? event.target.closest('[data-ptl-theme-open]') : null;
    if (!trigger) {
      return;
    }
    event.preventDefault();
    openDialog(trigger);
  });
}());

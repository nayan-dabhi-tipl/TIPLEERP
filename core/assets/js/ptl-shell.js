/* ==================================================================================================
   ptl-shell.js  (Phase 04 full, module-v2 PART D)
   Behaviour of the application menu written by ptl_shell_ui_pkg.render_app_menu (Page 0 of every business
   application): the application switcher, the category menus of the TOP position (disclosure buttons), the menu search
   over all the user's applications (Ajax PTL_APP_SEARCH, loaded on first use), the "/" shortcut, and the dialog of the
   first visit and of "Customize menu" (Ajax PTL_SAVE_MENU_PREF), plus "Reset menu preferences" (PTL_RESET_MENU_PREF).
   The user menu entries are APEX list entries, so they link to #ptl-menu-customize and #ptl-menu-reset.
   Without this script the menu still works as plain links (LEFT and RIGHT show every entry; TOP shows the categories
   open on hover and focus, see ptl-shell.css). No inline style, no eval, CSP clean.
   ================================================================================================== */
(function () {
  'use strict';

  var CODE_RE = /^[A-Z_]{1,30}$/;
  var HASH_CUSTOMIZE = '#ptl-menu-customize';
  var HASH_RESET = '#ptl-menu-reset';
  var block = null;

  function apexReady() {
    return window.apex && window.apex.server && typeof window.apex.server.process === 'function';
  }

  function clearHash() {
    if (window.history && window.history.replaceState) {
      window.history.replaceState(null, '', window.location.pathname + window.location.search);
    }
  }

  function notify(text, isError) {
    if (window.apex && window.apex.message) {
      if (isError) {
        window.apex.message.clearErrors();
        window.apex.message.showErrors([{ type: 'error', location: 'page', message: text, unsafe: false }]);
      } else {
        window.apex.message.showPageSuccess(text);
      }
    }
  }

  // ---------------------------------------------------------------- disclosure menus (switcher, TOP categories)
  function closeAll(except) {
    var open = document.querySelectorAll('.ptl-amenu [aria-expanded="true"]');
    Array.prototype.forEach.call(open, function (button) {
      if (button !== except && !button.classList.contains('ptl-asearch-input')) {
        setOpen(button, false);
      }
    });
  }

  function setOpen(button, isOpen) {
    var list = document.getElementById(button.getAttribute('aria-controls'));
    button.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
    if (list) {
      list.hidden = !isOpen;
    }
  }

  function toggle(button) {
    var willOpen = button.getAttribute('aria-expanded') !== 'true';
    closeAll(button);
    setOpen(button, willOpen);
    if (willOpen) {
      var first = document.getElementById(button.getAttribute('aria-controls'));
      first = first ? first.querySelector('a') : null;
      if (first && button.getAttribute('data-ptl-kb') === 'Y') {
        first.focus();
      }
    }
    button.removeAttribute('data-ptl-kb');
  }

  function onMenuKey(event) {
    var button = event.target.closest('.ptl-sw-btn, .ptl-amenu-catbtn');
    if (button && (event.key === 'ArrowDown' || event.key === 'Enter' || event.key === ' ')) {
      if (event.key === 'ArrowDown') {
        event.preventDefault();
        button.setAttribute('data-ptl-kb', 'Y');
        if (button.getAttribute('aria-expanded') !== 'true') {
          toggle(button);
        }
      } else {
        button.setAttribute('data-ptl-kb', 'Y');
      }
      return;
    }
    var list = event.target.closest('.ptl-sw-list, .ptl-pos-top .ptl-amenu-sub');
    if (!list) {
      return;
    }
    var links = Array.prototype.slice.call(list.querySelectorAll('a'));
    var at = links.indexOf(event.target);
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      var next = links[(at + (event.key === 'ArrowDown' ? 1 : links.length - 1)) % links.length];
      if (next) {
        next.focus();
      }
    } else if (event.key === 'Escape') {
      var owner = document.querySelector('[aria-controls="' + list.id + '"]');
      if (owner) {
        setOpen(owner, false);
        owner.focus();
      }
    }
  }

  // ---------------------------------------------------------------- search inside the application
  var searchData = null;
  var searchLoading = false;

  function loadSearch(done) {
    if (searchData || searchLoading || !apexReady()) {
      return;
    }
    searchLoading = true;
    window.apex.server.process('PTL_APP_SEARCH', {}, { dataType: 'json' }).done(function (data) {
      searchData = Array.isArray(data) ? data : [];
      searchLoading = false;
      if (done) {
        done();
      }
    }).fail(function () {
      searchLoading = false;
    });
  }

  function searchShow(input, show) {
    var list = document.getElementById(input.getAttribute('aria-controls'));
    list.hidden = !show;
    input.setAttribute('aria-expanded', show ? 'true' : 'false');
    if (!show) {
      input.removeAttribute('aria-activedescendant');
    }
  }

  function searchRender(input) {
    var list = document.getElementById(input.getAttribute('aria-controls'));
    var text = input.value.trim().toLowerCase();
    var min = parseInt(input.getAttribute('data-min-chars'), 10) || 1;
    var max = parseInt(input.getAttribute('data-max-results'), 10) || 9;
    list.textContent = '';
    if (text.length < min || !searchData) {
      searchShow(input, false);
      return;
    }
    var hits = searchData.filter(function (item) {
      return (item.name + ' ' + item.cat + ' ' + item.app).toLowerCase().indexOf(text) !== -1;
    }).slice(0, max);
    if (!hits.length) {
      var none = document.createElement('li');
      none.className = 'ptl-asearch-none';
      none.setAttribute('role', 'option');
      none.setAttribute('aria-disabled', 'true');
      none.textContent = 'No menu found';
      list.appendChild(none);
    }
    hits.forEach(function (item, index) {
      var li = document.createElement('li');
      li.setAttribute('role', 'option');
      li.id = 'ptl-asearch-o' + index;
      li.setAttribute('aria-selected', 'false');
      var link = document.createElement('a');
      link.href = item.url;
      link.tabIndex = -1;
      var icon = document.createElement('span');
      icon.className = 'fa ' + (/^fa-[a-z0-9-]{1,50}$/.test(item.icon) ? item.icon : 'fa-file-o');
      icon.setAttribute('aria-hidden', 'true');
      // module-v2b: the logo of the application in place of the icon (decorative, the name is written next to it);
      // only a same-origin path from the server is used
      if (sameOrigin(item.logo)) {
        icon = document.createElement('span');
        icon.className = 'ptl-asearch-logo';
        icon.appendChild(logoImg(item.logo, 'ptl-amenu-icon ptl-logo-l ' + (sameOrigin(item.logoDark) ? 'ptl-has-d' : 'ptl-plate-d')));
        if (sameOrigin(item.logoDark)) {
          icon.appendChild(logoImg(item.logoDark, 'ptl-amenu-icon ptl-logo-d'));
        }
      }
      var name = document.createElement('b');
      name.textContent = item.name;
      var where = document.createElement('small');
      where.textContent = item.app + ' / ' + item.cat;
      link.appendChild(icon);
      link.appendChild(name);
      link.appendChild(where);
      li.appendChild(link);
      list.appendChild(li);
    });
    searchShow(input, true);
  }

  function sameOrigin(url) {
    return typeof url === 'string' && url.charAt(0) === '/' && url.charAt(1) !== '/';
  }

  function logoImg(url, cls) {
    var img = document.createElement('img');
    img.className = cls;
    img.src = url;
    img.alt = '';
    img.width = 20;
    img.height = 20;
    return img;
  }

  function searchMove(input, step) {
    var options = Array.prototype.slice.call(document.querySelectorAll('#ptl-asearch-list [aria-selected]'));
    if (!options.length) {
      return;
    }
    var at = options.findIndex(function (o) { return o.getAttribute('aria-selected') === 'true'; });
    var next = options[(at + step + options.length) % options.length] || options[0];
    options.forEach(function (o) { o.setAttribute('aria-selected', o === next ? 'true' : 'false'); });
    input.setAttribute('aria-activedescendant', next.id);
    next.scrollIntoView({ block: 'nearest' });
  }

  function onSearchKey(event) {
    var input = event.target;
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      if (input.getAttribute('aria-expanded') !== 'true') {
        searchRender(input);
      }
      searchMove(input, event.key === 'ArrowDown' ? 1 : -1);
    } else if (event.key === 'Enter') {
      var active = document.getElementById(input.getAttribute('aria-activedescendant') || '');
      var link = active ? active.querySelector('a') : document.querySelector('#ptl-asearch-list a');
      if (link) {
        event.preventDefault();
        window.location.assign(link.href);
      }
    } else if (event.key === 'Escape') {
      if (input.value) {
        input.value = '';
      }
      searchShow(input, false);
    }
  }

  function initSearch(root) {
    var input = root.querySelector('.ptl-asearch-input');
    if (!input) {
      return;
    }
    input.addEventListener('focus', function () { loadSearch(function () { searchRender(input); }); });
    input.addEventListener('input', function () {
      if (searchData) {
        searchRender(input);
      } else {
        loadSearch(function () { searchRender(input); });
      }
    });
    input.addEventListener('keydown', onSearchKey);
    input.addEventListener('blur', function () {
      window.setTimeout(function () {
        if (!root.querySelector('.ptl-asearch').contains(document.activeElement)) {
          searchShow(input, false);
        }
      }, 150);
    });
    // "/" focuses the search, unless the user is typing somewhere
    document.addEventListener('keydown', function (event) {
      var tag = (event.target.tagName || '').toLowerCase();
      if (event.key === '/' && !event.ctrlKey && !event.metaKey && !event.altKey && tag !== 'input'
          && tag !== 'textarea' && tag !== 'select' && !event.target.isContentEditable) {
        event.preventDefault();
        input.focus();
      }
    });
  }

  // ---------------------------------------------------------------- the dialog (first visit, Customize menu)
  function dialogEl() {
    return document.getElementById('ptl-mdlg');
  }

  function chosen(dialog, name) {
    var input = dialog.querySelector('input[name="' + name + '"]:checked');
    return input ? input.value : null;
  }

  function preview(dialog) {
    dialog.setAttribute('data-pos', chosen(dialog, 'ptlMenuPos') || '');
    dialog.setAttribute('data-disp', chosen(dialog, 'ptlMenuDisp') || '');
  }

  function save(dialog, position, display) {
    var status = dialog.querySelector('.ptl-mdlg-status');
    var all = dialog.querySelector('input[name="ptlMenuAll"]');
    if (!CODE_RE.test(position || '') || !CODE_RE.test(display || '')) {
      status.textContent = 'Choose a menu position and a menu style.';
      return;
    }
    status.textContent = 'Saving...';
    Array.prototype.forEach.call(dialog.querySelectorAll('button'), function (b) { b.disabled = true; });
    window.apex.server.process('PTL_SAVE_MENU_PREF',
      { x01: position, x02: display, x03: all && all.checked ? 'Y' : 'N' }, { dataType: 'json' })
      .done(function (reply) {
        if (reply && reply.saved) {
          // the server writes the menu in the new position: reload the page (same URL, no hash)
          window.location.replace(window.location.pathname + window.location.search);
        } else {
          status.textContent = (reply && reply.message) || 'The menu settings could not be saved. Try again.';
          Array.prototype.forEach.call(dialog.querySelectorAll('button'), function (b) { b.disabled = false; });
        }
      })
      .fail(function () {
        status.textContent = 'The menu settings could not be saved. Try again.';
        Array.prototype.forEach.call(dialog.querySelectorAll('button'), function (b) { b.disabled = false; });
      });
  }

  function openDialog(isFirst, trigger) {
    var dialog = dialogEl();
    if (!dialog || typeof dialog.showModal !== 'function' || dialog.open) {
      return;
    }
    closeAll(null);
    dialog.classList.toggle('is-first', isFirst);
    dialog.querySelector('.ptl-mdlg-title').textContent =
      dialog.getAttribute(isFirst ? 'data-first-title' : 'data-custom-title');
    var apply = dialog.querySelector('.ptl-mdlg-apply');
    apply.textContent = apply.getAttribute(isFirst ? 'data-first-label' : 'data-custom-label');
    dialog.querySelector('.ptl-mdlg-skip').hidden = !isFirst;
    dialog.querySelector('.ptl-mdlg-cancel').hidden = isFirst;
    dialog.querySelector('.ptl-mdlg-status').textContent = '';
    dialog.ptlTrigger = trigger || null;
    preview(dialog);
    dialog.showModal();
    var checked = dialog.querySelector('input[name="ptlMenuPos"]:checked') || dialog.querySelector('input');
    if (checked) {
      checked.focus();
    }
  }

  function initDialog() {
    var dialog = dialogEl();
    if (!dialog) {
      return;
    }
    dialog.addEventListener('change', function () { preview(dialog); });
    // the first visit has to end with a choice (Skip or Apply): Esc does not close it
    dialog.addEventListener('cancel', function (event) {
      if (dialog.classList.contains('is-first')) {
        event.preventDefault();
      }
    });
    dialog.addEventListener('close', function () {
      if (dialog.ptlTrigger && document.contains(dialog.ptlTrigger)) {
        dialog.ptlTrigger.focus();
      }
    });
    dialog.querySelector('.ptl-mdlg-cancel').addEventListener('click', function () { dialog.close(); });
    dialog.querySelector('.ptl-mdlg-skip').addEventListener('click', function (event) {
      var skip = event.currentTarget;
      save(dialog, skip.getAttribute('data-pos'), skip.getAttribute('data-disp'));
    });
    dialog.querySelector('.ptl-mdlg-apply').addEventListener('click', function () {
      save(dialog, chosen(dialog, 'ptlMenuPos'), chosen(dialog, 'ptlMenuDisp'));
    });
  }

  function resetPrefs() {
    if (!apexReady()) {
      return;
    }
    var run = function () {
      window.apex.server.process('PTL_RESET_MENU_PREF', {}, { dataType: 'json' }).done(function (reply) {
        if (reply && reply.saved) {
          window.location.replace(window.location.pathname + window.location.search);
        } else {
          notify('The menu preferences could not be reset. Try again.', true);
        }
      }).fail(function () {
        notify('The menu preferences could not be reset. Try again.', true);
      });
    };
    if (window.apex.message && typeof window.apex.message.confirm === 'function') {
      window.apex.message.confirm('Reset the menu of every application to the default? You will be asked again '
        + 'how you want the menu.', function (ok) {
        if (ok) {
          run();
        }
      });
    } else {
      run();
    }
  }

  // ---------------------------------------------------------------- skip link
  // The menu sits in the title bar, which Universal Theme's skip link focuses: with the menu on the page the skip link
  // focuses the main content itself, so the menu is bypassed too (WCAG 2.4.1). Capture phase, before the theme's handler.
  document.addEventListener('click', function (event) {
    var skip = event.target.closest ? event.target.closest('.t-Body-skipToContent, a[href="#main"]') : null;
    var main = document.getElementById('main') || document.querySelector('.t-Body-content');
    if (!skip || !block || !main) {
      return;
    }
    event.preventDefault();
    event.stopImmediatePropagation();
    if (!main.hasAttribute('tabindex')) {
      main.setAttribute('tabindex', '-1');
    }
    main.focus();
  }, true);

  // ---------------------------------------------------------------- wiring
  document.addEventListener('click', function (event) {
    var target = event.target.closest ? event.target : null;
    if (!target) {
      return;
    }
    var link = target.closest('a[href$="' + HASH_CUSTOMIZE + '"], [data-ptl-menu-customize]');
    if (link) {
      event.preventDefault();
      openDialog(false, link);
      return;
    }
    if (target.closest('a[href$="' + HASH_RESET + '"]')) {
      event.preventDefault();
      resetPrefs();
      return;
    }
    var button = target.closest('.ptl-sw-btn, .ptl-amenu-catbtn');
    if (button) {
      toggle(button);
      return;
    }
    if (!target.closest('.ptl-sw-list, .ptl-amenu-sub')) {
      closeAll(null);
    }
  });

  window.addEventListener('hashchange', function () {
    if (window.location.hash === HASH_CUSTOMIZE) {
      clearHash();
      openDialog(false, null);
    } else if (window.location.hash === HASH_RESET) {
      clearHash();
      resetPrefs();
    }
  });

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape' && !(dialogEl() || {}).open) {
      var open = document.querySelector('.ptl-amenu button[aria-expanded="true"]');
      if (open) {
        setOpen(open, false);
        open.focus();
      }
    }
  });

  function init() {
    block = document.querySelector('.ptl-amenu');
    if (!block) {
      return;
    }
    document.documentElement.classList.add('ptl-amenu-js');
    block.addEventListener('keydown', onMenuKey);
    initSearch(block);
    initDialog();
    if (window.location.hash === HASH_CUSTOMIZE || window.location.hash === HASH_RESET) {
      clearHash();
    }
    if (block.getAttribute('data-first-visit') === 'Y' && apexReady()) {
      openDialog(true, null);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
}());

/* ==================================================================================================
   ptl-ui.js  (Phase 11, D-183)  - behaviour of the design system (ptl-ui.css), loaded by every application
   1. the menu as a drawer up to 960 px (application menu and Admin Console tree): button, scrim, Esc, focus
   2. reports on a phone: every cell gets the name of its column (data-label), ptl-ui.css shows a row as a card
   3. names for icon buttons that APEX leaves without one (list, combobox, calendar)
   4. the pressed button of a form shows that it is busy, and no second press is possible
   5. the user menu shows the initials
   6. a report column of numbers stands at the right
   Everything is an improvement of a page that works without it. No inline style, no eval, CSP clean.
   ================================================================================================== */
(function () {
  'use strict';

  var NARROW = '(max-width: 960px)';
  var root = document.documentElement;

  function all(selector, from) {
    return Array.prototype.slice.call((from || document).querySelectorAll(selector));
  }

  // ---------------------------------------------------------------- 1. drawer
  var opener = null;

  function drawerPanel() {
    return document.querySelector('.ptl-amenu .ptl-amenu-nav') || document.getElementById('t_Body_nav');
  }

  function setDrawer(isOpen) {
    var panel = drawerPanel();
    if (!panel || root.classList.contains('ptl-drawer-open') === isOpen) {
      return;
    }
    root.classList.toggle('ptl-drawer-open', isOpen);
    if (opener) {
      opener.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
    }
    if (isOpen) {
      var first = panel.querySelector('.ptl-drawer-close');
      if (first) {
        window.setTimeout(function () { first.focus(); }, 30);
      }
    } else if (opener && panel.contains(document.activeElement)) {
      opener.focus();
    }
  }

  function keepFocusInside(event) {
    var panel = drawerPanel();
    if (!root.classList.contains('ptl-drawer-open') || !panel) {
      return;
    }
    if (event.key === 'Escape') {
      event.preventDefault();
      setDrawer(false);
      return;
    }
    if (event.key !== 'Tab') {
      return;
    }
    var stops = all('a[href], button, input, [tabindex="0"]', panel).filter(function (e) { return e.offsetParent !== null && !e.disabled; });
    if (!stops.length) {
      return;
    }
    var last = stops[stops.length - 1];
    if (event.shiftKey && document.activeElement === stops[0]) {
      event.preventDefault();
      last.focus();
    } else if (!event.shiftKey && document.activeElement === last) {
      event.preventDefault();
      stops[0].focus();
    }
  }

  function initDrawer() {
    var panel = drawerPanel();
    var header = document.querySelector('.t-Header-controls');
    if (!panel || !header || document.body.classList.contains('t-Dialog-page')) {
      return;
    }
    var isTree = panel.id === 't_Body_nav';
    if (isTree && !panel.querySelector('.t-TreeNav a, .t-TreeNav .a-TreeView-label')) {
      // a page without a menu (the portal's own pages): no menu button that opens nothing
      document.body.classList.add('ptl-no-nav');
      return;
    }
    var scrim = document.createElement('div');
    scrim.className = 'ptl-drawer-scrim';
    scrim.addEventListener('click', function () { setDrawer(false); });
    document.body.appendChild(scrim);

    var close = document.createElement('button');
    close.type = 'button';
    close.className = 'ptl-drawer-close';
    close.setAttribute('aria-label', 'Close menu');
    var text = document.createElement('span');
    text.textContent = 'Menu';
    var icon = document.createElement('span');
    icon.className = 'fa fa-times';
    icon.setAttribute('aria-hidden', 'true');
    close.appendChild(text);
    close.appendChild(icon);
    close.addEventListener('click', function () { setDrawer(false); });
    panel.insertBefore(close, panel.firstChild);

    if (isTree) {
      // the Universal Theme button folds its tree: on a narrow screen it opens the drawer instead
      document.body.classList.add('ptl-has-tree');
      opener = document.getElementById('t_Button_navControl');
      if (opener) {
        opener.addEventListener('click', function (event) {
          if (window.matchMedia(NARROW).matches) {
            event.preventDefault();
            event.stopImmediatePropagation();
            expandTree();
            setDrawer(!root.classList.contains('ptl-drawer-open'));
          }
        }, true);
      }
    } else {
      opener = document.createElement('button');
      opener.type = 'button';
      opener.className = 't-Button t-Button--icon t-Button--header ptl-drawer-btn';
      opener.setAttribute('aria-label', 'Menu');
      opener.setAttribute('aria-expanded', 'false');
      var bars = document.createElement('span');
      bars.className = 'fa fa-bars';
      bars.setAttribute('aria-hidden', 'true');
      opener.appendChild(bars);
      opener.addEventListener('click', function () { setDrawer(true); });
      header.appendChild(opener);
    }
    document.addEventListener('keydown', keepFocusInside);
    panel.addEventListener('click', function (event) {
      if (event.target.closest('a[href]')) {
        setDrawer(false);
      }
    });
    var query = window.matchMedia(NARROW);
    var onChange = function () { if (!query.matches) { setDrawer(false); } };
    if (query.addEventListener) { query.addEventListener('change', onChange); }
  }

  // Universal Theme hides the texts of its folded tree: the drawer needs the open state
  function expandTree() {
    document.body.classList.remove('js-navCollapsed');
    document.body.classList.add('js-navExpanded');
  }

  // ---------------------------------------------------------------- 2. report rows as cards
  function headText(th) {
    var label = th.querySelector('.a-IRR-headerLink, .u-Report-sortHeading, .u-vh') || th;
    return (label.textContent || '').replace(/\s+/g, ' ').trim();
  }

  function labelTable(table) {
    var heads = all('tr th', table).filter(function (th) {
      return th.id && !th.classList.contains('a-IRR-header--group');
    });
    if (!heads.length) {
      return;
    }
    var names = {};
    heads.forEach(function (th) { names[th.id] = headText(th); });
    all('tr', table).forEach(function (row) {
      var titled = false;
      all('td', row).forEach(function (cell, index) {
        var key = (cell.getAttribute('headers') || '').split(' ').filter(function (id) { return names[id] !== undefined; }).pop();
        var name = key ? names[key] : (heads[index] ? names[heads[index].id] : '');
        var value = (cell.textContent || '').replace(/[\s -]+/g, '');
        var link = cell.querySelector('a, button');
        cell.setAttribute('data-label', name);
        if (cell.classList.contains('a-IRR-linkCol') || (link && !value && index === 0)) {
          cell.classList.add('ptl-cell-action');
          if (link && !link.getAttribute('aria-label')) {
            link.setAttribute('aria-label', 'Open');
          }
        } else if (!value && !cell.querySelector('img, .fa, input')) {
          cell.classList.add('ptl-cell-empty');
        } else if (!titled) {
          cell.classList.add('ptl-cell-title');
          titled = true;
        }
      });
      // the action names its row ("Open" and the text of the title cell) instead of forty times "Open"
      var action = row.querySelector('.ptl-cell-action a');
      var title = row.querySelector('.ptl-cell-title');
      if (action && title) {
        action.setAttribute('aria-label', 'Open ' + title.textContent.replace(/\s+/g, ' ').trim());
      }
    });
    table.classList.add('ptl-rows');
  }

  function labelReports(from) {
    all('.a-IRR-tableContainer .a-IRR-table, .t-Report-report', from).forEach(function (table) {
      if (!table.closest('.ptl-kpis') && !table.closest('.t-fht-thead')) {
        labelTable(table);
      }
    });
  }

  // ---------------------------------------------------------------- 3. names of icon buttons
  function fieldName(button) {
    var box = button.closest('.t-Form-fieldContainer');
    var label = box ? box.querySelector('.t-Form-label') : null;
    return label ? label.textContent.replace(/\s+/g, ' ').trim() : '';
  }

  function nameButtons(from) {
    all('button', from).forEach(function (button) {
      if ((button.textContent || '').trim() || button.getAttribute('aria-label') || button.getAttribute('aria-labelledby') || button.title) {
        return;
      }
      var name = fieldName(button);
      if (button.matches('.a-Button--popupLOV, .a-ComboSelect-button, [class*="popupLOV"]')) {
        button.setAttribute('aria-label', name ? 'List of ' + name : 'Open the list');
      } else if (button.matches('.a-Button--calendar, [class*="calendar"]')) {
        button.setAttribute('aria-label', name ? 'Calendar for ' + name : 'Open the calendar');
      } else if (button.matches('.a-Chip-clear, .a-Chip button')) {
        button.setAttribute('aria-label', 'Remove');
      } else if (button.matches('.a-Chips-clear, [class*="clear"]')) {
        button.setAttribute('aria-label', name ? 'Clear ' + name : 'Clear');
      } else if (name) {
        button.setAttribute('aria-label', name);
      }
    });
  }

  // ---------------------------------------------------------------- 4. busy button
  var pressed = null;

  function clearBusy() {
    all('.t-Button.ptl-busy').forEach(function (button) {
      button.classList.remove('ptl-busy');
      button.removeAttribute('aria-busy');
    });
    pressed = null;
  }

  function errorShown() {
    var box = document.getElementById('APEX_ERROR_MESSAGE');
    return !!document.querySelector('.apex-page-item-error, .t-Alert--danger, .a-Notification--error')
      || !!(box && box.offsetParent !== null && box.textContent.trim());
  }

  // looks every 200 ms for up to a minute, from 400 ms on (the errors of the previous submit are cleared by then)
  function watchErrors(button, tries) {
    window.setTimeout(function () {
      if (!button || !button.classList.contains('ptl-busy')) {
        return;
      }
      if (errorShown()) {
        clearBusy();
      } else if (tries < 300) {
        watchErrors(button, tries + 1);
      }
    }, tries === 0 ? 400 : 200);
  }

  function initBusy() {
    document.addEventListener('click', function (event) {
      var button = event.target.closest('button.t-Button');
      pressed = button && !button.closest('.t-Header') ? button : null;
    }, true);
    if (window.apex && window.apex.jQuery) {
      window.apex.jQuery(window.apex.gPageContext$ || document).on('apexbeforepagesubmit', function () {
        if (pressed) {
          pressed.classList.add('ptl-busy');
          pressed.setAttribute('aria-busy', 'true');
        }
        // fix round 1 (TP1-13): the submit may end with an error on the same page, either from a check in the browser
        // or from the server without a reload (APEX shows the errors of an Ajax submit in place); the button comes
        // back as soon as an error shows. A submit that leaves the page needs nothing.
        watchErrors(pressed, 0);
      });
    }
    window.addEventListener('pageshow', clearBusy);
  }

  // ---------------------------------------------------------------- 5. initials
  function initAvatar() {
    var item = document.querySelector('.t-NavigationBar-item.has-username');
    var label = item ? item.querySelector('.t-Button-label') : null;
    if (!label || item.classList.contains('ptl-has-avatar')) {
      return;
    }
    var source = document.querySelector('[data-ptl-user-name]');
    var name = source ? source.getAttribute('data-ptl-user-name') : label.textContent;
    name = (name || '').trim();
    var words = name.split(/[\s._-]+/).filter(Boolean);
    if (!words.length) {
      return;
    }
    if (source) {
      label.textContent = name;
    }
    var badge = document.createElement('span');
    badge.className = 'ptl-avatar';
    badge.setAttribute('aria-hidden', 'true');
    badge.textContent = (words[0].charAt(0) + (words.length > 1 ? words[words.length - 1].charAt(0) : words[0].charAt(1) || '')).toUpperCase();
    label.parentNode.insertBefore(badge, label);
    item.classList.add('ptl-has-avatar');
  }

  // ---------------------------------------------------------------- 6. columns of numbers stand at the right
  function alignNumbers(from) {
    all('.a-IRR-table, .t-Report-report', from).forEach(function (table) {
      if (table.closest('.ptl-kpis')) {
        return;
      }
      var cells = {};
      all('td[headers]', table).forEach(function (td) {
        var key = td.getAttribute('headers').split(' ').pop();
        (cells[key] = cells[key] || []).push(td);
      });
      Object.keys(cells).forEach(function (key) {
        var head = document.getElementById(key);
        var name = head ? headText(head) : '';
        var texts = cells[key].map(function (td) { return td.textContent.trim(); }).filter(Boolean);
        // an identifier or a year is a name, not a quantity
        if (!head || !texts.length || /\b(id|code|no\.?|number|year|phone|pin)$/i.test(name)
            || !texts.every(function (t) { return /^-?[\d.,\s]+%?$/.test(t) && /\d/.test(t); })) {
          return;
        }
        head.classList.add('ptl-num');
        all('th', table.closest('.a-IRR, .t-Report') || table).forEach(function (th) {
          if (headText(th) === name) { th.classList.add('ptl-num'); }
        });
        cells[key].forEach(function (td) { td.classList.add('ptl-num'); });
      });
    });
  }

  function refresh(from) {
    alignNumbers(from);
    labelReports(from);
    nameButtons(from);
  }

  // ---------------------------------------------------------------- 6. access denied (fix round 1, TP1-17)
  // APEX's error page after a failed authorization has one button that goes back in the browser history, often to the
  // sign-in page. It becomes the primary button back to the portal home, in the same session (sessions are shared).
  var PORTAL_ALIAS = 'ptl-portal';   // alias of the core application PTL-PORTAL (product name, CLAUDE.md section 7)

  function portalUrl() {
    var match = window.location.pathname.match(/^(.*\/r\/[^/]+\/)[^/]+\//);
    var session = new URLSearchParams(window.location.search).get('session');
    if (!match) {
      return null;
    }
    return match[1] + PORTAL_ALIAS + '/home' + (session ? '?session=' + encodeURIComponent(session) : '');
  }

  function initAccessDenied() {
    var button = document.querySelector('.t-PageBody--login .t-Alert--wizard .a-Error-back');
    var url = button && portalUrl();
    if (!url) {
      return;
    }
    button.textContent = 'Back to my applications';
    button.classList.remove('w50p', 't-Button--large');
    button.classList.add('ptl-denied-back');
    button.addEventListener('click', function (event) {
      event.preventDefault();
      event.stopImmediatePropagation();
      window.location.href = url;
    }, true);
  }

  function init() {
    initAccessDenied();
    initDrawer();
    initAvatar();
    initBusy();
    refresh(document);
    if (window.apex && window.apex.jQuery) {
      window.apex.jQuery(document.body).on('apexafterrefresh', function (event) {
        refresh(event.target);
        clearBusy();
      });
    }
    // widgets that APEX builds after the page is ready
    window.setTimeout(function () { refresh(document); }, 600);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
}());

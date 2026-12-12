/* ==================================================================================================
   ptl-theme-switcher.js  (module-v1 STEP 4, D-147; Phase D: preview first, save on Apply, D-167 to D-169)
   The "Theme" entry of the user menu (any element with data-ptl-theme-open, or a link to #ptl-theme) opens a drawer
   with three tabs:
     TIPL themes   the themes of ptl_theme with their design profile and a strip of their colours
     APEX styles   the Universal Theme styles of this APEX instance (apex_application_theme_styles, D-167)
     My themes     the user's own themes (ptl_user_custom_theme, D-168) and the builder: four colours, a name, a live
                   preview and the contrast check of the Light and Dark variants
   and the mode (Light, Dark, System; an APEX style fixes the mode). Clicking a card only PREVIEWS the theme on the page
   behind, nothing is saved: a TIPL theme by the attributes data-ptl-theme / data-ptl-mode (the theme style sheet holds
   a block per theme and mode), a custom theme by its variables set through the CSSOM on <html>, an APEX style by its
   Universal Theme style sheet (the page's theme style links are switched off, the style's files are linked, and
   data-ptl-src="apex" switches the colour rules of ptl-ut.css off). Apply saves (PTL_THEME_SAVE); Cancel, Esc or the
   close button restore the look the page had when the drawer opened. When the application has fixed its theme (D-169)
   the drawer says so and has no Apply.
   No inline style attribute, no eval, no HTML strings: every node is built with the DOM API, CSP clean.
   ================================================================================================== */
(function () {
  'use strict';

  var MODES = [
    { code: 'LIGHT', label: 'Light', icon: 'fa-sun-o' },
    { code: 'DARK', label: 'Dark', icon: 'fa-moon-o' },
    { code: 'SYSTEM', label: 'System', icon: 'fa-desktop' }
  ];
  var TABS = [
    { source: 'PTL', label: 'TIPL themes' },
    { source: 'APEX', label: 'APEX styles' },
    { source: 'CUSTOM', label: 'My themes' }
  ];
  var CODE_RE = /^[A-Z][A-Z0-9_]{0,29}$/;
  var STYLE_RE = /^[A-Za-z0-9][A-Za-z0-9_-]{0,99}$/;
  var HEX_RE = /^#[0-9a-f]{6}$/;
  // the design profile attributes of a classic theme (custom themes and APEX styles have no design profile)
  var CLASSIC = { '--ptl-profile': 'CLASSIC', '--ptl-p-surface': 'SOLID', '--ptl-p-header': 'CLASSIC',
    '--ptl-p-nav': 'ATTACHED', '--ptl-p-shape': 'ROUNDED', '--ptl-p-dialog': 'CLASSIC', '--ptl-p-toast': 'CLASSIC' };
  var CUSTOM_FIELDS = [
    { key: 'header', label: 'Header' },
    { key: 'accent', label: 'Accent and links' },
    { key: 'button', label: 'Buttons' },
    { key: 'page', label: 'Page background' }
  ];
  var darkQuery = window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)') : null;
  var uid = 0;

  function root() {
    return document.documentElement;
  }

  function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) {
      node.className = cls;
    }
    if (text !== undefined && text !== null) {
      node.textContent = text;
    }
    return node;
  }

  function icon(name) {
    var i = el('span', 'fa ' + name);
    i.setAttribute('aria-hidden', 'true');
    return i;
  }

  function button(label, cls, iconName) {
    var b = el('button', 'ptl-tsw-btn ' + (cls || ''));
    b.type = 'button';
    if (iconName) {
      b.appendChild(icon(iconName));
    }
    b.appendChild(el('span', null, label));
    return b;
  }

  function effectiveMode(modeCode) {
    if (modeCode === 'SYSTEM') {
      return darkQuery && darkQuery.matches ? 'dark' : 'light';
    }
    return modeCode === 'DARK' ? 'dark' : 'light';
  }

  function syncProfile() {
    if (window.ptlThemeBoot && typeof window.ptlThemeBoot.syncProfile === 'function') {
      window.ptlThemeBoot.syncProfile();
    }
  }

  function pageMessage(text) {
    var box = document.getElementById('ptl-theme-status');
    if (!box) {
      box = el('div', 'ptl-theme-status');
      box.id = 'ptl-theme-status';
      box.setAttribute('role', 'alert');
      document.body.appendChild(box);
    }
    box.textContent = text;
    box.hidden = false;
  }

  function ajax(name, data) {
    return window.apex.server.process(name, data || {}, { dataType: 'json' });
  }

  // ------------------------------------------------------------------ the theme style sheets of the page (APEX styles)
  // The Universal Theme style of the page is linked as .../themes/theme_<n>/<version>/css/<Style>.min.css (Core.min.css
  // of the same folder is the base, never touched). The files of another style are resolved against that link.
  function StyleLinks() {
    var links = [];
    var base = null;
    Array.prototype.forEach.call(document.querySelectorAll('link[rel="stylesheet"]'), function (link) {
      var href = link.getAttribute('href') || '';
      var m = href.match(/^(.*\/themes\/theme_\d+\/[^/]+\/)css\/([^/?#]+)\.css(\?v=([^&#]*))?/);
      if (m && !/^Core(\.min)?$/.test(m[2])) {
        links.push(link);
        if (!base) {
          base = { theme: m[1], apex: m[1].replace(/themes\/theme_\d+\/[^/]+\/$/, ''), version: m[4] || '' };
        }
      }
    });
    this.links = links;
    this.base = base;
    this.added = [];
  }

  StyleLinks.prototype.resolve = function (files) {
    var base = this.base;
    if (!base || !Array.isArray(files)) {
      return null;
    }
    var out = [];
    files.forEach(function (file) {
      if (typeof file !== 'string') {
        return;
      }
      var url = file.split('#THEME_FILES#').join(base.theme).split('#APEX_FILES#').join(base.apex)
        .split('#MIN#').join('.min').split('#APEX_VERSION#').join(base.version);
      // only files of this APEX instance's theme or image folders, nothing with an unresolved substitution
      if (url.indexOf('#') < 0 && (url.indexOf(base.theme) === 0 || url.indexOf(base.apex) === 0)) {
        out.push(url);
      }
    });
    return out.length ? out : null;
  };

  // files null: the page's own style links; otherwise the page's links are switched off and these are linked
  StyleLinks.prototype.show = function (files) {
    this.added.forEach(function (link) { link.remove(); });
    this.added = [];
    this.links.forEach(function (link) { link.disabled = !!files; });
    if (files && this.links.length) {
      var after = this.links[this.links.length - 1];
      var self = this;
      files.forEach(function (href) {
        var link = document.createElement('link');
        link.rel = 'stylesheet';
        link.href = href;
        link.setAttribute('data-ptl-style-preview', '');
        after.parentNode.insertBefore(link, after.nextSibling);
        after = link;
        self.added.push(link);
      });
    }
  };

  // ------------------------------------------------------------------ the drawer
  function Drawer(data, trigger) {
    this.trigger = trigger;
    this.links = new StyleLinks();
    this.inline = [];
    this.saving = false;
    this.initial = {
      theme: root().getAttribute('data-ptl-theme'),
      mode: root().getAttribute('data-ptl-mode'),
      choice: root().getAttribute('data-ptl-mode-choice'),
      src: root().getAttribute('data-ptl-src')
    };
    this.setData(data);
    this.saved = { source: data.source || 'PTL', code: this.codeOf(data), mode: data.modeCode || 'LIGHT' };
    this.pending = { source: this.saved.source, code: this.saved.code, mode: this.saved.mode };
    this.build();
  }

  Drawer.prototype.codeOf = function (data) {
    if (data.source === 'APEX') {
      return data.styleCode;
    }
    return data.source === 'CUSTOM' ? data.customCode : data.themeCode;
  };

  Drawer.prototype.setData = function (data) {
    if (!Array.isArray(data.themes) || !Array.isArray(data.apexStyles) || !Array.isArray(data.customThemes)) {
      throw new Error('invalid theme data');
    }
    data.themes.forEach(function (t) {
      if (!CODE_RE.test(t.code) || typeof t.name !== 'string') {
        throw new Error('invalid theme data');
      }
    });
    data.apexStyles = data.apexStyles.filter(function (s) {
      return STYLE_RE.test(s.code) && typeof s.name === 'string';
    });
    data.customThemes = data.customThemes.filter(function (c) {
      return CODE_RE.test(c.code) && typeof c.name === 'string' && c.light && c.dark;
    });
    this.data = data;
    this.allowed = data.choiceAllowed !== 'N';
    // the APEX style the page was rendered with: the saved APEX style, else the application's own style
    var pageStyle = null;
    var baseStyle = null;
    data.apexStyles.forEach(function (s) {
      if (s.isBase) {
        baseStyle = s;
      }
    });
    if (this.initial.src === 'apex') {
      data.apexStyles.forEach(function (s) {
        if (s.code === data.styleCode) {
          pageStyle = s;
        }
      });
    }
    this.pageStyle = pageStyle || baseStyle;
    this.baseStyle = baseStyle;
  };

  Drawer.prototype.find = function (source, code) {
    var list = source === 'APEX' ? this.data.apexStyles : source === 'CUSTOM' ? this.data.customThemes : this.data.themes;
    for (var i = 0; i < list.length; i += 1) {
      if (list[i].code === code) {
        return list[i];
      }
    }
    return null;
  };

  // ------------------------------------------------------------------ preview (nothing is saved)
  Drawer.prototype.clearInline = function () {
    var style = root().style;
    this.inline.forEach(function (name) { style.removeProperty(name); });
    this.inline = [];
  };

  Drawer.prototype.setInline = function (vars) {
    var style = root().style;
    var self = this;
    Object.keys(vars).forEach(function (name) {
      var value = String(vars[name]);
      if (/^--ptl-[a-z0-9-]+$/.test(name) && /^(#[0-9a-f]{6}|transparent|[A-Z_]{1,30})$/.test(value)) {
        style.setProperty(name, value);
        self.inline.push(name);
      }
    });
  };

  Drawer.prototype.styleFiles = function (style) {
    if (!style || style === this.pageStyle) {
      return null;
    }
    return this.links.resolve(style.files);
  };

  Drawer.prototype.preview = function (choice, customVars) {
    var r = root();
    var mode = choice.mode;
    this.clearInline();
    if (choice.source === 'APEX') {
      var style = this.find('APEX', choice.code);
      if (!style) {
        return;
      }
      mode = style.mode === 'DARK' ? 'DARK' : 'LIGHT';
      this.links.show(this.styleFiles(style));
      r.setAttribute('data-ptl-src', 'apex');
      r.setAttribute('data-ptl-theme', 'APEX');
      this.setInline(CLASSIC);
    } else {
      this.links.show(this.styleFiles(this.baseStyle));
      r.removeAttribute('data-ptl-src');
      r.setAttribute('data-ptl-theme', choice.code);
      if (choice.source === 'CUSTOM') {
        var theme = customVars || this.find('CUSTOM', choice.code);
        if (theme) {
          this.setInline(effectiveMode(mode) === 'dark' ? theme.dark : theme.light);
        }
        this.setInline(CLASSIC);
      }
    }
    r.setAttribute('data-ptl-mode', effectiveMode(mode));
    r.setAttribute('data-ptl-mode-choice', mode);
    syncProfile();
    this.previewing = { choice: choice, customVars: customVars };
  };

  Drawer.prototype.restore = function () {
    var r = root();
    var i = this.initial;
    this.clearInline();
    this.links.show(null);
    [['data-ptl-theme', i.theme], ['data-ptl-mode', i.mode], ['data-ptl-mode-choice', i.choice],
      ['data-ptl-src', i.src]].forEach(function (pair) {
      if (pair[1] === null) {
        r.removeAttribute(pair[0]);
      } else {
        r.setAttribute(pair[0], pair[1]);
      }
    });
    syncProfile();
    this.previewing = null;
  };

  // the system colour scheme changed while the choice is SYSTEM
  Drawer.prototype.onSystemChange = function () {
    if (this.previewing && this.previewing.choice.mode === 'SYSTEM' && this.previewing.choice.source !== 'APEX') {
      this.preview(this.previewing.choice, this.previewing.customVars);
    }
  };

  // ------------------------------------------------------------------ building the drawer
  Drawer.prototype.build = function () {
    var self = this;
    var dialog = el('dialog', 'ptl-tsw ptl-theme-dialog');
    this.dialog = dialog;
    uid += 1;
    var id = 'ptl-tsw-' + uid;
    dialog.setAttribute('aria-labelledby', id + '-title');

    var head = el('div', 'ptl-tsw-head ptl-theme-head');
    var title = el('h2', 'ptl-tsw-title', 'Theme');
    title.id = id + '-title';
    head.appendChild(title);
    var close = el('button', 'ptl-tsw-close');
    close.type = 'button';
    close.setAttribute('aria-label', 'Close without applying');
    close.appendChild(icon('fa-times'));
    head.appendChild(close);
    dialog.appendChild(head);

    var body = el('div', 'ptl-tsw-body');
    dialog.appendChild(body);
    this.body = body;

    if (!this.allowed) {
      var fixed = el('p', 'ptl-tsw-note ptl-tsw-note--info');
      fixed.appendChild(icon('fa-lock'));
      fixed.appendChild(el('span', null, 'The App Admin has fixed the theme for this application.'));
      body.appendChild(fixed);
    } else {
      body.appendChild(el('p', 'ptl-tsw-hint', 'Pick a theme to preview it. Nothing changes until you apply it.'));
    }

    // mode
    var modes = el('fieldset', 'ptl-tsw-modes');
    modes.appendChild(el('legend', 'ptl-tsw-legend', 'Mode'));
    var modeRow = el('div', 'ptl-tsw-seg');
    MODES.forEach(function (m) {
      var label = el('label', 'ptl-tsw-seg-item');
      var input = el('input');
      input.type = 'radio';
      input.name = id + '-mode';
      input.value = m.code;
      label.appendChild(input);
      label.appendChild(icon(m.icon));
      label.appendChild(el('span', null, m.label));
      modeRow.appendChild(label);
    });
    modes.appendChild(modeRow);
    this.modeNote = el('p', 'ptl-tsw-small');
    modes.appendChild(this.modeNote);
    body.appendChild(modes);
    this.modes = modes;

    // tabs
    var tablist = el('div', 'ptl-tsw-tabs');
    tablist.setAttribute('role', 'tablist');
    tablist.setAttribute('aria-label', 'Kind of theme');
    this.tabs = [];
    this.panels = {};
    TABS.forEach(function (t) {
      var tab = el('button', 'ptl-tsw-tab', t.label);
      tab.type = 'button';
      tab.id = id + '-tab-' + t.source;
      tab.setAttribute('role', 'tab');
      tab.setAttribute('aria-controls', id + '-panel-' + t.source);
      tab.dataset.source = t.source;
      tablist.appendChild(tab);
      self.tabs.push(tab);
      var panel = el('div', 'ptl-tsw-panel');
      panel.id = id + '-panel-' + t.source;
      panel.setAttribute('role', 'tabpanel');
      panel.setAttribute('aria-labelledby', tab.id);
      self.panels[t.source] = panel;
    });
    body.appendChild(tablist);
    TABS.forEach(function (t) { body.appendChild(self.panels[t.source]); });
    this.id = id;

    // footer
    var foot = el('div', 'ptl-tsw-foot');
    this.status = el('p', 'ptl-tsw-status');
    this.status.setAttribute('role', 'status');
    this.status.setAttribute('aria-live', 'polite');
    var cancel = button('Cancel', 'ptl-tsw-btn--secondary');
    this.apply = button('Apply', 'ptl-tsw-btn--primary', 'fa-check');
    foot.appendChild(cancel);
    foot.appendChild(this.status);
    if (this.allowed) {
      foot.appendChild(this.apply);
    }
    dialog.appendChild(foot);

    this.fillPanels();
    this.selectTab(this.saved.source === 'APEX' || this.saved.source === 'CUSTOM' ? this.saved.source : 'PTL', false);
    this.syncControls();

    // events
    close.addEventListener('click', function () { self.cancel(); });
    cancel.addEventListener('click', function () { self.cancel(); });
    this.apply.addEventListener('click', function () { self.save(); });
    dialog.addEventListener('cancel', function (event) {
      event.preventDefault();
      self.cancel();
    });
    modes.addEventListener('change', function (event) {
      if (event.target.name === id + '-mode') {
        self.pending.mode = event.target.value;
        self.previewPending();
      }
    });
    tablist.addEventListener('click', function (event) {
      var tab = event.target.closest('[role="tab"]');
      if (tab) {
        self.selectTab(tab.dataset.source, true);
      }
    });
    tablist.addEventListener('keydown', function (event) {
      var index = self.tabs.indexOf(document.activeElement);
      var next = -1;
      if (event.key === 'ArrowRight') {
        next = (index + 1) % self.tabs.length;
      } else if (event.key === 'ArrowLeft') {
        next = (index - 1 + self.tabs.length) % self.tabs.length;
      } else if (event.key === 'Home') {
        next = 0;
      } else if (event.key === 'End') {
        next = self.tabs.length - 1;
      }
      if (next >= 0) {
        event.preventDefault();
        self.selectTab(self.tabs[next].dataset.source, true);
      }
    });
    this.systemHandler = function () { self.onSystemChange(); };
    if (darkQuery && typeof darkQuery.addEventListener === 'function') {
      darkQuery.addEventListener('change', this.systemHandler);
    }
    dialog.addEventListener('close', function () {
      if (darkQuery && typeof darkQuery.removeEventListener === 'function') {
        darkQuery.removeEventListener('change', self.systemHandler);
      }
      dialog.remove();
      if (self.trigger && document.contains(self.trigger)) {
        self.trigger.focus();
      }
    }, { once: true });

    document.body.appendChild(dialog);
    dialog.showModal();
    var checked = dialog.querySelector('.ptl-tsw-panel:not([hidden]) input[type="radio"]:checked')
      || dialog.querySelector('.ptl-tsw-tab[aria-selected="true"]');
    if (checked) {
      checked.focus();
    }
  };

  Drawer.prototype.selectTab = function (source, focus) {
    var self = this;
    this.tabs.forEach(function (tab) {
      var on = tab.dataset.source === source;
      tab.setAttribute('aria-selected', on ? 'true' : 'false');
      tab.tabIndex = on ? 0 : -1;
      self.panels[tab.dataset.source].hidden = !on;
      if (on && focus) {
        tab.focus();
      }
    });
  };

  // the mode radios follow the pending choice; an APEX style fixes the mode
  Drawer.prototype.syncControls = function () {
    var self = this;
    var fixedMode = null;
    if (this.pending.source === 'APEX') {
      var style = this.find('APEX', this.pending.code);
      fixedMode = style && style.mode === 'DARK' ? 'DARK' : 'LIGHT';
    }
    Array.prototype.forEach.call(this.modes.querySelectorAll('input'), function (input) {
      input.checked = input.value === (fixedMode || self.pending.mode);
      input.disabled = !self.allowed || fixedMode !== null;
    });
    this.modeNote.textContent = fixedMode === 'DARK' ? 'This APEX style is dark only.'
      : fixedMode ? 'This APEX style has one look; the mode is set by the style.' : '';
    Array.prototype.forEach.call(this.dialog.querySelectorAll('input[name="' + this.id + '-pick"]'), function (input) {
      input.checked = input.value === self.pending.source + ':' + self.pending.code;
    });
    var changed = this.pending.source !== this.saved.source || this.pending.code !== this.saved.code
      || (fixedMode === null && this.pending.mode !== this.saved.mode);
    this.apply.disabled = !changed || this.saving;
  };

  Drawer.prototype.previewPending = function () {
    this.preview(this.pending);
    this.syncControls();
  };

  Drawer.prototype.pick = function (source, code) {
    this.pending.source = source;
    this.pending.code = code;
    this.status.textContent = '';
    this.status.classList.remove('is-error');
    this.previewPending();
  };

  // one card: a radio (the choice), the colour strip, the name, a small line, and "Current" for the saved theme
  Drawer.prototype.card = function (source, code, name, small, strip, stripClass) {
    var self = this;
    var label = el('label', 'ptl-tsw-card');
    var input = el('input');
    input.type = 'radio';
    input.name = this.id + '-pick';
    input.value = source + ':' + code;
    input.disabled = !this.allowed;
    label.appendChild(input);
    var bar = el('span', 'ptl-tsw-strip' + (stripClass ? ' ' + stripClass : ''));
    bar.setAttribute('aria-hidden', 'true');
    (strip || [null, null, null, null]).forEach(function (colour) {
      var part = el('span', 'ptl-tsw-strip-part');
      if (colour && HEX_RE.test(colour)) {
        part.style.backgroundColor = colour;
      }
      bar.appendChild(part);
    });
    label.appendChild(bar);
    var text = el('span', 'ptl-tsw-card-text');
    text.appendChild(el('span', 'ptl-tsw-card-name', name));
    if (small) {
      text.appendChild(el('span', 'ptl-tsw-card-small', small));
    }
    label.appendChild(text);
    if (source === this.saved.source && code === this.saved.code) {
      label.appendChild(el('span', 'ptl-tsw-current', 'Current'));
    }
    input.addEventListener('change', function () {
      if (input.checked) {
        self.pick(source, code);
      }
    });
    return label;
  };

  Drawer.prototype.grid = function (legend) {
    var set = el('fieldset', 'ptl-tsw-grid');
    set.appendChild(el('legend', 'ptl-tsw-sr', legend));
    return set;
  };

  Drawer.prototype.fillPanels = function () {
    var self = this;
    // TIPL themes
    var ptl = this.panels.PTL;
    ptl.textContent = '';
    var g1 = this.grid('TIPL themes');
    this.data.themes.forEach(function (t) {
      g1.appendChild(self.card('PTL', t.code, t.name, t.profile, t.strip));
    });
    ptl.appendChild(g1);
    // APEX styles
    var apexPanel = this.panels.APEX;
    apexPanel.textContent = '';
    if (!this.data.apexStyles.length || !this.links.base) {
      apexPanel.appendChild(el('p', 'ptl-tsw-empty', 'This application has no APEX theme styles to choose from.'));
    } else {
      apexPanel.appendChild(el('p', 'ptl-tsw-small',
        'The Universal Theme styles of this APEX instance. A style has its own colours and sets the mode.'));
      var g2 = this.grid('APEX styles');
      this.data.apexStyles.forEach(function (s) {
        g2.appendChild(self.card('APEX', s.code, s.name, s.mode === 'DARK' ? 'Dark only' : 'Light',
          null, s.mode === 'DARK' ? 'ptl-tsw-strip--dark' : 'ptl-tsw-strip--light'));
      });
      apexPanel.appendChild(g2);
    }
    this.fillCustom();
  };

  // ------------------------------------------------------------------ My themes (list and builder)
  Drawer.prototype.fillCustom = function () {
    var self = this;
    var panel = this.panels.CUSTOM;
    panel.textContent = '';
    var max = Number(this.data.customMax) || 10;
    var list = this.data.customThemes;
    var top = el('div', 'ptl-tsw-row');
    top.appendChild(el('span', 'ptl-tsw-small', list.length + ' of ' + max + ' themes'));
    var add = button('New theme', 'ptl-tsw-btn--secondary', 'fa-plus');
    add.disabled = list.length >= max;
    add.addEventListener('click', function () { self.openBuilder(null); });
    top.appendChild(add);
    panel.appendChild(top);
    if (list.length >= max) {
      panel.appendChild(el('p', 'ptl-tsw-small', 'You have the largest number of themes. Delete one to make another.'));
    }
    if (!list.length) {
      panel.appendChild(el('p', 'ptl-tsw-empty', 'Make a theme from four colours: header, accent, buttons and page.'));
      return;
    }
    var g = this.grid('My themes');
    list.forEach(function (c) {
      var wrap = el('div', 'ptl-tsw-card-wrap');
      wrap.appendChild(self.card('CUSTOM', c.code, c.name, 'Light and Dark', [c.header, c.accent, c.button, c.page]));
      var actions = el('div', 'ptl-tsw-card-actions');
      var edit = button('Edit', 'ptl-tsw-btn--link', 'fa-pencil');
      edit.setAttribute('aria-label', 'Edit ' + c.name);
      edit.addEventListener('click', function () { self.openBuilder(c); });
      var del = button('Delete', 'ptl-tsw-btn--link ptl-tsw-btn--danger', 'fa-trash-o');
      del.setAttribute('aria-label', 'Delete ' + c.name);
      del.addEventListener('click', function () { self.deleteCustom(c); });
      actions.appendChild(edit);
      actions.appendChild(del);
      wrap.appendChild(actions);
      g.appendChild(wrap);
    });
    panel.appendChild(g);
    this.syncControls();
  };

  Drawer.prototype.openBuilder = function (theme) {
    var self = this;
    var panel = this.panels.CUSTOM;
    panel.textContent = '';
    var start = theme || this.find('CUSTOM', this.saved.code) || {
      header: this.cssHex('--ptl-hd'), accent: this.cssHex('--ptl-acc'), button: this.cssHex('--ptl-btn'),
      page: this.cssHex('--ptl-bg')
    };
    var values = { header: start.header, accent: start.accent, button: start.button, page: start.page };
    var form = el('div', 'ptl-tsw-builder');
    form.appendChild(el('h3', 'ptl-tsw-subtitle', theme ? 'Edit theme' : 'New theme'));
    var nameId = this.id + '-name';
    var nameLabel = el('label', 'ptl-tsw-label', 'Name');
    nameLabel.htmlFor = nameId;
    var name = el('input', 'ptl-tsw-input');
    name.id = nameId;
    name.type = 'text';
    name.maxLength = 60;
    name.required = true;
    name.autocomplete = 'off';
    name.value = theme ? theme.name : '';
    form.appendChild(nameLabel);
    form.appendChild(name);
    var inputs = {};
    CUSTOM_FIELDS.forEach(function (f) {
      var row = el('div', 'ptl-tsw-colour');
      var pickId = self.id + '-' + f.key;
      var label = el('label', 'ptl-tsw-label', f.label);
      label.htmlFor = pickId + '-hex';
      var pick = el('input', 'ptl-tsw-picker');
      pick.type = 'color';
      pick.id = pickId;
      if (HEX_RE.test(values[f.key])) {
        pick.value = values[f.key];
      } else {
        values[f.key] = pick.value;
      }
      pick.setAttribute('aria-label', f.label + ' colour picker');
      var hex = el('input', 'ptl-tsw-input ptl-tsw-hex');
      hex.type = 'text';
      hex.id = pickId + '-hex';
      hex.maxLength = 7;
      hex.spellcheck = false;
      hex.autocomplete = 'off';
      hex.value = pick.value;
      pick.addEventListener('input', function () {
        hex.value = pick.value;
        values[f.key] = pick.value;
        schedule();
      });
      hex.addEventListener('input', function () {
        var v = hex.value.trim().toLowerCase();
        if (/^[0-9a-f]{6}$/.test(v)) {
          v = '#' + v;
        }
        hex.classList.toggle('is-invalid', !HEX_RE.test(v));
        if (HEX_RE.test(v)) {
          pick.value = v;
          values[f.key] = v;
          schedule();
        }
      });
      row.appendChild(label);
      var controls = el('div', 'ptl-tsw-colour-controls');
      controls.appendChild(pick);
      controls.appendChild(hex);
      row.appendChild(controls);
      form.appendChild(row);
      inputs[f.key] = hex;
    });
    form.appendChild(el('h4', 'ptl-tsw-legend', 'Contrast (4.5:1 needed)'));
    var checks = el('ul', 'ptl-tsw-checks');
    checks.setAttribute('aria-live', 'polite');
    form.appendChild(checks);
    var message = el('p', 'ptl-tsw-small');
    message.setAttribute('role', 'status');
    form.appendChild(message);
    var bar = el('div', 'ptl-tsw-row ptl-tsw-row--end');
    var back = button('Back', 'ptl-tsw-btn--secondary');
    var saveTheme = button('Save theme', 'ptl-tsw-btn--primary', 'fa-save');
    bar.appendChild(back);
    bar.appendChild(saveTheme);
    form.appendChild(bar);
    panel.appendChild(form);
    name.focus();

    var timer = null;
    var previewVars = null;
    var request = 0;
    function schedule() {
      window.clearTimeout(timer);
      timer = window.setTimeout(refresh, 250);
    }
    function refresh() {
      request += 1;
      var mine = request;
      ajax('PTL_THEME_CUSTOM', { x01: 'PREVIEW', x04: values.header, x05: values.accent, x06: values.button,
        x07: values.page }).done(function (reply) {
        if (mine !== request || !reply) {
          return;
        }
        if (reply.ok !== true) {
          message.textContent = reply.message || '';
          return;
        }
        message.textContent = '';
        previewVars = { light: reply.light, dark: reply.dark };
        self.pending = { source: 'CUSTOM', code: theme ? theme.code : 'MY_NEW', mode: self.pending.mode };
        self.preview(self.pending, previewVars);
        self.syncControls();
        self.apply.disabled = true;
        checks.textContent = '';
        (reply.checks || []).forEach(function (c) {
          var li = el('li', 'ptl-tsw-check ' + (c.ok ? 'is-ok' : 'is-warn'));
          li.appendChild(icon(c.ok ? 'fa-check-circle' : 'fa-warning'));
          li.appendChild(el('span', null, c.label + ': ' + Number(c.ratio).toFixed(2) + ':1'
            + (c.ok ? '' : ' - too low, choose a lighter or darker colour')));
          checks.appendChild(li);
        });
      });
    }
    back.addEventListener('click', function () {
      self.pending = { source: self.saved.source, code: self.saved.code, mode: self.pending.mode };
      self.fillCustom();
      self.previewPending();
    });
    saveTheme.addEventListener('click', function () {
      if (!name.value.trim()) {
        message.textContent = 'Give the theme a name.';
        name.focus();
        return;
      }
      saveTheme.disabled = true;
      ajax('PTL_THEME_CUSTOM', { x01: 'SAVE', x02: theme ? theme.code : '', x03: name.value.trim(),
        x04: values.header, x05: values.accent, x06: values.button, x07: values.page }).done(function (reply) {
        if (!reply || reply.ok !== true) {
          message.textContent = (reply && reply.message) || 'The theme was not saved. Try again.';
          saveTheme.disabled = false;
          return;
        }
        self.reload('CUSTOM', reply.code, 'Theme saved. Apply it to use it.');
      }).fail(function () {
        message.textContent = 'The theme was not saved. Try again.';
        saveTheme.disabled = false;
      });
    });
    refresh();
  };

  // the colour of a theme variable as the page shows it now (#rrggbb), for a new theme's first values
  Drawer.prototype.cssHex = function (name) {
    var styles = window.getComputedStyle(root());
    var value = styles.getPropertyValue(name).trim().toLowerCase();
    return HEX_RE.test(value) ? value : styles.getPropertyValue('--ptl-ink').trim().toLowerCase();
  };

  Drawer.prototype.deleteCustom = function (theme) {
    var self = this;
    var go = function () {
      ajax('PTL_THEME_CUSTOM', { x01: 'DELETE', x02: theme.code }).done(function (reply) {
        if (!reply || reply.ok !== true) {
          self.setStatus((reply && reply.message) || 'The theme was not deleted. Try again.', true);
          return;
        }
        if (self.pending.source === 'CUSTOM' && self.pending.code === theme.code) {
          self.pending = { source: self.saved.source, code: self.saved.code, mode: self.pending.mode };
        }
        self.reload(null, null, 'Theme deleted.');
      }).fail(function () {
        self.setStatus('The theme was not deleted. Try again.', true);
      });
    };
    if (window.apex.message && typeof window.apex.message.confirm === 'function') {
      window.apex.message.confirm('Delete the theme "' + theme.name + '"?', function (ok) {
        if (ok) {
          go();
        }
      }, { title: 'Delete theme', style: 'danger', confirmLabel: 'Delete', cancelLabel: 'Cancel' });
    } else {
      go();
    }
  };

  // after a custom theme was saved or deleted: new data, the saved choice may have changed (a deleted theme)
  Drawer.prototype.reload = function (pickSource, pickCode, text) {
    var self = this;
    ajax('PTL_THEME_DATA').done(function (data) {
      try {
        self.setData(data);
      } catch (e) {
        self.setStatus('Theme settings could not be loaded. Try again.', true);
        return;
      }
      self.saved = { source: data.source || 'PTL', code: self.codeOf(data), mode: data.modeCode || 'LIGHT' };
      if (pickSource) {
        self.pending = { source: pickSource, code: pickCode, mode: self.pending.mode };
      } else if (!self.find(self.pending.source, self.pending.code)) {
        self.pending = { source: self.saved.source, code: self.saved.code, mode: self.pending.mode };
      }
      self.fillPanels();
      self.previewPending();
      self.setStatus(text, false);
    }).fail(function () {
      self.setStatus('Theme settings could not be loaded. Try again.', true);
    });
  };

  Drawer.prototype.setStatus = function (text, isError) {
    this.status.textContent = text || '';
    this.status.classList.toggle('is-error', !!isError);
  };

  // ------------------------------------------------------------------ Apply and Cancel
  Drawer.prototype.save = function () {
    var self = this;
    var choice = this.pending;
    var mode = choice.mode;
    if (choice.source === 'APEX') {
      var style = this.find('APEX', choice.code);
      mode = style && style.mode === 'DARK' ? 'DARK' : 'LIGHT';
    }
    this.saving = true;
    this.apply.disabled = true;
    this.setStatus('Saving...', false);
    ajax('PTL_THEME_SAVE', { x01: choice.code, x02: mode, x03: choice.source }).done(function (reply) {
      self.saving = false;
      if (reply && reply.saved === true) {
        // the preview is what was saved: keep it, the next page is rendered with it (APEX style: by the server)
        self.dialog.close();
      } else {
        self.setStatus('Your choice was not saved. Try again.', true);
        self.syncControls();
      }
    }).fail(function (jqXHR) {
      self.saving = false;
      var text = jqXHR && jqXHR.responseJSON && jqXHR.responseJSON.error;
      self.setStatus(text && /fixed the theme/.test(text) ? 'The App Admin has fixed the theme for this application.'
        : 'Your choice was not saved. Try again.', true);
      self.syncControls();
    });
  };

  Drawer.prototype.cancel = function () {
    this.restore();
    this.dialog.close();
  };

  // ------------------------------------------------------------------ opening
  var open = function (trigger) {
    if (!window.apex || !window.apex.server || typeof HTMLDialogElement !== 'function') {
      pageMessage('Theme settings are not available in this browser. Reload the page and try again.');
      return;
    }
    if (document.querySelector('dialog.ptl-tsw')) {
      return;
    }
    ajax('PTL_THEME_DATA').done(function (data) {
      if (!data || data.enabled !== 'Y') {
        pageMessage('Theme settings are switched off.');
        return;
      }
      try {
        new Drawer(data, trigger);
      } catch (e) {
        pageMessage('Theme settings could not be loaded. Contact your administrator.');
      }
    }).fail(function () {
      pageMessage('Theme settings could not be loaded. Try again.');
    });
  };

  // The portal's own user menu has a button with data-ptl-theme-open. The navigation bar menu of the applications
  // (an APEX list) cannot carry a data attribute: its "Theme" entry links to #ptl-theme, which opens the drawer on click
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

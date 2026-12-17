/* ptl-access.js - Admin Console pages of Phase C (D-166), Fix C-1. No inline code: loaded as a static file by the
   pages User app access (P73), Users of my app (P75) and Register application (P32) only.
   1. User app access: picking a user loads the access of that user with the Ajax callback LOAD_USER_ACCESS (no page
      reload): summary row (initials, name, user name, e-mail, status badge, application count, a warning for an
      inactive or locked user), the two Comboboxes with count badges, and the read-only role applications. Changing to
      another user with unsaved changes asks first (in-page dialog); Cancel there puts the previous user back.
   2. Users of my app: the e-mail of the Add user form is looked up with the Ajax callback FIND_USER (no page reload):
      a known e-mail shows "Found: <name> - access will be linked", a new one shows Full name, Temporary password and
      Generate.
   3. Register application (Phase 4, D-170 to D-172): live preview of App ID, schema name and alias (PREVIEW), and
      the same e-mail lookup for the App Admin. */
(function () {
   'use strict';

   // ---------------------------------------------------------------- 1 User app access (P73)
   // UI fix 1: summary row of the user, count badges and Select all / Clear in the section headers, the role
   // applications as a collapsible read-only list, Cancel (back to the saved values) and Save access (enabled only when
   // something changed, with an "Unsaved changes" label).
   var P73 = {
      user: 'P73_USER_NAME', userApps: 'P73_USER_APPS', adminApps: 'P73_ADMIN_APPS',
      summary: 'ptl-uaa-summary', roles: 'ptl-uaa-roles', access: 'ptl-uaa-access', hint: 'ptl-uaa-hint',
      secUser: 'ptl-uaa-sec-user', secAdmin: 'ptl-uaa-sec-admin', save: 'ptl-uaa-save', cancel: 'ptl-uaa-cancel'
   };
   var BADGE = { ACTIVE: 'Active', INACTIVE: 'Inactive', LOCKED: 'Locked', NO_PASSWORD: 'No password' };
   var state = { user: null, label: null, snapshot: null, data: null };

   function list(v) {
      if (Array.isArray(v)) { return v.filter(Boolean); }
      return v ? String(v).split(':').filter(Boolean) : [];
   }

   function key(v) { return list(v).slice().sort().join(':'); }

   function current() {
      return key(apex.item(P73.userApps).getValue()) + '|' + key(apex.item(P73.adminApps).getValue());
   }

   function show(id, on) {
      var el = document.getElementById(id);
      if (el) { el.classList.toggle('u-hidden', !on); }
   }

   function el(tag, cls, text) {
      var e = document.createElement(tag);
      if (cls) { e.className = cls; }
      if (text !== undefined && text !== null) { e.textContent = text; }
      return e;
   }

   function body(id) {
      var region = document.getElementById(id);
      return region && (region.querySelector('.t-Region-body') || region);
   }

   function badge(code, text) {
      return el('span', 'ptl-badge ptl-badge--' + String(code || '').toUpperCase(), text);
   }

   function initials(name) {
      return String(name || '?').trim().split(/\s+/).slice(0, 2).map(function (w) { return w.charAt(0); }).join('')
         .toUpperCase();
   }

   function summary(d) {
      var box = document.getElementById(P73.summary);
      if (!box) { return; }
      box.textContent = '';
      var row = el('div', 'ptl-usum');
      row.appendChild(el('span', 'ptl-usum-avatar', initials(d.fullName)));
      var who = el('div', 'ptl-usum-who');
      who.appendChild(el('span', 'ptl-usum-name', d.fullName));
      var meta = el('span', 'ptl-usum-meta', d.user + (d.email ? ' · ' + d.email : ''));
      who.appendChild(meta);
      row.appendChild(who);
      var tags = el('div', 'ptl-usum-tags');
      tags.appendChild(badge(d.statusCode, BADGE[d.statusCode] || d.status));
      var n = Number(d.appCount || 0);
      tags.appendChild(el('span', 'ptl-usum-count', n + (n === 1 ? ' application' : ' applications')));
      row.appendChild(tags);
      box.appendChild(row);
      if (d.statusCode === 'INACTIVE' || d.statusCode === 'LOCKED') {
         var alert = el('div', 'ptl-note ptl-note--warning');
         alert.setAttribute('role', 'status');
         alert.appendChild(el('span', 'ptl-note-icon fa fa-exclamation-triangle'));
         alert.appendChild(el('span', null, 'This user is ' + (d.statusCode === 'LOCKED' ? 'locked' : 'inactive')
            + ' - the access will apply when the user is active again.'));
         box.appendChild(alert);
      }
      box.classList.remove('u-hidden');
   }

   // a count badge after the title of a section
   function count(sectionId, n, word) {
      var region = document.getElementById(sectionId);
      var title = region && region.querySelector('.t-Region-title');
      if (!title) { return; }
      var b = title.querySelector('.ptl-count');
      if (!b) { b = el('span', 'ptl-count'); title.appendChild(b); }
      b.textContent = n + ' ' + (word || 'selected');
   }

   function roles(names) {
      var box = body(P73.roles);
      if (!box) { return; }
      box.textContent = '';
      var sorted = (names || []).slice().sort(function (a, b) { return a.localeCompare(b); });
      count(P73.roles, sorted.length, sorted.length === 1 ? 'application' : 'applications');
      if (!sorted.length) {
         box.appendChild(el('p', 'ptl-muted', 'None. This user has no applications through roles.'));
         return;
      }
      var det = el('details', 'ptl-roles');
      det.appendChild(el('summary', null, 'Show the ' + sorted.length + ' applications'));
      var ul = el('ul', 'ptl-chips');
      sorted.forEach(function (n) {
         var li = el('li', 'ptl-chip ptl-chip--locked');
         li.title = n;
         li.appendChild(el('span', 'fa fa-lock', null)).setAttribute('aria-hidden', 'true');
         li.appendChild(el('span', 'ptl-chip-label', n));
         ul.appendChild(li);
      });
      det.appendChild(ul);
      box.appendChild(det);
      box.appendChild(el('p', 'ptl-muted', 'Change these in Roles (legacy).'));
   }

   // counts, Save enabled only when changed, "Unsaved changes" label
   function refresh() {
      count(P73.secUser, list(apex.item(P73.userApps).getValue()).length);
      count(P73.secAdmin, list(apex.item(P73.adminApps).getValue()).length);
      var changed = state.snapshot !== null && current() !== state.snapshot;
      var save = document.getElementById(P73.save);
      if (save) {
         save.disabled = !changed;
         var lbl = document.getElementById('ptl-uaa-unsaved');
         if (!lbl) {
            lbl = el('span', 'ptl-unsaved', 'Unsaved changes');
            lbl.id = 'ptl-uaa-unsaved';
            lbl.setAttribute('aria-live', 'polite');
            save.parentNode.insertBefore(lbl, save);
         }
         lbl.classList.toggle('u-hidden', !changed);
      }
   }

   function setLists(userApps, adminApps) {
      apex.item(P73.userApps).setValue(list(userApps), null, true);
      apex.item(P73.adminApps).setValue(list(adminApps), null, true);
      refresh();
   }

   function apply(data) {
      if (!data || !data.user) {
         state.user = null;
         state.snapshot = null;
         state.data = null;
         show(P73.summary, false);
         show(P73.access, false);
         show(P73.hint, true);
         return;
      }
      state.data = data;
      state.user = data.user;
      state.label = data.label;
      summary(data);
      roles(data.roleApps || []);
      show(P73.hint, false);
      show(P73.access, true);
      state.snapshot = null;
      setLists(data.userApps, data.adminApps);
      state.snapshot = current();
      refresh();
   }

   function load(user) {
      if (!user) { apply(null); return; }
      apex.server.process('LOAD_USER_ACCESS', { x01: user }, { dataType: 'json' })
         .done(apply)
         .fail(function (jq) {
            var msg = (jq && jq.responseJSON && jq.responseJSON.error) || 'The access of this user could not be loaded.';
            apex.message.clearErrors();
            apex.message.showErrors([{ type: 'error', location: 'page', message: msg, unsafe: false }]);
         });
   }

   function onUserChange() {
      var next = apex.item(P73.user).getValue();
      if (next === state.user) { return; }
      if (state.user && state.snapshot !== null && current() !== state.snapshot) {
         apex.message.confirm('Unsaved changes will be lost. Continue?', function (ok) {
            if (ok) {
               load(next);
            } else {
               apex.item(P73.user).setValue(state.user, state.label, true);
            }
         });
         return;
      }
      load(next);
   }

   function onClick(ev) {
      var b = ev.target && ev.target.closest ? ev.target.closest('button') : null;
      if (!b || !state.data) { return; }
      var all = list(state.data.allApps);
      if (b.id === 'ptl-uaa-all-user') { apex.item(P73.userApps).setValue(all, null, true); }
      else if (b.id === 'ptl-uaa-clear-user') { apex.item(P73.userApps).setValue([], null, true); }
      else if (b.id === 'ptl-uaa-all-admin') { apex.item(P73.adminApps).setValue(all, null, true); }
      else if (b.id === 'ptl-uaa-clear-admin') { apex.item(P73.adminApps).setValue([], null, true); }
      else if (b.id === P73.cancel) { setLists(state.data.userApps, state.data.adminApps); }
      else if (b.id === P73.save) { ev.preventDefault(); saveAccess(); return; }
      else { return; }
      ev.preventDefault();
      refresh();
   }

   // Phase D (D0, D-166): saving may leave an application without an App Admin. The Module Admin may still do it,
   // but is warned first and names the applications; "Save anyway" submits, Cancel keeps the page as it is.
   function submitSave() {
      state.snapshot = current();
      apex.page.submit({ request: 'SAVE', showWait: true });
   }

   function saveAccess() {
      var admins = list(apex.item(P73.adminApps).getValue()).join(':');
      apex.server.process('CHECK_NO_ADMIN', { x01: state.user, x02: admins }, { dataType: 'json' })
         .done(function (apps) {
            if (!Array.isArray(apps) || !apps.length) {
               submitSave();
               return;
            }
            apex.message.confirm('After saving, these applications will have no App Admin: ' + apps.join(', ')
               + '. Only the Module Admin can then manage their users.', function (ok) {
               if (ok) {
                  submitSave();
               }
            }, { title: 'Applications without an App Admin', style: 'warning', confirmLabel: 'Save anyway',
                 cancelLabel: 'Cancel' });
         })
         .fail(function (jq) {
            var msg = (jq && jq.responseJSON && jq.responseJSON.error) || 'The access could not be checked. Try again.';
            apex.message.clearErrors();
            apex.message.showErrors([{ type: 'error', location: 'page', message: msg, unsafe: false }]);
         });
   }

   function initP73() {
      if (!document.getElementById(P73.user)) { return; }
      apex.jQuery('#' + P73.user).on('change', onUserChange);
      apex.jQuery('#' + P73.userApps + ', #' + P73.adminApps).on('change', refresh);
      document.addEventListener('click', onClick);
      load(apex.item(P73.user).getValue());
   }

   // ---------------------------------------------------------------- 2 Users of my app (P75), App Admin of P32
   // The e-mail lookup of a user form; Phase 4: the same lookup serves the App Admin card of Register application.
   function emailLookup(cfg) {
      function newUserFields(on) {
         apex.item(cfg.name)[on ? 'show' : 'hide']();
         apex.item(cfg.password)[on ? 'show' : 'hide']();
         show(cfg.generate, on);
      }

      function foundField(name) {
         if (name) {
            apex.item(cfg.found).setValue('Found: ' + name + ' - access will be linked', null, true);
            apex.item(cfg.found).show();
         } else {
            apex.item(cfg.found).setValue('', null, true);
            apex.item(cfg.found).hide();
         }
      }

      function lookup() {
         var email = (apex.item(cfg.email).getValue() || '').trim();
         if (!email) {
            foundField(null);
            newUserFields(false);
            return;
         }
         apex.server.process('FIND_USER', { x01: email }, { dataType: 'json' })
            .done(function (data) {
               var name = data && data.name;
               foundField(name);
               newUserFields(!name);
            })
            .fail(function () {
               foundField(null);
               newUserFields(true);
            });
      }

      if (!document.getElementById(cfg.email)) { return; }
      apex.jQuery('#' + cfg.email).on('change', lookup);
      lookup();
   }

   function initP75() {
      emailLookup({
         email: 'P75_EMAIL', found: 'P75_FOUND', name: 'P75_FULL_NAME', password: 'P75_TEMP_PASSWORD',
         generate: 'ptl-generate'
      });
   }

   // ---------------------------------------------------------------- 3 Register application (P32, Phase 4)
   // The Technical card is a live preview (Ajax callback PREVIEW, no page reload): App ID, schema name and APEX alias
   // follow the name and the short code as they are typed, or come from the linked APEX application.
   var P32 = {
      name: 'P32_APP_NAME', code: 'P32_APP_CODE', mode: 'P32_APEX_MODE', link: 'P32_LINK_ALIAS',
      appId: 'P32_TECH_APP_ID', schema: 'P32_TECH_SCHEMA', alias: 'P32_TECH_ALIAS', message: 'P32_CODE_MESSAGE'
   };
   var previewTimer = null;

   function setDisplay(id, value) {
      apex.item(id).setValue(value === null || value === undefined || value === '' ? '-' : String(value), null, true);
   }

   function preview() {
      var mode = apex.item(P32.mode).getValue() || 'CREATE';
      apex.item(P32.link)[mode === 'LINK' ? 'show' : 'hide']();
      apex.server.process('PREVIEW', {
         x01: apex.item(P32.name).getValue(), x02: apex.item(P32.code).getValue(),
         x03: mode, x04: mode === 'LINK' ? apex.item(P32.link).getValue() : ''
      }, { dataType: 'json' })
         .done(function (data) {
            setDisplay(P32.appId, data.appId);
            setDisplay(P32.schema, data.schema);
            setDisplay(P32.alias, data.alias);
            apex.item(P32.message).setValue(data.codeMessage || '', null, true);
            apex.item(P32.message)[data.codeMessage ? 'show' : 'hide']();
         })
         .fail(function () {
            setDisplay(P32.appId, null);
            setDisplay(P32.schema, null);
            setDisplay(P32.alias, null);
         });
   }

   function schedulePreview() {
      window.clearTimeout(previewTimer);
      // the delay is the environment value REGISTER_PREVIEW_DELAY_MS, rendered by render_register_progress
      var marker = document.querySelector('[data-ptl-preview-delay-ms]');
      var delay = marker ? parseInt(marker.getAttribute('data-ptl-preview-delay-ms'), 10) : 0;
      previewTimer = window.setTimeout(preview, delay || 0);
   }

   function upperCode() {
      var input = document.getElementById(P32.code);
      var start = input.selectionStart;
      var value = input.value.toUpperCase();
      if (value !== input.value) {
         input.value = value;
         input.setSelectionRange(start, start);
      }
      schedulePreview();
   }

   function initP32() {
      if (!document.getElementById(P32.name)) { return; }
      apex.jQuery('#' + P32.name).on('input', schedulePreview);
      apex.jQuery('#' + P32.code).on('input', upperCode);
      apex.jQuery('#' + P32.mode + ', #' + P32.link).on('change', preview);
      emailLookup({
         email: 'P32_ADMIN_EMAIL', found: 'P32_ADMIN_FOUND', name: 'P32_ADMIN_FULL_NAME',
         password: 'P32_ADMIN_PASSWORD', generate: 'ptl-generate'
      });
      preview();
   }

   function init() {
      if (!window.apex || !apex.item) { return; }
      initP73();
      initP75();
      initP32();
   }

   // apexreadyend: after APEX has initialised the page items (Combobox, Popup LOV)
   if (window.apex && apex.jQuery) {
      apex.jQuery(document).one('apexreadyend', init);
   }
})();

/* ptl-access.js - Admin Console pages of Phase C (D-166), Fix C-1. No inline code: loaded as a static file by the
   pages User app access (P73) and Users of my app (P75) only.
   1. User app access: picking a user loads the access of that user with the Ajax callback LOAD_USER_ACCESS (no page
      reload): status, the two Comboboxes (App User, App Admin) and the read-only chips of the role applications. The
      access region is shown once a user is chosen. Changing to another user with unsaved changes asks first (in-page
      dialog); Cancel puts the previous user back.
   2. Users of my app: the e-mail of the Add user form is looked up with the Ajax callback FIND_USER (no page reload):
      a known e-mail shows "Found: <name> - access will be linked", a new one shows Full name, Temporary password and
      Generate. */
(function () {
   'use strict';

   // ---------------------------------------------------------------- 1 User app access (P73)
   var P73 = {
      user: 'P73_USER_NAME', status: 'P73_STATUS_TEXT', userApps: 'P73_USER_APPS', adminApps: 'P73_ADMIN_APPS',
      roles: 'ptl-uaa-roles', access: 'ptl-uaa-access', hint: 'ptl-uaa-hint'
   };
   var state = { user: null, label: null, snapshot: null };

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

   function chips(names) {
      var region = document.getElementById(P73.roles);
      var box = region && (region.querySelector('.t-Region-body') || region);
      if (!box) { return; }
      box.textContent = '';
      if (!names || !names.length) {
         box.textContent = 'None';
         return;
      }
      var ul = document.createElement('ul');
      ul.className = 'a-Chips a-Chips--wrap';
      names.forEach(function (n) {
         var li = document.createElement('li');
         li.className = 'a-Chip';
         var span = document.createElement('span');
         span.className = 'a-Chip-label';
         span.textContent = n;
         li.appendChild(span);
         ul.appendChild(li);
      });
      box.appendChild(ul);
   }

   function apply(data) {
      if (!data || !data.user) {
         state.user = null;
         state.snapshot = null;
         show(P73.access, false);
         show(P73.hint, true);
         return;
      }
      apex.item(P73.status).setValue(data.status || '', null, true);
      apex.item(P73.userApps).setValue(list(data.userApps), null, true);
      apex.item(P73.adminApps).setValue(list(data.adminApps), null, true);
      chips(data.roleApps || []);
      state.user = data.user;
      state.label = data.label;
      state.snapshot = current();
      show(P73.hint, false);
      show(P73.access, true);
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

   function initP73() {
      if (!document.getElementById(P73.user)) { return; }
      apex.jQuery('#' + P73.user).on('change', onUserChange);
      load(apex.item(P73.user).getValue());
   }

   // ---------------------------------------------------------------- 2 Users of my app (P75)
   var P75 = {
      email: 'P75_EMAIL', found: 'P75_FOUND', name: 'P75_FULL_NAME', password: 'P75_TEMP_PASSWORD',
      generate: 'ptl-generate'
   };

   function newUserFields(on) {
      apex.item(P75.name)[on ? 'show' : 'hide']();
      apex.item(P75.password)[on ? 'show' : 'hide']();
      show(P75.generate, on);
   }

   function foundField(name) {
      if (name) {
         apex.item(P75.found).setValue('Found: ' + name + ' - access will be linked', null, true);
         apex.item(P75.found).show();
      } else {
         apex.item(P75.found).setValue('', null, true);
         apex.item(P75.found).hide();
      }
   }

   function lookup() {
      var email = (apex.item(P75.email).getValue() || '').trim();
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

   function initP75() {
      if (!document.getElementById(P75.email)) { return; }
      apex.jQuery('#' + P75.email).on('change', lookup);
      lookup();
   }

   function init() {
      if (!window.apex || !apex.item) { return; }
      initP73();
      initP75();
   }

   // apexreadyend: after APEX has initialised the page items (Combobox, Popup LOV)
   if (window.apex && apex.jQuery) {
      apex.jQuery(document).one('apexreadyend', init);
   }
})();

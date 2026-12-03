/* ==================================================================================================
   portal.js - interaction of the DCM-PORTAL landing page (Phase 03). Source of the minified, versioned file.
   The page is rendered on the server (dcm_portal_ui_pkg); this file only adds behaviour:
   tile hover / focus / tap switches the menu panel, arrows and keys scroll the strip, the filter hides menus,
   the user menu and the header search open and close. No inline handlers, no innerHTML, no eval; every element
   is made with createElement and textContent (strict Content-Security-Policy, D-046).
   ================================================================================================== */
(function () {
  'use strict';

  var HOVER_DELAY_MS = 90;
  var SCROLL_STEP = 0.8;
  var EDGE_PX = 4;

  function q(sel, root) { return (root || document).querySelector(sel); }
  function qa(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }

  function init() {
    var root = q('.dcm-portal');
    if (!root) { return; }
    initStrip(root);
    initFilter(root);
    initUserMenu(root);
    initSearch(root);
  }

  /* ---------- application strip, panel switch ---------- */
  function initStrip(root) {
    var track = q('#dcm-track', root);
    var prev = q('#dcm-al', root);
    var next = q('#dcm-ar', root);
    var panel = q('#dcm-panel', root);
    if (!track || !panel) { return; }
    var hoverTimer = null;

    function select(code, animate) {
      qa('.tile', track).forEach(function (tile) {
        var on = tile.getAttribute('data-app') === code;
        tile.classList.toggle('on', on);
        if (on) { tile.setAttribute('aria-current', 'true'); } else { tile.removeAttribute('aria-current'); }
      });
      qa('.mpb', panel).forEach(function (block) {
        block.hidden = block.getAttribute('data-app') !== code;
      });
      if (animate) {
        panel.classList.remove('fade');
        void panel.offsetWidth;
        panel.classList.add('fade');
      }
    }

    function arrows() {
      if (prev) { prev.disabled = track.scrollLeft < EDGE_PX; }
      if (next) { next.disabled = track.scrollLeft + track.clientWidth >= track.scrollWidth - EDGE_PX; }
    }

    function tileOf(target) { return target.closest ? target.closest('.tile') : null; }

    track.addEventListener('mouseover', function (e) {
      var tile = tileOf(e.target);
      if (!tile) { return; }
      clearTimeout(hoverTimer);
      hoverTimer = setTimeout(function () { select(tile.getAttribute('data-app'), true); }, HOVER_DELAY_MS);
    });
    track.addEventListener('mouseleave', function () { clearTimeout(hoverTimer); });
    track.addEventListener('focusin', function (e) {
      var tile = tileOf(e.target);
      if (tile) { select(tile.getAttribute('data-app'), true); }
    });
    track.addEventListener('click', function (e) {
      var tile = tileOf(e.target);
      if (!tile) { return; }
      e.preventDefault();
      select(tile.getAttribute('data-app'), true);
    });
    track.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowRight' && next) { next.click(); }
      if (e.key === 'ArrowLeft' && prev) { prev.click(); }
    });
    track.addEventListener('scroll', arrows);
    window.addEventListener('resize', arrows);
    if (prev) { prev.addEventListener('click', function () { track.scrollBy({ left: -track.clientWidth * SCROLL_STEP }); }); }
    if (next) { next.addEventListener('click', function () { track.scrollBy({ left: track.clientWidth * SCROLL_STEP }); }); }

    qa('[data-prev]', root).forEach(function (link) {
      link.addEventListener('click', function (e) {
        e.preventDefault();
        var code = link.getAttribute('data-prev');
        select(code, true);
        var tile = q('.tile[data-app="' + code + '"]', track);
        if (tile) { tile.scrollIntoView({ block: 'nearest', inline: 'center' }); }
      });
    });
    arrows();
  }

  /* ---------- filter of the menus of one application ---------- */
  function initFilter(root) {
    qa('[data-filter]', root).forEach(function (input) {
      input.addEventListener('input', function () {
        var block = input.closest('.mpb');
        var term = input.value.trim().toLowerCase();
        var shown = 0;
        qa('.mcat', block).forEach(function (cat) {
          var any = 0;
          qa('.mi', cat).forEach(function (item) {
            var match = item.textContent.toLowerCase().indexOf(term) !== -1;
            item.hidden = !match;
            if (match) { any += 1; }
          });
          cat.hidden = any === 0;
          shown += any;
        });
        var empty = q('.empty', block);
        if (empty) { empty.hidden = shown !== 0; }
      });
    });
  }

  /* ---------- user menu ---------- */
  function initUserMenu(root) {
    var button = q('#dcm-hav', root);
    var menu = q('#dcm-ump', root);
    if (!button || !menu) { return; }
    function setOpen(open) {
      menu.hidden = !open;
      menu.classList.toggle('on', open);
      button.setAttribute('aria-expanded', open ? 'true' : 'false');
    }
    button.addEventListener('click', function (e) { e.stopPropagation(); setOpen(menu.hidden); });
    document.addEventListener('click', function (e) { if (!menu.contains(e.target)) { setOpen(false); } });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && !menu.hidden) { setOpen(false); button.focus(); }
    });
  }

  /* ---------- global menu search (index = the menu links already in the page) ---------- */
  function initSearch(root) {
    var input = q('#dcm-search', root);
    var box = q('#dcm-sres', root);
    var wrap = q('#dcm-srch', root);
    var toggle = q('#dcm-sbtn', root);
    if (!input || !box) { return; }
    var maxResults = parseInt(input.getAttribute('data-max-results'), 10) || 9;
    var minChars = parseInt(input.getAttribute('data-min-chars'), 10) || 1;
    var index = null;
    var hits = [];
    var active = -1;

    function buildIndex() {
      index = [];
      qa('.mpb', root).forEach(function (block) {
        var appName = q('h2', block).textContent;
        var appCode = block.getAttribute('data-app');
        var glyph = q('.tile[data-app="' + appCode + '"] .aic .fa', root);
        var iconClass = glyph ? glyph.getAttribute('class') : 'fa';
        qa('.mcat', block).forEach(function (cat) {
          var heading = q('h3', cat);
          var count = q('em', heading);
          var catText = heading.textContent.replace(count ? count.textContent : '', '').trim();
          qa('.mi', cat).forEach(function (item) {
            index.push({
              menu: q('span:not(.i):not(.go)', item).textContent, app: appName, category: catText,
              href: item.getAttribute('href'), icon: iconClass, code: appCode
            });
          });
        });
      });
    }

    function setActive(i) {
      var links = qa('a', box);
      links.forEach(function (a, n) {
        a.classList.toggle('f', n === i);
        a.setAttribute('aria-selected', n === i ? 'true' : 'false');
      });
      active = i;
      if (links[i]) { input.setAttribute('aria-activedescendant', links[i].id); }
    }

    function close() {
      box.hidden = true;
      box.classList.remove('on');
      input.setAttribute('aria-expanded', 'false');
      input.removeAttribute('aria-activedescendant');
    }

    function render() {
      var term = input.value.trim().toLowerCase();
      if (term.length < minChars) { close(); return; }
      if (!index) { buildIndex(); }
      hits = index.filter(function (e) {
        return e.menu.toLowerCase().indexOf(term) !== -1 || e.app.toLowerCase().indexOf(term) !== -1;
      }).slice(0, maxResults);
      while (box.firstChild) { box.removeChild(box.firstChild); }
      if (!hits.length) {
        var none = document.createElement('div');
        none.className = 'em';
        none.textContent = 'No menu found in your applications.';
        box.appendChild(none);
      }
      hits.forEach(function (h, n) {
        var a = document.createElement('a');
        a.href = h.href;
        a.id = 'dcm-hit-' + n;
        a.setAttribute('role', 'option');
        a.className = 'dcm-app-' + h.code;
        var ic = document.createElement('span');
        ic.className = 'aic';
        var glyphEl = document.createElement('span');
        glyphEl.className = h.icon;
        glyphEl.setAttribute('aria-hidden', 'true');
        ic.appendChild(glyphEl);
        var text = document.createElement('span');
        var title = document.createElement('b');
        title.textContent = h.menu;
        var sub = document.createElement('small');
        sub.textContent = h.app + ' › ' + h.category;
        text.appendChild(title);
        text.appendChild(sub);
        a.appendChild(ic);
        a.appendChild(text);
        box.appendChild(a);
      });
      box.hidden = false;
      box.classList.add('on');
      input.setAttribute('aria-expanded', 'true');
      if (hits.length) { setActive(0); }
    }

    input.addEventListener('input', render);
    input.addEventListener('focus', render);
    input.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' && hits.length) {
        e.preventDefault();
        window.location.assign(hits[Math.max(active, 0)].href);
      } else if (e.key === 'ArrowDown' && hits.length) {
        e.preventDefault();
        setActive((active + 1) % hits.length);
      } else if (e.key === 'ArrowUp' && hits.length) {
        e.preventDefault();
        setActive((active - 1 + hits.length) % hits.length);
      } else if (e.key === 'Escape') {
        close();
      }
    });
    document.addEventListener('click', function (e) {
      if (!wrap.contains(e.target) && !(toggle && toggle.contains(e.target))) {
        close();
        wrap.classList.remove('open');
        if (toggle) { toggle.setAttribute('aria-expanded', 'false'); }
      }
    });
    if (toggle) {
      toggle.addEventListener('click', function (e) {
        e.stopPropagation();
        var open = wrap.classList.toggle('open');
        toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
        if (open) { input.focus(); }
      });
    }
  }

  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', init); } else { init(); }
}());

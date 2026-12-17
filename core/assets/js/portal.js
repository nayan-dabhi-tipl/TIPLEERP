/* ==================================================================================================
   portal.js - interaction of the PTL-PORTAL landing page (Phase 03). Source of the minified, versioned file.
   The page is rendered on the server (ptl_portal_ui_pkg); this file only adds behaviour:
   tile hover / focus / tap switches the menu panel, arrows and keys scroll the strip, the filter hides menus,
   the user menu and the header search open and close. No inline handlers, no innerHTML, no eval; every element
   is made with createElement and textContent (strict Content-Security-Policy, D-046).
   ================================================================================================== */
(function () {
  'use strict';

  var HOVER_DELAY_MS = 90;
  var SCROLL_STEP = 0.8;
  var EDGE_PX = 4;
  var LIVE_MIN_AGE_MS = 5000;
  var LIVE_REGIONS = ['.ptl-r-greet', '.ptl-r-qa'];

  function q(sel, root) { return (root || document).querySelector(sel); }
  function qa(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }

  function init() {
    var root = q('.ptl-portal');
    if (!root) { return; }
    initStrip(root);
    initFilter(root);
    initUserMenu(root);
    initSearch(root);
    initLive(root);
  }

  /* ---------- application strip, panel switch ---------- */
  function initStrip(root) {
    var track = q('#ptl-track', root);
    var prev = q('#ptl-al', root);
    var next = q('#ptl-ar', root);
    var panel = q('#ptl-panel', root);
    if (!track || !panel) { return; }
    var hoverTimer = null;

    function select(code, animate) {
      qa('.tile', track).forEach(function (tile) {
        var on = tile.getAttribute('data-app') === code;
        tile.classList.toggle('on', on);
        if (on) { tile.setAttribute('aria-current', 'true'); } else { tile.removeAttribute('aria-current'); }
      });
      qa('.mpb', panel).forEach(function (block) {
        var wasHidden = block.hidden;
        block.hidden = block.getAttribute('data-app') !== code;
        /* the menu list of the application that is shown now starts at the top (it is a scroll area, CR-01) */
        if (wasHidden && !block.hidden) {
          var list = q('.mgrid', block);
          if (list) { list.scrollTop = 0; }
        }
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

    function tileOf(target) { return target.closest ? target.closest('.tile[data-app]') : null; } /* not the Admin Console tile */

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

    /* Most used applications: delegated, so the rows still work after the live refresh replaced them. A plain click
       selects the tile; middle click, ctrl-click and "open in new tab" use the real link (the application home). */
    root.addEventListener('click', function (e) {
      var link = e.target.closest ? e.target.closest('[data-prev]') : null;
      if (!link || e.button !== 0 || e.ctrlKey || e.metaKey || e.shiftKey || e.altKey) { return; }
      e.preventDefault();
      var code = link.getAttribute('data-prev');
      select(code, true);
      var tile = q('.tile[data-app="' + code + '"]', track);
      /* scroll the strip only: scrollIntoView would also move the page, which does not scroll in the fit-mode layout (CR-01) */
      if (tile) { track.scrollTo({ left: tile.offsetLeft - (track.clientWidth - tile.offsetWidth) / 2 }); }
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
    var button = q('#ptl-hav', root);
    var menu = q('#ptl-ump', root);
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
    var input = q('#ptl-search', root);
    var box = q('#ptl-sres', root);
    var wrap = q('#ptl-srch', root);
    var toggle = q('#ptl-sbtn', root);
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
        // the icon box of the tile: its glyph, or its logo pictures (module-v2b); cloned into each result
        var box0 = q('.tile[data-app="' + appCode + '"] .aic', root);
        qa('.mcat', block).forEach(function (cat) {
          var heading = q('h3', cat);
          var count = q('em', heading);
          var catText = heading.textContent.replace(count ? count.textContent : '', '').trim();
          qa('.mi', cat).forEach(function (item) {
            index.push({
              menu: q('span:not(.i):not(.go)', item).textContent, app: appName, category: catText,
              href: item.getAttribute('href'), box: box0, code: appCode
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
        a.id = 'ptl-hit-' + n;
        a.setAttribute('role', 'option');
        a.className = 'ptl-app-' + h.code;
        var ic;
        if (h.box) {
          ic = h.box.cloneNode(true);
          qa('img', ic).forEach(function (img) { img.removeAttribute('loading'); });
        } else {
          ic = document.createElement('span');
          ic.className = 'aic';
          var glyphEl = document.createElement('span');
          glyphEl.className = 'fa';
          glyphEl.setAttribute('aria-hidden', 'true');
          ic.appendChild(glyphEl);
        }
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
    // keyboard shortcut "/" (module-v2): jumps to the search field unless the user is typing somewhere
    document.addEventListener('keydown', function (e) {
      var t = e.target;
      var typing = t && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName));
      if (e.key === '/' && !typing && !e.ctrlKey && !e.metaKey && !e.altKey && input.offsetParent !== null) {
        e.preventDefault();
        input.focus();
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

  /* ---------- Quick access and the counts stay current (DEF-03-10) ----------
     The page is not cached (Cache-Control: no-store), but the browser can show an old copy: Back or Forward restore
     the page from the back/forward cache, and a tab that stayed open while the user worked in another tab or window
     shows the data of the moment it was loaded. So the page asks the server for its own address again and swaps only
     the greeting/counts region and the Quick access region. The selected application, the filter and the scroll
     position of the user stay as they are. If the answer is not a portal page (the session ended in another tab) the
     page is reloaded, which shows the sign-in page. The answer is parsed with DOMParser (no script runs) and the nodes
     are imported; nothing is written with innerHTML. */
  function initLive(root) {
    var busy = false;
    var loadedAt = Date.now();

    function liveUrl() {
      var url = new URL(window.location.href);
      url.searchParams.delete('request');
      url.searchParams.delete('cs');
      url.hash = '';
      return url.href;
    }

    function swap(text) {
      var doc = new DOMParser().parseFromString(text, 'text/html');
      var pairs = LIVE_REGIONS.map(function (sel) { return [q(sel, root), doc.querySelector(sel)]; });
      var complete = pairs.every(function (pair) { return pair[0] && pair[1]; });
      if (!complete) { return false; }
      pairs.forEach(function (pair) {
        /* Quick access is a scroll area in the fit-mode layout (CR-01): keep its scroll position and keyboard focus */
        var area = q('.qa', pair[0]);
        var top = area ? area.scrollTop : 0;
        var hadFocus = !!area && document.activeElement === area;
        var fresh = document.importNode(pair[1], true);
        pair[0].replaceChildren.apply(pair[0], Array.prototype.slice.call(fresh.childNodes));
        var again = q('.qa', pair[0]);
        if (again) {
          again.scrollTop = top;
          if (hadFocus) { again.focus({ preventScroll: true }); }
        }
      });
      return true;
    }

    function refresh(force) {
      if (busy || (!force && Date.now() - loadedAt < LIVE_MIN_AGE_MS)) { return; }
      busy = true;
      fetch(liveUrl(), { credentials: 'same-origin', cache: 'no-store', redirect: 'manual' })
        .then(function (response) {
          /* a redirect means the session ended: reload, the server then shows the sign-in page */
          if (response.type === 'opaqueredirect') { window.location.reload(); return null; }
          return response.ok ? response.text() : null;
        })
        .then(function (text) {
          if (text === null) { return; }
          if (swap(text)) { loadedAt = Date.now(); } else { window.location.reload(); }
        })
        .catch(function () { /* offline or server error: keep what the page shows */ })
        .then(function () { busy = false; });
    }

    window.addEventListener('pageshow', function (e) { if (e.persisted) { refresh(true); } });
    document.addEventListener('visibilitychange', function () {
      if (document.visibilityState === 'visible') { refresh(false); }
    });
    window.addEventListener('focus', function () { refresh(false); });
  }

  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', init); } else { init(); }
}());

/* ptl-logo-theme.js - theme suggestion from a logo (Phase 5, D-181). No inline code: a static file, loaded only by the
   Admin Console pages Branding (P10), Register application (P32) and App settings (P77).
   1. The colours are read here, in the browser: the chosen file (or the current logo, a file of the portal itself) is
      drawn small on a canvas; transparent, near-white, near-black and grey pixels are ignored; the others are divided
      by hue and grouped with k-means in CIE Lab within each hue. Two lists come out: the base colours by area, and the
      accent colours, vivid ones that may cover a small part only (fix 5-1).
      Nothing is uploaded for this and no other web address is read.
   2. The Ajax callback LOGO_THEMES (ptl_logo_theme_pkg) turns the colours into complete themes with Light and Dark and
      the proven contrast; they are shown as cards with a small preview of both.
   3. Apply submits the page with the chosen one (the server computes and checks it again); Cancel throws the suggestions
      away. Register application has no Apply: the choice is kept in a hidden item and applied with the registration.
   Every tuning value is a data attribute of #ptl-logo-theme, from the LOGO_THEME_ keys of the environment settings.
   No HTML strings, no inline style attribute (the preview colours are set through the CSSOM): CSP clean. */
(function () {
   'use strict';
   var VAR = /^--ptl-[a-z0-9-]+$/;
   var VALUE = /^(#[0-9a-f]{6}|transparent)$/;
   var SWATCHES = [['--ptl-hd', 'Header'], ['--ptl-mark', 'Accent'], ['--ptl-btn', 'Buttons'], ['--ptl-acc', 'Links'],
      ['--ptl-bg', 'Page'], ['--ptl-surf', 'Cards']];
   var panel, status, cards, buttons, choices = [], run = 0;

   // ---------------------------------------------------------------- small helpers
   function el(tag, cls, text) {
      var e = document.createElement(tag);
      if (cls) { e.className = cls; }
      if (text !== undefined && text !== null) { e.textContent = text; }
      return e;
   }

   function opt(name) { return panel.getAttribute('data-' + name) || ''; }
   function num(name) { return parseFloat(opt(name)); }

   function say(text, kind) {
      status.textContent = text || '';
      status.classList.toggle('is-warning', kind === 'warning');
      status.classList.toggle('is-busy', kind === 'busy');
   }

   function show(node, on) {
      if (node) { node.classList.toggle('u-hidden', !on); }
   }

   // the native file input of a File Upload item (with or without drop zone)
   function fileInput() {
      var id = opt('file-item');
      var node = document.getElementById(id);
      if (node && node.files) { return node; }
      var box = node || document.getElementById(id + '_CONTAINER');
      return (box && box.querySelector('input[type="file"]'))
         || document.querySelector('#' + id + '_CONTAINER input[type="file"]');
   }

   function chosenFile() {
      var input = fileInput();
      return input && input.files && input.files.length ? input.files[0] : null;
   }

   // ---------------------------------------------------------------- 1 the colours of the logo
   function userError(text) {
      var e = new Error(text);
      e.forUser = true;
      return e;
   }

   function readFile(file) {
      return new Promise(function (resolve, reject) {
         var types = opt('types').toLowerCase().replace(/\s/g, '').split(',');
         if (types.indexOf((file.type || '').toLowerCase()) < 0) {
            reject(userError('Choose a PNG, JPG, SVG or WebP file.'));
            return;
         }
         if (file.size > num('max-kb') * 1024) {
            reject(userError('The file is larger than ' + num('max-kb') + ' KB. Choose a smaller logo.'));
            return;
         }
         var reader = new FileReader();
         reader.onload = function () { resolve(reader.result); };
         reader.onerror = function () { reject(userError('The file could not be read.')); };
         reader.readAsDataURL(file);
      });
   }

   function loadImage(url) {
      return new Promise(function (resolve, reject) {
         var img = new Image();
         img.onload = function () { resolve(img); };
         img.onerror = function () { reject(userError('The logo could not be opened as a picture.')); };
         img.src = url;
      });
   }

   function pixels(img) {
      var longest = num('sample-px');
      // an SVG without a size of its own has none here: a square is drawn
      var w = img.naturalWidth || longest;
      var h = img.naturalHeight || longest;
      // a vector or small picture is also drawn at the full sample size: thin lines keep their colour
      var scale = longest / Math.max(w, h);
      var canvas = document.createElement('canvas');
      canvas.width = Math.max(1, Math.round(w * scale));
      canvas.height = Math.max(1, Math.round(h * scale));
      var ctx = canvas.getContext('2d', { willReadFrequently: true });
      ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
      return ctx.getImageData(0, 0, canvas.width, canvas.height).data;
   }

   function hsl(r, g, b) {
      var max = Math.max(r, g, b) / 255, min = Math.min(r, g, b) / 255;
      var l = (max + min) / 2, d = max - min;
      var h = d === 0 ? 0 : (max === r / 255 ? (g - b) / 255 / d + 6 : max === g / 255 ? (b - r) / 255 / d + 2
         : (r - g) / 255 / d + 4);
      // vivid: the plain distance of the strongest and the weakest channel; unlike s it is low for pale and dark tones
      return { h: h * 60 % 360, s: d === 0 ? 0 : d / (1 - Math.abs(2 * l - 1)), l: l, vivid: d };
   }

   function lab(r, g, b) {
      function lin(v) { v /= 255; return v > 0.04045 ? Math.pow((v + 0.055) / 1.055, 2.4) : v / 12.92; }
      function f(t) { return t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16 / 116; }
      var R = lin(r), G = lin(g), B = lin(b);
      var x = f((0.4124 * R + 0.3576 * G + 0.1805 * B) / 0.95047);
      var y = f(0.2126 * R + 0.7152 * G + 0.0722 * B);
      var z = f((0.0193 * R + 0.1192 * G + 0.9505 * B) / 1.08883);
      return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
   }

   function distance(a, b) {
      return Math.sqrt(Math.pow(a[0] - b[0], 2) + Math.pow(a[1] - b[1], 2) + Math.pow(a[2] - b[2], 2));
   }

   // the coloured pixels as a short list of colours with their number; near-equal pixels share an entry
   function histogram(data) {
      var minAlpha = num('min-alpha') * 2.55, minSat = num('min-saturation') / 100;
      var minL = num('min-lightness') / 100, maxL = num('max-lightness') / 100;
      var bins = {}, visible = 0;
      for (var i = 0; i < data.length; i += 4) {
         if (data[i + 3] < minAlpha) { continue; }
         visible += 1;
         var r = data[i], g = data[i + 1], b = data[i + 2], c = hsl(r, g, b);
         if (c.l < minL || c.l > maxL || c.s < minSat) { continue; }
         var key = (r >> 3) + ',' + (g >> 3) + ',' + (b >> 3);
         var bin = bins[key] || (bins[key] = { n: 0, r: 0, g: 0, b: 0 });
         bin.n += 1; bin.r += r; bin.g += g; bin.b += b;
      }
      var list = Object.keys(bins).map(function (k) {
         var bin = bins[k], rgb = [Math.round(bin.r / bin.n), Math.round(bin.g / bin.n), Math.round(bin.b / bin.n)];
         var c = hsl(rgb[0], rgb[1], rgb[2]);
         return { n: bin.n, rgb: rgb, lab: lab(rgb[0], rgb[1], rgb[2]), hue: c.h, vivid: c.vivid };
      });
      list.sort(function (a, b) { return b.n - a.n; });
      return { list: list, visible: visible };
   }

   function hueGap(a, b) {
      var d = Math.abs(a - b) % 360;
      return d > 180 ? 360 - d : d;
   }

   // the colours divided by hue (fix 5-1): the strongest hue first, then always the strongest one that is clearly
   // different from all before. Every colour belongs to its nearest hue and is grouped only within it, so blue, cyan
   // and orange are never mixed, however smooth the gradient or small the part of the logo.
   function families(list) {
      var gap = num('hue-gap'), seeds = [], i;
      var weight = [];
      for (i = 0; i < 360; i += 1) { weight.push(0); }
      list.forEach(function (p) { weight[Math.floor(p.hue) % 360] += p.n * p.vivid; });
      var smooth = weight.map(function (_, hue) {
         var sum = 0;
         weight.forEach(function (w, other) { if (w && hueGap(hue, other) <= gap / 2) { sum += w; } });
         return sum;
      });
      while (seeds.length < num('colours')) {
         var best = -1;
         for (i = 0; i < 360; i += 1) {
            if (smooth[i] > 0 && (best < 0 || smooth[i] > smooth[best])
               && seeds.every(function (s) { return hueGap(s, i) >= gap; })) { best = i; }
         }
         if (best < 0) { break; }
         seeds.push(best);
      }
      var parts = seeds.map(function () { return []; });
      list.forEach(function (p) {
         var at = 0;
         seeds.forEach(function (s, j) { if (hueGap(s, p.hue) < hueGap(seeds[at], p.hue)) { at = j; } });
         parts[at].push(p);
      });
      return parts.filter(function (part) { return part.length > 0; });
   }

   // k-means; the first centres are the most frequent colour and then always the colour farthest from the others
   function clusters(list) {
      var count = Math.min(num('colours'), list.length), rounds = num('rounds');
      var centres = [list[0].lab.slice()], i, k;
      while (centres.length < count) {
         var best = null, bestScore = 0;
         list.forEach(function (p) {
            var near = Math.min.apply(null, centres.map(function (c) { return distance(c, p.lab); }));
            var score = near * near * p.n;
            if (score > bestScore) { bestScore = score; best = p; }
         });
         if (!best) { break; }
         centres.push(best.lab.slice());
      }
      var groups = [];
      for (i = 0; i < rounds; i += 1) {
         groups = centres.map(function () { return { n: 0, sum: [0, 0, 0], top: null }; });
         list.forEach(function (p) {
            var at = 0, low = Infinity;
            centres.forEach(function (c, j) { var d = distance(c, p.lab); if (d < low) { low = d; at = j; } });
            var group = groups[at];
            group.n += p.n;
            for (k = 0; k < 3; k += 1) { group.sum[k] += p.lab[k] * p.n; }
            if (!group.top) { group.top = p; }   // the list is sorted: the most frequent real colour of the group
         });
         var moved = 0;
         groups.forEach(function (group, j) {
            if (!group.n) { return; }
            var next = group.sum.map(function (v) { return v / group.n; });
            moved = Math.max(moved, distance(next, centres[j]));
            centres[j] = next;
         });
         if (moved < 0.5) { break; }
      }
      return groups.filter(function (group) { return group.n > 0; });
   }

   function hex(rgb) {
      return '#' + rgb.map(function (v) { return ('0' + v.toString(16)).slice(-2); }).join('');
   }

   // the typical shade of one hue: the groups of its shades ranked by area and by how vivid they are
   function family(part) {
      var weight = num('saturation-weight') / 100, limit = num('distance'), joined = [];
      clusters(part).sort(function (a, b) { return b.n - a.n; }).forEach(function (group) {
         var same = joined.filter(function (j) { return distance(j.top.lab, group.top.lab) < limit; })[0];
         if (same) { same.n += group.n; } else { joined.push(group); }
      });
      var total = joined.reduce(function (sum, group) { return sum + group.n; }, 0);
      joined.forEach(function (group) { group.score = (1 - weight) * group.n / total + weight * group.top.vivid; });
      joined.sort(function (a, b) { return b.score - a.score; });
      return { n: total, top: joined[0].top };
   }

   // { base: the colours that cover the logo, largest first; accent: the vivid ones, a small part of it is enough }.
   // Both lists are empty when the logo is only black, white or grey.
   function rank(data) {
      var h = histogram(data), gap = num('hue-gap'), found = [];
      if (!h.list.length) { return { base: [], accent: [] }; }
      families(h.list).map(family).sort(function (a, b) { return b.n - a.n; }).forEach(function (f) {
         // the typical shades of two neighbouring hues can be nearer than the hues themselves: one colour
         var same = found.filter(function (o) { return hueGap(o.top.hue, f.top.hue) < gap; })[0];
         if (same) { same.n += f.n; } else { found.push(f); }
      });
      function pickOut(test) {
         return found.filter(test).map(function (f) { return hex(f.top.rgb); });
      }
      return {
         base: pickOut(function (f) { return f.n / h.visible >= num('min-share') / 100; }),
         accent: pickOut(function (f) {
            return f.n / h.visible >= num('accent-share') / 100 && f.top.vivid >= num('accent-saturation') / 100;
         })
      };
   }

   // ---------------------------------------------------------------- 2 the cards
   function setVars(node, vars) {
      Object.keys(vars || {}).forEach(function (name) {
         if (VAR.test(name) && VALUE.test(vars[name])) { node.style.setProperty(name, vars[name]); }
      });
   }

   function mini(vars, label) {
      var box = el('div', 'ptl-lt-mini');
      setVars(box, vars);
      var view = el('div', 'ptl-lt-view');
      view.setAttribute('aria-hidden', 'true');
      view.appendChild(el('div', 'ptl-lt-hd', 'Application'));
      var page = el('div', 'ptl-lt-page');
      var card = el('div', 'ptl-lt-surface');
      card.appendChild(el('strong', null, 'Card title'));
      card.appendChild(el('span', 'ptl-lt-mute', 'Text on a card'));
      card.appendChild(el('span', 'ptl-lt-link', 'A link'));
      card.appendChild(el('span', 'ptl-lt-btn', 'Button'));
      page.appendChild(card);
      view.appendChild(page);
      box.appendChild(view);
      var strip = el('div', 'ptl-lt-strip');
      strip.setAttribute('aria-hidden', 'true');
      SWATCHES.forEach(function (s) {
         var sw = el('span', 'ptl-lt-swatch');
         sw.style.setProperty('--ptl-lt-c', 'var(' + s[0] + ')');
         sw.title = s[1] + ' ' + ((vars || {})[s[0]] || '');
         strip.appendChild(sw);
      });
      box.appendChild(strip);
      var wrap = el('div', 'ptl-lt-mode');
      wrap.appendChild(el('span', 'ptl-lt-label', label));
      wrap.appendChild(box);
      return wrap;
   }

   function setValue(id, value) {
      if (id && document.getElementById(id)) { apex.item(id).setValue(value, null, true); }
   }

   function pick(index) {
      var c = choices[index];
      setValue(opt('value-item'), c ? JSON.stringify({ name: c.name, header: c.header, accent: c.accent,
         button: c.button, page: c.page }) : '');
      if (buttons.apply) { buttons.apply.disabled = !c; }
      if (c && !opt('request')) {
         // registration: one default theme only, the suggestion or the list
         setValue(opt('theme-item'), '');
         say(c.name + ' will be the default theme of the new application.');
      }
   }

   function render(data) {
      choices = data.suggestions || [];
      cards.textContent = '';
      choices.forEach(function (c, i) {
         var card = el('label', 'ptl-lt-card');
         var head = el('span', 'ptl-lt-head');
         var radio = el('input');
         radio.type = 'radio';
         radio.name = 'ptl-lt-choice';
         radio.value = String(i);
         radio.addEventListener('change', function () { pick(i); });
         head.appendChild(radio);
         head.appendChild(el('span', 'ptl-lt-name', c.name));
         card.appendChild(head);
         var modes = el('span', 'ptl-lt-modes');
         modes.appendChild(mini(c.light, 'Light'));
         modes.appendChild(mini(c.dark, 'Dark'));
         card.appendChild(modes);
         card.appendChild(el('span', 'ptl-lt-contrast', 'Text contrast ' + c.contrast + ' : 1 or better'));
         cards.appendChild(card);
      });
      cards.hidden = !choices.length;
      show(buttons.apply, choices.length > 0);
      show(buttons.cancel, choices.length > 0);
      pick(-1);
      if (!choices.length) {
         say('No theme with enough contrast could be made from this logo. Choose a theme from the list.', 'warning');
      } else if (data.neutral) {
         say('This logo has no usable colours (only black, white or grey). Here are neutral themes instead.', 'warning');
      } else {
         say('Choose one of the themes made from the colours of the logo.');
      }
   }

   function reset(text) {
      run += 1;   // an answer that is still on its way is ignored
      choices = [];
      cards.textContent = '';
      cards.hidden = true;
      show(buttons.apply, false);
      show(buttons.cancel, false);
      setValue(opt('value-item'), '');
      panel.removeAttribute('aria-busy');
      if (buttons.suggest) { buttons.suggest.disabled = false; }
      say(text || '');
   }

   // ---------------------------------------------------------------- 3 the buttons
   function suggest() {
      var file = chosenFile(), url = opt('logo-url');
      if (!file && !url) {
         reset('');
         say('Choose a logo file first.', 'warning');
         return;
      }
      reset('');
      var mine = run;
      panel.setAttribute('aria-busy', 'true');
      buttons.suggest.disabled = true;
      say('Reading the colours of the ' + (file ? 'chosen file' : 'current logo') + '...', 'busy');
      (file ? readFile(file) : Promise.resolve(url)).then(loadImage).then(function (img) {
         var colours = rank(pixels(img));
         return new Promise(function (resolve, reject) {
            apex.server.process('LOGO_THEMES', { x01: colours.base.join(','), x02: colours.accent.join(',') }, { dataType: 'json' })
               .done(resolve).fail(function () { reject(new Error('LOGO_THEMES')); });
         });
      }).then(function (data) {
         if (mine !== run) { return; }
         if (!data || !data.suggestions) { throw new Error('LOGO_THEMES'); }
         render(data);
      }).catch(function (e) {
         if (mine !== run) { return; }
         reset('');
         say(e && e.forUser ? e.message : 'The suggestions could not be made. Reload the page and try again.', 'warning');
      }).then(function () {
         if (mine !== run) { return; }
         panel.removeAttribute('aria-busy');
         buttons.suggest.disabled = false;
      });
   }

   function apply() {
      if (!apex.item(opt('value-item')).getValue()) {
         say('Choose one of the suggested themes first.', 'warning');
         return;
      }
      buttons.apply.disabled = true;
      apex.page.submit({ request: opt('request'), showWait: true });
      // the page stays when the server refuses: the button works again
      window.setTimeout(function () { buttons.apply.disabled = false; }, 3000);
   }

   function init() {
      panel = document.getElementById('ptl-logo-theme');
      if (!panel || !window.apex || !apex.item) { return; }
      status = panel.querySelector('.ptl-lt-status');
      cards = panel.querySelector('.ptl-lt-cards');
      buttons = {
         suggest: document.getElementById('ptl-lt-suggest'),
         apply: document.getElementById('ptl-lt-apply'),
         cancel: document.getElementById('ptl-lt-cancel')
      };
      if (!buttons.suggest) { return; }
      reset('');
      buttons.suggest.addEventListener('click', suggest);
      if (buttons.apply) { buttons.apply.addEventListener('click', apply); }
      if (buttons.cancel) {
         buttons.cancel.addEventListener('click', function () { reset('Nothing was changed.'); });
      }
      // another logo: the suggestions on the page belong to the old one
      apex.jQuery('#' + opt('file-item')).on('change', function () { reset(''); });
      if (opt('theme-item')) {
         apex.jQuery('#' + opt('theme-item')).on('change', function () {
            if (apex.item(opt('theme-item')).getValue()) {
               reset(choices.length ? 'The theme of the list is used.' : '');
            }
         });
      }
   }

   if (window.apex && apex.jQuery) {
      apex.jQuery(document).one('apexreadyend', init);
   }
})();

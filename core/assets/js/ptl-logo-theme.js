/* ptl-logo-theme.js - theme suggestion from a logo (Phase 5, D-181). No inline code: a static file, loaded only by the
   Admin Console pages Branding (P10), Register application (P32) and App settings (P77), after ptl-material-color.js
   (Google's Material Color Utilities, Apache-2.0, bundled; the global ptlMaterialColor).
   1. The chosen file (or the current logo, a file of the portal itself, when no file is chosen) is drawn small on a
      canvas; transparent pixels are skipped. QuantizerCelebi reduces the pixels, Score ranks the colours for a user
      interface. Nothing is uploaded for this and no other web address is read.
   2. Every suggestion takes another colour of the logo as its base and a very different one as its accent. The library's
      scheme of the base gives the neutral roles, its tonal palettes (HCT) every lighter or darker tone, so a hue never
      turns brown or lavender. The roles are mapped to the 26 values of a theme, see tokens().
   3. The Ajax callback LOGO_THEMES (ptl_logo_theme_pkg) proves the contrast; what fails is not shown.
   4. Apply submits the page with the chosen one (the server checks it again); Cancel throws the suggestions away.
      Register application has no Apply: the choice is kept in a hidden item and applied with the registration.
   Every tuning value is a data attribute of #ptl-logo-theme, from the LOGO_THEME_ keys of the environment settings.
   No HTML strings, no inline style attribute (the preview colours are set through the CSSOM): CSP clean. */
(function () {
   'use strict';
   var VAR = /^--ptl-[a-z0-9-]+$/;
   var VALUE = /^(#[0-9a-f]{6}|transparent)$/;
   var SWATCHES = [['--ptl-hd', 'Header'], ['--ptl-mark', 'Accent'], ['--ptl-btn', 'Buttons'], ['--ptl-acc', 'Links'],
      ['--ptl-bg', 'Page'], ['--ptl-surf', 'Cards']];
   // HCT hues that read as brown when they are darkened (orange and yellow): they keep their own tone, with dark text
   var WARM_FROM = 35, WARM_TO = 115;
   // a hue difference beyond a third of the colour circle counts as completely different
   var FULL_DIFFERENCE = 120;
   // tones (0 black to 100 white) of a header: the main colour deep, the others not lighter than the second value
   var TONE_DEEP = 30, TONE_HEADER = 45, TONE_HEADER_DARK = 35;
   var GRAPHIC_CONTRAST = 3;      // WCAG 1.4.11: buttons and bars against what they lie on
   var ROUNDING = 0.1;            // a tone is computed a little over the limit: colours are whole numbers
   var NO_COLOUR = 0;             // what Score returns for a logo that is only black, white or grey
   var M = window.ptlMaterialColor;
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

   // a file is chosen but the browser does not hand it over: never read the old logo instead without saying so
   function unreadableChoice() {
      var value = apex.item(opt('file-item')).getValue();
      return !!(value && String(value).length);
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

   // The colours of the logo that suit a theme, in the order of Score; empty: only black, white or grey. Of neighbouring
   // hues the one with the largest area stays.
   function sourceColours(data) {
      var minAlpha = num('min-alpha') * 2.55, list = [], i;
      for (i = 0; i < data.length; i += 4) {
         if (data[i + 3] >= minAlpha) { list.push(M.argbFromRgb(data[i], data[i + 1], data[i + 2])); }
      }
      if (!list.length) { return []; }
      M.restartRandom();   // the same logo always gives the same themes
      var found = M.QuantizerCelebi.quantize(list, num('max-colours'));
      var parts = [];
      found.forEach(function (n, argb) { parts.push({ hct: M.Hct.fromInt(argb), n: n }); });
      var ranked = M.Score.score(found, { desired: num('source-colours'), fallbackColorARGB: NO_COLOUR, filter: true })
         .filter(function (argb) { return argb !== NO_COLOUR; })
         .map(function (argb, rank) {
            var hct = M.Hct.fromInt(argb);
            // the area of the logo in this hue, in the same 30 degrees that Score looks at
            var area = parts.reduce(function (sum, p) {
               return sum + (p.hct.chroma >= M.Score.CUTOFF_CHROMA && hueGap(p.hct.hue, hct.hue) < 15 ? p.n : 0);
            }, 0);
            return { hct: hct, area: area, rank: rank };
         });
      var vivid = ranked.reduce(function (max, c) { return Math.max(max, c.hct.chroma); }, 0) * num('min-chroma') / 100;
      var out = [];
      ranked.filter(function (c) { return c.hct.chroma >= vivid; })
         .sort(function (x, y) { return y.area - x.area; })
         .forEach(function (c) {
            if (out.every(function (o) { return hueGap(o.hct.hue, c.hct.hue) >= num('difference'); })) { out.push(c); }
         });
      return out.sort(function (x, y) { return x.rank - y.rank; });
   }

   function hueGap(a, b) { return M.differenceDegrees(a, b); }

   // ---------------------------------------------------------------- 2 the themes
   function scheme(hct, dark) {
      var kinds = { FIDELITY: M.SchemeFidelity, CONTENT: M.SchemeContent, TONAL_SPOT: M.SchemeTonalSpot,
         VIBRANT: M.SchemeVibrant };
      return new (kinds[opt('scheme')] || M.SchemeFidelity)(hct, dark, num('contrast-level'));
   }

   function neutralScheme(dark) {
      return new M.SchemeMonochrome(M.Hct.from(0, 0, 50), dark, num('contrast-level'));
   }

   function isWarm(hct) { return hct.hue >= WARM_FROM && hct.hue <= WARM_TO && hct.chroma >= M.Score.CUTOFF_CHROMA; }

   function hex(palette, tone) { return M.hexFromArgb(palette.tone(tone)); }
   function wanted() { return num('min-contrast') + ROUNDING; }

   // white text when it reads on the tone, otherwise black
   function inkTone(tone) {
      return M.Contrast.ratioOfTones(100, tone) >= wanted() ? 100 : 0;
   }

   // the tone itself, or the nearest one on which white (or black for a light tone) reads
   function groundTone(tone, light) {
      if (Math.max(M.Contrast.ratioOfTones(100, tone), M.Contrast.ratioOfTones(0, tone)) >= wanted()) { return tone; }
      return light ? M.Contrast.lighterUnsafe(0, wanted()) : M.Contrast.darkerUnsafe(100, wanted());
   }

   // the tone nearest to the colour of the logo that reads on every ground: darker on light ones, lighter on dark ones
   function textTone(tone, grounds, ratio, dark) {
      return grounds.reduce(function (best, ground) {
         return dark ? Math.max(best, M.Contrast.lighterUnsafe(ground, ratio))
            : Math.min(best, M.Contrast.darkerUnsafe(ground, ratio));
      }, tone);
   }

   function toneOf(argb) { return M.Hct.fromInt(argb).tone; }

   // The 26 values of one variant from the roles of the library (the table is in core/docs/admin-guide.md):
   // base and accent are HCT colours of the logo, null = no colour; head is the tone of the light header.
   function tokens(base, accent, head, dark) {
      var baseRoles = base ? scheme(base, dark) : neutralScheme(dark);
      var accentRoles = accent ? scheme(accent, dark) : neutralScheme(dark);
      var warmBase = !!base && isWarm(base), warmAccent = !!accent && isWarm(accent);
      // grounds and neutral texts: of the base; a warm base would make brownish ones
      var neutral = !warmBase ? baseRoles : (!warmAccent ? accentRoles : neutralScheme(dark));
      var basePalette = baseRoles.primaryPalette, accentPalette = accentRoles.primaryPalette;
      var accentTone = accent ? accent.tone : (dark ? 70 : 30);
      var t = {};
      function hexOf(argb) { return M.hexFromArgb(argb); }

      t.PAGE_BG = hexOf(neutral.surface);
      t.CARD_BG = hexOf(dark ? neutral.surfaceContainer : neutral.surfaceContainerLowest);
      t.SOFT_PANEL_BG = hexOf(neutral.surfaceContainerLow);
      t.TABLE_HEADER_BG = hexOf(dark ? neutral.surfaceContainerHigh : neutral.surfaceContainer);
      t.MENU_BG = hexOf(neutral.surfaceContainerLow);
      t.BORDER = hexOf(neutral.outlineVariant);
      t.TEXT_MAIN = hexOf(neutral.onSurface);
      t.TEXT_SECONDARY = hexOf(neutral.onSurfaceVariant);
      t.MENU_TEXT = hexOf(neutral.onSurface);
      t.BUTTON_SECONDARY_BG = hexOf(dark ? neutral.surfaceContainerHigh : neutral.surfaceContainerLowest);
      t.BUTTON_SECONDARY_TEXT = hexOf(neutral.onSurface);

      var headTone = groundTone(dark && !warmBase ? Math.min(head, TONE_HEADER_DARK) : head, warmBase);
      t.HEADER_BG = hex(basePalette, headTone);
      t.HEADER_TEXT = hex(basePalette, inkTone(headTone));

      // the accent: buttons, badge, bars and the card "continue" in the colour of the logo
      var card = toneOf(neutral.surfaceContainer), page = toneOf(neutral.surface);
      var buttonTone = groundTone(dark ? textTone(accentTone, [card, page], GRAPHIC_CONTRAST, true) : accentTone,
         warmAccent || dark);
      t.BUTTON_PRIMARY_BG = hex(accentPalette, buttonTone);
      t.BUTTON_PRIMARY_TEXT = hex(accentPalette, inkTone(buttonTone));
      t.LOGO_BADGE_BG = t.CONTINUE_CARD_BG = t.BUTTON_PRIMARY_BG;
      t.LOGO_BADGE_TEXT = t.CONTINUE_CARD_TEXT = t.BUTTON_PRIMARY_TEXT;
      t.CHART_BAR = hex(accentPalette, textTone(accentTone, dark ? [card] : [100], GRAPHIC_CONTRAST + ROUNDING, dark));

      // Links are text. On light grounds a warm accent would have to be brown: the base is used then (the button keeps
      // the accent). The ground of a selected row has the colour of the links, or of the base under a warm accent.
      var useBase = warmAccent && !warmBase;
      var linkPalette = useBase && !dark ? basePalette : accentPalette;
      var linkStart = useBase && !dark ? (base ? base.tone : accentTone) : accentTone;
      var selectedTone = dark ? 20 : 95;
      t.SELECTED_BG = warmAccent && warmBase ? hexOf(neutral.surfaceContainerHigh)
         : hex((useBase ? baseRoles : accentRoles).secondaryPalette, selectedTone);
      var grounds = dark ? [toneOf(neutral.surfaceContainerHigh), selectedTone]
         : [toneOf(neutral.surfaceContainer), selectedTone, toneOf(M.argbFromHex(t.SELECTED_BG))];
      t.LINK_ACTIVE = hex(linkPalette, textTone(linkStart, grounds, wanted(), dark));
      t.ICON = t.LINK_ACTIVE;

      // the status colours of the portal theme, in a tone that reads on the card
      ['SUCCESS', 'WARNING', 'ERROR'].forEach(function (name) {
         var argb = M.argbFromHex(opt('status-' + name.toLowerCase() + (dark ? '-dark' : '-light')));
         t['STATUS_' + name] = hex(M.TonalPalette.fromInt(argb),
            textTone(toneOf(argb), [dark ? card : 100], wanted(), dark));
      });
      return t;
   }

   // the everyday name of a colour
   function colourName(value) {
      var r = parseInt(value.slice(1, 3), 16) / 255, g = parseInt(value.slice(3, 5), 16) / 255;
      var b = parseInt(value.slice(5, 7), 16) / 255, max = Math.max(r, g, b), d = max - Math.min(r, g, b);
      if (!d) { return 'grey'; }
      var h = 60 * (max === r ? ((g - b) / d + 6) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4);
      if (h < 12 || h >= 345) { return 'red'; }
      if (h < 42) { return max < 0.6 ? 'brown' : 'orange'; }
      if (h < 68) { return max < 0.6 ? 'olive' : 'gold'; }
      if (h < 155) { return 'green'; }
      if (h < 200) { return h < 172 || max < 0.7 ? 'teal' : 'cyan'; }
      if (h < 239) { return 'blue'; }
      if (h < 258) { return 'indigo'; }
      return h < 290 ? 'purple' : 'pink';
   }

   function capital(text) { return text.charAt(0).toUpperCase() + text.slice(1); }

   function suggestion(name, base, accent, head) {
      return { name: name, light: tokens(base, accent, head, false), dark: tokens(base, accent, head, true) };
   }

   function headTone(hct, main) {
      return isWarm(hct) ? hct.tone : Math.min(hct.tone, main ? TONE_DEEP : TONE_HEADER);
   }

   // Bases: the colours in the order of Score, at most one orange or yellow. Accent of a base: the other colour with the
   // most different hue, the better ranked one when several are completely different. The reverse of an earlier pair
   // counts half (of the first pair a third): it is taken only when all others are close to the base. Two suggestions never have the same name.
   function pairs(found) {
      var out = [], shown = [], warm = false;
      found.forEach(function (base) {
         if (out.length >= num('suggestions') || (warm && isWarm(base.hct))) { return; }
         function rate(c) {
            var reverse = shown.findIndex(function (pair) { return pair[0] === c && pair[1] === base; });
            var gap = Math.min(hueGap(base.hct.hue, c.hct.hue), FULL_DIFFERENCE);
            return reverse < 0 ? gap : gap / (reverse === 0 ? 3 : 2);
         }
         var accent = found.filter(function (c) { return c !== base; })
            .reduce(function (best, c) { return rate(c) > rate(best) ? c : best; });
         var main = !shown.length;
         var made = suggestion('', base.hct, accent.hct, headTone(base.hct, main));
         var name = colourName(made.light.HEADER_BG);
         made.name = 'From logo - ' + (main && !isWarm(base.hct) ? 'Deep ' + name : capital(name)) + ' & '
            + colourName(made.light.BUTTON_PRIMARY_BG);
         if (out.some(function (o) { return o.name === made.name; })) { return; }
         warm = warm || isWarm(base.hct);
         shown.push([base, accent]);
         out.push(made);
      });
      return out;
   }

   // { kind, themes }: several colours = pairs; one colour = that colour and neutral versions; none = neutral themes
   function build(found) {
      if (found.length > 1) { return { kind: 'PAIRS', themes: pairs(found) }; }
      var list;
      if (found.length) {
         var one = found[0].hct, name = colourName(M.hexFromArgb(one.toInt()));
         var own = 'From logo - ' + (isWarm(one) ? capital(name) : 'Deep ' + name);
         list = [suggestion(own, one, one, headTone(one, true)),
            suggestion('From logo - Neutral & ' + name, null, one, TONE_DEEP),
            suggestion('From logo - Light neutral & ' + name, null, one, 92)];
      } else {
         list = [suggestion('Neutral - Charcoal', null, null, 25), suggestion('Neutral - Graphite', null, null, 40),
            suggestion('Neutral - Light', null, null, 92)];
      }
      return { kind: found.length ? 'ONE' : 'NONE', themes: list.slice(0, num('suggestions')) };
   }

   // ---------------------------------------------------------------- 3 the cards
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
      setValue(opt('value-item'), c ? JSON.stringify(c.theme) : '');
      if (buttons.apply) { buttons.apply.disabled = !c; }
      if (c && !opt('request')) {
         // registration: one default theme only, the suggestion or the list
         setValue(opt('theme-item'), '');
         say(c.name + ' will be the default theme of the new application.');
      }
   }

   function render(data, made, source) {
      // the server answers with the position of every theme that passed
      choices = data.suggestions || [];
      choices.forEach(function (c) { c.theme = made.themes[c.no - 1]; c.name = c.theme.name; });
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
      } else if (made.kind === 'NONE') {
         say(source + ' has no usable colours (only black, white or grey). Here are neutral themes instead.',
            'warning');
      } else if (made.kind === 'ONE') {
         say(source + ' has one usable colour. Here are a theme of that colour and neutral versions.', 'warning');
      } else {
         say('Themes from the colours of ' + source + '. Choose one.');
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

   // ---------------------------------------------------------------- 4 the buttons
   function suggest() {
      var file = chosenFile(), url = opt('logo-url');
      if (!file && unreadableChoice()) {
         reset('');
         say('The chosen file could not be read. Choose it again with the file button.', 'warning');
         return;
      }
      if (!file && !url) {
         reset('');
         say('Choose a logo file first.', 'warning');
         return;
      }
      reset('');
      var mine = run;
      panel.setAttribute('aria-busy', 'true');
      buttons.suggest.disabled = true;
      var source = file ? file.name : 'The current logo', made;
      say('Reading the colours: ' + source + '...', 'busy');
      (file ? readFile(file) : Promise.resolve(url)).then(loadImage).then(function (img) {
         made = build(sourceColours(pixels(img)));
         return new Promise(function (resolve, reject) {
            var themes = made.themes.map(function (t) { return JSON.stringify(t); });
            apex.server.process('LOGO_THEMES', { f01: themes }, { dataType: 'json' })
               .done(resolve).fail(function () { reject(new Error('LOGO_THEMES')); });
         });
      }).then(function (data) {
         if (mine !== run) { return; }
         if (!data || !data.suggestions) { throw new Error('LOGO_THEMES'); }
         render(data, made, source);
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
      if (!panel || !window.apex || !apex.item || !M) { return; }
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

'use strict';
// probe_contrast.js - diagnostic (module-v1 STEP 6): signs in temporary copies of the sample users, opens the first FIN and
// INV menu page from the portal and prints every axe color-contrast node (selector, colours, ratio). Changes nothing but
// its own temporary ZZPC_* users, which it removes. Usage: node tools/test/probe_contrast.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim()
  .replace(/\/?$/, '/');

(async () => {
  const run = 'PC';
  const made = await users.createAll(run);
  const password = users.readPassword(made.pwFile);
  const portal = (await apps.aliases()).portal.toLowerCase();
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    for (const u of made.users) {
      const page = await browser.newPage();
      await page.setViewport({ width: 1366, height: 768 });
      await page.goto(base + portal + '/login', { waitUntil: 'networkidle2' });
      await page.type('input[name="P9999_USERNAME"]', u.name);
      await page.type('input[name="P9999_PASSWORD"]', password);
      await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
      for (const app of ['FIN', 'INV']) {
        const link = await page.$(`.mpb[data-app="${app}"] .mgrid a[href]`);
        if (!link) { console.log(u.source + ' ' + app + ': not granted'); continue; }
        const href = await link.evaluate((e) => e.href);
        await page.goto(href, { waitUntil: 'networkidle2' });
        await page.evaluate(axeSource);
        const v = await page.evaluate(() => window.axe.run({ runOnly: ['color-contrast'] }).then((r) => r.violations
          .flatMap((x) => x.nodes.map((n) => n.target.join(' ') + ' | ' + (n.any[0] && n.any[0].data ?
            JSON.stringify(n.any[0].data) : '') + ' | ' + n.html.slice(0, 120)))));
        const theme = await page.evaluate(() => document.documentElement.getAttribute('data-ptl-theme') + '/' +
          document.documentElement.getAttribute('data-ptl-mode') + ' ' + location.pathname.split('/').slice(-2).join('/'));
        console.log(u.source + ' ' + app + ' [' + theme + ']: ' + v.length + ' node(s)');
        if (process.argv.includes('--variants')) {
          // every available theme variant applied the way the switcher does it (two attributes on <html>), then axe
          const variants = (await db.lines(
            `select t.theme_code || '|' || v.mode_code from ptl_theme t join ptl_theme_variant v on v.theme_code = t.theme_code ` +
            `where t.is_active = 'Y' and ptl_theme_pkg.is_available(t.theme_code) = 'Y' order by t.display_seq, v.mode_code desc;`))
            .map((r) => r.split('|'));
          for (const [code, mode] of variants) {
            await page.evaluate((c, m) => { document.documentElement.setAttribute('data-ptl-theme', c);
              document.documentElement.setAttribute('data-ptl-mode', m.toLowerCase()); }, code, mode);
            await new Promise((r) => setTimeout(r, 1500));   // colour transitions settle
            const n = await page.evaluate(() => window.axe.run({ runOnly: ['color-contrast'] }).then((r) => r.violations
              .flatMap((x) => x.nodes.map((nd) => nd.target.join(' ') + ' ' + JSON.stringify(nd.any[0] && nd.any[0].data)))));
            console.log('   VARIANT ' + code + '/' + mode + ': ' + n.length + (n.length ? ' - ' + n[0] : ''));
          }
        }
        v.forEach((l) => console.log('   ' + l));
        if (v.length && process.argv.includes('--trace')) {
          const t = await page.evaluate((sel) => {
            const out = [];
            for (let e = document.querySelector(sel); e && e !== document.body; e = e.parentElement) {
              const cs = getComputedStyle(e);
              out.push(e.tagName + '.' + String(e.className).trim().replace(/\s+/g, '.').slice(0, 90) + ' bg=' + cs.backgroundColor +
                ' bgimg=' + cs.backgroundImage.slice(0, 60) + ' color=' + cs.color);
            }
            const ul = document.querySelector(sel).closest('ul');
            const rules = [];
            for (const sh of document.styleSheets) {
              let rs; try { rs = sh.cssRules; } catch (e) { continue; }
              for (const r of rs) {
                if (!r.selectorText || !r.style) { continue; }
                let m = false; try { m = ul.matches(r.selectorText) || document.querySelector(sel).matches(r.selectorText); } catch (e) { m = false; }
                const decl = ['background-color', 'background', 'color', '--a-treeview-node-background-color'].map((k) => r.style.getPropertyValue(k) ? k + ':' + r.style.getPropertyValue(k) : '').filter(Boolean).join('; ');
                if (m && decl) { rules.push((sh.href || 'inline').split('/').pop().split('?')[0] + ' :: ' + r.selectorText.split(',').filter((x) => { try { return ul.matches(x) || document.querySelector(sel).matches(x); } catch (e) { return false; } }).join(' , ') + ' { ' + decl + ' }'); }
              }
            }
            out.push(...rules.map((x) => 'RULE ' + x));
            const cs = getComputedStyle(ul); out.push('VAR sel-bg=' + cs.getPropertyValue('--a-treeview-node-selected-background-color') + ' sel-text=' + cs.getPropertyValue('--a-treeview-node-selected-text-color'));
            const sheets = [...document.styleSheets].map((s) => (s.href || 'inline').split('/').pop().split('?')[0]);
            return out.concat(['sheets: ' + sheets.join(', ')]);
          }, v[0].split(' | ')[0]);
          t.forEach((l) => console.log('      ' + l));
          if (process.env.PROBE_JS) { (await page.evaluate(fs.readFileSync(process.env.PROBE_JS, 'utf8'))).forEach((l) => console.log('      JS ' + l)); }
          if (process.argv.includes('--once')) { break; }
        }
        await page.goBack({ waitUntil: 'networkidle2' });
      }
      await page.close();
    }
  } finally {
    await browser.close();
    await users.removeAll(run);
    users.shredPassword(made.pwFile);
    console.log('left ' + (await users.leftovers(run)));
  }
})().catch((e) => { console.error(e.message); process.exit(1); });

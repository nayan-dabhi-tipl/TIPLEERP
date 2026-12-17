'use strict';
// local-pages.js - the built-in pages (offline, server settings, about) under erptipl://app/, served from src/pages/.
// Only the files listed here exist. An own scheme instead of file:// keeps the pages away from the local disk.
const { protocol } = require('electron');
const fs = require('fs');
const path = require('path');

const SCHEME = 'erptipl';
const BASE = SCHEME + '://app/';
const TYPES = {
  'about.html': 'text/html; charset=utf-8',
  'about.js': 'text/javascript; charset=utf-8',
  'offline.html': 'text/html; charset=utf-8',
  'offline.js': 'text/javascript; charset=utf-8',
  'settings.html': 'text/html; charset=utf-8',
  'settings.js': 'text/javascript; charset=utf-8',
  'page.css': 'text/css; charset=utf-8',
  'icon.png': 'image/png'
};
const CSP = "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self'; base-uri 'none'; "
  + "form-action 'none'; frame-ancestors 'none'";

// before app ready
function registerScheme() {
  protocol.registerSchemesAsPrivileged([{ scheme: SCHEME, privileges: { standard: true, secure: true } }]);
}

// after app ready
function serve() {
  protocol.handle(SCHEME, async (request) => {
    const name = new URL(request.url).pathname.slice(1);
    if (!Object.hasOwn(TYPES, name)) {
      return new Response('Not found', { status: 404 });
    }
    const body = await fs.promises.readFile(path.join(__dirname, 'pages', name));
    return new Response(body, { headers: { 'content-type': TYPES[name], 'content-security-policy': CSP } });
  });
}

const isLocal = (url) => String(url).startsWith(BASE);

module.exports = { BASE, registerScheme, serve, isLocal };

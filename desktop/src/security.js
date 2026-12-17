'use strict';
// security.js - what the pages of the server may do: navigation, new windows, permissions (Phase 8, D-179).
const { shell } = require('electron');
const settings = require('./settings');

// copy buttons and full screen work; camera, microphone, location, notifications and everything else are refused
const ALLOWED_PERMISSIONS = new Set(['fullscreen', 'clipboard-sanitized-write']);
const EXTERNAL_PROTOCOLS = new Set(['https:', 'http:', 'mailto:', 'tel:']);

function parse(url) {
  try {
    return new URL(url);
  } catch (e) {
    return null;
  }
}

// also true for blob: addresses that a page of the server made
function isServer(url) {
  const server = settings.current().url;
  const target = parse(url);
  return Boolean(server && target) && target.origin === new URL(server).origin;
}

function openExternal(url) {
  const target = parse(url);
  if (target && EXTERNAL_PROTOCOLS.has(target.protocol)) {
    shell.openExternal(target.href).catch((e) => console.error('no program for this link: ' + e.message));
  }
}

function applySession(ses) {
  ses.setPermissionRequestHandler((contents, permission, callback) =>
    callback(ALLOWED_PERMISSIONS.has(permission) && isServer(contents.getURL())));
  ses.setPermissionCheckHandler((contents, permission, origin) =>
    ALLOWED_PERMISSIONS.has(permission) && isServer(origin));
  ses.setDevicePermissionHandler(() => false);
}

// onLocalAction(url): true when the address was a link of a built-in page (erptipl://...)
function guard(contents, { childOptions, onLocalAction }) {
  contents.on('will-frame-navigate', (event) => {
    const { url, isMainFrame, frame } = event;
    if (isServer(url)) {
      return;
    }
    if (isMainFrame) {
      event.preventDefault();
      if (!onLocalAction(url)) {
        openExternal(url);
      }
    } else if (frame && isServer(frame.url)) {
      // a link inside an APEX dialog (a frame with a page of the server); the first page of any other frame is left to
      // the Content-Security-Policy of the server
      event.preventDefault();
      openExternal(url);
    }
  });
  contents.on('will-redirect', (event) => {
    if (event.isMainFrame && !isServer(event.url)) {
      event.preventDefault();
      openExternal(event.url);
    }
  });
  contents.on('will-attach-webview', (event) => event.preventDefault());
  contents.setWindowOpenHandler(({ url }) => {
    // an empty window is filled by the page that opened it (print previews); its links are guarded too
    if (isServer(url) || url === 'about:blank' || url === '') {
      return { action: 'allow', overrideBrowserWindowOptions: childOptions() };
    }
    openExternal(url);
    return { action: 'deny' };
  });
}

module.exports = { applySession, guard, isServer, openExternal };

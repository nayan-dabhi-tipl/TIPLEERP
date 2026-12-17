'use strict';
// window-state.js - size, position and maximised state of the main window, kept in <user data folder>/window.json.
const { app, screen } = require('electron');
const fs = require('fs');
const path = require('path');

const DEFAULT = { width: 1280, height: 800 };

function file() {
  return path.join(app.getPath('userData'), 'window.json');
}

// the position is used only while enough of the window is on a connected display
function visible(b) {
  return screen.getAllDisplays().some(({ workArea: a }) =>
    Math.min(b.x + b.width, a.x + a.width) - Math.max(b.x, a.x) >= 100
    && b.y >= a.y && b.y <= a.y + a.height - 50);
}

function load() {
  try {
    const s = JSON.parse(fs.readFileSync(file(), 'utf8'));
    if (![s.x, s.y, s.width, s.height].every(Number.isFinite)) {
      return DEFAULT;
    }
    return visible(s) ? s : { width: s.width, height: s.height, maximized: s.maximized };
  } catch (e) {
    return DEFAULT; // first start
  }
}

function track(win) {
  win.on('close', () => {
    try {
      fs.writeFileSync(file(), JSON.stringify({ ...win.getNormalBounds(), maximized: win.isMaximized() }), 'utf8');
    } catch (e) {
      console.error('window.json could not be written: ' + e.message);
    }
  });
}

module.exports = { load, track };

'use strict';
// menu.js - the window menu with its shortcuts, and the right-click menu of the text fields (spelling suggestions).
const { Menu } = require('electron');

function windowMenu(actions) {
  const reload = (item, win) => actions.reload(win);
  return Menu.buildFromTemplate([
    {
      label: '&File',
      submenu: [
        { label: '&Print...', accelerator: 'CmdOrCtrl+P', click: (item, win) => actions.print(win) },
        { type: 'separator' },
        { label: '&Server settings...', click: () => actions.serverSettings() },
        { type: 'separator' },
        { label: '&Quit', role: 'quit' }
      ]
    },
    {
      label: '&View',
      submenu: [
        { label: '&Back', accelerator: 'Alt+Left', click: (item, win) => actions.back(win) },
        { label: '&Forward', accelerator: 'Alt+Right', click: (item, win) => actions.forward(win) },
        { label: '&Reload', accelerator: 'F5', click: reload },
        { label: 'Reload', accelerator: 'CmdOrCtrl+R', click: reload, visible: false },
        { type: 'separator' },
        { label: 'Zoom &in', role: 'zoomIn', accelerator: 'CmdOrCtrl+Plus' },
        { role: 'zoomIn', accelerator: 'CmdOrCtrl+=', visible: false },
        { role: 'zoomIn', accelerator: 'CmdOrCtrl+numadd', visible: false },
        { label: 'Zoom &out', role: 'zoomOut', accelerator: 'CmdOrCtrl+-' },
        { role: 'zoomOut', accelerator: 'CmdOrCtrl+numsub', visible: false },
        { label: '&Normal size', role: 'resetZoom', accelerator: 'CmdOrCtrl+0' },
        { type: 'separator' },
        { label: 'F&ull screen', role: 'togglefullscreen', accelerator: 'F11' }
      ]
    },
    {
      label: '&Help',
      submenu: [{ label: '&About ERP TIPL', click: () => actions.about() }]
    }
  ]);
}

function attachContextMenu(contents, getWindow) {
  contents.on('context-menu', (event, p) => {
    const items = [];
    if (p.misspelledWord) {
      for (const word of p.dictionarySuggestions) {
        items.push({ label: word, click: () => contents.replaceMisspelling(word) });
      }
      items.push(
        { label: 'Add to dictionary', click: () => contents.session.addWordToSpellCheckerDictionary(p.misspelledWord) },
        { type: 'separator' }
      );
    }
    if (p.isEditable) {
      items.push({ role: 'cut' }, { role: 'copy' }, { role: 'paste' }, { type: 'separator' }, { role: 'selectAll' });
    } else if (p.selectionText) {
      items.push({ role: 'copy' });
    }
    if (items.length) {
      Menu.buildFromTemplate(items).popup({ window: getWindow() });
    }
  });
}

module.exports = { windowMenu, attachContextMenu };

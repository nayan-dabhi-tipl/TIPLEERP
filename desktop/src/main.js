'use strict';
// main.js - ERP TIPL, the desktop window of the ERP portal (Phase 8, D-179). It shows the sign-in page of the portal and
// nothing of its own but the page "Cannot reach the ERP server", the server settings, About and the menu. It never sees or
// stores a password: the session is the cookie of the server, as in a browser.
const { app, BrowserWindow, Menu, dialog, ipcMain, nativeTheme, session } = require('electron');
const path = require('path');
const settings = require('./settings');
const windowState = require('./window-state');
const localPages = require('./local-pages');
const security = require('./security');
const { windowMenu, attachContextMenu } = require('./menu');
const { handleDownloads } = require('./downloads');
// the publisher and the company web address: the same values the packages and the Windows uninstall entry use
const { author: PUBLISHER, homepage: WEBSITE } = require('../package.json');

const TITLE = 'ERP TIPL';
const APP_ID = 'com.tavishinfotech.erptipl'; // same as appId in electron-builder.yml
const ICON = path.join(__dirname, 'pages', 'icon.png');
const ERR_ABORTED = -3; // the page was replaced by another one or became a download: not a failure

let mainWindow = null;
let settingsWindow = null;
let aboutWindow = null;
const failedUrl = new WeakMap(); // web contents -> the address to retry from the offline page

// ------------------------------------------------------------------ windows
function webPreferences(extra) {
  return {
    contextIsolation: true,
    nodeIntegration: false,
    sandbox: true,
    webSecurity: true,
    spellcheck: true,
    plugins: true, // the built-in PDF viewer, for reports shown in the window
    devTools: !app.isPackaged,
    ...extra
  };
}

function windowOptions(extra) {
  return {
    title: TITLE,
    icon: ICON,
    backgroundColor: nativeTheme.shouldUseDarkColors ? '#111827' : '#ffffff',
    ...extra
  };
}

function childOptions() {
  return windowOptions({ autoHideMenuBar: true, webPreferences: webPreferences() });
}

function load(contents, url) {
  contents.loadURL(url).catch(() => { /* reported by did-fail-load */ });
}

function showOffline(contents, url, reason) {
  failedUrl.set(contents, url);
  const server = url || settings.current().url || '';
  const query = new URLSearchParams({ address: server ? new URL(server).origin : '', reason });
  load(contents, localPages.BASE + 'offline.html?' + query);
}

function openStart(contents) {
  const { url } = settings.current();
  if (url) {
    load(contents, url);
  } else {
    showOffline(contents, '', 'No server address is set.');
  }
}

function retry(contents) {
  const url = failedUrl.get(contents);
  if (url) {
    load(contents, url);
  } else {
    openStart(contents);
  }
}

// the links of the offline page; true when the address belongs to the built-in pages
function localAction(contents, url) {
  if (!localPages.isLocal(url)) {
    return false;
  }
  if (localPages.isLocal(contents.getURL())) { // a page of the server may not use them: ignored
    const name = url.slice(localPages.BASE.length);
    if (name === 'retry') {
      retry(contents);
    } else if (name === 'start') {
      openStart(contents);
    } else if (name === 'server-settings') {
      openSettings();
    }
  }
  return true;
}

// every window with pages of the server: the main window and the windows these pages open
function setUpPortalWindow(win) {
  const contents = win.webContents;
  security.guard(contents, { childOptions, onLocalAction: (url) => localAction(contents, url) });
  attachContextMenu(contents, () => win);
  contents.on('did-create-window', (child) => {
    child.isPopup = true;
    setUpPortalWindow(child);
  });
  contents.on('did-fail-load', (event, code, description, url, isMainFrame) => {
    if (isMainFrame && code !== ERR_ABORTED && !localPages.isLocal(url)) {
      showOffline(contents, security.isServer(url) ? url : '', description || 'Error ' + code);
    }
  });
  contents.on('did-navigate', (event, url, status) => {
    if (status >= 500) {
      showOffline(contents, url, 'The server answered with error ' + status + '.');
    }
  });
  // APEX asks before unsaved changes are lost; Electron shows no question of its own and would just stay on the page
  contents.on('will-prevent-unload', (event) => {
    const choice = dialog.showMessageBoxSync(win, {
      type: 'question',
      title: TITLE,
      message: 'Leave this page?',
      detail: 'Changes you made may not be saved.',
      buttons: ['Leave', 'Stay'],
      defaultId: 1,
      cancelId: 1,
      noLink: true
    });
    if (choice === 0) {
      event.preventDefault(); // = do not prevent leaving
    }
  });
}

function createMainWindow() {
  const { x, y, width, height, maximized } = windowState.load();
  mainWindow = new BrowserWindow(windowOptions({
    x, y, width, height, minWidth: 480, minHeight: 480, webPreferences: webPreferences()
  }));
  if (maximized) {
    mainWindow.maximize();
  }
  windowState.track(mainWindow);
  mainWindow.on('page-title-updated', (event) => event.preventDefault()); // the title stays ERP TIPL
  mainWindow.on('closed', () => {
    mainWindow = null;
    app.quit(); // also closes the windows the portal opened
  });
  setUpPortalWindow(mainWindow);
  openStart(mainWindow.webContents);
}

// ------------------------------------------------------------------ server settings
function openSettings() {
  if (settingsWindow) {
    settingsWindow.focus();
    return;
  }
  settingsWindow = new BrowserWindow(windowOptions({
    title: 'Server settings - ' + TITLE,
    parent: mainWindow,
    modal: true,
    width: 640,
    height: 600,
    minimizable: false,
    maximizable: false,
    webPreferences: webPreferences({ plugins: false, preload: path.join(__dirname, 'settings-preload.js') })
  }));
  settingsWindow.removeMenu();
  settingsWindow.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  settingsWindow.webContents.on('will-navigate', (event) => event.preventDefault());
  settingsWindow.on('closed', () => { settingsWindow = null; });
  load(settingsWindow.webContents, localPages.BASE + 'settings.html');
}

// only the settings window may call these
function handleSettings(channel, handler) {
  ipcMain.handle(channel, (event, argument) => {
    if (!settingsWindow || event.sender !== settingsWindow.webContents
        || !event.senderFrame || !localPages.isLocal(event.senderFrame.url)) {
      throw new Error('not allowed');
    }
    return handler(argument);
  });
}

function registerSettings() {
  handleSettings('settings:get', () => ({ current: settings.current(), profiles: settings.profiles() }));
  handleSettings('settings:save', (choice) => {
    try {
      settings.save({ profile: String(choice && choice.profile), url: String((choice && choice.url) || '') });
    } catch (e) {
      return { error: e.message };
    }
    // after the answer is on its way: the settings window and the windows of the previous server close, the portal opens
    setImmediate(() => {
      if (settingsWindow) {
        settingsWindow.close();
      }
      BrowserWindow.getAllWindows().filter((win) => win.isPopup).forEach((win) => win.close());
      openStart(mainWindow.webContents);
    });
    return {};
  });
  handleSettings('settings:cancel', () => { setImmediate(() => settingsWindow && settingsWindow.close()); });
}

// ------------------------------------------------------------------ about
// a page and not a message box: a message box cannot hold a link
function openAbout() {
  if (aboutWindow) {
    aboutWindow.focus();
    return;
  }
  aboutWindow = new BrowserWindow(windowOptions({
    title: 'About ' + TITLE,
    parent: mainWindow,
    modal: true,
    width: 480,
    height: 460,
    minimizable: false,
    maximizable: false,
    webPreferences: webPreferences({ plugins: false })
  }));
  const { webContents } = aboutWindow;
  const close = () => setImmediate(() => aboutWindow && aboutWindow.close());
  const follow = (url) => {
    if (url === localPages.BASE + 'website') {
      security.openExternal(WEBSITE);
    } else if (url === localPages.BASE + 'close') {
      close();
    }
  };
  aboutWindow.removeMenu();
  webContents.on('will-navigate', (event) => {
    event.preventDefault();
    follow(event.url);
  });
  webContents.setWindowOpenHandler(({ url }) => {
    follow(url);
    return { action: 'deny' };
  });
  webContents.on('before-input-event', (event, input) => {
    if (input.type === 'keyDown' && input.code === 'Escape') {
      close();
    }
  });
  aboutWindow.on('closed', () => { aboutWindow = null; });
  const query = new URLSearchParams({
    name: TITLE + ' ' + app.getVersion(),
    publisher: PUBLISHER,
    website: WEBSITE,
    server: settings.current().url || 'not set'
  });
  load(webContents, localPages.BASE + 'about.html?' + query);
}

// ------------------------------------------------------------------ menu
const target = (win) => (win && win !== settingsWindow && win !== aboutWindow ? win : mainWindow);

const actions = {
  print: (win) => target(win).webContents.print({}, (ok, reason) => {
    if (!ok && reason && !/cancel/i.test(reason)) {
      dialog.showMessageBox(target(win), { type: 'error', title: TITLE, message: 'Printing failed.', detail: reason });
    }
  }),
  serverSettings: openSettings,
  back: (win) => target(win).webContents.navigationHistory.goBack(),
  forward: (win) => target(win).webContents.navigationHistory.goForward(),
  reload: (win) => {
    const { webContents } = target(win);
    if (localPages.isLocal(webContents.getURL())) {
      retry(webContents);
    } else {
      webContents.reload();
    }
  },
  about: openAbout
};

// ------------------------------------------------------------------ start
function start() {
  localPages.serve();
  security.applySession(session.defaultSession);
  session.defaultSession.setSpellCheckerLanguages(['en-GB', 'en-US']);
  handleDownloads(session.defaultSession);
  registerSettings();
  Menu.setApplicationMenu(windowMenu(actions));
  createMainWindow();
  // auto-update (later): start electron-updater here, see README "Later"
}

const remoteDebugging = ['remote-debugging-port', 'remote-debugging-pipe'].some((s) => app.commandLine.hasSwitch(s));
if (app.isPackaged && remoteDebugging) {
  app.exit(1); // the installed app has no developer tools, also not from outside
} else if (!app.requestSingleInstanceLock()) {
  app.quit(); // the first window comes to the front (second-instance)
} else {
  app.setAppUserModelId(APP_ID);
  localPages.registerScheme();
  app.on('second-instance', () => {
    if (mainWindow) {
      if (mainWindow.isMinimized()) {
        mainWindow.restore();
      }
      mainWindow.show();
      mainWindow.focus();
    }
  });
  app.on('window-all-closed', () => app.quit());
  app.whenReady().then(start);
}

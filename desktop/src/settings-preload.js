'use strict';
// settings-preload.js - the only preload: three calls for the built-in page Server settings. Pages of the server have none.
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('serverSettings', {
  get: () => ipcRenderer.invoke('settings:get'),
  save: (choice) => ipcRenderer.invoke('settings:save', choice),
  cancel: () => ipcRenderer.invoke('settings:cancel')
});

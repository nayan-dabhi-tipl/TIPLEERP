'use strict';
// downloads.js - every download asks where to save it (the save dialog of the system); a failed one is reported.
const { app, dialog, BrowserWindow } = require('electron');
const path = require('path');

function handleDownloads(ses) {
  ses.on('will-download', (event, item, contents) => {
    item.setSaveDialogOptions({ defaultPath: path.join(app.getPath('downloads'), item.getFilename()) });
    item.once('done', (doneEvent, state) => {
      const win = contents && !contents.isDestroyed() ? BrowserWindow.fromWebContents(contents) : null;
      // a window that was opened only for this download stays empty: close it
      const onlyForDownload = win && win.isPopup && !contents.getURL();
      if (state === 'interrupted') {
        const options = {
          type: 'error', title: 'ERP TIPL', message: 'The download did not finish.', detail: item.getFilename()
        };
        if (win && !onlyForDownload) {
          dialog.showMessageBox(win, options);
        } else {
          dialog.showMessageBox(options);
        }
      }
      if (onlyForDownload) {
        win.close();
      }
    });
  });
}

module.exports = { handleDownloads };

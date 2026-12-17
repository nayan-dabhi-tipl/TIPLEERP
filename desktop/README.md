# ERP TIPL - desktop app

A window for the ERP portal on Windows (and Linux), made with Electron. It opens the sign-in page of the portal; every
user signs in with their own portal account and sees only their own applications, which open in the same window. The app
holds no business logic and never sees or stores a password: the session is the cookie of the server, as in a browser.

| | |
|---|---|
| Name, version | ERP TIPL 1.0.0 |
| Publisher | Tavish Infotech, https://www.tavishinfotech.com/ |
| App id | `com.tavishinfotech.erptipl` |

## Folders

```
desktop/
  package.json          name, version, commands
  electron-builder.yml  packaging: Windows installer, AppImage, .deb, placeholders for signing and the Store
  config/default.json   server profiles DEV and PROD, the default profile
  build/                icon-master.png (the artwork) and the icons made from it
  scripts/              make_icons.py, set_profile.py
  src/                  main.js (windows), settings.js (address), security.js (links, permissions), menu.js,
                        downloads.js, window-state.js, local-pages.js, settings-preload.js
  src/pages/            built-in pages: "Cannot reach the ERP server", Server settings, About
  dist/                 the built files (not in git)
```

## Server address

No address is written in the code. The app uses the first of these that is usable:

1. The choice of the user, `server.json` in the user data folder (written by File > Server settings):
   - Windows: `%APPDATA%\ERP TIPL\server.json`
   - Linux: `~/.config/ERP TIPL/server.json`
   - content: `{"profile": "PROD"}` or `{"profile": "CUSTOM", "url": "https://..."}`
2. `defaultProfile` of `config/default.json`, packed into the app (now DEV).

The address of a profile is written before the build:

```
npm run profile                                        # DEV from ptl_env_config (INSTANCE_URL, portal alias), read only
npm run profile -- --profile PROD --url https://...    # an address given by hand
```

The first form needs `PTL_SQLCL` (the SQLcl program) and the saved connection `TIPLERP`. **PROD has no address yet**: it
is greyed out in Server settings until it is set here and the app is built again. For a production build also set
`defaultProfile` to `PROD`.

**Switch DEV / PROD on one computer:** File > Server settings, choose the server (or Other address, https only), Save and
reload. Deleting `server.json` goes back to the default profile. `window.json` in the same folder keeps the window size
and position.

## Build (Ubuntu)

Needs Node.js 22.12 or later. Everything goes to `desktop/dist/`.

```
cd desktop
npm install
npm run dev             # run from the source, with developer tools
npm run build:linux     # ERP TIPL-1.0.0.AppImage and erp-tipl_1.0.0_amd64.deb
npm run build:win       # ERP TIPL Setup 1.0.0.exe
npm run icons           # only after a change of build/icon-master.png (needs python3 with Pillow)
```

**The Windows build on Ubuntu needs Wine, once per computer** (it runs the half-built installer to write the uninstaller):

```
sudo apt install wine wine32:i386
```

(`sudo dpkg --add-architecture i386 && sudo apt update` first when apt does not know `wine32:i386`.) Without Wine the
build stops and may leave an `ERP TIPL Setup 1.0.0.exe` of less than 1 MB in `dist/`: that is an unfinished file, delete
it. The real installer is about 110 MB. On a Windows computer the same commands need no Wine.

A build that stops with `getaddrinfo EAI_AGAIN` could not look up the download server: start it again.

**Publisher and web address** are set once, in `author` and `homepage` of `package.json`. Help > About, the .deb and the
Windows uninstall entry (Settings > Apps) take them from there.

## Install

**Windows:** copy `ERP TIPL Setup 1.0.0.exe` to the PC and start it. It installs for the current user (no administrator
needed), lets you choose the folder, and makes a Start menu entry and a desktop shortcut. Remove it under Settings > Apps.

Until the installer is signed, Windows SmartScreen shows **"Windows protected your PC", publisher "Unknown publisher"**:
choose **More info > Run anyway**. Do this only for a file that comes directly from Tavish Infotech.

**Ubuntu, .deb (recommended):** `sudo apt install ./erp-tipl_1.0.0_amd64.deb`, start ERP TIPL from the applications;
remove with `sudo apt remove erp-tipl`. The package installs the AppArmor profile that the Chromium sandbox needs.

**Ubuntu, AppImage:** make it executable and start it. Ubuntu 24.04 and later do not let an AppImage use the sandbox;
its start script then adds `--no-sandbox` by itself. Use it for a quick look only and the .deb for daily work.

## Behaviour

- Links stay inside the address of the configured server. A link to another site opens in the default browser; pop-ups and
  downloads of the server work, a download asks where to save the file.
- A sign-in service on another address (for example Microsoft Entra, planned in Phase 03e) would open in the browser and
  not come back: the app needs a list of allowed sign-in addresses when that is introduced.
- Camera, microphone, location, notifications and every other permission are refused, except full screen and copying to the
  clipboard. Certificate errors are never ignored. The installed app has no developer tools. Only one window runs: a second
  start brings the first one to the front.
- Spelling is checked in English. Chromium downloads the dictionary once from a Google server; without internet access to it
  there are no spelling marks, everything else works.
- Keys: F5 or Ctrl+R reload, Ctrl+P print, Ctrl with + - 0 zoom, Alt+Left / Alt+Right back / forward, F11 full screen.

## Later

- **Code signing:** the place is marked in `electron-builder.yml` (`win`). The certificate and its password come from the
  environment of the build, never from this repository.
- **Auto-update:** add `electron-updater` as a dependency, a `publish` block in `electron-builder.yml`, and start it at the
  marked place in `start()` of `src/main.js`. Sign the app first.
- **Microsoft Store (Phase 9):** the `appx` block is prepared as a comment with the same app id and publisher; identity name
  and publisher (`CN=...`) come from Partner Center. The Store signs the package and does the updates, so a Store build has
  no own updater.

# Third-party notices

Open-source parts that are shipped with the portal. Everything is a static file of the applications; nothing is loaded from the
internet when the portal runs.

| Part | Version | Copyright | Licence | Shipped as |
|---|---|---|---|---|
| [Material Color Utilities](https://github.com/material-foundation/material-color-utilities) (`@material/material-color-utilities`) | 0.4.0 | 2021-2025 Google LLC | Apache License 2.0, [full text](core/assets/dist/ptl-material-color-LICENSE.txt) | `ptl-material-color.<version>.min.js` and `ptl-material-color-LICENSE.txt` in the Admin Console |
| Inter (font) | see the licence file | The Inter Project Authors | SIL Open Font License 1.1, [full text](core/assets/fonts/Inter-OFL-LICENSE.txt) | woff2 files of the core applications |
| Montserrat (font) | see the licence file | The Montserrat Project Authors | SIL Open Font License 1.1, [full text](core/assets/fonts/Montserrat-OFL-LICENSE.txt) | woff2 files of the core applications |

**Changes to Material Color Utilities:** only the functions that the portal uses are bundled and minified, and the calls of
`Math.random` are replaced by a fixed sequence (`core/tools/js-build/seeded-random.js`), so that one logo always gives the same
colours. The source is otherwise unchanged. The version is pinned in `core/tools/js-build/package-lock.json`.

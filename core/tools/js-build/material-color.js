// material-color.js - entry of the bundle ptl-material-color.<ADMIN_VERSION>.min.js (Phase 5 fix 5-2, D-181).
// Only the parts of Google's Material Color Utilities that ptl-logo-theme.js uses; core/tools/build-assets.sh bundles them
// with the licence notice. The page gets one global object: ptlMaterialColor. Nothing is loaded at run time.
export {
   QuantizerCelebi, Score, Hct, TonalPalette, Contrast, SchemeFidelity, SchemeContent, SchemeTonalSpot, SchemeVibrant,
   SchemeMonochrome, argbFromRgb, argbFromHex, hexFromArgb, differenceDegrees
} from '@material/material-color-utilities';
export { restartRandom } from './seeded-random.js';

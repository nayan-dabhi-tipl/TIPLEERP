#!/usr/bin/env bash
# build-assets.sh - dev-only tool: minifies and versions the portal CSS and JS (D-060).
# Needs Node (npx esbuild). It is NEVER needed at runtime or at install time: both the sources in core/assets/ and the
# minified files in core/assets/dist/ are committed, and the APEX application carries the minified files.
# Usage (from the repository root):  core/tools/build-assets.sh
# The default theme block of the css files is generated first (core/tools/gen_theme_defaults.py, D-087 H-05).
# Output: core/assets/dist/portal.<VERSION>.min.css/js, ptl-admin.<VERSION>.min.css/js (Admin Console), ptl-login.<VERSION>.min.css and
# ptl-theme-switcher.<VERSION>.min.css/js, ptl-ut.<VERSION>.min.css (Universal Theme mapping), ptl-design.<VERSION>.min.css
# (design profiles) and ptl-theme-boot.<VERSION>.min.js (head script of the profile attributes), then copies
# into core/apex/ptl-portal/shared-components/static-files/ (the portal also gets the licences) and of the sign-in css and
# the two fonts into the static files of ptl-master, ptl-starter (the reference of sync_apps.py, D-128), demo-fin and demo-inv
# (static files cannot be subscribed).
set -euo pipefail
cd "$(dirname "$0")/../.."
version="$(tr -d '[:space:]' < core/assets/VERSION)"
# the default theme (the only colour literals of the css) is generated from the core theme seed first
python3 core/tools/gen_theme_defaults.py
mkdir -p core/assets/dist
npx --yes esbuild@0.28.2 core/assets/css/portal.css --minify --outfile="core/assets/dist/portal.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/css/ptl-login.css --minify --outfile="core/assets/dist/ptl-login.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/portal.js --minify --target=es2018 --outfile="core/assets/dist/portal.${version}.min.js"
npx --yes esbuild@0.28.2 core/assets/css/ptl-ut.css --minify --outfile="core/assets/dist/ptl-ut.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/css/ptl-theme-switcher.css --minify --outfile="core/assets/dist/ptl-theme-switcher.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/ptl-theme-switcher.js --minify --target=es2018 --outfile="core/assets/dist/ptl-theme-switcher.${version}.min.js"
# module-v2 PART B: design profiles (the look of the premium themes) and the boot script in the head
npx --yes esbuild@0.28.2 core/assets/css/ptl-design.css --minify --outfile="core/assets/dist/ptl-design.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/ptl-theme-boot.js --minify --target=es2018 --outfile="core/assets/dist/ptl-theme-boot.${version}.min.js"
# module-v2 PART D (Phase 04 full): the application menu of the business applications (starter, kept by sync_apps.py)
npx --yes esbuild@0.28.2 core/assets/css/ptl-shell.css --minify --outfile="core/assets/dist/ptl-shell.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/ptl-shell.js --minify --target=es2018 --outfile="core/assets/dist/ptl-shell.${version}.min.js"
# Phase 11 (D-183): the design system of every application
npx --yes esbuild@0.28.2 core/assets/css/ptl-ui.css --minify --outfile="core/assets/dist/ptl-ui.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/ptl-ui.js --minify --target=es2018 --outfile="core/assets/dist/ptl-ui.${version}.min.js"
# module-v1 STEP 5: the Admin Console PTL-ADMIN
# UI fix 1: the Admin Console files carry their own version (core/assets/ADMIN_VERSION): a new file name for every console
# change, so no browser keeps an old copy, without renaming the files of every other application
admin_version="$(tr -d '[:space:]' < core/assets/ADMIN_VERSION)"
npx --yes esbuild@0.28.2 core/assets/css/ptl-admin.css --minify --outfile="core/assets/dist/ptl-admin.${admin_version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/ptl-admin.js --minify --target=es2018 --outfile="core/assets/dist/ptl-admin.${admin_version}.min.js"
# Fix C-1: the Ajax loading of the access pages (User app access, Users of my app), linked by those pages only
npx --yes esbuild@0.28.2 core/assets/js/ptl-access.js --minify --target=es2018 --outfile="core/assets/dist/ptl-access.${admin_version}.min.js"
# Phase 5 (D-181): theme suggestion from the logo, linked by Branding, Register application and App settings
npx --yes esbuild@0.28.2 core/assets/js/ptl-logo-theme.js --minify --target=es2018 --outfile="core/assets/dist/ptl-logo-theme.${admin_version}.min.js"
# Phase 5 fix 5-2 (D-181): Google's Material Color Utilities, pinned in core/tools/js-build/package-lock.json and bundled
# into one file; the licence (Apache-2.0) goes with it. node_modules is not in git and never shipped.
(cd core/tools/js-build && { [ -d node_modules ] || npm ci --silent; })
mcu="core/tools/js-build/node_modules/@material/material-color-utilities"
mcu_version="$(node -p "require('./${mcu}/package.json').version")"
npx --yes esbuild@0.28.2 core/tools/js-build/material-color.js --bundle --minify --target=es2018 --format=iife \
   --global-name=ptlMaterialColor --legal-comments=none \
   --define:Math.random=ptlRandom --inject:core/tools/js-build/seeded-random.js \
   --banner:js="/*! Material Color Utilities ${mcu_version} | Copyright 2021-2025 Google LLC | Apache-2.0, see ptl-material-color-LICENSE.txt | bundled and minified for ptl ${admin_version} */" \
   --outfile="core/assets/dist/ptl-material-color.${admin_version}.min.js"
cp "${mcu}/LICENSE" core/assets/dist/ptl-material-color-LICENSE.txt
target="core/apex/ptl-portal/shared-components/static-files"
mkdir -p "${target}"
cp "core/assets/dist/portal.${version}.min.css" "core/assets/dist/portal.${version}.min.js" \
   "core/assets/dist/ptl-theme-switcher.${version}.min.css" "core/assets/dist/ptl-theme-switcher.${version}.min.js" \
   "core/assets/dist/ptl-ut.${version}.min.css" "core/assets/dist/ptl-design.${version}.min.css" \
   "core/assets/dist/ptl-theme-boot.${version}.min.js" "${target}/"
cp core/assets/fonts/*.woff2 core/assets/fonts/*.txt "${target}/"
for app in core/apex/ptl-portal core/apex/ptl-master core/apex/ptl-starter core/apex/ptl-admin samples/demo/apex/demo-fin samples/demo/apex/demo-inv; do
   dir="${app}/shared-components/static-files"
   mkdir -p "${dir}"
   cp "core/assets/dist/ptl-login.${version}.min.css" core/assets/fonts/*.woff2 "${dir}/"
   if [[ "${app}" == core/apex/* ]]; then
      cp "core/assets/dist/ptl-theme-switcher.${version}.min.css" \
         "core/assets/dist/ptl-theme-switcher.${version}.min.js" "core/assets/dist/ptl-ut.${version}.min.css" \
         "core/assets/dist/ptl-design.${version}.min.css" "core/assets/dist/ptl-theme-boot.${version}.min.js" \
         "core/assets/dist/ptl-ui.${version}.min.css" "core/assets/dist/ptl-ui.${version}.min.js" "${dir}/"
   fi
   if [[ "${app}" == core/apex/ptl-starter ]]; then
      cp "core/assets/dist/ptl-shell.${version}.min.css" "core/assets/dist/ptl-shell.${version}.min.js" "${dir}/"
   fi
   if [[ "${app}" == core/apex/ptl-admin ]]; then
      cp "core/assets/dist/ptl-admin.${admin_version}.min.css" "core/assets/dist/ptl-admin.${admin_version}.min.js" \
         "core/assets/dist/ptl-access.${admin_version}.min.js" \
         "core/assets/dist/ptl-material-color.${admin_version}.min.js" core/assets/dist/ptl-material-color-LICENSE.txt \
         "core/assets/dist/ptl-logo-theme.${admin_version}.min.js" "${dir}/"
   fi
   # the static theme rules are not versioned (ptl-theme.css); master and the sample applications carry a copy
   if [ -f "${dir}/ptl-theme.css" ]; then cp core/assets/css/ptl-theme.css "${dir}/ptl-theme.css"; fi
done
echo "built version ${version}"

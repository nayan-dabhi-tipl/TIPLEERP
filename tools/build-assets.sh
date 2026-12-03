#!/usr/bin/env bash
# build-assets.sh - dev-only tool: minifies and versions the portal CSS and JS (D-060).
# Needs Node (npx esbuild). It is NEVER needed at runtime or at install time: both the sources in assets/ and the
# minified files in assets/dist/ are committed, and the APEX application carries the minified files.
# Usage (from the repository root):  tools/build-assets.sh
# Output: assets/dist/portal.<VERSION>.min.css, portal.<VERSION>.min.js and ptl-login.<VERSION>.min.css, then a copy
# into apex/ptl-portal/shared-components/static-files/ (the portal also gets the licences) and of the sign-in css and
# the two fonts into the static files of ptl-master, demo-fin and demo-inv (static files cannot be subscribed).
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(tr -d '[:space:]' < assets/VERSION)"
mkdir -p assets/dist
npx --yes esbuild@0.28.2 assets/css/portal.css --minify --outfile="assets/dist/portal.${version}.min.css"
npx --yes esbuild@0.28.2 assets/css/ptl-login.css --minify --outfile="assets/dist/ptl-login.${version}.min.css"
npx --yes esbuild@0.28.2 assets/js/portal.js --minify --target=es2018 --outfile="assets/dist/portal.${version}.min.js"
target="apex/ptl-portal/shared-components/static-files"
mkdir -p "${target}"
cp "assets/dist/portal.${version}.min.css" "assets/dist/portal.${version}.min.js" "${target}/"
cp assets/fonts/*.woff2 assets/fonts/*.txt "${target}/"
for app in ptl-portal ptl-master demo-fin demo-inv; do
   dir="apex/${app}/shared-components/static-files"
   mkdir -p "${dir}"
   cp "assets/dist/ptl-login.${version}.min.css" assets/fonts/*.woff2 "${dir}/"
done
echo "built version ${version}"

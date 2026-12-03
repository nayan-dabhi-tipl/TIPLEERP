#!/usr/bin/env bash
# build-assets.sh - dev-only tool: minifies and versions the portal CSS and JS (D-060).
# Needs Node (npx esbuild). It is NEVER needed at runtime or at install time: both the sources in core/assets/ and the
# minified files in core/assets/dist/ are committed, and the APEX application carries the minified files.
# Usage (from the repository root):  core/tools/build-assets.sh
# Output: core/assets/dist/portal.<VERSION>.min.css, portal.<VERSION>.min.js and ptl-login.<VERSION>.min.css, then a copy
# into core/apex/ptl-portal/shared-components/static-files/ (the portal also gets the licences) and of the sign-in css and
# the two fonts into the static files of ptl-master, demo-fin and demo-inv (static files cannot be subscribed).
set -euo pipefail
cd "$(dirname "$0")/../.."
version="$(tr -d '[:space:]' < core/assets/VERSION)"
mkdir -p core/assets/dist
npx --yes esbuild@0.28.2 core/assets/css/portal.css --minify --outfile="core/assets/dist/portal.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/css/ptl-login.css --minify --outfile="core/assets/dist/ptl-login.${version}.min.css"
npx --yes esbuild@0.28.2 core/assets/js/portal.js --minify --target=es2018 --outfile="core/assets/dist/portal.${version}.min.js"
target="core/apex/ptl-portal/shared-components/static-files"
mkdir -p "${target}"
cp "core/assets/dist/portal.${version}.min.css" "core/assets/dist/portal.${version}.min.js" "${target}/"
cp core/assets/fonts/*.woff2 core/assets/fonts/*.txt "${target}/"
for app in core/apex/ptl-portal core/apex/ptl-master samples/demo/apex/demo-fin samples/demo/apex/demo-inv; do
   dir="${app}/shared-components/static-files"
   mkdir -p "${dir}"
   cp "core/assets/dist/ptl-login.${version}.min.css" core/assets/fonts/*.woff2 "${dir}/"
done
echo "built version ${version}"

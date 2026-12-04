#!/usr/bin/env bash
# Scratch folder for test passwords and count snapshots: ~/.cache/ptl-test (mode 700), files mode 600.
# Usage: tools/test_scratch.sh dir            create the folder (700) and print its path
#        tools/test_scratch.sh file <name>    create an empty file <name> inside it (600) and print its path
#        tools/test_scratch.sh check          verify the modes (exit 1 if the folder is not 700 or a file is not 600)
# Never prints a file's content. Tests write passwords only into files made with "file".
set -euo pipefail
dir="${HOME}/.cache/ptl-test"
mkdir -p "${dir}"
chmod 700 "${dir}"
case "${1:-}" in
  dir) echo "${dir}" ;;
  file)
    name="${2:?file name required}"
    case "${name}" in */*|.*) echo "test_scratch.sh: plain file name only" >&2; exit 2 ;; esac
    ( umask 077; : >> "${dir}/${name}" )
    chmod 600 "${dir}/${name}"
    echo "${dir}/${name}" ;;
  check)
    [ "$(stat -c %a "${dir}")" = "700" ] || { echo "folder is not 700" >&2; exit 1; }
    bad=$(find "${dir}" -type f ! -perm 600 | wc -l)
    [ "${bad}" = "0" ] || { echo "${bad} file(s) are not 600" >&2; exit 1; }
    echo "OK: folder 700, files 600" ;;
  *) echo "usage: $0 dir | file <name> | check" >&2; exit 2 ;;
esac

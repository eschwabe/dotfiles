#!/usr/bin/env bash
# Parse every shell script, JSON and TOML file without running it.
# Needs bash and Python 3.11 or newer.
set -uo pipefail
root=$(git rev-parse --show-toplevel) || exit 1
cd "$root" || exit 1
files=$(git ls-files) || exit 1
[ -n "$files" ] || { echo "No tracked files found in $root"; exit 1; }

failed=0
check() {
  "$@" || { echo "FAILED: $*"; failed=1; }
}

while IFS= read -r file; do
  case "$file" in
    *.json) check python3 -c 'import json, sys; json.load(open(sys.argv[1]))' "$file" ;;
    *.toml) check python3 -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' "$file" ;;
    *)
      case "$(head -n 1 "$file" | tr -d '\0')" in
        '#!'*bash*) check bash -n "$file" ;;
      esac
      ;;
  esac
done <<<"$files"

exit "$failed"

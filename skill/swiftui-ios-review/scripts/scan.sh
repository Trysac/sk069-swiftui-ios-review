#!/bin/sh
# Usage: sh scan.sh <file-or-dir>
# Lite scanner for SwiftUI code. Prints file:line: RULE message.
# Exit 0 no findings, 1 findings, 2 usage or input error.
set -eu
target=${1:-}
[ -n "$target" ] || { echo "usage: sh scan.sh <file-or-dir>" >&2; exit 2; }
[ -e "$target" ] || { echo "error: cannot read $target" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
if [ -d "$target" ]; then
  files=$(find "$target" -name '*.swift' -type f | LC_ALL=C sort)
else
  files=$target
fi
[ -n "$files" ] || { echo "error: no .swift files under $target" >&2; exit 2; }
found=0
for file in $files; do
  out=$(awk -f "$here/scan.awk" "$file")
  if [ -n "$out" ]; then
    echo "$out"
    found=1
  fi
done
exit $found

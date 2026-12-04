#!/bin/sh
# Local checks for sk069-swiftui-ios-review. Swift build and tests run only when
# a Swift toolchain is on PATH (CI on macos-latest always runs them).
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
fail=0
step() { printf '== %s\n' "$1"; }

step "lite scanner: positive fixture must report every line rule"
pos=$(sh skill/swiftui-ios-review/scripts/scan.sh testdata/positive || true)
if [ -z "$pos" ]; then
  echo "FAIL: positive fixture produced no findings"; fail=1
else
  for r in R01 R02 R03 R04 R06 R08; do
    printf '%s\n' "$pos" | grep -q "SK069-$r" || { echo "FAIL: missing $r"; fail=1; }
  done
  echo "ok: $(printf '%s\n' "$pos" | wc -l | tr -d ' ') findings"
fi

step "lite scanner: clean fixtures must be silent"
for f in testdata/negative/*.swift; do
  if out=$(sh skill/swiftui-ios-review/scripts/scan.sh "$f"); then
    echo "ok: $f"
  else
    echo "FAIL: $f"; echo "$out"; fail=1
  fi
done

step "lite scanner: deterministic output"
a=$(sh skill/swiftui-ios-review/scripts/scan.sh testdata/positive || true)
b=$(sh skill/swiftui-ios-review/scripts/scan.sh testdata/positive || true)
[ "$a" = "$b" ] && echo "ok" || { echo "FAIL: output differs between runs"; fail=1; }

step "swift build and test"
if command -v swift >/dev/null 2>&1; then
  swift build && swift test || fail=1
else
  echo "SKIP: swift not on PATH (CI runs it on macos-latest)"
fi

if [ "$fail" -ne 0 ]; then echo "CHECKS FAILED"; exit 1; fi
echo "ALL CHECKS PASSED"

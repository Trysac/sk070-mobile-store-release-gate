#!/bin/sh
# Local checks for sk070-mobile-store-release-gate. Swift build and tests run only
# when a Swift toolchain is on PATH (CI on macos-latest always runs them).
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
gate=skill/mobile-store-release-gate/scripts/gate.sh
fail=0

expect_rules() { # label output rules...
  label=$1; out=$2; shift 2
  for r in "$@"; do
    printf '%s\n' "$out" | grep -q "SK070-$r" || { echo "FAIL: $label missing $r"; fail=1; }
  done
}

echo "== lite gate: ios-bad must report iOS rules"
ios_bad=$(sh "$gate" testdata/ios-bad --platform ios || true)
expect_rules ios-bad "$ios_bad" R01 R02 R03 R07 R08 && echo "ok"

echo "== lite gate: android-bad must report Android rules"
android_bad=$(sh "$gate" testdata/android-bad --platform both || true)
expect_rules android-bad "$android_bad" R03 R04 R05 R06 R07 R08 && echo "ok"

echo "== lite gate: compliant fixtures must be clean"
for pair in "ios-ok:ios" "android-ok:android"; do
  d=${pair%%:*}; p=${pair#*:}
  if out=$(sh "$gate" "testdata/$d" --platform "$p" 2>&1); then echo "ok: $d"
  else echo "FAIL: $d (exit $?)"; printf 'output was:
%s
' "$out"; fail=1; fi
done

echo "== lite gate: deterministic output"
a=$(sh "$gate" testdata/android-bad --platform both || true)
b=$(sh "$gate" testdata/android-bad --platform both || true)
[ "$a" = "$b" ] && echo "ok" || { echo "FAIL: output differs"; fail=1; }

echo "== swift build and test"
if command -v swift >/dev/null 2>&1; then
  swift build && swift test || fail=1
else
  echo "SKIP: swift not on PATH (CI runs it on macos-latest)"
fi

if [ "$fail" -ne 0 ]; then echo "CHECKS FAILED"; exit 1; fi
echo "ALL CHECKS PASSED"

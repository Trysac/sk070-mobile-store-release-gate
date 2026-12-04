#!/bin/sh
# Lite store gate. Usage: sh gate.sh <path> --platform ios|android|both [--policy policy-data.json]
# Exit 0 no findings, 1 findings, 2 usage or input error. Paths with spaces are not supported.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=${1:-}
[ -n "$root" ] || { echo "usage: sh gate.sh <path> --platform ios|android|both [--policy file]" >&2; exit 2; }
shift
platform=""
policy="policy-data.json"
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || { echo "missing value for $1" >&2; exit 2; }
  case $1 in
    --platform) platform=$2 ;;
    --policy) policy=$2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift 2
done
case $platform in ios|android|both) ;; *) echo "--platform needs ios, android or both" >&2; exit 2 ;; esac
[ -d "$root" ] || { echo "error: not a directory: $root" >&2; exit 2; }
[ -f "$policy" ] || { echo "error: policy file not found: $policy" >&2; exit 2; }

num() { sed -n "s/.*\"$1\"[^0-9]*\([0-9][0-9]*\).*/\1/p" "$policy"; }
minsdk=$(num minTargetSdk)
ios_title=$(num 'ios.title')
ios_subtitle=$(num 'ios.subtitle')
android_title=$(num 'android.title')
android_short=$(num 'android.shortDescription')
for v in "$minsdk" "$ios_title" "$ios_subtitle" "$android_title" "$android_short"; do
  [ -n "$v" ] || { echo "error: $policy is missing a value" >&2; exit 2; }
done

files=$(find "$root" -type f | grep -vE '/(\.[^/]+|Pods|build|DerivedData|Packages|node_modules)/' | LC_ALL=C sort || true)
has_plist=0; first_plist=""; has_meta=0; privacy_file=/dev/null
for f in $files; do
  case $f in
    */Info.plist) [ "$has_plist" -eq 1 ] || first_plist=$f; has_plist=1 ;;
    */PrivacyInfo.xcprivacy) privacy_file=$f ;;
    */store-metadata.json) has_meta=1 ;;
  esac
done

run() { # kind file
  flat=$(tr '\n' ' ' < "$2")
  printf '%s\n' "$flat" | awk -v kind="$1" -v file="$2" -v platform="$platform" \
    -v minsdk="$minsdk" -v ios_title="$ios_title" -v ios_subtitle="$ios_subtitle" \
    -v android_title="$android_title" -v android_short="$android_short" -f "$here/gate.awk"
}

swift_check() { # file
  for pair in "UserDefaults:NSPrivacyAccessedAPICategoryUserDefaults" \
              "systemUptime:NSPrivacyAccessedAPICategorySystemBootTime"; do
    api=${pair%%:*}; category=${pair#*:}
    if grep -q "$api" "$1" && ! grep -q "$category" "$privacy_file"; then
      echo "$1:1: SK070-R02 $api used without $category in the privacy manifest"
    fi
  done
}

# A function, not $( ), because bash 3.2 (macOS) misparses case patterns inside command substitution.
scan() {
  for f in $files; do
    case $f in
      */Info.plist) [ "$platform" = android ] || run plist "$f" ;;
      */AndroidManifest.xml) [ "$platform" = ios ] || run manifest "$f" ;;
      */build.gradle|*/build.gradle.kts) [ "$platform" = ios ] || run gradle "$f" ;;
      */store-metadata.json) run meta "$f" ;;
      *.swift) [ "$platform" = android ] || swift_check "$f" ;;
    esac
  done
  if [ "$platform" != android ] && [ "$has_plist" -eq 1 ] && [ "$privacy_file" = /dev/null ]; then
    echo "$first_plist:1: SK070-R02 PrivacyInfo.xcprivacy is missing"
  fi
  [ "$has_meta" -eq 1 ] || echo "store-metadata.json:1: SK070-R08 store-metadata.json not found"
}
out=$(scan)

if [ -n "$out" ]; then
  printf '%s\n' "$out"
  exit 1
fi
echo "no findings"

# Lite store-gate scanner. gate.sh passes one flattened line per file (newlines joined by spaces).
# Variables from -v: kind (plist|manifest|gradle|meta), file, platform, minsdk,
# ios_title, ios_subtitle, android_title, android_short.
# Text analysis only. The input is never executed.
function report(rule, msg) { printf "%s:1: %s %s\n", file, rule, msg }
function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
function field(s, key,   v) {
  found = 0
  if (match(s, "\"" key "\"[ ]*:[ ]*\"[^\"]*\"")) {
    found = 1
    v = substr(s, RSTART, RLENGTH)
    sub(/^[^:]*:[ ]*"/, "", v)
    sub(/"$/, "", v)
    return v
  }
  return ""
}
function plist(s,   t, m, key, val, pos, len) {
  t = s
  while (match(t, /<key>NS[A-Za-z]+UsageDescription<\/key>[ ]*<string>[^<]*<\/string>/)) {
    pos = RSTART; len = RLENGTH
    m = substr(t, pos, len)
    key = m; sub(/^<key>/, "", key); sub(/<\/key>.*$/, "", key)
    val = m; sub(/^.*<string>/, "", val); sub(/<\/string>$/, "", val)
    val = trim(val)
    if (length(val) < 15 || index(" please permission access camera location microphone ", " " tolower(val) " ") > 0)
      report("SK070-R01", key " is empty or generic")
    t = substr(t, pos + len)
  }
  if (s ~ /<key>NSAllowsArbitraryLoads<\/key>[ ]*<true[ ]*\/>/)
    report("SK070-R03", "NSAllowsArbitraryLoads is enabled")
}
function manifest(s,   t, tag, rest, name, close_at, body, n, perms, comments, i, e, v, pos, len) {
  if (s ~ /usesCleartextTraffic[ ]*=[ ]*"true"/)
    report("SK070-R03", "usesCleartextTraffic is true")
  t = s
  while (match(t, /<(activity|activity-alias|service|receiver|provider)[ >\/][^>]*>/)) {
    tag = substr(t, RSTART, RLENGTH)
    rest = substr(t, RSTART + RLENGTH)
    name = tag; sub(/^</, "", name); sub(/[ >\/].*$/, "", name)
    close_at = index(rest, "</" name ">")
    body = close_at > 0 ? substr(rest, 1, close_at - 1) : rest
    if (index(body, "<intent-filter") > 0 && index(tag, "android:exported") == 0)
      report("SK070-R04", name " has an intent-filter without android:exported")
    t = rest
  }
  n = split("ACCESS_BACKGROUND_LOCATION READ_SMS RECEIVE_SMS SEND_SMS MANAGE_EXTERNAL_STORAGE READ_CALL_LOG", perms, " ")
  comments = ""
  t = s
  while ((pos = index(t, "<!--")) > 0) {
    rest = substr(t, pos + 4)
    e = index(rest, "-->")
    if (e == 0) break
    comments = comments " " substr(rest, 1, e - 1)
    t = substr(rest, e + 3)
  }
  for (i = 1; i <= n; i++)
    if (index(s, "android.permission." perms[i]) > 0 && index(comments, perms[i]) == 0)
      report("SK070-R05", perms[i] " has no justification comment")
  t = s
  while (match(t, /android:targetSdkVersion[ ]*=[ ]*"[0-9]+"/)) {
    pos = RSTART; len = RLENGTH
    v = substr(t, pos, len)
    sub(/^[^"]*"/, "", v); sub(/"$/, "", v)
    if (v + 0 < minsdk + 0) report("SK070-R06", "targetSdkVersion " v " is below " minsdk)
    t = substr(t, pos + len)
  }
}
function gradle(s,   t, v, pos, len) {
  t = s
  while (match(t, /targetSdk[ ]*=?[ ]*[0-9]+/)) {
    pos = RSTART; len = RLENGTH
    v = substr(t, pos, len)
    sub(/^targetSdk[ ]*=?[ ]*/, "", v)
    if (v + 0 < minsdk + 0) report("SK070-R06", "targetSdk " v " is below " minsdk)
    t = substr(t, pos + len)
  }
}
function meta(s,   v) {
  if (platform != "android") {
    v = field(s, "title")
    if (found && length(v) > ios_title + 0) report("SK070-R07", "title has " length(v) " characters; iOS limit is " ios_title)
    v = field(s, "subtitle")
    if (found && length(v) > ios_subtitle + 0) report("SK070-R07", "subtitle has " length(v) " characters; limit is " ios_subtitle)
  }
  if (platform != "ios") {
    v = field(s, "title")
    if (found && length(v) > android_title + 0) report("SK070-R07", "title has " length(v) " characters; Android limit is " android_title)
    v = field(s, "shortDescription")
    if (found && length(v) > android_short + 0) report("SK070-R07", "shortDescription has " length(v) " characters; limit is " android_short)
  }
  v = field(s, "privacyPolicyUrl")
  if (!found || trim(v) == "") report("SK070-R08", "privacyPolicyUrl is empty or missing")
  if (index(s, "\"dataDeclaration\"") == 0) report("SK070-R08", "dataDeclaration is missing")
}
{
  if (kind == "plist") plist($0)
  else if (kind == "manifest") manifest($0)
  else if (kind == "gradle") gradle($0)
  else if (kind == "meta") meta($0)
}

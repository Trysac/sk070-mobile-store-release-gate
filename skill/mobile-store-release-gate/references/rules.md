# Rules

- SK070-R01: iOS usage description (`NS*UsageDescription`) is shorter than 15 characters or only a generic word. Write the purpose the user sees.
- SK070-R02: `PrivacyInfo.xcprivacy` is missing, or code uses a required-reason API (UserDefaults, systemUptime) without declaring its category.
- SK070-R03: `NSAllowsArbitraryLoads` is true, or `usesCleartextTraffic="true"`. Use HTTPS.
- SK070-R04: an Android component has an intent-filter and no `android:exported`. Declare it explicitly.
- SK070-R05: a sensitive permission (background location, SMS, all files, call log) has no XML comment that names it. Write the justification next to the permission.
- SK070-R06: `targetSdkVersion` or `targetSdk` is below `minTargetSdk` in `policy-data.json`.
- SK070-R07: store text is longer than the limit in `policy-data.json`.
- SK070-R08: `store-metadata.json` is missing, has no `privacyPolicyUrl`, or has no `dataDeclaration`.

Limits in `policy-data.json` are data. Keep their date and source current.

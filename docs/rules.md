# Rules

| Id | Severity | Check |
|----|----------|-------|
| SK070-R01 | warning | iOS usage description (`NS*UsageDescription`) shorter than 15 characters or generic |
| SK070-R02 | error | `PrivacyInfo.xcprivacy` missing, or a required-reason API used without its category declared |
| SK070-R03 | error | `NSAllowsArbitraryLoads` true (iOS) or `usesCleartextTraffic="true"` (Android) |
| SK070-R04 | error | Android component with an intent-filter and no `android:exported` |
| SK070-R05 | warning | Sensitive permission (background location, SMS, all files, call log) with no XML comment naming it |
| SK070-R06 | error | `targetSdkVersion` or `targetSdk` below `minTargetSdk` in `policy-data.json` |
| SK070-R07 | error | Store text longer than the limit in `policy-data.json` |
| SK070-R08 | error | `store-metadata.json` missing, unreadable, without `privacyPolicyUrl`, or without `dataDeclaration` |

Policy values live only in `policy-data.json`, with the date. The rules never fetch them.

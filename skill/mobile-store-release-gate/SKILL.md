---
name: mobile-store-release-gate
description: "Pre-submission gate for App Store and Google Play: privacy manifest, permission strings, manifest flags, listing metadata limits and policy checklist. Not legal advice. Use before submitting a build."
metadata:
  version: "1.0.0"
---

# Mobile store release gate

Run before uploading a build to App Store Connect or Play Console. The gate reads local project files only. It does not sign, upload, read certificates or secrets, and it does not guarantee approval.

1. Locate `Info.plist`, `PrivacyInfo.xcprivacy`, `AndroidManifest.xml`, `build.gradle(.kts)` and `store-metadata.json`.
2. Run the gate: `sh scripts/gate.sh <project> --platform ios|android|both`. Exit 0 means no findings, 1 means findings, 2 means usage or input error.
3. Cross-check each declared permission with the APIs used in the code. Read `references/rules.md`.
4. Check by hand the items the scanner cannot see: account deletion, purchases, content policy and data safety answers.
5. Fix and run the gate again until it reports no findings.
6. Report the result with the policy date from `policy-data.json`.

## When NOT to use

- Code review of the app itself: use android-compose-review, swiftui-ios-review or flutter-app-review.
- Guaranteed store approval: the gate checks known items; reviewers apply policies that change.
- Uploading or submitting the build: the gate reads files and never contacts the stores.
- Web releases: use deploy-plan-rollback.
- A full launch across code, accessibility and store: the mobile-launch-pack router sequences them.

## Rules

SK070-R01 to R08 are listed in `references/rules.md`: usage strings, privacy manifest, cleartext and ATS, exported components, sensitive permissions, target SDK, listing limits, and the privacy URL and data declaration.

## Limits

- Text analysis, not a compiler or a store validator.
- Policy values come only from `policy-data.json`, which must be confirmed against the store pages before each submission.
- The gate does not open the privacy URL and does not contact the network.
- Not legal advice.

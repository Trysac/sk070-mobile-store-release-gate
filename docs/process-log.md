# Process log

## Time

2026-12-04. Build by hand in one session, Windows PC without a Swift toolchain.

## Tokens

<!-- tokens: filled by orchestrator -->

## Errors causes and fixes

- No runtime error in the lite checks on the first run. The Swift code is not compiled locally; compile errors, if any, appear only in CI on macos-latest and are recorded there.

## Decisions

- Policy values are data in `policy-data.json` with date and source; the rules never fetch them.
- The lite gate covers all eight rules with text checks; the Swift CLI is the full version.
- Swift code is validated on macos-latest in CI because this machine has no Swift toolchain.
- Metadata checks use the local `store-metadata.json` only; the privacy URL is never opened.

## Verification

- `sh scripts/check.sh`: lite gate on fixtures, compliant fixtures clean, deterministic output. Passed locally.
- Swift build and tests: pending CI on macos-latest.

# store-gate

Pre-submission gate for App Store and Google Play builds. Reads local files and reports rule findings.

Zero dependencies. Swift 5.9 or newer, Foundation only. No network access.

## Install

    git clone <this repository> store-gate
    cd store-gate
    swift build -c release

The binary is `.build/release/store-gate`. The shell gate needs no install.

## Usage

    store-gate gate <path> --platform ios|android|both [--format json|md] [--policy policy-data.json]
    store-gate --version
    store-gate --help

Shell gate (no compile step):

    sh skill/mobile-store-release-gate/scripts/gate.sh <path> --platform ios|android|both

## Exit codes

- 0: no findings
- 1: findings
- 2: usage or input error

## Checks

    sh scripts/check.sh

Runs the shell gate on fixtures and the Swift build and tests when a Swift toolchain is available. CI runs the Swift checks on macOS.

See `docs/usage.md` and `docs/rules.md`. The policy data is dated; it is not legal advice.

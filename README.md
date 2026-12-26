# store-gate

Pre-submission gate for App Store and Google Play builds. Reads local files and reports rule findings.

Zero dependencies. Swift 5.9 or newer, Foundation only. No network access.

## Install

    git clone https://github.com/Trysac/sk070-mobile-store-release-gate.git store-gate
    cd store-gate
    swift build -c release

The binary is `.build/release/store-gate`. The shell gate needs no install.

## Use it in an agent

The skill is the folder `skill/mobile-store-release-gate/`. Copy it to where your agent looks for skills; for Claude Code:

```sh
git clone --depth 1 https://github.com/Trysac/sk070-mobile-store-release-gate.git
mkdir -p ~/.claude/skills
cp -r sk070-mobile-store-release-gate/skill/mobile-store-release-gate ~/.claude/skills/
```

Start a new session and ask for the task ("Is this build ready for the App Store?") or call it by name: `/mobile-store-release-gate`.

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

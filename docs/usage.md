# Usage

    store-gate gate <path> --platform ios|android|both [--format json|md] [--policy policy-data.json]

- `<path>`: the project root. Hidden directories, `Pods`, `build`, `DerivedData` and `Packages` are skipped.
- `--platform`: which store rules apply.
- `--policy`: policy data file (default `policy-data.json` in the current directory).
- Exit codes: 0 no findings, 1 findings, 2 usage or input error.

The report lists the policy date. Treat it as a checklist, not legal advice.

## store-metadata.json

Local file with these keys: `title`, `subtitle` (iOS), `shortDescription` (Android), `privacyPolicyUrl`, `dataDeclaration`. The gate never opens the URL.

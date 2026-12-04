# Process log

## Time

2026-12-04. Build by hand in one session, Windows PC without a Swift toolchain.

## Tokens

<!-- tokens: filled by orchestrator -->

## Errors causes and fixes

- The first lite scanner did not strip block comments, so commented rule text fired. Fix: track block comments across lines in `scan.awk`.
- `\.` inside a regex literal caused an awk warning and a wrong message text. Fix: match the keypath with `index()` and a plain message.

## Decisions

- The lite scanner covers R01, R02, R03, R04, R06 and R08. R05 and R07 need frame tracking and are in the Swift CLI only.
- Swift code is validated on macos-latest in CI because this machine has no Swift toolchain.

## Verification

- `sh scripts/check.sh`: lite scanner on fixtures, deterministic output, clean fixtures silent.
- Swift build and tests: pending CI on macos-latest.

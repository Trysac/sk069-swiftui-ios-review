# swiftui-review

Review SwiftUI and iOS Swift code for state handling, Swift 6 concurrency and view performance.

Zero dependencies. Swift 5.9 or newer, Foundation only.

## Build and run

    swift build -c release
    .build/release/swiftui-review check path/to/Sources --format md

Shell scanner (no compile step):

    sh skill/swiftui-ios-review/scripts/scan.sh path/to/Sources

## Usage

    swiftui-review check <path> [--format json|md] [--min-severity info|warning|error]
    swiftui-review --version
    swiftui-review --help

## Exit codes

- 0: no findings at or above the minimum severity
- 1: findings
- 2: usage or input error

## Checks

    scripts/check.sh

Runs the shell scanner on fixtures and the Swift build and tests when a Swift toolchain is available. CI runs the Swift checks on macOS.

See `docs/usage.md` and `docs/rules.md`.

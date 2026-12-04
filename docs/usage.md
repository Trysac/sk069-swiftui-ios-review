# Usage

Run the CLI on a file or directory of `.swift` files. Hidden directories and `Packages` are skipped.

    swiftui-review check Sources/App --format json --min-severity warning

The JSON output lists findings sorted by file, line and rule. The same input always gives the same output.

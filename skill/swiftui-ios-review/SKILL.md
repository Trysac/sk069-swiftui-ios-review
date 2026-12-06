---
name: swiftui-ios-review
description: "Review SwiftUI/iOS code: property wrappers and state, Swift 6 concurrency (MainActor, Sendable), view body performance and list identity. Use on .swift views and view models."
metadata:
  version: "1.0.0"
---

# SwiftUI iOS review

Review `.swift` views and view models before delivery. Work in this order.

1. Identify views, view models and actors (`struct ...: View`, `ObservableObject`, `@MainActor`).
2. Run the scanner: `sh scripts/scan.sh <file-or-dir>`. Exit 0 means no findings, 1 means findings, 2 means usage or input error.
3. Verify each finding by reading the code. Discard false positives and say why.
4. Propose the smallest correction for each confirmed finding. See `references/checklist.md`.
5. Check actor isolation of every model that the views observe.
6. Report findings by severity: errors first, then warnings, then info.

## When NOT to use

- UIKit-only code: the rules target SwiftUI views and view models.
- App Store submission checks: use mobile-store-release-gate.
- Android or Flutter apps: use android-compose-review or flutter-app-review.
- Runtime profiling: use Instruments; this review is static.
- Compiler-verified concurrency: the Swift 6 checks are heuristics; enable strict concurrency in the compiler to confirm.

## Rules

| Id | Severity | Meaning |
|----|----------|---------|
| SK069-R01 | error | `@ObservedObject` initialized inside the view; use `@StateObject` |
| SK069-R02 | warning | `@State` not `private` |
| SK069-R03 | error | `ObservableObject` class without `@MainActor` |
| SK069-R04 | error | `@unchecked Sendable` without a justification comment |
| SK069-R05 | warning | `DispatchQueue.main.async` inside an `async` function (full CLI only) |
| SK069-R06 | warning | `ForEach` over an index range or `id: \.self` |
| SK069-R07 | warning | heavy `sorted`/`filter`/`map` inside `body` (full CLI only) |
| SK069-R08 | info | `AnyView` where `@ViewBuilder` is enough |

Full rule text: `references/checklist.md`.

## Limits

- The scanner is text analysis, not a compiler. It does not run Xcode, Instruments or the Swift compiler.
- R05 and R07 need the function and body context tracked by the Swift CLI; the shell scanner does not report them.
- Out of scope: visual design review, UIKit-only code, performance profiling.

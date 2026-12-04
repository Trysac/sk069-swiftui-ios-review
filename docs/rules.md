# Rules

| Id | Severity | Detection |
|----|----------|-----------|
| SK069-R01 | error | `@ObservedObject var x = ...` (initializer present) |
| SK069-R02 | warning | `@State` declaration without `private` |
| SK069-R03 | error | class with `ObservableObject` and no `@MainActor` |
| SK069-R04 | error | `@unchecked Sendable` with no comment on the same or previous line |
| SK069-R05 | warning | `DispatchQueue.main.async` in an `async` function body |
| SK069-R06 | warning | `ForEach(0..<n.count)` or `id: \.self` |
| SK069-R07 | warning | `sorted`, `filter` or `map` inside `var body` |
| SK069-R08 | info | `AnyView(` |

Comments and string literals are removed before matching, so a rule pattern inside a comment or a string does not fire.

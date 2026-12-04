# Checklist

- [ ] Each view that owns an object uses `@StateObject`, not `@ObservedObject`, for objects it creates (R01).
- [ ] View state is `private` (R02).
- [ ] Observable models that drive UI are `@MainActor` (R03).
- [ ] Every `@unchecked Sendable` has a comment that says why the type is safe (R04).
- [ ] No `DispatchQueue.main.async` inside `async` code; use `await MainActor.run` or an isolated type (R05).
- [ ] `ForEach` uses identifiable, stable data, not index ranges or `id: \.self` on unstable values (R06).
- [ ] No heavy collection work inside `body`; compute it in the model (R07).
- [ ] `AnyView` is replaced by `@ViewBuilder` or a generic view (R08).

Migration from `ObservableObject` to `@Observable`: use the Observation macro for models that do not need Combine publishers; keep `@MainActor` on the type.

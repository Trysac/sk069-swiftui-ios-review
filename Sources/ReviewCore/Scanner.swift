import Foundation

/// Rule catalogue. Severities and messages are fixed; docs/rules.md explains each rule.
public enum Rules {
    public static let catalog: [(id: String, severity: Severity)] = [
        ("SK069-R01", .error),
        ("SK069-R02", .warning),
        ("SK069-R03", .error),
        ("SK069-R04", .error),
        ("SK069-R05", .warning),
        ("SK069-R06", .warning),
        ("SK069-R07", .warning),
        ("SK069-R08", .info),
    ]
}

/// A open scope (a function or a `var body`) tracked by brace depth.
struct Frame {
    var depth: Int
    let isAsync: Bool
    let isBody: Bool
}

func matches(_ line: String, _ pattern: String) -> Bool {
    return line.range(of: pattern, options: .regularExpression) != nil
}

/// Text-based scanner: no type resolution, no SwiftSyntax. Heuristic by design.
public enum Scanner {
    public static func scan(file: String, text: String) -> [Finding] {
        let normalized = text.replacingOccurrences(of: "\r\n", with: "\n")
        let raw = normalized.components(separatedBy: "\n")
        let code = Stripper.codeLines(normalized)
        var findings: [Finding] = []
        var stack: [Frame] = []
        var pending: Frame? = nil
        var depth = 0
        var previousCode = ""

        func add(_ rule: String, _ line: Int, _ message: String) {
            let severity = Rules.catalog.first(where: { $0.id == rule })?.severity ?? .info
            findings.append(Finding(file: file, line: line, rule: rule, severity: severity, message: message))
        }

        for (index, line) in code.enumerated() {
            let number = index + 1
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }

            let inBody = stack.contains(where: { $0.isBody })
            let inAsync = stack.contains(where: { $0.isAsync })

            if matches(line, #"@ObservedObject\s+(private\s+|fileprivate\s+)?(var|let)\s+\w+\s*(:[^=]+)?="#) {
                add("SK069-R01", number, "@ObservedObject is initialized in the view; use @StateObject so the view owns the instance")
            }
            if matches(line, #"@State\s+(var|let)\s"#) && !matches(line, #"(private|fileprivate)\s+@State|@State\s+(private|fileprivate)\s"#) {
                add("SK069-R02", number, "@State is not private; keep view state private to the view")
            } else if matches(line, #"@State\s+(private\s+)?(var|let)\s+\w+\s*:\s*\w*(Model|Store|Manager)\b"#) {
                add("SK069-R02", number, "@State holds a reference type; use @StateObject or an injected model")
            }
            if matches(line, #"\bclass\s+\w+[^{]*:[^{]*\bObservableObject\b"#)
                && !line.contains("@MainActor") && !previousCode.contains("@MainActor") {
                add("SK069-R03", number, "ObservableObject class is not isolated to @MainActor")
            }
            if matches(line, #"@unchecked\s+Sendable"#) {
                let hasComment = raw[index].contains("//") || (index > 0 && raw[index - 1].contains("//"))
                if !hasComment {
                    add("SK069-R04", number, "@unchecked Sendable without a justification comment")
                }
            }
            if line.contains("DispatchQueue.main.async") && inAsync {
                add("SK069-R05", number, "DispatchQueue.main.async inside an async context; use await MainActor.run or @MainActor")
            }
            if matches(line, #"ForEach\(\s*0\s*\.\.<"#) || matches(line, #"id:\s*\\\.self\b"#) {
                add("SK069-R06", number, "ForEach over an index range or id: \\.self; use identifiable stable data")
            }
            if inBody && matches(line, #"\.(sorted|filter|map|reduce|compactMap)\b"#) {
                add("SK069-R07", number, "collection work inside body runs on every redraw; move it to the view model")
            }
            if matches(line, #"\bAnyView\("#) {
                add("SK069-R08", number, "AnyView erases the type; @ViewBuilder or a generic view is enough")
            }

            if matches(line, #"\bfunc\s+\w+"#) {
                pending = Frame(depth: 0, isAsync: matches(line, #"\basync\b"#), isBody: false)
            }
            if matches(line, #"\bvar\s+body\s*:"#) {
                pending = Frame(depth: 0, isAsync: false, isBody: true)
            }
            for ch in line {
                if ch == "{" {
                    depth += 1
                    if var frame = pending {
                        frame.depth = depth - 1
                        stack.append(frame)
                        pending = nil
                    }
                } else if ch == "}" {
                    depth -= 1
                    while let top = stack.last, depth <= top.depth {
                        stack.removeLast()
                    }
                }
            }
            previousCode = line
        }
        return findings
    }
}

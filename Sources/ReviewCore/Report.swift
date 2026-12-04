import Foundation

public struct FileReport {
    public let findings: [Finding]
    public let filesScanned: Int

    public init(findings: [Finding], filesScanned: Int) {
        self.findings = findings
        self.filesScanned = filesScanned
    }

    /// Sorted by file, line and rule id, so output is identical across runs.
    public var sorted: [Finding] {
        return findings.sorted {
            if $0.file != $1.file { return $0.file < $1.file }
            if $0.line != $1.line { return $0.line < $1.line }
            return $0.rule < $1.rule
        }
    }

    public func markdown() -> String {
        var out = "# swiftui-review report\n\nFiles scanned: \(filesScanned). Findings: \(findings.count).\n\n"
        if findings.isEmpty {
            return out + "No findings.\n"
        }
        out += "| file | line | rule | severity | message |\n|---|---|---|---|---|\n"
        for f in sorted {
            out += "| \(f.file) | \(f.line) | \(f.rule) | \(f.severity.name) | \(f.message) |\n"
        }
        return out
    }

    public func json() -> String {
        var items: [String] = []
        for f in sorted {
            items.append("{\"file\":\"\(escape(f.file))\",\"line\":\(f.line),\"rule\":\"\(f.rule)\",\"severity\":\"\(f.severity.name)\",\"message\":\"\(escape(f.message))\"}")
        }
        let body = items.isEmpty ? "[]" : "[\n  " + items.joined(separator: ",\n  ") + "\n]"
        return "{\"tool\":\"swiftui-review\",\"files_scanned\":\(filesScanned),\"findings\":\(body)}\n"
    }

    private func escape(_ s: String) -> String {
        var out = ""
        for ch in s {
            switch ch {
            case "\\": out += "\\\\"
            case "\"": out += "\\\""
            case "\n": out += "\\n"
            case "\t": out += "\\t"
            default: out.append(ch)
            }
        }
        return out
    }
}

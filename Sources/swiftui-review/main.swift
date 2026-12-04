import Foundation
import ReviewCore

let version = "swiftui-review 1.0.0"
let usage = """
usage: swiftui-review check <path> [--format json|md] [--min-severity info|warning|error]
       swiftui-review --version
       swiftui-review --help
"""

func fail(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n" + usage + "\n").data(using: .utf8)!)
    exit(2)
}

var args = Array(CommandLine.arguments.dropFirst())
if args.contains("--version") { print(version); exit(0) }
if args.isEmpty || args.contains("--help") { print(usage); exit(args.isEmpty ? 2 : 0) }
guard args.first == "check", args.count >= 2 else { fail("error: expected 'check <path>'") }
args.removeFirst()
let path = args.removeFirst()
var format = "md"
var minSeverity = Severity.info
var index = 0
while index < args.count {
    let flag = args[index]
    guard index + 1 < args.count else { fail("error: \(flag) needs a value") }
    let value = args[index + 1]
    switch flag {
    case "--format":
        guard value == "json" || value == "md" else { fail("error: unknown format \(value)") }
        format = value
    case "--min-severity":
        guard let s = Severity(name: value) else { fail("error: unknown severity \(value)") }
        minSeverity = s
    default:
        fail("error: unknown flag \(flag)")
    }
    index += 2
}

guard let files = FileCollector.collect(path) else { fail("error: cannot read \(path)") }
if files.isEmpty { fail("error: no .swift files under \(path)") }

var all: [Finding] = []
for file in files {
    guard let text = try? String(contentsOfFile: file.full, encoding: .utf8) else {
        fail("error: cannot read \(file.display) as UTF-8")
    }
    all += Scanner.scan(file: file.display, text: text)
}
let kept = all.filter { $0.severity >= minSeverity }
let report = FileReport(findings: kept, filesScanned: files.count)
print(format == "json" ? report.json() : report.markdown(), terminator: "")
exit(kept.isEmpty ? 0 : 1)

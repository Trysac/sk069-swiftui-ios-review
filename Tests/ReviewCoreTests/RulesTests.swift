import XCTest
@testable import ReviewCore

final class RulesTests: XCTestCase {
    private func fixture(_ relative: String) throws -> String {
        // #filePath: <repo>/Tests/ReviewCoreTests/RulesTests.swift
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("testdata/" + relative), encoding: .utf8)
    }

    func testPositiveFixtureTriggersEveryRule() throws {
        let findings = Scanner.scan(file: "rules.swift", text: try fixture("positive/rules.swift"))
        let rules = Set(findings.map { $0.rule })
        for rule in Rules.catalog {
            XCTAssertTrue(rules.contains(rule.id), "missing \(rule.id)")
        }
    }

    func testCleanFixtureHasNoFindings() throws {
        let findings = Scanner.scan(file: "clean.swift", text: try fixture("negative/clean.swift"))
        XCTAssertEqual(findings, [], "unexpected: \(findings)")
    }

    func testCommentsAndStringsDoNotTrigger() throws {
        let findings = Scanner.scan(file: "s.swift", text: try fixture("negative/strings-and-comments.swift"))
        XCTAssertEqual(findings, [])
    }

    func testObservedObjectWithoutInitializerIsClean() {
        let text = "struct V: View {\n    @ObservedObject var model: Counter\n}\n"
        XCTAssertFalse(Scanner.scan(file: "v.swift", text: text).contains { $0.rule == "SK069-R01" })
    }

    func testUncheckedSendableWithCommentIsClean() {
        let text = "// reason\nfinal class C: @unchecked Sendable {}\n"
        XCTAssertFalse(Scanner.scan(file: "c.swift", text: text).contains { $0.rule == "SK069-R04" })
    }

    func testAsyncRuleNeedsAsyncFunction() {
        let text = "func f() {\n    DispatchQueue.main.async { }\n}\n"
        XCTAssertFalse(Scanner.scan(file: "f.swift", text: text).contains { $0.rule == "SK069-R05" })
    }

    func testBodyRuleOnlyInsideBody() {
        let text = "func f() {\n    let x = [1].sorted()\n}\n"
        XCTAssertFalse(Scanner.scan(file: "f.swift", text: text).contains { $0.rule == "SK069-R07" })
    }

    func testStripperKeepsLineCount() {
        let text = "a /* x\n y */ b\n\"s\\\"q\" // c\nlast"
        XCTAssertEqual(Stripper.codeLines(text).count, 4)
    }

    func testReportIsDeterministic() {
        let f1 = Finding(file: "b.swift", line: 2, rule: "SK069-R02", severity: .warning, message: "m")
        let f2 = Finding(file: "a.swift", line: 9, rule: "SK069-R01", severity: .error, message: "m")
        let a = FileReport(findings: [f1, f2], filesScanned: 2).json()
        let b = FileReport(findings: [f2, f1], filesScanned: 2).json()
        XCTAssertEqual(a, b)
    }
}

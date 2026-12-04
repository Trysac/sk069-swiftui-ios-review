public enum Severity: Int, Comparable {
    case info = 0
    case warning = 1
    case error = 2

    public static func < (lhs: Severity, rhs: Severity) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    public var name: String {
        switch self {
        case .info: return "info"
        case .warning: return "warning"
        case .error: return "error"
        }
    }

    public init?(name: String) {
        switch name {
        case "info": self = .info
        case "warning": self = .warning
        case "error": self = .error
        default: return nil
        }
    }
}

public struct Finding: Equatable {
    public let file: String
    public let line: Int
    public let rule: String
    public let severity: Severity
    public let message: String

    public init(file: String, line: Int, rule: String, severity: Severity, message: String) {
        self.file = file
        self.line = line
        self.rule = rule
        self.severity = severity
        self.message = message
    }
}

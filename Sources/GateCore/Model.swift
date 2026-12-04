import Foundation

public enum Severity: Int, Comparable, Sendable {
    case info = 0
    case warning = 1
    case error = 2

    public static func < (lhs: Severity, rhs: Severity) -> Bool {
        lhs.rawValue < rhs.rawValue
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

public enum Platform: String, Sendable {
    case ios
    case android
    case both
}

public struct Finding: Equatable, Sendable {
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

/// Policy values loaded from policy-data.json. Data only, never executed.
public struct Policy: Codable, Equatable, Sendable {
    public let dated: String
    public let minTargetSdk: Int
    public let limits: [String: Int]

    public init(dated: String, minTargetSdk: Int, limits: [String: Int]) {
        self.dated = dated
        self.minTargetSdk = minTargetSdk
        self.limits = limits
    }
}

public enum Rules {
    public static let ids: [String] = [
        "SK070-R01", "SK070-R02", "SK070-R03", "SK070-R04",
        "SK070-R05", "SK070-R06", "SK070-R07", "SK070-R08",
    ]
}

public enum GateError: Error, Equatable {
    case missingInput(String)
    case notDirectory(String)
}

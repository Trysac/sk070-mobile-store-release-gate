import Foundation

public enum Report {
    public static func markdown(_ findings: [Finding], policy: Policy) -> String {
        var lines = [
            "# Store gate report",
            "",
            "Policy data dated \(policy.dated). Not legal advice; verify the store policies before each submission.",
            "",
        ]
        if findings.isEmpty {
            lines.append("No findings.")
        } else {
            lines.append("| Severity | Rule | File | Line | Message |")
            lines.append("|---|---|---|---|---|")
            for finding in findings {
                lines.append("| \(finding.severity.name) | \(finding.rule) | \(finding.file) | \(finding.line) | \(finding.message) |")
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public static func json(_ findings: [Finding], policy: Policy) -> String {
        let items: [[String: Any]] = findings.map { finding in
            [
                "file": finding.file,
                "line": finding.line,
                "rule": finding.rule,
                "severity": finding.severity.name,
                "message": finding.message,
            ]
        }
        let root: [String: Any] = [
            "policyDated": policy.dated,
            "notLegalAdvice": true,
            "findings": items,
        ]
        let data = (try? JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys])) ?? Data()
        return String(decoding: data, as: UTF8.self) + "\n"
    }
}

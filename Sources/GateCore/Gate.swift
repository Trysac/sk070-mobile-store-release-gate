import Foundation

public enum Gate {
    static let skipDirectories: Set<String> = ["Pods", "build", "Packages", "DerivedData", "node_modules"]
    static let genericUsageValues: Set<String> = ["please", "permission", "access", "camera", "location", "microphone"]
    static let sensitivePermissions = [
        "ACCESS_BACKGROUND_LOCATION", "READ_SMS", "RECEIVE_SMS", "SEND_SMS",
        "MANAGE_EXTERNAL_STORAGE", "READ_CALL_LOG",
    ]
    static let requiredReasonAPIs: [(api: String, category: String)] = [
        ("UserDefaults", "NSPrivacyAccessedAPICategoryUserDefaults"),
        ("systemUptime", "NSPrivacyAccessedAPICategorySystemBootTime"),
    ]

    public static func run(root: String, platform: Platform, policy: Policy) throws -> [Finding] {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: root, isDirectory: &isDirectory) else {
            throw GateError.missingInput(root)
        }
        guard isDirectory.boolValue else { throw GateError.notDirectory(root) }
        let files = collect(root: root)
        var findings: [Finding] = []
        if platform != .android {
            findings += iosChecks(root: root, files: files)
        }
        if platform != .ios {
            findings += androidChecks(root: root, files: files, policy: policy)
        }
        findings += metadataChecks(root: root, files: files, platform: platform, policy: policy)
        return findings.sorted { ($0.file, $0.line, $0.rule) < ($1.file, $1.line, $1.rule) }
    }

    static func collect(root: String) -> [String] {
        guard let enumerator = FileManager.default.enumerator(atPath: root) else { return [] }
        var result: [String] = []
        for case let relative as String in enumerator {
            let parts = relative.split(separator: "/").map(String.init)
            if parts.contains(where: { $0.hasPrefix(".") || skipDirectories.contains($0) }) { continue }
            var isDirectory: ObjCBool = false
            let full = root + "/" + relative
            if FileManager.default.fileExists(atPath: full, isDirectory: &isDirectory), !isDirectory.boolValue {
                result.append(relative)
            }
        }
        return result.sorted()
    }

    static func iosChecks(root: String, files: [String]) -> [Finding] {
        var findings: [Finding] = []
        let plists = files.filter { fileName($0) == "Info.plist" }
        let privacyManifest = files.first { fileName($0) == "PrivacyInfo.xcprivacy" }
        let manifestText = privacyManifest.flatMap { readText(root, $0) } ?? ""

        for plist in plists {
            let text = readText(root, plist) ?? ""
            for group in captures(text, #"<key>(NS[A-Za-z]+UsageDescription)</key>\s*<string>([^<]*)</string>"#) {
                let value = group[2].trimmingCharacters(in: .whitespacesAndNewlines)
                if value.count < 15 || genericUsageValues.contains(value.lowercased()) {
                    findings.append(Finding(file: plist, line: 1, rule: "SK070-R01", severity: .warning,
                                            message: "\(group[1]) is empty or generic"))
                }
            }
            if !captures(text, #"<key>NSAllowsArbitraryLoads</key>\s*<true\s*/>"#).isEmpty {
                findings.append(Finding(file: plist, line: 1, rule: "SK070-R03", severity: .error,
                                        message: "NSAllowsArbitraryLoads is enabled"))
            }
        }

        if !plists.isEmpty && privacyManifest == nil {
            findings.append(Finding(file: plists[0], line: 1, rule: "SK070-R02", severity: .error,
                                    message: "PrivacyInfo.xcprivacy is missing"))
        }
        for source in files where fileName(source).hasSuffix(".swift") {
            let text = readText(root, source) ?? ""
            for item in requiredReasonAPIs where text.contains(item.api) && !manifestText.contains(item.category) {
                findings.append(Finding(file: source, line: 1, rule: "SK070-R02", severity: .error,
                                        message: "\(item.api) used without \(item.category) in the privacy manifest"))
            }
        }
        return findings
    }

    static func androidChecks(root: String, files: [String], policy: Policy) -> [Finding] {
        var findings: [Finding] = []
        for manifest in files where fileName(manifest) == "AndroidManifest.xml" {
            let text = readText(root, manifest) ?? ""
            if !captures(text, #"usesCleartextTraffic\s*=\s*"true""#).isEmpty {
                findings.append(Finding(file: manifest, line: 1, rule: "SK070-R03", severity: .error,
                                        message: "usesCleartextTraffic is true"))
            }
            for group in captures(text, #"<(activity|activity-alias|service|receiver|provider)\b([^>]*)>([\s\S]*?)</\1>"#) {
                if group[3].contains("<intent-filter") && !group[2].contains("android:exported") {
                    findings.append(Finding(file: manifest, line: 1, rule: "SK070-R04", severity: .error,
                                            message: "\(group[1]) has an intent-filter without android:exported"))
                }
            }
            let comments = captures(text, #"<!--([\s\S]*?)-->"#).map { $0[1] }.joined(separator: " ")
            for permission in sensitivePermissions
            where text.contains("android.permission." + permission) && !comments.contains(permission) {
                findings.append(Finding(file: manifest, line: 1, rule: "SK070-R05", severity: .warning,
                                        message: "\(permission) has no justification comment"))
            }
            for group in captures(text, #"android:targetSdkVersion\s*=\s*"(\d+)""#) {
                if let version = Int(group[1]), version < policy.minTargetSdk {
                    findings.append(Finding(file: manifest, line: 1, rule: "SK070-R06", severity: .error,
                                            message: "targetSdkVersion \(version) is below \(policy.minTargetSdk)"))
                }
            }
        }
        for gradle in files where ["build.gradle", "build.gradle.kts"].contains(fileName(gradle)) {
            let text = readText(root, gradle) ?? ""
            for group in captures(text, #"\btargetSdk\s*=?\s*(\d+)"#) {
                if let version = Int(group[1]), version < policy.minTargetSdk {
                    findings.append(Finding(file: gradle, line: 1, rule: "SK070-R06", severity: .error,
                                            message: "targetSdk \(version) is below \(policy.minTargetSdk)"))
                }
            }
        }
        return findings
    }

    static func metadataChecks(root: String, files: [String], platform: Platform, policy: Policy) -> [Finding] {
        guard let metadataPath = files.first(where: { fileName($0) == "store-metadata.json" }) else {
            return [Finding(file: "store-metadata.json", line: 1, rule: "SK070-R08", severity: .error,
                            message: "store-metadata.json not found")]
        }
        guard let data = readText(root, metadataPath)?.data(using: .utf8),
              let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            return [Finding(file: metadataPath, line: 1, rule: "SK070-R08", severity: .error,
                            message: "store-metadata.json is not a JSON object")]
        }
        var findings: [Finding] = []
        var checks: [(key: String, limit: String)] = []
        if platform != .android {
            checks += [("title", "ios.title"), ("subtitle", "ios.subtitle")]
        }
        if platform != .ios {
            checks += [("title", "android.title"), ("shortDescription", "android.shortDescription")]
        }
        for check in checks {
            guard let limit = policy.limits[check.limit], let value = object[check.key] as? String else { continue }
            if value.count > limit {
                findings.append(Finding(file: metadataPath, line: 1, rule: "SK070-R07", severity: .error,
                                        message: "\(check.key) has \(value.count) characters; limit is \(limit)"))
            }
        }
        let privacyURL = (object["privacyPolicyUrl"] as? String ?? "").trimmingCharacters(in: .whitespaces)
        if privacyURL.isEmpty {
            findings.append(Finding(file: metadataPath, line: 1, rule: "SK070-R08", severity: .error,
                                    message: "privacyPolicyUrl is empty"))
        }
        if object["dataDeclaration"] == nil {
            findings.append(Finding(file: metadataPath, line: 1, rule: "SK070-R08", severity: .error,
                                    message: "dataDeclaration is missing"))
        }
        return findings
    }
}

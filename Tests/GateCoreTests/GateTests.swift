import XCTest
@testable import GateCore

final class GateTests: XCTestCase {
    private var repoRoot: String {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .path
    }

    private func fixture(_ name: String) -> String {
        repoRoot + "/testdata/" + name
    }

    private func policy() throws -> Policy {
        let data = try Data(contentsOf: URL(fileURLWithPath: repoRoot + "/policy-data.json"))
        return try JSONDecoder().decode(Policy.self, from: data)
    }

    private func ruleSet(_ findings: [Finding]) -> Set<String> {
        Set(findings.map { $0.rule })
    }

    func testIOSBadFixtureTriggersIOSRules() throws {
        let findings = try Gate.run(root: fixture("ios-bad"), platform: .ios, policy: policy())
        let rules = ruleSet(findings)
        for rule in ["SK070-R01", "SK070-R02", "SK070-R03", "SK070-R07", "SK070-R08"] {
            XCTAssertTrue(rules.contains(rule), "missing \(rule): \(findings)")
        }
    }

    func testAndroidBadFixtureTriggersAndroidRules() throws {
        let findings = try Gate.run(root: fixture("android-bad"), platform: .android, policy: policy())
        let rules = ruleSet(findings)
        for rule in ["SK070-R03", "SK070-R04", "SK070-R05", "SK070-R06", "SK070-R07", "SK070-R08"] {
            XCTAssertTrue(rules.contains(rule), "missing \(rule): \(findings)")
        }
    }

    func testIOSOkFixtureHasNoFindings() throws {
        let findings = try Gate.run(root: fixture("ios-ok"), platform: .ios, policy: policy())
        XCTAssertEqual(findings, [], "unexpected: \(findings)")
    }

    func testAndroidOkFixtureHasNoFindings() throws {
        let findings = try Gate.run(root: fixture("android-ok"), platform: .android, policy: policy())
        XCTAssertEqual(findings, [], "unexpected: \(findings)")
    }

    func testPlatformFilterSkipsOtherPlatform() throws {
        let findings = try Gate.run(root: fixture("android-bad"), platform: .ios, policy: policy())
        XCTAssertFalse(ruleSet(findings).contains("SK070-R04"))
        XCTAssertFalse(ruleSet(findings).contains("SK070-R06"))
    }

    func testLowerPolicyKeepsCompliantProjectClean() throws {
        var lowered = try policy()
        lowered = Policy(dated: lowered.dated, minTargetSdk: 20, limits: lowered.limits)
        let findings = try Gate.run(root: fixture("android-ok"), platform: .android, policy: lowered)
        XCTAssertEqual(findings, [])
    }

    func testMissingInputThrows() {
        XCTAssertThrowsError(try Gate.run(root: fixture("does-not-exist"), platform: .both, policy: try! policy()))
    }

    func testReportIsDeterministic() throws {
        let p = try policy()
        let findings = try Gate.run(root: fixture("android-bad"), platform: .both, policy: p)
        XCTAssertEqual(Report.json(findings, policy: p), Report.json(try Gate.run(root: fixture("android-bad"), platform: .both, policy: p), policy: p))
    }
}

import Foundation
import GateCore

let usage = """
usage: store-gate gate <path> --platform ios|android|both [--format json|md] [--policy <file>]
       store-gate --version
       store-gate --help
"""

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n" + usage + "\n").utf8))
    exit(2)
}

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments.first == "--version" {
    print("store-gate 1.0.0")
    exit(0)
}
if arguments.isEmpty {
    fail("missing command")
}
if arguments.first == "--help" {
    print(usage)
    exit(0)
}
guard arguments.first == "gate", arguments.count >= 2 else {
    fail("expected: gate <path> --platform ...")
}

let inputPath = arguments[1]
var platform: Platform?
var format = "md"
var policyPath = "policy-data.json"
var index = 2
while index < arguments.count {
    switch arguments[index] {
    case "--platform":
        index += 1
        guard index < arguments.count, let value = Platform(rawValue: arguments[index]) else {
            fail("--platform needs ios, android or both")
        }
        platform = value
    case "--format":
        index += 1
        guard index < arguments.count, ["json", "md"].contains(arguments[index]) else {
            fail("--format needs json or md")
        }
        format = arguments[index]
    case "--policy":
        index += 1
        guard index < arguments.count else { fail("--policy needs a file") }
        policyPath = arguments[index]
    default:
        fail("unknown argument \(arguments[index])")
    }
    index += 1
}

guard let selected = platform else {
    fail("--platform is required")
}

do {
    let policyData = try Data(contentsOf: URL(fileURLWithPath: policyPath))
    let policy = try JSONDecoder().decode(Policy.self, from: policyData)
    let findings = try Gate.run(root: inputPath, platform: selected, policy: policy)
    let output = format == "json"
        ? Report.json(findings, policy: policy)
        : Report.markdown(findings, policy: policy)
    print(output, terminator: "")
    exit(findings.isEmpty ? 0 : 1)
} catch GateError.missingInput(let path) {
    fail("error: cannot read \(path)")
} catch GateError.notDirectory(let path) {
    fail("error: not a directory: \(path)")
} catch {
    fail("error: \(error)")
}

import Foundation

/// Reads a UTF-8 file relative to root, or nil when it cannot be read.
func readText(_ root: String, _ relative: String) -> String? {
    try? String(contentsOfFile: root + "/" + relative, encoding: .utf8)
}

/// Returns every match as an array of capture groups (index 0 is the whole match).
func captures(_ text: String, _ pattern: String) -> [[String]] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return [] }
    let ns = text as NSString
    let matches = regex.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length))
    return matches.map { match in
        (0..<match.numberOfRanges).map { index in
            let range = match.range(at: index)
            return range.location == NSNotFound ? "" : ns.substring(with: range)
        }
    }
}

func fileName(_ relative: String) -> String {
    (relative as NSString).lastPathComponent
}

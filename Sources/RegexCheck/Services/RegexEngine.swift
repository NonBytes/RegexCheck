import Foundation

enum RegexEngine {
    static func evaluate(pattern: String, text: String, flags: RegexFlags) -> RegexEvaluationSummary {
        guard !pattern.isEmpty else {
            return .empty
        }

        let start = CFAbsoluteTimeGetCurrent()
        let regex: NSRegularExpression
        do {
            regex = try NSRegularExpression(pattern: pattern, options: flags.nsOptions)
        } catch {
            return RegexEvaluationSummary(
                isValid: false,
                errorMessage: error.localizedDescription,
                matches: [],
                elapsedMs: 0,
                coveragePercent: 0,
                totalGroupsPerMatch: 0
            )
        }

        let nsText = text as NSString
        let fullRange = NSRange(location: 0, length: nsText.length)
        let rawMatches: [NSTextCheckingResult]
        if flags.global {
            rawMatches = regex.matches(in: text, options: [], range: fullRange)
        } else if let first = regex.firstMatch(in: text, options: [], range: fullRange) {
            rawMatches = [first]
        } else {
            rawMatches = []
        }
        let elapsedMs = (CFAbsoluteTimeGetCurrent() - start) * 1000.0

        let namedGroups = extractNamedGroupNames(from: pattern)
        var results: [RegexMatchResult] = []
        var matchedChars = 0

        // Precompute line start offsets for fast line number lookup
        let lineStarts = computeLineStarts(in: nsText)

        for (idx, match) in rawMatches.enumerated() {
            let range = match.range
            let fullMatch = range.location != NSNotFound ? nsText.substring(with: range) : ""
            matchedChars += range.length
            let lineNum = lineNumber(for: range.location, lineStarts: lineStarts)

            var groups: [CaptureGroupInfo] = []
            if match.numberOfRanges > 1 {
                for gIdx in 1..<match.numberOfRanges {
                    let gRange = match.range(at: gIdx)
                    let value: String? = gRange.location != NSNotFound ? nsText.substring(with: gRange) : nil
                    let name = gIdx - 1 < namedGroups.count ? namedGroups[gIdx - 1] : nil
                    groups.append(
                        CaptureGroupInfo(
                            id: gIdx,
                            name: name,
                            value: value,
                            rangeLocation: gRange.location,
                            rangeLength: gRange.length
                        )
                    )
                }
            }

            results.append(
                RegexMatchResult(
                    id: idx + 1,
                    fullMatch: fullMatch,
                    rangeLocation: range.location,
                    rangeLength: range.length,
                    lineNumber: lineNum,
                    groups: groups
                )
            )
        }

        let coverage: Int
        if nsText.length > 0 {
            coverage = min(100, Int(round((Double(matchedChars) / Double(nsText.length)) * 100.0)))
        } else {
            coverage = 0
        }

        return RegexEvaluationSummary(
            isValid: true,
            errorMessage: nil,
            matches: results,
            elapsedMs: elapsedMs,
            coveragePercent: coverage,
            totalGroupsPerMatch: regex.numberOfCaptureGroups
        )
    }

    static func replace(pattern: String, text: String, template: String, flags: RegexFlags) -> (output: String, count: Int, error: String?) {
        guard !pattern.isEmpty else { return (text, 0, nil) }
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: flags.nsOptions)
            let nsText = text as NSString
            let range = NSRange(location: 0, length: nsText.length)
            if flags.global {
                let count = regex.numberOfMatches(in: text, options: [], range: range)
                let replaced = regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: template)
                return (replaced, count, nil)
            } else if let first = regex.firstMatch(in: text, options: [], range: range) {
                let replaced = regex.stringByReplacingMatches(in: text, options: [], range: first.range, withTemplate: template)
                return (replaced, 1, nil)
            } else {
                return (text, 0, nil)
            }
        } catch {
            return (text, 0, error.localizedDescription)
        }
    }

    static func runBatch(pattern: String, flags: RegexFlags, cases: [BatchTestCase]) -> (results: [BatchTestResult], error: String?) {
        guard !pattern.isEmpty else {
            return (cases.map { BatchTestResult(id: $0.id, input: $0.input, shouldMatch: $0.shouldMatch, didMatch: false, firstMatch: nil) }, nil)
        }
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: flags.nsOptions)
            let results = cases.map { item in
                let nsInput = item.input as NSString
                let range = NSRange(location: 0, length: nsInput.length)
                let match = regex.firstMatch(in: item.input, options: [], range: range)
                let matchedStr = match.map { nsInput.substring(with: $0.range) }
                return BatchTestResult(
                    id: item.id,
                    input: item.input,
                    shouldMatch: item.shouldMatch,
                    didMatch: match != nil,
                    firstMatch: matchedStr
                )
            }
            return (results, nil)
        } catch {
            return ([], error.localizedDescription)
        }
    }

    static func detectWarnings(pattern: String) -> [String] {
        var warnings: [String] = []
        if pattern.contains(".*.*") || pattern.contains(".+.+") {
            warnings.append("Multiple greedy wildcards may cause excessive backtracking.")
        }
        if let nested = try? NSRegularExpression(pattern: #"\([^)]*[+*][^)]*\)[+*]"#),
           nested.firstMatch(in: pattern, range: NSRange(location: 0, length: (pattern as NSString).length)) != nil {
            warnings.append("Potential catastrophic backtracking (nested quantifier detected).")
        }
        if pattern.hasPrefix(".*") && !pattern.hasPrefix("^") {
            warnings.append("Leading '.*' without anchor '^' may scan redundantly across lines.")
        }
        return warnings
    }

    static func explain(pattern: String) -> [RegexTokenExplanation] {
        var tokens: [RegexTokenExplanation] = []
        let chars = Array(pattern)
        var i = 0
        var groupIndex = 0

        while i < chars.count {
            let ch = chars[i]

            // Escapes
            if ch == "\\" {
                if i + 1 < chars.count {
                    let next = chars[i + 1]
                    let tok = "\\\(next)"
                    tokens.append(explainEscape(tok))
                    i += 2
                    continue
                } else {
                    tokens.append(RegexTokenExplanation(token: "\\", category: .escape, summary: "Trailing backslash", detail: "Incomplete escape sequence at end of pattern."))
                    i += 1
                    continue
                }
            }

            // Character class [...]
            if ch == "[" {
                var j = i + 1
                if j < chars.count && chars[j] == "^" { j += 1 }
                if j < chars.count && chars[j] == "]" { j += 1 }
                while j < chars.count {
                    if chars[j] == "\\" && j + 1 < chars.count {
                        j += 2
                        continue
                    }
                    if chars[j] == "]" {
                        j += 1
                        break
                    }
                    j += 1
                }
                let slice = String(chars[i..<j])
                let negated = slice.hasPrefix("[^")
                tokens.append(
                    RegexTokenExplanation(
                        token: slice,
                        category: .charClass,
                        summary: negated ? "Negated character class" : "Character class",
                        detail: negated
                            ? "Matches any single character NOT in the set \(slice)."
                            : "Matches any single character in the set \(slice)."
                    )
                )
                i = j
                continue
            }

            // Groups & Lookarounds
            if ch == "(" {
                if i + 1 < chars.count && chars[i + 1] == "?" {
                    if i + 2 < chars.count && chars[i + 2] == ":" {
                        tokens.append(RegexTokenExplanation(token: "(?:", category: .group, summary: "Non-capturing group", detail: "Groups sub-expressions without creating a numbered capture group."))
                        i += 3
                        continue
                    } else if i + 2 < chars.count && chars[i + 2] == "=" {
                        tokens.append(RegexTokenExplanation(token: "(?=", category: .lookaround, summary: "Positive lookahead", detail: "Asserts that what follows matches the inner pattern without consuming characters."))
                        i += 3
                        continue
                    } else if i + 2 < chars.count && chars[i + 2] == "!" {
                        tokens.append(RegexTokenExplanation(token: "(?!", category: .lookaround, summary: "Negative lookahead", detail: "Asserts that what follows does NOT match the inner pattern."))
                        i += 3
                        continue
                    } else if i + 3 < chars.count && chars[i + 2] == "<" && chars[i + 3] == "=" {
                        tokens.append(RegexTokenExplanation(token: "(?<=", category: .lookaround, summary: "Positive lookbehind", detail: "Asserts that what precedes matches the inner pattern."))
                        i += 4
                        continue
                    } else if i + 3 < chars.count && chars[i + 2] == "<" && chars[i + 3] == "!" {
                        tokens.append(RegexTokenExplanation(token: "(?<!", category: .lookaround, summary: "Negative lookbehind", detail: "Asserts that what precedes does NOT match the inner pattern."))
                        i += 4
                        continue
                    } else if i + 2 < chars.count && chars[i + 2] == "<" {
                        // Named capture group (?<name>...)
                        var j = i + 3
                        while j < chars.count && chars[j] != ">" { j += 1 }
                        let name = String(chars[(i + 3)..<min(j, chars.count)])
                        groupIndex += 1
                        let endIdx = min(j + 1, chars.count)
                        tokens.append(RegexTokenExplanation(token: String(chars[i..<endIdx]), category: .group, summary: "Named group '\(name)' (#\(groupIndex))", detail: "Captures match into group #\(groupIndex) accessible by name '\(name)'."))
                        i = endIdx
                        continue
                    }
                }
                groupIndex += 1
                tokens.append(RegexTokenExplanation(token: "(", category: .group, summary: "Capturing group #\(groupIndex)", detail: "Begins capturing group #\(groupIndex). Matched text can be referenced with $\(groupIndex)."))
                i += 1
                continue
            }

            if ch == ")" {
                tokens.append(RegexTokenExplanation(token: ")", category: .group, summary: "End group", detail: "Closes the current capturing or non-capturing group."))
                i += 1
                continue
            }

            // Quantifiers {n,m}
            if ch == "{" {
                var j = i + 1
                while j < chars.count && chars[j] != "}" { j += 1 }
                if j < chars.count {
                    var endIdx = j + 1
                    var modifier = "greedy"
                    if endIdx < chars.count && (chars[endIdx] == "?" || chars[endIdx] == "+") {
                        modifier = chars[endIdx] == "?" ? "lazy" : "possessive"
                        endIdx += 1
                    }
                    let tok = String(chars[i..<endIdx])
                    tokens.append(RegexTokenExplanation(token: tok, category: .quantifier, summary: "Quantifier (\(modifier))", detail: "Repeats the preceding token according to bounds \(tok)."))
                    i = endIdx
                    continue
                }
            }

            if ch == "*" || ch == "+" || ch == "?" {
                var tok = String(ch)
                var mode = "greedy"
                if i + 1 < chars.count && (chars[i + 1] == "?" || chars[i + 1] == "+") {
                    tok.append(chars[i + 1])
                    mode = chars[i + 1] == "?" ? "lazy (fewest possible)" : "possessive (no backtracking)"
                    i += 2
                } else {
                    i += 1
                }
                let baseDesc: String
                switch ch {
                case "*": baseDesc = "0 or more times"
                case "+": baseDesc = "1 or more times"
                default: baseDesc = "0 or 1 time (optional)"
                }
                tokens.append(RegexTokenExplanation(token: tok, category: .quantifier, summary: "Matches \(baseDesc)", detail: "Repeats the preceding token \(baseDesc), \(mode)."))
                continue
            }

            switch ch {
            case "^":
                tokens.append(RegexTokenExplanation(token: "^", category: .anchor, summary: "Start of line / string", detail: "Matches the position at the beginning of a line (with 'm' flag) or string."))
            case "$":
                tokens.append(RegexTokenExplanation(token: "$", category: .anchor, summary: "End of line / string", detail: "Matches the position at the end of a line (with 'm' flag) or string."))
            case ".":
                tokens.append(RegexTokenExplanation(token: ".", category: .charClass, summary: "Any character", detail: "Matches any single character except newline (unless 's' dotall flag is enabled)."))
            case "|":
                tokens.append(RegexTokenExplanation(token: "|", category: .alternation, summary: "Alternation (OR)", detail: "Matches either the expression before or the expression after the pipe."))
            default:
                // Group consecutive literals for cleaner output
                var j = i + 1
                let special: Set<Character> = ["\\", "[", "(", ")", "{", "*", "+", "?", "^", "$", ".", "|"]
                while j < chars.count && !special.contains(chars[j]) {
                    // Stop before a character that has a quantifier attached
                    if j + 1 < chars.count && (chars[j + 1] == "*" || chars[j + 1] == "+" || chars[j + 1] == "?" || chars[j + 1] == "{") {
                        break
                    }
                    j += 1
                }
                let literal = String(chars[i..<j])
                tokens.append(RegexTokenExplanation(token: literal, category: .literal, summary: "Literal '\(literal)'", detail: "Matches the exact character sequence \"\(literal)\"."))
                i = j
                continue
            }

            i += 1
        }

        return tokens
    }

    private static func explainEscape(_ tok: String) -> RegexTokenExplanation {
        switch tok {
        case "\\d": return RegexTokenExplanation(token: tok, category: .charClass, summary: "Digit [0-9]", detail: "Matches any ASCII or Unicode digit character.")
        case "\\D": return RegexTokenExplanation(token: tok, category: .charClass, summary: "Non-digit [^0-9]", detail: "Matches any character that is not a digit.")
        case "\\w": return RegexTokenExplanation(token: tok, category: .charClass, summary: "Word character", detail: "Matches any letter, digit, or underscore [a-zA-Z0-9_].")
        case "\\W": return RegexTokenExplanation(token: tok, category: .charClass, summary: "Non-word character", detail: "Matches any character that is not a word character.")
        case "\\s": return RegexTokenExplanation(token: tok, category: .charClass, summary: "Whitespace", detail: "Matches spaces, tabs, newlines, and Unicode whitespace.")
        case "\\S": return RegexTokenExplanation(token: tok, category: .charClass, summary: "Non-whitespace", detail: "Matches any character that is not whitespace.")
        case "\\b": return RegexTokenExplanation(token: tok, category: .anchor, summary: "Word boundary", detail: "Matches the zero-width position between a word and non-word character.")
        case "\\B": return RegexTokenExplanation(token: tok, category: .anchor, summary: "Non-word boundary", detail: "Matches any position that is NOT a word boundary.")
        case "\\n": return RegexTokenExplanation(token: tok, category: .escape, summary: "Newline", detail: "Matches a line feed (LF, U+000A) character.")
        case "\\r": return RegexTokenExplanation(token: tok, category: .escape, summary: "Carriage return", detail: "Matches a carriage return (CR, U+000D) character.")
        case "\\t": return RegexTokenExplanation(token: tok, category: .escape, summary: "Tab", detail: "Matches a horizontal tab (U+0009) character.")
        case "\\A": return RegexTokenExplanation(token: tok, category: .anchor, summary: "Start of string", detail: "Matches strictly at the beginning of the entire input string.")
        case "\\Z": return RegexTokenExplanation(token: tok, category: .anchor, summary: "End of string", detail: "Matches strictly at the end of the input string.")
        default:
            let ch = String(tok.dropFirst())
            return RegexTokenExplanation(token: tok, category: .escape, summary: "Escaped '\(ch)'", detail: "Matches the literal character '\(ch)'.")
        }
    }

    private static func extractNamedGroupNames(from pattern: String) -> [String?] {
        // Scan open parens in pattern order to align with NSRegularExpression group indices
        var names: [String?] = []
        let chars = Array(pattern)
        var i = 0
        var inCharClass = false

        while i < chars.count {
            let ch = chars[i]
            if ch == "\\" {
                i += 2
                continue
            }
            if ch == "[" {
                inCharClass = true
                i += 1
                continue
            }
            if ch == "]" && inCharClass {
                inCharClass = false
                i += 1
                continue
            }
            if !inCharClass && ch == "(" {
                if i + 1 < chars.count && chars[i + 1] == "?" {
                    if i + 2 < chars.count && chars[i + 2] == "<" {
                        if i + 3 < chars.count && (chars[i + 3] == "=" || chars[i + 3] == "!") {
                            // lookbehind, non-capturing
                        } else {
                            var j = i + 3
                            while j < chars.count && chars[j] != ">" { j += 1 }
                            let name = String(chars[(i + 3)..<min(j, chars.count)])
                            names.append(name.isEmpty ? nil : name)
                        }
                    }
                    // Other (?...) constructs like (?:, (?=, (?! are non-capturing
                } else {
                    names.append(nil)
                }
            }
            i += 1
        }
        return names
    }

    private static func computeLineStarts(in text: NSString) -> [Int] {
        var starts = [0]
        var idx = 0
        while idx < text.length {
            if text.character(at: idx) == 10 { // '\n'
                starts.append(idx + 1)
            }
            idx += 1
        }
        return starts
    }

    private static func lineNumber(for location: Int, lineStarts: [Int]) -> Int {
        var low = 0
        var high = lineStarts.count - 1
        while low <= high {
            let mid = (low + high) / 2
            if lineStarts[mid] <= location {
                low = mid + 1
            } else {
                high = mid - 1
            }
        }
        return max(1, high + 1)
    }
}

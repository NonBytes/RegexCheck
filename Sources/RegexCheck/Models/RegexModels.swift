import Foundation

struct RegexFlags: Codable, Equatable, Hashable, Sendable {
    var global: Bool = true
    var caseInsensitive: Bool = false
    var anchorsMatchLines: Bool = true
    var dotMatchesLineSeparators: Bool = false
    var allowCommentsAndWhitespace: Bool = false

    var nsOptions: NSRegularExpression.Options {
        var opts: NSRegularExpression.Options = []
        if caseInsensitive { opts.insert(.caseInsensitive) }
        if anchorsMatchLines { opts.insert(.anchorsMatchLines) }
        if dotMatchesLineSeparators { opts.insert(.dotMatchesLineSeparators) }
        if allowCommentsAndWhitespace { opts.insert(.allowCommentsAndWhitespace) }
        return opts
    }

    var shortString: String {
        var s = ""
        if global { s += "g" }
        if caseInsensitive { s += "i" }
        if anchorsMatchLines { s += "m" }
        if dotMatchesLineSeparators { s += "s" }
        if allowCommentsAndWhitespace { s += "x" }
        return s.isEmpty ? "none" : s
    }

    var activeLabels: [String] {
        var labels: [String] = []
        if global { labels.append("global") }
        if caseInsensitive { labels.append("case-insensitive") }
        if anchorsMatchLines { labels.append("multiline") }
        if dotMatchesLineSeparators { labels.append("dotall") }
        if allowCommentsAndWhitespace { labels.append("extended") }
        return labels
    }
}

struct CaptureGroupInfo: Identifiable, Codable, Equatable, Sendable {
    let id: Int
    let name: String?
    let value: String?
    let rangeLocation: Int
    let rangeLength: Int

    var isMatched: Bool { value != nil }
}

struct RegexMatchResult: Identifiable, Codable, Equatable, Sendable {
    let id: Int
    let fullMatch: String
    let rangeLocation: Int
    let rangeLength: Int
    let lineNumber: Int
    let groups: [CaptureGroupInfo]
}

struct RegexEvaluationSummary: Equatable, Sendable {
    let isValid: Bool
    let errorMessage: String?
    let matches: [RegexMatchResult]
    let elapsedMs: Double
    let coveragePercent: Int
    let totalGroupsPerMatch: Int

    static let empty = RegexEvaluationSummary(
        isValid: true,
        errorMessage: nil,
        matches: [],
        elapsedMs: 0,
        coveragePercent: 0,
        totalGroupsPerMatch: 0
    )
}

enum TokenCategory: String, CaseIterable, Sendable {
    case anchor = "Anchor"
    case charClass = "Char Class"
    case quantifier = "Quantifier"
    case group = "Group"
    case lookaround = "Lookaround"
    case escape = "Escape"
    case alternation = "Alternation"
    case literal = "Literal"
}

struct RegexTokenExplanation: Identifiable, Equatable, Sendable {
    let id = UUID()
    let token: String
    let category: TokenCategory
    let summary: String
    let detail: String
}

struct BatchTestCase: Identifiable, Codable, Equatable, Sendable {
    var id: UUID = UUID()
    var input: String
    var shouldMatch: Bool
}

struct BatchTestResult: Identifiable, Equatable, Sendable {
    let id: UUID
    let input: String
    let shouldMatch: Bool
    let didMatch: Bool
    let firstMatch: String?
    var passed: Bool { shouldMatch == didMatch }
}

struct RegexPreset: Identifiable, Hashable, Sendable {
    let id = UUID()
    let name: String
    let category: String
    let pattern: String
    let flags: RegexFlags
    let sampleText: String
    let description: String
}

struct HistoryRunVersion: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let timestamp: Date
    let samplePreview: String
    let matchCount: Int
    let groupCount: Int
    let elapsedMs: Double
    let coveragePercent: Int
    let flagsShort: String
    let flagLabels: [String]
}

struct HistoryEntry: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let pattern: String
    var runs: [HistoryRunVersion]

    var latestRun: HistoryRunVersion? { runs.first }
}

enum AppTab: String, CaseIterable, Identifiable {
    case tester = "Test & Match"
    case batch = "Batch Test"
    case replace = "Find & Replace"
    case explain = "Explain Pattern"
    case examples = "Examples"
    case library = "Pattern Library"
    case docs = "Docs"
    case history = "History"

    var id: String { rawValue }
}

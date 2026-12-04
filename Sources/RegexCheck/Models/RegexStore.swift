import Foundation
import SwiftUI
import AppKit

@MainActor
@Observable
final class RegexStore {
    var selectedTab: AppTab = .tester
    var isDarkMode: Bool = false

    var pattern: String = ""
    var flags: RegexFlags = RegexFlags()
    var sampleText: String = ""
    var replaceTemplate: String = ""

    var batchCases: [BatchTestCase] = []

    var history: [HistoryEntry] = []
    var historySearchQuery: String = ""
    var expandedHistoryIDs: Set<UUID> = []
    var selectedVersionByEntry: [UUID: UUID] = [:]

    var summary: RegexEvaluationSummary {
        RegexEngine.evaluate(pattern: pattern, text: sampleText, flags: flags)
    }

    var tokenExplanations: [RegexTokenExplanation] {
        RegexEngine.explain(pattern: pattern)
    }

    var warnings: [String] {
        RegexEngine.detectWarnings(pattern: pattern)
    }

    var replaceResult: (output: String, count: Int, error: String?) {
        RegexEngine.replace(pattern: pattern, text: sampleText, template: replaceTemplate, flags: flags)
    }

    var batchEvaluation: (results: [BatchTestResult], error: String?) {
        RegexEngine.runBatch(pattern: pattern, flags: flags, cases: batchCases)
    }

    private let historyFileURL: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("RegexCheck", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.historyFileURL = dir.appendingPathComponent("history.json")
        loadHistory()
    }

    func loadExample() {
        pattern = #"(?<user>[a-zA-Z0-9._%+-]+)@(?<domain>[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})"#
        flags = RegexFlags()
        sampleText = """
        Contact support@regexcheck.dev for licensing or billing@company.co.th for invoices.
        Invalid samples: user@.com, @missing-user.org, plain-text
        Engineering alerts: dev.ops+alerts@sub.example.io
        """
        replaceTemplate = "$1 [at] $2"
        batchCases = [
            BatchTestCase(input: "alice@example.com", shouldMatch: true),
            BatchTestCase(input: "dev.ops+ci@sub.domain.co.th", shouldMatch: true),
            BatchTestCase(input: "invalid@.com", shouldMatch: false),
            BatchTestCase(input: "@no-user.org", shouldMatch: false),
            BatchTestCase(input: "bob@localhost", shouldMatch: false),
            BatchTestCase(input: "team_lead@regexcheck.dev", shouldMatch: true)
        ]
    }

    func loadExampleCase(_ example: RegexExampleCase, targetTab: AppTab = .tester) {
        pattern = example.pattern
        flags = example.flags
        sampleText = example.sampleText
        replaceTemplate = example.replaceTemplate
        batchCases = example.batchCases
        selectedTab = targetTab
    }

    func loadPreset(_ preset: RegexPreset) {
        pattern = preset.pattern
        flags = preset.flags
        sampleText = preset.sampleText
        selectedTab = .tester
    }

    func saveCurrentToHistory() {
        let trimmed = pattern.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let eval = summary
        guard eval.isValid else { return }

        let preview = sampleText
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let shortPreview = preview.count > 80 ? String(preview.prefix(80)) + "…" : preview

        let run = HistoryRunVersion(
            id: UUID(),
            timestamp: Date(),
            samplePreview: shortPreview.isEmpty ? "(empty input)" : shortPreview,
            matchCount: eval.matches.count,
            groupCount: eval.totalGroupsPerMatch,
            elapsedMs: eval.elapsedMs,
            coveragePercent: eval.coveragePercent,
            flagsShort: flags.shortString,
            flagLabels: flags.activeLabels
        )

        if let idx = history.firstIndex(where: { $0.pattern == pattern }) {
            history[idx].runs.insert(run, at: 0)
            let entry = history.remove(at: idx)
            history.insert(entry, at: 0)
            expandedHistoryIDs.insert(entry.id)
            selectedVersionByEntry[entry.id] = run.id
        } else {
            let entry = HistoryEntry(id: UUID(), pattern: pattern, runs: [run])
            history.insert(entry, at: 0)
            expandedHistoryIDs.insert(entry.id)
            selectedVersionByEntry[entry.id] = run.id
        }
        persistHistory()
    }

    func restoreHistoryEntry(_ entry: HistoryEntry) {
        pattern = entry.pattern
        selectedTab = .tester
    }

    func deleteHistoryEntry(_ entry: HistoryEntry) {
        history.removeAll { $0.id == entry.id }
        expandedHistoryIDs.remove(entry.id)
        selectedVersionByEntry.removeValue(forKey: entry.id)
        persistHistory()
    }

    func clearHistory() {
        history.removeAll()
        expandedHistoryIDs.removeAll()
        selectedVersionByEntry.removeAll()
        persistHistory()
    }

    func exportHistoryEntryJSON(_ entry: HistoryEntry) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(entry),
              let str = String(data: data, encoding: .utf8) else { return }
        saveTextWithPanel(str, defaultName: "regex-history.json")
    }

    func exportHistoryEntryMarkdown(_ entry: HistoryEntry) {
        let latest = entry.latestRun
        var md = "# RegexCheck Report\n\n"
        md += "- **Pattern:** `\(entry.pattern)`\n"
        md += "- **Total Runs:** \(entry.runs.count)\n"
        if let latest {
            md += "- **Latest Matches:** \(latest.matchCount)\n"
            md += "- **Coverage:** \(latest.coveragePercent)%\n"
            md += "- **Flags:** `\(latest.flagsShort)`\n"
            md += "- **Elapsed:** \(String(format: "%.2f ms", latest.elapsedMs))\n"
        }
        md += "\n## Run History\n\n"
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy, HH:mm:ss"
        for run in entry.runs {
            md += "- `\(formatter.string(from: run.timestamp))` — **\(run.matchCount) matches**, \(run.coveragePercent)% coverage (\(String(format: "%.2f ms", run.elapsedMs)))\n"
        }
        saveTextWithPanel(md, defaultName: "regex-report.md")
    }

    func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    private func saveTextWithPanel(_ content: String, defaultName: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = defaultName
        panel.canCreateDirectories = true
        if panel.runModal() == .OK, let url = panel.url {
            try? content.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    private func persistHistory() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(history) {
            try? data.write(to: historyFileURL)
        }
    }

    private func loadHistory() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: historyFileURL),
           let decoded = try? decoder.decode([HistoryEntry].self, from: data),
           !decoded.isEmpty {
            self.history = decoded
            if let first = decoded.first {
                expandedHistoryIDs.insert(first.id)
                if let latest = first.latestRun {
                    selectedVersionByEntry[first.id] = latest.id
                }
            }
            return
        }

        // Seed initial sample history so the History tab looks polished out of the box
        let now = Date()
        let firstRun1 = HistoryRunVersion(
            id: UUID(),
            timestamp: now,
            samplePreview: "Contact support@regexcheck.dev for licensing or billing@company.co.th...",
            matchCount: 3,
            groupCount: 2,
            elapsedMs: 0.34,
            coveragePercent: 42,
            flagsShort: "m",
            flagLabels: ["multiline"]
        )
        let firstRun2 = HistoryRunVersion(
            id: UUID(),
            timestamp: now.addingTimeInterval(-3600 * 5),
            samplePreview: "admin@example.com, invalid@.com",
            matchCount: 1,
            groupCount: 2,
            elapsedMs: 0.21,
            coveragePercent: 55,
            flagsShort: "im",
            flagLabels: ["case-insensitive", "multiline"]
        )
        let entry1 = HistoryEntry(
            id: UUID(),
            pattern: #"(?<user>[a-zA-Z0-9._%+-]+)@(?<domain>[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})"#,
            runs: [firstRun1, firstRun2]
        )
        let entry2 = HistoryEntry(
            id: UUID(),
            pattern: #"\b(?:(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)\.){3}(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)\b"#,
            runs: [
                HistoryRunVersion(
                    id: UUID(),
                    timestamp: now.addingTimeInterval(-7200),
                    samplePreview: "Gateway: 192.168.1.1, DNS: 8.8.8.8",
                    matchCount: 2,
                    groupCount: 0,
                    elapsedMs: 0.18,
                    coveragePercent: 61,
                    flagsShort: "m",
                    flagLabels: ["multiline"]
                )
            ]
        )

        self.history = [entry1, entry2]
        expandedHistoryIDs.insert(entry1.id)
        selectedVersionByEntry[entry1.id] = firstRun1.id
    }
}

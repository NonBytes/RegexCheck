import SwiftUI

struct HistoryView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    private var filteredEntries: [HistoryEntry] {
        let q = store.historySearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return store.history }
        return store.history.filter { entry in
            entry.pattern.lowercased().contains(q)
            || entry.runs.contains { $0.samplePreview.lowercased().contains(q) }
        }
    }

    private var totalRuns: Int {
        store.history.reduce(0) { $0 + $1.runs.count }
    }

    private var avgCoverage: Int {
        let allRuns = store.history.flatMap(\.runs)
        guard !allRuns.isEmpty else { return 0 }
        let sum = allRuns.reduce(0) { $0 + $1.coveragePercent }
        return Int(round(Double(sum) / Double(allRuns.count)))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header matching screenshot: "| Pattern History" + "Clear All"
                SectionHeader("Pattern History") {
                    if !store.history.isEmpty {
                        Button("Clear All") {
                            store.clearHistory()
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(PillTone.red.foreground(isDark: isDark))
                    }
                }

                // Filter input matching screenshot
                HStack(spacing: 8) {
                    TextField("Filter by pattern or sample...", text: $store.historySearchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(AppTheme.cardBackground(isDark: isDark))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                )

                // Summary stats pill bar matching screenshot
                SurfaceCard(padding: 10) {
                    HStack(spacing: 8) {
                        PillBadge(text: "\(store.history.count) Patterns", icon: "curlybraces", tone: .neutral, isCapsule: true)
                        PillBadge(text: "\(totalRuns) Saved Runs", icon: "clock", tone: .neutral, isCapsule: true)
                        PillBadge(text: "Avg Coverage: \(avgCoverage)/100", icon: "waveform.path.ecg", tone: .amber, isCapsule: true)
                        Spacer()
                    }
                }

                if filteredEntries.isEmpty {
                    SurfaceCard {
                        Text("No saved runs yet. Click \"Save Run\" in the Test & Match tab to record pattern evaluations.")
                            .font(.system(size: 13))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    }
                } else {
                    VStack(spacing: 12) {
                        ForEach(filteredEntries) { entry in
                            historyCard(for: entry)
                        }
                    }
                }
            }
            .padding(22)
        }
    }

    @ViewBuilder
    private func historyCard(for entry: HistoryEntry) -> some View {
        let isExpanded = store.expandedHistoryIDs.contains(entry.id)
        let selectedID = store.selectedVersionByEntry[entry.id] ?? entry.latestRun?.id
        let activeRun = entry.runs.first { $0.id == selectedID } ?? entry.latestRun

        SurfaceCard(
            borderColor: isExpanded ? AppTheme.accentBlue.opacity(0.65) : AppTheme.border(isDark: isDark),
            padding: 14
        ) {
            // Top Row
            HStack(spacing: 8) {
                PillBadge(text: "REGEX", tone: .neutral, isMonospace: true, isCapsule: true)

                RegexPatternText(pattern: entry.pattern, fontSize: 12.5, weight: .semibold, lineLimit: 1)
                    .truncationMode(.middle)

                PillBadge(text: "\(entry.runs.count) run\(entry.runs.count == 1 ? "" : "s")", tone: .blue)

                Spacer()

                if let activeRun {
                    PillBadge(text: "Flags: \(activeRun.flagsShort)", tone: .neutral, isMonospace: true)
                    PillBadge(
                        text: "Cov \(activeRun.coveragePercent) · \(gradeLetter(for: activeRun))",
                        tone: activeRun.matchCount > 0 ? .green : .red
                    )
                    Text(formatDate(activeRun.timestamp))
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                }

                Button {
                    store.deleteHistoryEntry(entry)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                }
                .buttonStyle(.plain)

                Button {
                    if isExpanded {
                        store.expandedHistoryIDs.remove(entry.id)
                    } else {
                        store.expandedHistoryIDs.insert(entry.id)
                    }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppTheme.accentBlue)
                }
                .buttonStyle(.plain)
            }

            // Second Row: Metric & Flag Pills
            if let activeRun {
                FlowLayout(spacing: 6) {
                    PillBadge(
                        text: "\(activeRun.matchCount) Matches",
                        tone: activeRun.matchCount > 0 ? .green : .red
                    )
                    PillBadge(
                        text: "\(activeRun.groupCount) Groups",
                        tone: .blue
                    )
                    PillBadge(
                        text: String(format: "%.2f ms", activeRun.elapsedMs),
                        tone: .amber
                    )
                    ForEach(activeRun.flagLabels, id: \.self) { flagLabel in
                        PillBadge(text: flagLabel, tone: .neutral, isMonospace: true)
                    }
                }
            }

            if isExpanded {
                Divider()
                    .padding(.vertical, 2)

                // Versions row matching screenshot
                HStack(spacing: 8) {
                    Text("Versions:")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(entry.runs) { run in
                                let isSelected = run.id == activeRun?.id
                                Button {
                                    store.selectedVersionByEntry[entry.id] = run.id
                                } label: {
                                    PillBadge(
                                        text: "\(run.coveragePercent) · \(gradeLetter(for: run)) · \(formatDate(run.timestamp))",
                                        tone: isSelected ? .blue : .neutral,
                                        isMonospace: true,
                                        isCapsule: true
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                // Export / Restore Action Row
                HStack(spacing: 8) {
                    ActionPillButton(title: "Export JSON", icon: "arrow.down.doc", tone: .neutral) {
                        store.exportHistoryEntryJSON(entry)
                    }
                    ActionPillButton(title: "Export Markdown", icon: "arrow.down.doc.fill", tone: .neutral) {
                        store.exportHistoryEntryMarkdown(entry)
                    }
                    Spacer()
                    ActionPillButton(title: "Load in Test & Match", icon: "arrow.uturn.backward", tone: .blue) {
                        store.restoreHistoryEntry(entry)
                    }
                }

                // Expanded Ring Summary Card matching screenshot
                if let activeRun {
                    let tone: PillTone = activeRun.matchCount > 0 ? .green : .red
                    ScoreRingCard(
                        score: activeRun.coveragePercent,
                        unitLabel: "/100",
                        badgeLetter: gradeLetter(for: activeRun),
                        title: activeRun.matchCount > 0 ? "Match Coverage" : "No Matches",
                        subtitle: activeRun.samplePreview,
                        tone: tone,
                        pills: [
                            ("\(activeRun.matchCount) Matches", "checkmark.circle", activeRun.matchCount > 0 ? .green : .neutral),
                            ("\(activeRun.groupCount) Groups", "curlybraces", .blue),
                            (String(format: "%.2f ms", activeRun.elapsedMs), "bolt", .amber),
                            ("Flags: \(activeRun.flagsShort)", "flag", .neutral)
                        ]
                    )
                }
            }
        }
    }

    private func gradeLetter(for run: HistoryRunVersion) -> String {
        if run.matchCount == 0 { return "D" }
        if run.coveragePercent >= 70 { return "A" }
        if run.coveragePercent >= 40 { return "B" }
        return "C"
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yyyy, HH:mm:ss"
        return f.string(from: date)
    }
}

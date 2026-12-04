import SwiftUI

struct BatchView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var newCaseText: String = ""
    @State private var newCaseShouldMatch: Bool = true

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        let batch = store.batchEvaluation
        let passedCount = batch.results.filter(\.passed).count
        let totalCount = batch.results.count
        let passRate = totalCount > 0 ? Int(round(Double(passedCount) / Double(totalCount) * 100.0)) : 0

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader("Active Regex Pattern") {
                    HStack(spacing: 8) {
                        ActionPillButton(title: "Example", icon: "sparkles", tone: .purple) {
                            store.loadExample()
                        }
                        if !store.pattern.isEmpty {
                            ActionPillButton(title: "Clear", icon: "xmark.circle", tone: .red) {
                                store.pattern = ""
                            }
                        }
                        ActionPillButton(title: "Edit in Test & Match", icon: "pencil", tone: .blue) {
                            store.selectedTab = .tester
                        }
                    }
                }

                SurfaceCard(padding: 12) {
                    HStack(spacing: 8) {
                        Text("/")
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))

                        RegexPatternField(text: $store.pattern, fontSize: 13, isDark: isDark)
                            .frame(height: 22)

                        Text("/\(store.flags.shortString == "none" ? "" : store.flags.shortString)")
                            .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.accentBlue)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(AppTheme.subtleBackground(isDark: isDark))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                    )
                }

                SectionHeader("Test String") {
                    ActionPillButton(title: "Import Lines to Batch", icon: "text.badge.plus", tone: .blue) {
                        let lines = store.sampleText
                            .components(separatedBy: .newlines)
                            .map { $0.trimmingCharacters(in: .whitespaces) }
                            .filter { !$0.isEmpty }
                        let existing = Set(store.batchCases.map(\.input))
                        for line in lines where !existing.contains(line) {
                            store.batchCases.append(BatchTestCase(input: line, shouldMatch: true))
                        }
                    }
                }

                SurfaceCard(padding: 4) {
                    HighlightedTextEditor(
                        text: $store.sampleText,
                        matches: store.summary.isValid ? store.summary.matches : [],
                        isDark: isDark
                    )
                    .frame(minHeight: 84, maxHeight: 120)
                }

                SectionHeader("Batch Assertions") {
                    PillBadge(
                        text: "\(passedCount)/\(totalCount) Passed",
                        icon: passedCount == totalCount ? "checkmark.circle" : "exclamationmark.circle",
                        tone: passedCount == totalCount ? .green : .amber,
                        isCapsule: true
                    )
                }

                // Ring Score Summary
                let ringTone: PillTone = batch.error != nil ? .red : (passRate == 100 ? .green : (passRate >= 60 ? .amber : .red))
                let grade = passRate == 100 ? "A" : (passRate >= 80 ? "B" : (passRate >= 50 ? "C" : "D"))

                ScoreRingCard(
                    score: passRate,
                    unitLabel: "% pass",
                    badgeLetter: grade,
                    title: "Batch Suite Score",
                    subtitle: batch.error ?? "\(passedCount) of \(totalCount) test cases matched expected outcome.",
                    tone: ringTone,
                    pills: [
                        ("\(passedCount) Passed", "checkmark.circle", .green),
                        ("\(totalCount - passedCount) Failed", "xmark.circle", (totalCount - passedCount) == 0 ? .neutral : .red),
                        ("Flags: \(store.flags.shortString)", "flag", .neutral)
                    ]
                )

                // Add new case bar
                SurfaceCard(padding: 12) {
                    HStack(spacing: 10) {
                        TextField("Add test input string...", text: $newCaseText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 13, design: .monospaced))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .fill(AppTheme.subtleBackground(isDark: isDark))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 7, style: .continuous)
                                    .stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                            )

                        Picker("", selection: $newCaseShouldMatch) {
                            Text("Should Match").tag(true)
                            Text("Should Not Match").tag(false)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 230)

                        ActionPillButton(title: "Add Case", icon: "plus", tone: .blue) {
                            let trimmed = newCaseText
                            guard !trimmed.isEmpty else { return }
                            store.batchCases.append(BatchTestCase(input: trimmed, shouldMatch: newCaseShouldMatch))
                            newCaseText = ""
                        }
                    }
                }

                // Test case list
                VStack(spacing: 10) {
                    ForEach(Array(store.batchCases.enumerated()), id: \.element.id) { index, testCase in
                        let res = batch.results.first { $0.id == testCase.id }
                        let passed = res?.passed ?? false

                        SurfaceCard(
                            borderColor: passed ? AppTheme.border(isDark: isDark) : PillTone.red.border(isDark: isDark),
                            padding: 12
                        ) {
                            HStack(spacing: 10) {
                                PillBadge(
                                    text: passed ? "PASS" : "FAIL",
                                    icon: passed ? "checkmark" : "xmark",
                                    tone: passed ? .green : .red,
                                    isMonospace: true
                                )

                                Text(testCase.input)
                                    .font(.system(size: 13, design: .monospaced))
                                    .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                                    .textSelection(.enabled)

                                Spacer()

                                Button {
                                    store.batchCases[index].shouldMatch.toggle()
                                } label: {
                                    PillBadge(
                                        text: testCase.shouldMatch ? "Expect: Match" : "Expect: No Match",
                                        tone: testCase.shouldMatch ? .blue : .neutral
                                    )
                                }
                                .buttonStyle(.plain)

                                PillBadge(
                                    text: (res?.didMatch ?? false) ? "Actual: Match" : "Actual: None",
                                    tone: (res?.didMatch ?? false) ? .green : .amber
                                )

                                Button {
                                    store.batchCases.removeAll { $0.id == testCase.id }
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 12))
                                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(22)
        }
    }
}

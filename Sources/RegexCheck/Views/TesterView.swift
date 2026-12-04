import SwiftUI

struct TesterView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var copiedPattern = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        let eval = store.summary
        let warnings = store.warnings

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Pattern Section
                SectionHeader("Regex Pattern") {
                    HStack(spacing: 8) {
                        ActionPillButton(
                            title: "Example",
                            icon: "sparkles",
                            tone: .purple
                        ) {
                            store.loadExample()
                        }

                        if !store.pattern.isEmpty {
                            ActionPillButton(
                                title: "Clear",
                                icon: "xmark.circle",
                                tone: .red
                            ) {
                                store.pattern = ""
                            }
                        }

                        ActionPillButton(
                            title: copiedPattern ? "Copied" : "Copy",
                            icon: copiedPattern ? "checkmark" : "doc.on.doc",
                            tone: copiedPattern ? .green : .neutral
                        ) {
                            store.copyToClipboard(store.pattern)
                            copiedPattern = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                copiedPattern = false
                            }
                        }

                        ActionPillButton(
                            title: "Save Run",
                            icon: "clock.arrow.circlepath",
                            tone: .blue
                        ) {
                            store.saveCurrentToHistory()
                        }
                    }
                }

                SurfaceCard(borderColor: eval.isValid ? nil : PillTone.red.border(isDark: isDark)) {
                    HStack(spacing: 8) {
                        Text("/")
                            .font(.system(size: 16, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))

                        RegexPatternField(text: $store.pattern, fontSize: 13.5, isDark: isDark)
                            .frame(height: 22)

                        Text("/\(store.flags.shortString == "none" ? "" : store.flags.shortString)")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.accentBlue)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(AppTheme.subtleBackground(isDark: isDark))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                    )

                    // Flag toggles & status pills
                    HStack(spacing: 8) {
                        flagToggle("g", title: "Global (All)", isOn: $store.flags.global)
                        flagToggle("i", title: "Case Insensitive", isOn: $store.flags.caseInsensitive)
                        flagToggle("m", title: "Multiline (^$)", isOn: $store.flags.anchorsMatchLines)
                        flagToggle("s", title: "Dotall (.)", isOn: $store.flags.dotMatchesLineSeparators)
                        flagToggle("x", title: "Extended", isOn: $store.flags.allowCommentsAndWhitespace)
                        Spacer()
                        if eval.isValid {
                            PillBadge(
                                text: eval.matches.isEmpty ? "No Matches" : "\(eval.matches.count) Match\(eval.matches.count == 1 ? "" : "es")",
                                icon: eval.matches.isEmpty ? "minus.circle" : "checkmark.circle",
                                tone: eval.matches.isEmpty ? .neutral : .green,
                                isCapsule: true
                            )
                        } else {
                            PillBadge(text: "Invalid Pattern", icon: "xmark.octagon", tone: .red, isCapsule: true)
                        }
                    }

                    if let error = eval.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(PillTone.red.foreground(isDark: isDark))
                            Text(error)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(PillTone.red.foreground(isDark: isDark))
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(PillTone.red.background(isDark: isDark))
                        )
                    }

                    if !warnings.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(warnings, id: \.self) { warning in
                                HStack(spacing: 6) {
                                    Image(systemName: "bolt.trianglebadge.exclamationmark")
                                        .font(.system(size: 11))
                                    Text(warning)
                                        .font(.system(size: 11.5))
                                }
                                .foregroundStyle(PillTone.amber.foreground(isDark: isDark))
                            }
                        }
                        .padding(.top, 2)
                    }
                }

                // Summary Strip (matches HeaderLens stats pill bar)
                SurfaceCard(padding: 10) {
                    FlowLayout(spacing: 8) {
                        PillBadge(
                            text: "\(eval.matches.count) Matches",
                            icon: "scope",
                            tone: eval.matches.isEmpty ? .neutral : .blue,
                            isCapsule: true
                        )
                        PillBadge(
                            text: "\(eval.totalGroupsPerMatch) Capture Groups",
                            icon: "square.stack.3d.up",
                            tone: .neutral,
                            isCapsule: true
                        )
                        PillBadge(
                            text: String(format: "%.2f ms", eval.elapsedMs),
                            icon: "clock",
                            tone: eval.elapsedMs < 5 ? .green : .amber,
                            isCapsule: true
                        )
                        PillBadge(
                            text: "Coverage: \(eval.coveragePercent)%",
                            icon: "waveform.path.ecg",
                            tone: eval.coveragePercent > 0 ? .amber : .neutral,
                            isCapsule: true
                        )
                    }
                }

                // Test String Editor
                SectionHeader("Test String") {
                    Button("Clear") {
                        store.sampleText = ""
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(PillTone.red.foreground(isDark: isDark))
                }

                SurfaceCard(padding: 4) {
                    HighlightedTextEditor(
                        text: $store.sampleText,
                        matches: eval.isValid ? eval.matches : [],
                        isDark: isDark
                    )
                    .frame(minHeight: 165, maxHeight: 240)
                }

                // Match Summary Ring Card + Match List
                SectionHeader("Match Breakdown") {
                    Text("\(eval.matches.count) item\(eval.matches.count == 1 ? "" : "s")")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                }

                let ringTone: PillTone = !eval.isValid ? .red : (eval.matches.isEmpty ? .amber : .green)
                let gradeLetter = !eval.isValid ? "E" : (eval.matches.isEmpty ? "0" : "A")
                let ringTitle = !eval.isValid ? "Syntax Error" : (eval.matches.isEmpty ? "No Matches Found" : "Pattern Matched Successfully")
                let ringSub = !eval.isValid
                    ? "Fix the regular expression syntax above."
                    : "\(eval.matches.count) match(es) covering \(eval.coveragePercent)% of input text."

                ScoreRingCard(
                    score: eval.isValid ? eval.coveragePercent : 0,
                    unitLabel: "% cov",
                    badgeLetter: gradeLetter,
                    title: ringTitle,
                    subtitle: ringSub,
                    tone: ringTone,
                    pills: [
                        ("\(eval.matches.count) Matches", "checkmark.circle", eval.matches.isEmpty ? .neutral : .green),
                        ("\(eval.totalGroupsPerMatch) Groups", "curlybraces", .blue),
                        (String(format: "%.2f ms", eval.elapsedMs), "bolt", .amber),
                        ("Flags: \(store.flags.shortString)", "flag", .neutral)
                    ]
                )

                if !eval.matches.isEmpty {
                    VStack(spacing: 10) {
                        ForEach(eval.matches) { match in
                            SurfaceCard(padding: 12) {
                                HStack(spacing: 8) {
                                    PillBadge(text: "MATCH #\(match.id)", tone: .blue, isMonospace: true)
                                    Text(match.fullMatch)
                                        .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                                        .textSelection(.enabled)
                                    Spacer()
                                    PillBadge(text: "Line \(match.lineNumber)", tone: .neutral, isMonospace: true)
                                    PillBadge(text: "[\(match.rangeLocation)..\(match.rangeLocation + match.rangeLength)]", tone: .neutral, isMonospace: true)
                                }

                                if !match.groups.isEmpty {
                                    FlowLayout(spacing: 6) {
                                        ForEach(match.groups) { group in
                                            let label = group.name != nil ? "$\(group.id) (\(group.name!))" : "$\(group.id)"
                                            let val = group.value ?? "nil"
                                            PillBadge(
                                                text: "\(label): \(val)",
                                                tone: group.isMatched ? .green : .neutral,
                                                isMonospace: true
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(22)
        }
    }

    private func flagToggle(_ short: String, title: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            HStack(spacing: 5) {
                Text(short)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
            }
            .foregroundStyle(isOn.wrappedValue ? PillTone.blue.foreground(isDark: isDark) : AppTheme.secondaryText(isDark: isDark))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isOn.wrappedValue ? PillTone.blue.background(isDark: isDark) : AppTheme.subtleBackground(isDark: isDark))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(isOn.wrappedValue ? PillTone.blue.border(isDark: isDark) : AppTheme.border(isDark: isDark), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

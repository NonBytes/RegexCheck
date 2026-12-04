import SwiftUI

struct ExplainView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        let tokens = store.tokenExplanations
        let eval = store.summary
        let warnings = store.warnings

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader("Pattern Breakdown") {
                    PillBadge(
                        text: "\(tokens.count) Token\(tokens.count == 1 ? "" : "s")",
                        icon: "text.magnifyingglass",
                        tone: .blue,
                        isCapsule: true
                    )
                }

                SurfaceCard {
                    if store.pattern.isEmpty {
                        Text("(empty pattern)")
                            .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    } else {
                        RegexPatternText(pattern: store.pattern, fontSize: 13.5)
                    }

                    if !eval.isValid, let err = eval.errorMessage {
                        PillBadge(text: err, icon: "xmark.octagon", tone: .red)
                    } else if !warnings.isEmpty {
                        ForEach(warnings, id: \.self) { w in
                            PillBadge(text: w, icon: "exclamationmark.triangle", tone: .amber)
                        }
                    } else {
                        PillBadge(text: "Valid syntax · No backtracking warnings", icon: "checkmark.shield", tone: .green, isCapsule: true)
                    }
                }

                if tokens.isEmpty {
                    SurfaceCard {
                        Text("Enter a regular expression in the Test & Match tab to inspect its token-by-token explanation.")
                            .font(.system(size: 13))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    }
                } else {
                    VStack(spacing: 10) {
                        ForEach(Array(tokens.enumerated()), id: \.element.id) { idx, item in
                            SurfaceCard(padding: 12) {
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(idx + 1)")
                                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                                        .frame(width: 24, height: 24)
                                        .background(
                                            Circle().fill(AppTheme.subtleBackground(isDark: isDark))
                                        )

                                    PillBadge(
                                        text: item.token,
                                        tone: toneForCategory(item.category),
                                        isMonospace: true
                                    )

                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 8) {
                                            Text(item.summary)
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                                            PillBadge(text: item.category.rawValue, tone: .neutral, isCapsule: true)
                                        }
                                        Text(item.detail)
                                            .font(.system(size: 12))
                                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                                    }

                                    Spacer(minLength: 0)
                                }
                            }
                        }
                    }
                }
            }
            .padding(22)
        }
    }

    private func toneForCategory(_ category: TokenCategory) -> PillTone {
        switch category {
        case .anchor: return .purple
        case .charClass: return .blue
        case .quantifier: return .amber
        case .group: return .green
        case .lookaround: return .red
        case .escape: return .blue
        case .alternation: return .amber
        case .literal: return .neutral
        }
    }
}

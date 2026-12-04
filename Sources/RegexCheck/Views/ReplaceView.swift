import SwiftUI

struct ReplaceView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var copiedOutput = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        let result = store.replaceResult

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader("Substitution Template") {
                    PillBadge(
                        text: "\(result.count) Replacement\(result.count == 1 ? "" : "s")",
                        icon: "arrow.triangle.2.circlepath",
                        tone: result.count > 0 ? .green : .neutral,
                        isCapsule: true
                    )
                }

                SurfaceCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Text("Active Pattern:")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                            RegexPatternText(pattern: store.pattern.isEmpty ? "(empty)" : store.pattern, fontSize: 12, lineLimit: 1)
                            Text("/\(store.flags.shortString == "none" ? "" : store.flags.shortString)")
                                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                                .foregroundStyle(AppTheme.accentBlue)
                        }

                        TextField("Replacement template (use $0, $1, $2...)", text: $store.replaceTemplate)
                            .textFieldStyle(.plain)
                            .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(AppTheme.primaryText(isDark: isDark))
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

                        FlowLayout(spacing: 6) {
                            quickTokenButton("$0", label: "Full match")
                            quickTokenButton("$1", label: "Group 1")
                            quickTokenButton("$2", label: "Group 2")
                            quickTokenButton("\\n", label: "Newline")
                            quickTokenButton("\\t", label: "Tab")
                        }
                    }
                }

                if let err = result.error {
                    SurfaceCard(borderColor: PillTone.red.border(isDark: isDark)) {
                        Text(err)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(PillTone.red.foreground(isDark: isDark))
                    }
                }

                SectionHeader("Transformed Output") {
                    ActionPillButton(
                        title: copiedOutput ? "Copied" : "Copy Output",
                        icon: copiedOutput ? "checkmark" : "doc.on.doc",
                        tone: copiedOutput ? .green : .blue
                    ) {
                        store.copyToClipboard(result.output)
                        copiedOutput = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            copiedOutput = false
                        }
                    }
                }

                SurfaceCard {
                    Text(result.output.isEmpty ? "(empty output)" : result.output)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundStyle(result.output.isEmpty ? AppTheme.secondaryText(isDark: isDark) : AppTheme.primaryText(isDark: isDark))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding(6)
                }
            }
            .padding(22)
        }
    }

    private func quickTokenButton(_ token: String, label: String) -> some View {
        Button {
            store.replaceTemplate += token
        } label: {
            PillBadge(text: "\(token) · \(label)", tone: .neutral, isMonospace: true)
        }
        .buttonStyle(.plain)
    }
}

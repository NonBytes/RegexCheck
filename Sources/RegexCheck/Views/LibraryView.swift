import SwiftUI

struct LibraryView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchQuery: String = ""

    private var isDark: Bool { colorScheme == .dark }

    private var filteredPresets: [RegexPreset] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return RegexPresets.all }
        return RegexPresets.all.filter {
            $0.name.lowercased().contains(q)
            || $0.category.lowercased().contains(q)
            || $0.description.lowercased().contains(q)
            || $0.pattern.lowercased().contains(q)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeader("Pattern Library") {
                    PillBadge(text: "\(RegexPresets.all.count) Presets", icon: "books.vertical", tone: .blue, isCapsule: true)
                }

                // Filter field matching screenshot style
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    TextField("Filter presets by name, category, or syntax...", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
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

                VStack(spacing: 10) {
                    ForEach(filteredPresets) { preset in
                        SurfaceCard(padding: 14) {
                            HStack(alignment: .center, spacing: 10) {
                                PillBadge(text: preset.category.uppercased(), tone: .blue, isMonospace: true)
                                Text(preset.name)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                                Spacer()
                                ActionPillButton(title: "Load in Test & Match", icon: "arrow.up.right.square", tone: .blue) {
                                    store.loadPreset(preset)
                                }
                            }

                            Text(preset.description)
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.secondaryText(isDark: isDark))

                            RegexPatternText(pattern: preset.pattern, fontSize: 12)
                                .padding(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .fill(AppTheme.subtleBackground(isDark: isDark))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                                )
                        }
                    }
                }

                SectionHeader("Quick Reference Cheat Sheet")

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(RegexPresets.cheatSheet) { item in
                        SurfaceCard(padding: 10) {
                            HStack(spacing: 10) {
                                PillBadge(text: item.token, tone: .blue, isMonospace: true)
                                Text(item.meaning)
                                    .font(.system(size: 12))
                                    .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                                Spacer()
                                Text(item.category)
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                            }
                        }
                    }
                }
            }
            .padding(22)
        }
    }
}

import SwiftUI

struct ExamplesView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchQuery: String = ""
    @State private var selectedCategory: String = "All"

    private var isDark: Bool { colorScheme == .dark }

    private var categories: [String] {
        var seen = Set<String>()
        var list = ["All"]
        for item in RegexExamples.all where !seen.contains(item.category) {
            seen.insert(item.category)
            list.append(item.category)
        }
        return list
    }

    private var filteredExamples: [RegexExampleCase] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return RegexExamples.all.filter { item in
            let matchesCat = selectedCategory == "All" || item.category == selectedCategory
            guard matchesCat else { return false }
            guard !q.isEmpty else { return true }
            return item.title.lowercased().contains(q)
                || item.category.lowercased().contains(q)
                || item.description.lowercased().contains(q)
                || item.pattern.lowercased().contains(q)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader("Interactive Examples") {
                    PillBadge(
                        text: "\(RegexExamples.all.count) Cases",
                        icon: "sparkles",
                        tone: .purple,
                        isCapsule: true
                    )
                }

                // Search bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    TextField("Filter 50 examples (e.g. Email, Thai, JWT, AWS, Log)...", text: $searchQuery)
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

                FlowLayout(spacing: 8) {
                    ForEach(categories, id: \.self) { cat in
                        let isSelected = selectedCategory == cat
                        Button {
                            selectedCategory = cat
                        } label: {
                            PillBadge(
                                text: cat,
                                tone: isSelected ? .purple : .neutral,
                                isCapsule: true
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                VStack(spacing: 12) {
                    ForEach(filteredExamples) { example in
                        SurfaceCard(padding: 14) {
                            HStack(spacing: 8) {
                                PillBadge(text: "#\(example.number)", tone: .purple, isMonospace: true)
                                PillBadge(text: example.category.uppercased(), tone: .blue, isMonospace: true)
                                Text(example.title)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundStyle(AppTheme.primaryText(isDark: isDark))

                                Spacer()

                                PillBadge(
                                    text: "\(example.batchCases.count) Batch Cases",
                                    tone: .neutral,
                                    isCapsule: true
                                )

                                ActionPillButton(title: "Batch Test", icon: "checklist", tone: .neutral) {
                                    store.loadExampleCase(example, targetTab: .batch)
                                }

                                ActionPillButton(title: "Try in Test & Match", icon: "play.circle", tone: .blue) {
                                    store.loadExampleCase(example, targetTab: .tester)
                                }
                            }

                            Text(example.description)
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.secondaryText(isDark: isDark))

                            RegexPatternText(pattern: example.pattern, fontSize: 12)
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
            }
            .padding(22)
        }
    }
}

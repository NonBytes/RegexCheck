import SwiftUI

struct RegexDocItem: Identifiable {
    let id = UUID()
    let syntax: String
    let title: String
    let category: DocCategory
    let tone: PillTone
    let explanation: String
    let examplePattern: String
    let exampleSample: String
    let note: String?
}

enum DocCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case classes = "Character Classes"
    case anchors = "Anchors"
    case quantifiers = "Quantifiers"
    case groups = "Groups"
    case lookarounds = "Lookarounds"
    case flags = "Flags"

    var id: String { rawValue }
}

struct DocsView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchQuery: String = ""
    @State private var selectedCategory: DocCategory = .all

    private var isDark: Bool { colorScheme == .dark }

    private var filteredItems: [RegexDocItem] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return Self.docItems.filter { item in
            let matchesCategory = selectedCategory == .all || item.category == selectedCategory
            guard matchesCategory else { return false }
            guard !q.isEmpty else { return true }
            return item.syntax.lowercased().contains(q)
                || item.title.lowercased().contains(q)
                || item.explanation.lowercased().contains(q)
                || item.category.rawValue.lowercased().contains(q)
        }
    }

    private var groupedCategories: [DocCategory] {
        let cats = DocCategory.allCases.filter { $0 != .all }
        return cats.filter { cat in
            filteredItems.contains { $0.category == cat }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader("Regex Reference & Documentation") {
                    PillBadge(
                        text: "\(filteredItems.count) Topics",
                        icon: "book",
                        tone: .blue,
                        isCapsule: true
                    )
                }

                // Search Bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    TextField("Search syntax, e.g. \\d, lookahead, quantifier, ^...", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                    if !searchQuery.isEmpty {
                        Button {
                            searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                        }
                        .buttonStyle(.plain)
                    }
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

                // Category Filter Pills
                FlowLayout(spacing: 8) {
                    ForEach(DocCategory.allCases) { cat in
                        let isSelected = selectedCategory == cat
                        Button {
                            selectedCategory = cat
                        } label: {
                            PillBadge(
                                text: cat.rawValue,
                                tone: isSelected ? .blue : .neutral,
                                isCapsule: true
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                if filteredItems.isEmpty {
                    SurfaceCard {
                        Text("No documentation topics match \"\(searchQuery)\".")
                            .font(.system(size: 13))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    }
                } else {
                    ForEach(groupedCategories) { category in
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(category.rawValue)

                            ForEach(filteredItems.filter { $0.category == category }) { item in
                                docCard(item)
                            }
                        }
                        .padding(.top, 4)
                    }
                }
            }
            .padding(22)
        }
    }

    private func docCard(_ item: RegexDocItem) -> some View {
        SurfaceCard(padding: 14) {
            HStack(alignment: .center, spacing: 10) {
                PillBadge(text: item.syntax, tone: item.tone, isMonospace: true)
                Text(item.title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                Spacer()
                ActionPillButton(title: "Try It", icon: "play.circle", tone: .blue) {
                    store.pattern = item.examplePattern
                    store.sampleText = item.exampleSample
                    store.selectedTab = .tester
                }
            }

            Text(item.explanation)
                .font(.system(size: 12.5))
                .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("EXAMPLE PATTERN")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    RegexPatternText(pattern: item.examplePattern, fontSize: 12)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(AppTheme.subtleBackground(isDark: isDark))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text("SAMPLE TEXT")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    Text(item.exampleSample.replacingOccurrences(of: "\n", with: " "))
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(AppTheme.primaryText(isDark: isDark))
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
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

            if let note = item.note {
                HStack(spacing: 6) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 11))
                    Text(note)
                        .font(.system(size: 11.5))
                }
                .foregroundStyle(PillTone.amber.foreground(isDark: isDark))
            }
        }
    }

    private static let docItems: [RegexDocItem] = [
        // Character Classes
        RegexDocItem(
            syntax: ".",
            title: "Any Character (Wildcard)",
            category: .classes,
            tone: .blue,
            explanation: "Matches any single character except a newline (\\n). Enable the 's' (Dotall) flag if you want '.' to match newlines too.",
            examplePattern: #"c.t"#,
            exampleSample: "cat, cut, c9t, c-t",
            note: "To match a literal dot '.', escape it as '\\.'."
        ),
        RegexDocItem(
            syntax: "\\d / \\D",
            title: "Digit / Non-Digit",
            category: .classes,
            tone: .blue,
            explanation: "\\d matches any digit (0–9). \\D (uppercase) matches anything that is NOT a digit.",
            examplePattern: #"\d{3}-\d{4}"#,
            exampleSample: "Call 555-1234 or 800-9999",
            note: nil
        ),
        RegexDocItem(
            syntax: "\\w / \\W",
            title: "Word / Non-Word Character",
            category: .classes,
            tone: .blue,
            explanation: "\\w matches letters, digits, and underscore [a-zA-Z0-9_]. \\W matches any character outside that set (spaces, punctuation, symbols).",
            examplePattern: #"\w+"#,
            exampleSample: "user_01, hello-world!",
            note: nil
        ),
        RegexDocItem(
            syntax: "\\s / \\S",
            title: "Whitespace / Non-Whitespace",
            category: .classes,
            tone: .blue,
            explanation: "\\s matches spaces, tabs, and line breaks. \\S matches any visible non-whitespace character.",
            examplePattern: #"key\s*=\s*\S+"#,
            exampleSample: "key = value123",
            note: nil
        ),
        RegexDocItem(
            syntax: "[abc] / [^abc]",
            title: "Character Set / Negated Set",
            category: .classes,
            tone: .blue,
            explanation: "[...] matches any single character listed inside the brackets (supports ranges like [a-z] or [0-9]). Adding '^' at the start [^...] negates it to match anything NOT in the set.",
            examplePattern: #"[a-f0-9]{6}"#,
            exampleSample: "color: 2563eb, ff00aa, xyz123",
            note: "Inside [...], most special characters like '.' and '+' behave as literal characters."
        ),

        // Anchors
        RegexDocItem(
            syntax: "^ / $",
            title: "Start / End of Line or String",
            category: .anchors,
            tone: .purple,
            explanation: "^ asserts the start position and $ asserts the end position. With 'm' (Multiline) enabled, they match the start and end of each line; otherwise they match the start and end of the entire string.",
            examplePattern: #"^ERROR:.*$"#,
            exampleSample: "INFO: ok\nERROR: disk full\nWARN: retry",
            note: "Anchors do not consume characters — they only check position."
        ),
        RegexDocItem(
            syntax: "\\b / \\B",
            title: "Word Boundary / Non-Boundary",
            category: .anchors,
            tone: .purple,
            explanation: "\\b matches the boundary between a word character (\\w) and a non-word character (\\W). Great for matching whole words without partial matches.",
            examplePattern: #"\bcat\b"#,
            exampleSample: "cat, catalog, scatter, my cat",
            note: "\\bcat\\b matches 'cat' and 'my cat', but NOT 'catalog' or 'scatter'."
        ),

        // Quantifiers
        RegexDocItem(
            syntax: "* / + / ?",
            title: "Zero+, One+, or Optional",
            category: .quantifiers,
            tone: .amber,
            explanation: "'*' repeats 0 or more times. '+' repeats 1 or more times. '?' repeats 0 or 1 time (makes the preceding token optional).",
            examplePattern: #"https?://\S+"#,
            exampleSample: "http://a.com https://b.com",
            note: nil
        ),
        RegexDocItem(
            syntax: "{n} / {n,m}",
            title: "Exact & Range Repetition",
            category: .quantifiers,
            tone: .amber,
            explanation: "{n} matches exactly n times. {n,} matches at least n times. {n,m} matches between n and m times.",
            examplePattern: #"\d{4}-\d{2}-\d{2}"#,
            exampleSample: "Date: 2026-12-04",
            note: nil
        ),
        RegexDocItem(
            syntax: "*? / +? / ??",
            title: "Lazy (Non-Greedy) Quantifiers",
            category: .quantifiers,
            tone: .amber,
            explanation: "By default, quantifiers are greedy (match as much as possible). Adding '?' makes them lazy so they stop at the earliest possible match.",
            examplePattern: #"".+?""#,
            exampleSample: #"say "hello" and "world""#,
            note: "Without '?', \".+\" would match from the first quote all the way to the last quote!"
        ),

        // Groups
        RegexDocItem(
            syntax: "(...)",
            title: "Capturing Group",
            category: .groups,
            tone: .green,
            explanation: "Groups tokens together and saves the matched substring so you can inspect it or reference it in Find & Replace as $1, $2, etc.",
            examplePattern: #"(\d{2}):(\d{2})"#,
            exampleSample: "Time: 10:48 and 23:59",
            note: nil
        ),
        RegexDocItem(
            syntax: "(?:...)",
            title: "Non-Capturing Group",
            category: .groups,
            tone: .green,
            explanation: "Groups tokens together (for applying quantifiers or alternation '|') WITHOUT creating a numbered capture group.",
            examplePattern: #"(?:http|https)://\S+"#,
            exampleSample: "https://regexcheck.dev",
            note: "Cleaner and slightly faster when you don't need to extract the group value."
        ),
        RegexDocItem(
            syntax: "(?<name>...)",
            title: "Named Capturing Group",
            category: .groups,
            tone: .green,
            explanation: "Assigns a readable name to a capturing group so you can see what each captured value represents.",
            examplePattern: #"(?<user>[^@]+)@(?<domain>\S+)"#,
            exampleSample: "support@regexcheck.dev",
            note: nil
        ),
        RegexDocItem(
            syntax: "|",
            title: "Alternation (OR)",
            category: .groups,
            tone: .red,
            explanation: "Matches either the expression on the left OR the expression on the right. Combine with (...) or (?:...) to scope the choices.",
            examplePattern: #"\b(?:GET|POST|DELETE)\b"#,
            exampleSample: "GET /users, POST /login, PUT /item",
            note: nil
        ),

        // Lookarounds
        RegexDocItem(
            syntax: "(?=...) / (?!...)",
            title: "Positive / Negative Lookahead",
            category: .lookarounds,
            tone: .red,
            explanation: "(?=...) checks that what follows matches the pattern without consuming it. (?!...) checks that what follows does NOT match.",
            examplePattern: #"\d+(?=px)"#,
            exampleSample: "width: 120px, height: 40em",
            note: "Matches '120' (not '120px') because lookahead doesn't include 'px' in the match."
        ),
        RegexDocItem(
            syntax: "(?<=...) / (?<!...)",
            title: "Positive / Negative Lookbehind",
            category: .lookarounds,
            tone: .red,
            explanation: "(?<=...) checks that what precedes the current position matches. (?<!...) checks that what precedes does NOT match.",
            examplePattern: #"(?<=\$)\d+"#,
            exampleSample: "Price: $199, Discount: 20%",
            note: "Matches '199' only when preceded by '$'."
        ),

        // Flags
        RegexDocItem(
            syntax: "g / i / m / s / x",
            title: "Regex Flags",
            category: .flags,
            tone: .neutral,
            explanation: "'g' (Global) finds all matches instead of stopping at the first. 'i' ignores case. 'm' makes ^/$ match per line. 's' lets '.' match newlines. 'x' ignores unescaped whitespace and allows # comments.",
            examplePattern: #"hello"#,
            exampleSample: "Hello HELLO hello",
            note: "Toggle these flags directly below the pattern input in Test & Match."
        )
    ]
}

import SwiftUI

struct ContentView: View {
    @Bindable var store: RegexStore
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var tabNamespace

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            tabBar
            Divider()
                .overlay(AppTheme.border(isDark: isDark))

            Group {
                switch store.selectedTab {
                case .tester:
                    TesterView(store: store)
                case .replace:
                    ReplaceView(store: store)
                case .explain:
                    ExplainView(store: store)
                case .batch:
                    BatchView(store: store)
                case .examples:
                    ExamplesView(store: store)
                case .library:
                    LibraryView(store: store)
                case .docs:
                    DocsView(store: store)
                case .history:
                    HistoryView(store: store)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(AppTheme.canvasBackground(isDark: isDark))
        .preferredColorScheme(store.isDarkMode ? .dark : .light)
    }

    private var headerBar: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x3B82F6), Color(hex: 0x1D4ED8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 36, height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.25), lineWidth: 1)
                    )
                    .shadow(color: Color(hex: 0x2563EB).opacity(0.25), radius: 3, y: 1)

                Text("/.*/")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("RegexCheck")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText(isDark: isDark))

                HStack(spacing: 8) {
                    Text("Regular expression tester & pattern analyzer")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))

                    Text("REGEXCHECK")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(0.5)
                        .foregroundStyle(AppTheme.accentBlue)
                }
            }

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    store.isDarkMode.toggle()
                }
            } label: {
                Image(systemName: store.isDarkMode ? "moon.fill" : "sun.max")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    .frame(width: 32, height: 32)
                    .background(
                        Circle().fill(AppTheme.cardBackground(isDark: isDark))
                    )
                    .overlay(
                        Circle().stroke(AppTheme.border(isDark: isDark), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .help("Toggle Light / Dark Mode (⌘D)")
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 10)
    }

    private var tabBar: some View {
        HStack(spacing: 22) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = store.selectedTab == tab
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        store.selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(tab.rawValue)
                            .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                            .foregroundStyle(isSelected ? AppTheme.accentBlue : AppTheme.secondaryText(isDark: isDark))

                        ZStack {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: 2)
                            if isSelected {
                                Rectangle()
                                    .fill(AppTheme.accentBlue)
                                    .frame(height: 2)
                                    .matchedGeometryEffect(id: "ActiveTabUnderline", in: tabNamespace)
                            }
                        }
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }
}

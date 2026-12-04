import SwiftUI

struct PillBadge: View {
    let text: String
    var icon: String? = nil
    var tone: PillTone = .neutral
    var isMonospace: Bool = false
    var isCapsule: Bool = false
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
            }
            Text(text)
                .font(isMonospace ? .system(size: 11.5, weight: .medium, design: .monospaced) : .system(size: 11.5, weight: .medium))
                .lineLimit(1)
        }
        .foregroundStyle(tone.foreground(isDark: isDark))
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: isCapsule ? 999 : 6, style: .continuous)
                .fill(tone.background(isDark: isDark))
        )
        .overlay(
            RoundedRectangle(cornerRadius: isCapsule ? 999 : 6, style: .continuous)
                .stroke(tone.border(isDark: isDark), lineWidth: 1)
        )
    }
}

struct SectionHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    init(_ title: String, @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }) {
        self.title = title
        self.trailing = trailing
    }

    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(AppTheme.accentBlue)
                .frame(width: 3, height: 15)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText(isDark: isDark))
            Spacer()
            trailing()
        }
    }
}

struct SurfaceCard<Content: View>: View {
    var borderColor: Color? = nil
    var padding: CGFloat = 14
    @ViewBuilder var content: () -> Content
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content()
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.cardBackground(isDark: isDark))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(borderColor ?? AppTheme.border(isDark: isDark), lineWidth: 1)
        )
    }
}

struct ActionPillButton: View {
    let title: String
    let icon: String
    var tone: PillTone = .neutral
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @State private var isHovering = false

    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .medium))
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
            }
            .foregroundStyle(tone.foreground(isDark: isDark))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(isHovering ? tone.border(isDark: isDark).opacity(0.2) : tone.background(isDark: isDark))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .stroke(tone.border(isDark: isDark), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}

struct ScoreRingCard: View {
    let score: Int
    let unitLabel: String
    let badgeLetter: String
    let title: String
    let subtitle: String
    let tone: PillTone
    let pills: [(text: String, icon: String?, tone: PillTone)]
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }

    private var progress: Double {
        Double(max(0, min(100, score))) / 100.0
    }

    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(AppTheme.border(isDark: isDark), lineWidth: 7)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        tone.foreground(isDark: isDark),
                        style: StrokeStyle(lineWidth: 7, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.35), value: progress)

                VStack(spacing: 0) {
                    Text("\(score)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(tone.foreground(isDark: isDark))
                    Text(unitLabel)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                }
            }
            .frame(width: 74, height: 74)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(badgeLetter)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(tone.foreground(isDark: isDark))
                        .frame(width: 30, height: 30)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(tone.background(isDark: isDark))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .stroke(tone.border(isDark: isDark), lineWidth: 1)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(tone.foreground(isDark: isDark))
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.secondaryText(isDark: isDark))
                    }
                }

                FlowLayout(spacing: 6) {
                    ForEach(Array(pills.enumerated()), id: \.offset) { _, item in
                        PillBadge(
                            text: item.text,
                            icon: item.icon,
                            tone: item.tone,
                            isCapsule: true
                        )
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.cardBackground(isDark: isDark))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(tone.border(isDark: isDark), lineWidth: 1)
        )
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }

        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

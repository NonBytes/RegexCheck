import SwiftUI

enum PillTone {
    case neutral
    case blue
    case green
    case red
    case amber
    case purple

    func foreground(isDark: Bool) -> Color {
        switch self {
        case .neutral: return isDark ? Color(hex: 0xCBD5E1) : Color(hex: 0x334155)
        case .blue:    return isDark ? Color(hex: 0x60A5FA) : Color(hex: 0x2563EB)
        case .green:   return isDark ? Color(hex: 0x4ADE80) : Color(hex: 0x15803D)
        case .red:     return isDark ? Color(hex: 0xF87171) : Color(hex: 0xDC2626)
        case .amber:   return isDark ? Color(hex: 0xFBBF24) : Color(hex: 0xA16207)
        case .purple:  return isDark ? Color(hex: 0xC084FC) : Color(hex: 0x7E22CE)
        }
    }

    func background(isDark: Bool) -> Color {
        switch self {
        case .neutral: return isDark ? Color(hex: 0x1E293B) : Color(hex: 0xF8FAFC)
        case .blue:    return isDark ? Color(hex: 0x1E3A8A).opacity(0.28) : Color(hex: 0xEFF6FF)
        case .green:   return isDark ? Color(hex: 0x14532D).opacity(0.28) : Color(hex: 0xF0FDF4)
        case .red:     return isDark ? Color(hex: 0x7F1D1D).opacity(0.28) : Color(hex: 0xFEF2F2)
        case .amber:   return isDark ? Color(hex: 0x78350F).opacity(0.28) : Color(hex: 0xFEFCE8)
        case .purple:  return isDark ? Color(hex: 0x581C87).opacity(0.28) : Color(hex: 0xFAF5FF)
        }
    }

    func border(isDark: Bool) -> Color {
        switch self {
        case .neutral: return isDark ? Color(hex: 0x334155) : Color(hex: 0xCBD5E1)
        case .blue:    return isDark ? Color(hex: 0x3B82F6).opacity(0.55) : Color(hex: 0x93C5FD)
        case .green:   return isDark ? Color(hex: 0x22C55E).opacity(0.55) : Color(hex: 0x86EFAC)
        case .red:     return isDark ? Color(hex: 0xEF4444).opacity(0.55) : Color(hex: 0xFCA5A5)
        case .amber:   return isDark ? Color(hex: 0xF59E0B).opacity(0.55) : Color(hex: 0xFCD34D)
        case .purple:  return isDark ? Color(hex: 0xA855F7).opacity(0.55) : Color(hex: 0xD8B4FE)
        }
    }
}

enum AppTheme {
    static func canvasBackground(isDark: Bool) -> Color {
        isDark ? Color(hex: 0x0B1120) : Color(hex: 0xFFFFFF)
    }

    static func subtleBackground(isDark: Bool) -> Color {
        isDark ? Color(hex: 0x111827) : Color(hex: 0xF8FAFC)
    }

    static func cardBackground(isDark: Bool) -> Color {
        isDark ? Color(hex: 0x0F172A) : Color(hex: 0xFFFFFF)
    }

    static func border(isDark: Bool) -> Color {
        isDark ? Color(hex: 0x1E293B) : Color(hex: 0xE2E8F0)
    }

    static func strongBorder(isDark: Bool) -> Color {
        isDark ? Color(hex: 0x334155) : Color(hex: 0xCBD5E1)
    }

    static func primaryText(isDark: Bool) -> Color {
        isDark ? Color(hex: 0xF1F5F9) : Color(hex: 0x0F172A)
    }

    static func secondaryText(isDark: Bool) -> Color {
        isDark ? Color(hex: 0x94A3B8) : Color(hex: 0x64748B)
    }

    static let accentBlue = Color(hex: 0x2563EB)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

import SwiftUI

// MARK: - Design System matching Web GTD
enum GTDTheme {
    // Background gradient: from-slate-900 via-purple-900 to-slate-900
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.09, blue: 0.16),   // slate-900
            Color(red: 0.34, green: 0.11, blue: 0.36),   // purple-900
            Color(red: 0.06, green: 0.09, blue: 0.16),   // slate-900
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Accent: indigo-to-purple gradient
    static let accentGradient = LinearGradient(
        colors: [
            Color(red: 0.39, green: 0.40, blue: 0.95),   // indigo-500
            Color(red: 0.66, green: 0.33, blue: 0.97),   // purple-500
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    // Card: bg-white/10 backdrop-blur-lg border-white/20
    static let cardBackground = Color.white.opacity(0.08)
    static let cardBorder = Color.white.opacity(0.12)

    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)

    // Specific colors
    static let indigo = Color(red: 0.39, green: 0.40, blue: 0.95)
    static let purple = Color(red: 0.66, green: 0.33, blue: 0.97)
    static let green = Color(red: 0.13, green: 0.73, blue: 0.45)
    static let orange = Color(red: 0.96, green: 0.62, blue: 0.04)
    static let red = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let pink = Color(red: 0.93, green: 0.28, blue: 0.60)
    static let cyan = Color(red: 0.02, green: 0.71, blue: 0.83)

    // Pill button
    static let pillBackground = Color.black.opacity(0.4)
    static let pillBorder = Color.white.opacity(0.1)

    // Spacing
    static let spacingSM: CGFloat = 8
    static let spacingMD: CGFloat = 12
    static let spacingLG: CGFloat = 16
    static let spacingXL: CGFloat = 24

    // Radius matching rounded-3xl = 24, rounded-2xl = 16, rounded-xl = 12
    static let radiusXL: CGFloat = 24
    static let radiusLG: CGFloat = 16
    static let radiusMD: CGFloat = 12

    // Animation
    static let spring = Animation.spring(response: 0.35, dampingFraction: 0.75)
    static let quick = Animation.easeInOut(duration: 0.2)
}

// MARK: - Glass Card Modifier
struct GlassCard: ViewModifier {
    var padding: CGFloat = GTDTheme.spacingXL

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: GTDTheme.radiusXL)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: GTDTheme.radiusXL)
                            .fill(GTDTheme.cardBackground)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: GTDTheme.radiusXL)
                            .strokeBorder(GTDTheme.cardBorder, lineWidth: 1)
                    }
            }
            .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
    }
}

extension View {
    func glassCard(padding: CGFloat = GTDTheme.spacingXL) -> some View {
        modifier(GlassCard(padding: padding))
    }
}

import SwiftUI

// MARK: - Design System matching Web GTD
enum GTDTheme {
    // Accent: indigo-to-purple gradient
    static let accentGradient = LinearGradient(
        colors: [
            Color(hex: "6366f1") ?? .indigo,  // indigo-500
            Color(hex: "a855f7") ?? .purple,  // purple-500
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    // Card: bg-white/[0.03] backdrop-blur-2xl border-white/10
    static let cardBackground = Color.white.opacity(0.04)
    static let cardBorder = Color.white.opacity(0.12)

    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)

    // Specific colors
    static let indigo = Color(hex: "6366f1") ?? .indigo
    static let purple = Color(hex: "a855f7") ?? .purple
    static let green = Color(hex: "22c55e") ?? .green
    static let orange = Color(hex: "f97316") ?? .orange
    static let red = Color(hex: "ef4444") ?? .red
    static let pink = Color(hex: "ec4899") ?? .pink
    static let cyan = Color(hex: "06b6d4") ?? .cyan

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
    
    // Background corresponding to Tailwind radial gradient
    @ViewBuilder
    static var appBackground: some View {
        ZStack {
            Color(hex: "0f172a") ?? .black // slate-900 base
            
            // Top Right purple glow (via-purple-900/20)
            RadialGradient(
                colors: [
                    (Color(hex: "581c87") ?? .purple).opacity(0.4),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 100,
                endRadius: 900
            )
            
            // Bottom Left subtle indigo glow for balance
            RadialGradient(
                colors: [
                    (Color(hex: "6366f1") ?? .indigo).opacity(0.15),
                    Color.clear
                ],
                center: .bottomLeading,
                startRadius: 50,
                endRadius: 700
            )
        }
        .ignoresSafeArea()
    }
}

// MARK: - Glass Card Modifier
struct GlassCard: ViewModifier {
    var padding: CGFloat = GTDTheme.spacingXL

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: GTDTheme.radiusXL, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark) // 强制使用深色 Material 避免浅色模式下泛白
                    .overlay {
                        RoundedRectangle(cornerRadius: GTDTheme.radiusXL, style: .continuous)
                            .fill(GTDTheme.cardBackground)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: GTDTheme.radiusXL, style: .continuous)
                            .strokeBorder(GTDTheme.cardBorder, lineWidth: 1)
                            .blendMode(.screen)
                    }
            }
            .shadow(color: .black.opacity(0.4), radius: 30, y: 15)
    }
}

extension View {
    func glassCard(padding: CGFloat = GTDTheme.spacingXL) -> some View {
        modifier(GlassCard(padding: padding))
    }
}

import SwiftUI

// MARK: - Design System
enum GTDTheme {
    // MARK: Colors
    static let accent = Color.accentColor
    static let teal = Color(hue: 0.48, saturation: 0.7, brightness: 0.85)
    static let indigo = Color(hue: 0.72, saturation: 0.6, brightness: 0.8)
    static let coral = Color(hue: 0.02, saturation: 0.65, brightness: 0.95)
    static let amber = Color(hue: 0.1, saturation: 0.7, brightness: 0.95)
    static let mint = Color(hue: 0.42, saturation: 0.5, brightness: 0.9)

    static let surfacePrimary = Color(.windowBackgroundColor)
    static let surfaceSecondary = Color(.controlBackgroundColor)
    static let textPrimary = Color(.labelColor)
    static let textSecondary = Color(.secondaryLabelColor)
    static let textTertiary = Color(.tertiaryLabelColor)
    static let separator = Color(.separatorColor)

    // MARK: Gradients
    static let accentGradient = LinearGradient(
        colors: [teal, indigo],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmGradient = LinearGradient(
        colors: [coral, amber],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let coolGradient = LinearGradient(
        colors: [mint, teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Section Colors
    static func sectionColor(for section: SidebarSection) -> Color {
        switch section {
        case .inbox: .blue
        case .today: .orange
        case .nextActions: teal
        case .projects: indigo
        case .waiting: .purple
        case .someday: mint
        case .completed: .green
        }
    }

    static func priorityColor(for priority: Priority) -> Color {
        switch priority {
        case .none: textTertiary
        case .low: .blue
        case .medium: .orange
        case .high: .red
        }
    }

    // MARK: Spacing
    static let spacingXS: CGFloat = 4
    static let spacingSM: CGFloat = 8
    static let spacingMD: CGFloat = 12
    static let spacingLG: CGFloat = 16
    static let spacingXL: CGFloat = 24

    // MARK: Corner Radius
    static let radiusSM: CGFloat = 6
    static let radiusMD: CGFloat = 10
    static let radiusLG: CGFloat = 14

    // MARK: Animation
    static let springAnimation = Animation.spring(response: 0.35, dampingFraction: 0.75)
    static let quickAnimation = Animation.easeInOut(duration: 0.2)
}

// MARK: - View Modifiers

struct GlassBackground: ViewModifier {
    var cornerRadius: CGFloat = GTDTheme.radiusMD

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
    }
}

struct CardStyle: ViewModifier {
    var isSelected: Bool = false

    func body(content: Content) -> some View {
        content
            .padding(GTDTheme.spacingMD)
            .background {
                RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                    .fill(isSelected ? Color.accentColor.opacity(0.1) : Color(.controlBackgroundColor))
                    .overlay {
                        RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                            .strokeBorder(
                                isSelected ? Color.accentColor.opacity(0.3) : Color.clear,
                                lineWidth: 1
                            )
                    }
            }
    }
}

extension View {
    func glassBackground(cornerRadius: CGFloat = GTDTheme.radiusMD) -> some View {
        modifier(GlassBackground(cornerRadius: cornerRadius))
    }

    func cardStyle(isSelected: Bool = false) -> some View {
        modifier(CardStyle(isSelected: isSelected))
    }
}

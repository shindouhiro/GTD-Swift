import Foundation
import SwiftUI

// MARK: - View Mode (Calendar / Table)
enum ViewMode: String, CaseIterable, Identifiable {
    case calendar
    case table

    var id: String { rawValue }

    var label: String {
        switch self {
        case .calendar: "日历"
        case .table: "列表"
        }
    }

    var icon: String {
        switch self {
        case .calendar: "calendar"
        case .table: "list.bullet"
        }
    }
}

// MARK: - Date Filter
enum DateFilterType: String, CaseIterable, Identifiable {
    case today
    case lastMonth
    case lastYear
    case all

    var id: String { rawValue }

    var label: String {
        switch self {
        case .today: "今天"
        case .lastMonth: "最近一月"
        case .lastYear: "最近一年"
        case .all: "全部"
        }
    }
}

// MARK: - Category
struct GTDCategory: Identifiable, Codable, Hashable {
    var id: String = UUID().uuidString
    var name: String
    var color: String  // hex color
    var icon: String   // SF Symbol name

    var swiftColor: Color {
        Color(hex: color) ?? .indigo
    }

    static let defaults: [GTDCategory] = [
        GTDCategory(name: "工作", color: "#6366f1", icon: "briefcase.fill"),
        GTDCategory(name: "学习", color: "#8b5cf6", icon: "book.fill"),
        GTDCategory(name: "生活", color: "#ec4899", icon: "heart.fill"),
        GTDCategory(name: "运动", color: "#10b981", icon: "figure.run"),
        GTDCategory(name: "阅读", color: "#f59e0b", icon: "text.book.closed.fill"),
        GTDCategory(name: "项目", color: "#06b6d4", icon: "hammer.fill"),
    ]
}

// MARK: - Color Extension
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

        self.init(
            red: Double((rgb & 0xFF0000) >> 16) / 255.0,
            green: Double((rgb & 0x00FF00) >> 8) / 255.0,
            blue: Double(rgb & 0x0000FF) / 255.0
        )
    }
}

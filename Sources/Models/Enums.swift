import Foundation

// MARK: - GTD Item Status
enum ItemStatus: String, Codable, CaseIterable, Identifiable {
    case inbox = "inbox"
    case nextAction = "next"
    case waiting = "waiting"
    case someday = "someday"
    case done = "done"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .inbox: "收集箱"
        case .nextAction: "下一步行动"
        case .waiting: "等待中"
        case .someday: "将来 / 也许"
        case .done: "已完成"
        }
    }

    var icon: String {
        switch self {
        case .inbox: "tray.and.arrow.down"
        case .nextAction: "bolt.fill"
        case .waiting: "clock.arrow.circlepath"
        case .someday: "sparkles"
        case .done: "checkmark.circle.fill"
        }
    }
}

// MARK: - Priority
enum Priority: Int, Codable, CaseIterable, Comparable, Identifiable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .none: "无"
        case .low: "低"
        case .medium: "中"
        case .high: "高"
        }
    }

    var color: String {
        switch self {
        case .none: "secondary"
        case .low: "blue"
        case .medium: "orange"
        case .high: "red"
        }
    }

    var icon: String {
        switch self {
        case .none: "minus"
        case .low: "arrow.down"
        case .medium: "arrow.right"
        case .high: "arrow.up"
        }
    }

    static func < (lhs: Priority, rhs: Priority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Project Status
enum ProjectStatus: String, Codable, CaseIterable, Identifiable {
    case active = "active"
    case completed = "completed"
    case onHold = "onHold"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .active: "进行中"
        case .completed: "已完成"
        case .onHold: "暂停"
        }
    }

    var icon: String {
        switch self {
        case .active: "folder.fill"
        case .completed: "folder.fill.badge.checkmark"
        case .onHold: "folder.fill.badge.minus"
        }
    }
}

// MARK: - Sidebar Section
enum SidebarSection: String, CaseIterable, Identifiable {
    case inbox
    case today
    case nextActions
    case projects
    case waiting
    case someday
    case completed

    var id: String { rawValue }

    var label: String {
        switch self {
        case .inbox: "收集箱"
        case .today: "今天"
        case .nextActions: "下一步行动"
        case .projects: "项目"
        case .waiting: "等待中"
        case .someday: "将来 / 也许"
        case .completed: "已完成"
        }
    }

    var icon: String {
        switch self {
        case .inbox: "tray.and.arrow.down.fill"
        case .today: "star.fill"
        case .nextActions: "bolt.fill"
        case .projects: "folder.fill"
        case .waiting: "clock.arrow.circlepath"
        case .someday: "sparkles"
        case .completed: "checkmark.circle.fill"
        }
    }
}

// MARK: - Predefined Contexts
enum GTDContext: String, CaseIterable, Identifiable {
    case none = ""
    case computer = "💻 电脑"
    case phone = "📱 手机"
    case office = "🏢 办公室"
    case home = "🏠 家"
    case errands = "🛒 外出"
    case anywhere = "🌍 任何地方"

    var id: String { rawValue }
}

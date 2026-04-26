import Foundation
import SwiftData

@Model
final class GTDItem {
    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""

    // Store raw values for SwiftData @Query predicate compatibility
    var statusRaw: String = ItemStatus.inbox.rawValue
    var priorityRaw: Int = Priority.none.rawValue

    var dueDate: Date?
    var context: String = ""
    var createdAt: Date = Date()
    var completedAt: Date?

    var project: GTDProject?

    // MARK: - Computed Properties

    var status: ItemStatus {
        get { ItemStatus(rawValue: statusRaw) ?? .inbox }
        set {
            statusRaw = newValue.rawValue
            if newValue == .done {
                completedAt = Date()
            } else {
                completedAt = nil
            }
        }
    }

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .none }
        set { priorityRaw = newValue.rawValue }
    }

    var isDone: Bool { status == .done }

    var isOverdue: Bool {
        guard let dueDate else { return false }
        return !isDone && dueDate < Date()
    }

    var isDueToday: Bool {
        guard let dueDate else { return false }
        return Calendar.current.isDateInToday(dueDate)
    }

    // MARK: - Init

    init(
        title: String,
        notes: String = "",
        status: ItemStatus = .inbox,
        priority: Priority = .none,
        dueDate: Date? = nil,
        context: String = "",
        project: GTDProject? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.statusRaw = status.rawValue
        self.priorityRaw = priority.rawValue
        self.dueDate = dueDate
        self.context = context
        self.createdAt = Date()
        self.project = project
    }
}

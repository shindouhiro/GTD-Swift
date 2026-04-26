import Foundation
import SwiftData

@Model
final class GTDProject {
    var id: UUID = UUID()
    var name: String = ""
    var notes: String = ""
    var statusRaw: String = ProjectStatus.active.rawValue
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify)
    var items: [GTDItem] = []

    // MARK: - Computed Properties

    var status: ProjectStatus {
        get { ProjectStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    var activeItems: [GTDItem] {
        items.filter { $0.status != .done }
    }

    var completedItems: [GTDItem] {
        items.filter { $0.status == .done }
    }

    var progress: Double {
        guard !items.isEmpty else { return 0 }
        return Double(completedItems.count) / Double(items.count)
    }

    // MARK: - Init

    init(name: String, notes: String = "") {
        self.id = UUID()
        self.name = name
        self.notes = notes
        self.statusRaw = ProjectStatus.active.rawValue
        self.createdAt = Date()
    }
}

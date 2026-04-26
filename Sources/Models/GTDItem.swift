import Foundation
import SwiftData

@Model
final class GTDItem {
    var id: UUID = UUID()
    var text: String = ""
    var date: Date = Date()
    var completed: Bool = false
    var categoryId: String = ""
    var createdAt: Date = Date()

    init(
        text: String,
        date: Date = Date(),
        completed: Bool = false,
        categoryId: String = ""
    ) {
        self.id = UUID()
        self.text = text
        self.date = date
        self.completed = completed
        self.categoryId = categoryId
        self.createdAt = Date()
    }
}

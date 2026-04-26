import SwiftUI

@Observable
final class AppState {
    var viewMode: ViewMode = .calendar
    var dateFilter: DateFilterType = .today
    var selectedDate: Date? = Date()
    var selectedCategoryId: String?
    var isAddingTodo = false
    var newTodoText = ""
    var newTodoCategoryId: String?
    var searchText = ""
}

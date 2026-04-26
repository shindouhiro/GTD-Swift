import SwiftUI

@Observable
final class AppState {
    var selectedSection: SidebarSection = .inbox
    var selectedItem: GTDItem?
    var isAddingItem = false
    var isAddingProject = false
    var searchText = ""
    var selectedProject: GTDProject?

    // Quick add
    var quickAddTitle = ""
}

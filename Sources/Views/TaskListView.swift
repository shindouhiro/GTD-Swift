import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext

    // All items - filtered in computed properties based on section
    @Query(sort: \GTDItem.createdAt, order: .reverse) private var allItems: [GTDItem]
    @Query(filter: #Predicate<GTDProject> { $0.statusRaw == "active" }) private var projects: [GTDProject]

    private var filteredItems: [GTDItem] {
        let sectionItems: [GTDItem]
        switch appState.selectedSection {
        case .inbox:
            sectionItems = allItems.filter { $0.status == .inbox }
        case .today:
            sectionItems = allItems.filter { ($0.isDueToday || $0.isOverdue) && !$0.isDone }
        case .nextActions:
            sectionItems = allItems.filter { $0.status == .nextAction }
        case .waiting:
            sectionItems = allItems.filter { $0.status == .waiting }
        case .someday:
            sectionItems = allItems.filter { $0.status == .someday }
        case .completed:
            sectionItems = allItems.filter { $0.status == .done }
        case .projects:
            sectionItems = []  // handled separately
        }

        if appState.searchText.isEmpty {
            return sectionItems
        }
        return sectionItems.filter {
            $0.title.localizedCaseInsensitiveContains(appState.searchText)
            || $0.notes.localizedCaseInsensitiveContains(appState.searchText)
        }
    }

    var body: some View {
        Group {
            if appState.selectedSection == .projects {
                projectListContent
            } else {
                taskListContent
            }
        }
        .navigationTitle(appState.selectedSection.label)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                sortMenu
                Button {
                    appState.isAddingItem = true
                } label: {
                    Image(systemName: "plus")
                }
                .help("新建任务 ⌘N")
            }
        }
    }

    // MARK: - Task List

    @ViewBuilder
    private var taskListContent: some View {
        if filteredItems.isEmpty {
            EmptyStateView(section: appState.selectedSection)
        } else {
            List(selection: Binding(
                get: { appState.selectedItem },
                set: { appState.selectedItem = $0 }
            )) {
                ForEach(filteredItems) { item in
                    TaskRowView(item: item)
                        .tag(item)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                withAnimation(GTDTheme.springAnimation) {
                                    modelContext.delete(item)
                                }
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                withAnimation(GTDTheme.springAnimation) {
                                    item.status = item.isDone ? .inbox : .done
                                }
                            } label: {
                                Label(
                                    item.isDone ? "恢复" : "完成",
                                    systemImage: item.isDone ? "arrow.uturn.backward" : "checkmark"
                                )
                            }
                            .tint(.green)
                        }
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
    }

    // MARK: - Project List

    @ViewBuilder
    private var projectListContent: some View {
        if projects.isEmpty {
            EmptyStateView(section: .projects)
        } else {
            List(selection: Binding(
                get: { appState.selectedItem },
                set: { appState.selectedItem = $0 }
            )) {
                ForEach(projects) { project in
                    ProjectRowView(project: project)
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
        }
    }

    // MARK: - Sort Menu

    private var sortMenu: some View {
        Menu {
            Button("按创建时间") {}
            Button("按到期日期") {}
            Button("按优先级") {}
            Divider()
            Button("升序") {}
            Button("降序") {}
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
        .help("排序")
    }
}

// MARK: - Project Row

struct ProjectRowView: View {
    let project: GTDProject

    var body: some View {
        VStack(alignment: .leading, spacing: GTDTheme.spacingSM) {
            HStack {
                Image(systemName: project.status.icon)
                    .foregroundStyle(GTDTheme.indigo)
                    .imageScale(.large)

                VStack(alignment: .leading, spacing: 2) {
                    Text(project.name)
                        .font(.headline)

                    Text("\(project.activeItems.count) 个活动任务 · \(project.completedItems.count) 已完成")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            if !project.items.isEmpty {
                ProgressView(value: project.progress)
                    .tint(GTDTheme.indigo)
                    .scaleEffect(y: 1.5)
            }
        }
        .padding(.vertical, GTDTheme.spacingXS)
    }
}

import SwiftUI
import SwiftData

struct SidebarView: View {
    @Environment(AppState.self) private var appState
    @Query(filter: #Predicate<GTDItem> { $0.statusRaw == "inbox" })
    private var inboxItems: [GTDItem]
    @Query(filter: #Predicate<GTDItem> { $0.statusRaw != "done" })
    private var activeItems: [GTDItem]
    @Query(filter: #Predicate<GTDProject> { $0.statusRaw == "active" })
    private var activeProjects: [GTDProject]

    private var todayCount: Int {
        activeItems.filter { $0.isDueToday || $0.isOverdue }.count
    }

    var body: some View {
        @Bindable var appState = appState

        List(selection: $appState.selectedSection) {
            Section {
                sidebarRow(.inbox, count: inboxItems.count)
                sidebarRow(.today, count: todayCount)
            }

            Section("执行") {
                sidebarRow(.nextActions, count: activeItems.filter { $0.status == .nextAction }.count)
                sidebarRow(.waiting, count: activeItems.filter { $0.status == .waiting }.count)
                sidebarRow(.someday, count: activeItems.filter { $0.status == .someday }.count)
            }

            Section("组织") {
                sidebarRow(.projects, count: activeProjects.count)
                sidebarRow(.completed, count: 0)
            }
        }
        .listStyle(.sidebar)
        .safeAreaInset(edge: .bottom) {
            bottomActions
        }
        .navigationTitle("GTD")
    }

    // MARK: - Sidebar Row

    @ViewBuilder
    private func sidebarRow(_ section: SidebarSection, count: Int) -> some View {
        Label {
            HStack {
                Text(section.label)
                Spacer()
                if count > 0 {
                    Text("\(count)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(GTDTheme.sectionColor(for: section).opacity(0.8))
                        )
                }
            }
        } icon: {
            Image(systemName: section.icon)
                .foregroundStyle(GTDTheme.sectionColor(for: section))
                .symbolRenderingMode(.hierarchical)
        }
        .tag(section)
    }

    // MARK: - Bottom Actions

    private var bottomActions: some View {
        HStack(spacing: GTDTheme.spacingSM) {
            Button {
                appState.isAddingItem = true
            } label: {
                Label("新建任务", systemImage: "plus.circle.fill")
                    .font(.callout.weight(.medium))
            }
            .buttonStyle(.borderless)
            .keyboardShortcut("n", modifiers: .command)

            Spacer()

            Button {
                appState.isAddingProject = true
            } label: {
                Image(systemName: "folder.badge.plus")
                    .font(.callout)
            }
            .buttonStyle(.borderless)
            .help("新建项目")
        }
        .padding(.horizontal, GTDTheme.spacingMD)
        .padding(.vertical, GTDTheme.spacingSM)
    }
}

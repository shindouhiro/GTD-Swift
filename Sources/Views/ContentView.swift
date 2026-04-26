import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @State private var columnVisibility = NavigationSplitViewVisibility.all

    var body: some View {
        @Bindable var appState = appState

        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 230, max: 280)
        } content: {
            TaskListView()
                .navigationSplitViewColumnWidth(min: 300, ideal: 380, max: 500)
        } detail: {
            if let item = appState.selectedItem {
                TaskDetailView(item: item)
            } else {
                DetailPlaceholderView()
            }
        }
        .navigationSplitViewStyle(.balanced)
        .searchable(text: $appState.searchText, placement: .sidebar, prompt: "搜索任务…")
        .sheet(isPresented: $appState.isAddingItem) {
            AddItemSheet()
        }
        .sheet(isPresented: $appState.isAddingProject) {
            AddProjectSheet()
        }
        .onAppear {
            addSampleDataIfEmpty()
        }
    }

    private func addSampleDataIfEmpty() {
        let descriptor = FetchDescriptor<GTDItem>()
        guard let count = try? modelContext.fetchCount(descriptor), count == 0 else { return }

        let project = GTDProject(name: "学习 SwiftUI", notes: "深入学习 Apple 最新的 UI 框架")
        modelContext.insert(project)

        let items: [GTDItem] = [
            GTDItem(title: "阅读 SwiftUI 官方文档", status: .nextAction, priority: .high, context: "💻 电脑", project: project),
            GTDItem(title: "完成 SwiftData 教程", status: .nextAction, priority: .medium, context: "💻 电脑", project: project),
            GTDItem(title: "回复小明的邮件", status: .inbox, priority: .medium),
            GTDItem(title: "购买生日礼物", status: .inbox, context: "🛒 外出"),
            GTDItem(title: "预约牙医", status: .waiting, context: "📱 手机"),
            GTDItem(title: "学习日语 N2", status: .someday, priority: .low),
            GTDItem(title: "整理书架", status: .nextAction, context: "🏠 家"),
            GTDItem(title: "写周报", status: .nextAction, priority: .high, dueDate: Date(), context: "💻 电脑"),
        ]
        items.forEach { modelContext.insert($0) }
    }
}

// MARK: - Detail Placeholder

struct DetailPlaceholderView: View {
    var body: some View {
        VStack(spacing: GTDTheme.spacingLG) {
            Image(systemName: "text.badge.checkmark")
                .font(.system(size: 56, weight: .thin))
                .foregroundStyle(.tertiary)
                .symbolEffect(.pulse, options: .repeating.speed(0.3))

            Text("选择一个任务查看详情")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Add Project Sheet

struct AddProjectSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var notes = ""

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("新建项目")
                    .font(.headline)
                Spacer()
                Button("取消") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            // Form
            Form {
                TextField("项目名称", text: $name)
                    .textFieldStyle(.roundedBorder)

                TextField("备注", text: $notes, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6)
            }
            .formStyle(.grouped)
            .padding()

            Divider()

            // Actions
            HStack {
                Spacer()
                Button("创建") {
                    let project = GTDProject(name: name, notes: notes)
                    modelContext.insert(project)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty)
            }
            .padding()
        }
        .frame(width: 420, height: 300)
    }
}

#Preview {
    ContentView()
        .environment(AppState())
        .modelContainer(for: [GTDItem.self, GTDProject.self], inMemory: true)
}

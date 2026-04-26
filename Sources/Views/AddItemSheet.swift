import SwiftUI
import SwiftData

struct AddItemSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(filter: #Predicate<GTDProject> { $0.statusRaw == "active" })
    private var projects: [GTDProject]

    @State private var title = ""
    @State private var notes = ""
    @State private var status: ItemStatus = .inbox
    @State private var priority: Priority = .none
    @State private var context: GTDContext = .none
    @State private var hasDueDate = false
    @State private var dueDate = Date()
    @State private var selectedProjectID: UUID?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("新建任务")
                    .font(.headline)
                Spacer()
                Button("取消") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()

            Divider()

            // Form
            ScrollView {
                VStack(alignment: .leading, spacing: GTDTheme.spacingLG) {
                    TextField("任务标题", text: $title)
                        .textFieldStyle(.roundedBorder)
                        .font(.title3)

                    TextField("备注（可选）", text: $notes, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2...4)

                    Grid(alignment: .leading, horizontalSpacing: GTDTheme.spacingLG, verticalSpacing: GTDTheme.spacingMD) {
                        GridRow {
                            Text("状态").foregroundStyle(.secondary)
                            Picker("", selection: $status) {
                                ForEach(ItemStatus.allCases.filter { $0 != .done }) { s in
                                    Label(s.label, systemImage: s.icon).tag(s)
                                }
                            }.labelsHidden()
                        }
                        GridRow {
                            Text("优先级").foregroundStyle(.secondary)
                            Picker("", selection: $priority) {
                                ForEach(Priority.allCases) { p in Text(p.label).tag(p) }
                            }.labelsHidden()
                        }
                        GridRow {
                            Text("上下文").foregroundStyle(.secondary)
                            Picker("", selection: $context) {
                                ForEach(GTDContext.allCases) { c in
                                    Text(c == .none ? "无" : c.rawValue).tag(c)
                                }
                            }.labelsHidden()
                        }
                        GridRow {
                            Text("到期日").foregroundStyle(.secondary)
                            HStack {
                                Toggle("", isOn: $hasDueDate).labelsHidden()
                                if hasDueDate {
                                    DatePicker("", selection: $dueDate, displayedComponents: [.date])
                                        .labelsHidden()
                                }
                            }
                        }
                        GridRow {
                            Text("项目").foregroundStyle(.secondary)
                            Picker("", selection: $selectedProjectID) {
                                Text("无").tag(nil as UUID?)
                                ForEach(projects) { p in Text(p.name).tag(p.id as UUID?) }
                            }.labelsHidden()
                        }
                    }
                    .font(.callout)
                }
                .padding()
            }

            Divider()

            // Actions
            HStack {
                Spacer()
                Button("创建") { createItem() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(title.isEmpty)
            }
            .padding()
        }
        .frame(width: 480, height: 440)
    }

    private func createItem() {
        let item = GTDItem(
            title: title,
            notes: notes,
            status: status,
            priority: priority,
            dueDate: hasDueDate ? dueDate : nil,
            context: context.rawValue,
            project: projects.first { $0.id == selectedProjectID }
        )
        modelContext.insert(item)
        dismiss()
    }
}

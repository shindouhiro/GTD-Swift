import SwiftUI
import SwiftData

struct TaskDetailView: View {
    @Bindable var item: GTDItem
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<GTDProject> { $0.statusRaw == "active" })
    private var projects: [GTDProject]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: GTDTheme.spacingXL) {
                headerSection
                Divider()
                statusSection
                Divider()
                detailsSection
                Divider()
                notesSection
                Spacer()
            }
            .padding(GTDTheme.spacingXL)
        }
        .frame(minWidth: 300)
    }

    private var headerSection: some View {
        HStack(spacing: GTDTheme.spacingMD) {
            Button {
                withAnimation(GTDTheme.springAnimation) {
                    item.status = item.isDone ? .inbox : .done
                }
            } label: {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title)
                    .foregroundStyle(item.isDone ? .green : .secondary)
            }
            .buttonStyle(.plain)

            TextField("任务标题", text: $item.title, axis: .vertical)
                .font(.title2.weight(.semibold))
                .textFieldStyle(.plain)
                .lineLimit(1...3)
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: GTDTheme.spacingMD) {
            Text("状态").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            HStack(spacing: GTDTheme.spacingSM) {
                ForEach(ItemStatus.allCases.filter { $0 != .done }) { status in
                    Button {
                        withAnimation(GTDTheme.springAnimation) { item.status = status }
                    } label: {
                        Label(status.label, systemImage: status.icon)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, GTDTheme.spacingSM)
                            .padding(.vertical, GTDTheme.spacingXS)
                            .background(item.status == status ? Color.accentColor.opacity(0.15) : Color(.controlBackgroundColor))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: GTDTheme.spacingMD) {
            Text("详情").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            Grid(alignment: .leading, horizontalSpacing: GTDTheme.spacingLG, verticalSpacing: GTDTheme.spacingMD) {
                GridRow {
                    Label("优先级", systemImage: "flag").foregroundStyle(.secondary)
                    Picker("", selection: $item.priorityRaw) {
                        ForEach(Priority.allCases) { p in Text(p.label).tag(p.rawValue) }
                    }.labelsHidden().frame(width: 120)
                }
                GridRow {
                    Label("上下文", systemImage: "mappin").foregroundStyle(.secondary)
                    Picker("", selection: $item.context) {
                        ForEach(GTDContext.allCases) { c in Text(c == .none ? "无" : c.rawValue).tag(c.rawValue) }
                    }.labelsHidden().frame(width: 160)
                }
                GridRow {
                    Label("到期日", systemImage: "calendar").foregroundStyle(.secondary)
                    HStack {
                        DatePicker("", selection: Binding(get: { item.dueDate ?? Date() }, set: { item.dueDate = $0 }), displayedComponents: [.date]).labelsHidden()
                        if item.dueDate != nil {
                            Button { item.dueDate = nil } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }.buttonStyle(.plain)
                        }
                    }
                }
                GridRow {
                    Label("项目", systemImage: "folder").foregroundStyle(.secondary)
                    Picker("", selection: Binding(get: { item.project?.id }, set: { id in item.project = projects.first { $0.id == id } })) {
                        Text("无").tag(nil as UUID?)
                        ForEach(projects) { p in Text(p.name).tag(p.id as UUID?) }
                    }.labelsHidden().frame(width: 160)
                }
            }.font(.callout)
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: GTDTheme.spacingMD) {
            Text("备注").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            TextEditor(text: $item.notes)
                .font(.body)
                .scrollContentBackground(.hidden)
                .padding(GTDTheme.spacingSM)
                .background(Color(.controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: GTDTheme.radiusSM))
                .frame(minHeight: 120)
        }
    }
}

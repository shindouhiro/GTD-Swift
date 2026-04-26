import SwiftUI

struct TaskRowView: View {
    @Bindable var item: GTDItem
    @Environment(\.modelContext) private var modelContext
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: GTDTheme.spacingMD) {
            // Checkbox
            Button {
                withAnimation(GTDTheme.springAnimation) {
                    item.status = item.isDone ? .inbox : .done
                }
            } label: {
                ZStack {
                    Circle()
                        .strokeBorder(
                            item.isDone
                                ? Color.green
                                : GTDTheme.priorityColor(for: item.priority).opacity(0.6),
                            lineWidth: 1.5
                        )
                        .frame(width: 22, height: 22)

                    if item.isDone {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 22, height: 22)

                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    } else if isHovering {
                        Circle()
                            .fill(GTDTheme.priorityColor(for: item.priority).opacity(0.1))
                            .frame(width: 22, height: 22)
                    }
                }
            }
            .buttonStyle(.plain)

            // Content
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.body)
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? .secondary : .primary)
                    .lineLimit(1)

                HStack(spacing: GTDTheme.spacingSM) {
                    if item.context.isNotEmpty {
                        Text(item.context)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if let dueDate = item.dueDate {
                        Label(dueDate.shortString, systemImage: "calendar")
                            .font(.caption2)
                            .foregroundStyle(item.isOverdue ? .red : .secondary)
                    }

                    if let project = item.project {
                        Label(project.name, systemImage: "folder")
                            .font(.caption2)
                            .foregroundStyle(GTDTheme.indigo)
                    }
                }
            }

            Spacer()

            // Priority indicator
            if item.priority != .none {
                Image(systemName: item.priority.icon)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(GTDTheme.priorityColor(for: item.priority))
                    .opacity(isHovering ? 1 : 0.7)
            }
        }
        .padding(.vertical, GTDTheme.spacingXS)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(GTDTheme.quickAnimation) {
                isHovering = hovering
            }
        }
    }
}

import SwiftUI
import SwiftData

// MARK: - Category Filter matching web CategorySelector
struct CategoryFilterView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: GTDTheme.spacingMD) {
            Text("按分类筛选")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.white)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // All button
                    categoryButton(label: "全部", icon: "square.grid.3x3", color: nil, isSelected: appState.selectedCategoryId == nil) {
                        appState.selectedCategoryId = nil
                    }

                    ForEach(GTDCategory.defaults) { cat in
                        categoryButton(label: cat.name, icon: cat.icon, color: cat.swiftColor, isSelected: appState.selectedCategoryId == cat.id) {
                            appState.selectedCategoryId = appState.selectedCategoryId == cat.id ? nil : cat.id
                        }
                    }
                }
            }
        }
        .glassCard(padding: 16)
    }

    private func categoryButton(label: String, icon: String, color: Color?, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                        .fill(color ?? Color.white.opacity(0.2))
                        .shadow(color: (color ?? .white).opacity(0.3), radius: 6)
                } else {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                        .fill(Color.white.opacity(0.05))
                }
            }
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(GTDTheme.spring, value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Task Table View matching web TaskTable.tsx
struct TaskTableView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GTDItem.date, order: .reverse) private var allTodos: [GTDItem]

    private var filteredTodos: [GTDItem] {
        var items = allTodos

        // Category filter
        if let catId = appState.selectedCategoryId {
            items = items.filter { $0.categoryId == catId }
        }

        // Date filter
        let now = Date()
        let cal = Calendar.current
        switch appState.dateFilter {
        case .today:
            items = items.filter { cal.isDateInToday($0.date) }
        case .lastMonth:
            let monthAgo = cal.date(byAdding: .month, value: -1, to: now)!
            items = items.filter { $0.date >= monthAgo && $0.date <= now }
        case .lastYear:
            let yearAgo = cal.date(byAdding: .year, value: -1, to: now)!
            items = items.filter { $0.date >= yearAgo && $0.date <= now }
        case .all:
            break
        }

        return items
    }

    var body: some View {
        VStack(spacing: 0) {
            if filteredTodos.isEmpty {
                Text("没有匹配的任务")
                    .foregroundStyle(GTDTheme.textTertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 60)
            } else {
                // Table Header
                HStack(spacing: 0) {
                    Text("内容")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("日期")
                        .frame(width: 120)
                    Text("分类")
                        .frame(width: 120)
                    Text("操作")
                        .frame(width: 80)
                }
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(GTDTheme.textSecondary)
                .textCase(.uppercase)
                .tracking(1)
                .padding(.horizontal, GTDTheme.spacingXL)
                .padding(.vertical, GTDTheme.spacingLG)
                .overlay(alignment: .bottom) {
                    Divider().overlay(Color.white.opacity(0.1))
                }

                // Table Rows
                ForEach(filteredTodos) { todo in
                    TaskTableRowView(todo: todo)
                }
            }
        }
        .glassCard(padding: 0)
        .padding(.horizontal, 0)
    }
}

// MARK: - Task Table Row
struct TaskTableRowView: View {
    @Bindable var todo: GTDItem
    @Environment(\.modelContext) private var modelContext
    @State private var isHovering = false
    
    var body: some View {
        let category = GTDCategory.defaults.first { $0.id == todo.categoryId }

        HStack(spacing: 0) {
            // Checkbox + Text
            HStack(spacing: 12) {
                Button {
                    withAnimation(GTDTheme.spring) { todo.completed.toggle() }
                } label: {
                    ZStack {
                        Circle()
                            .strokeBorder(todo.completed ? GTDTheme.green : Color.white.opacity(0.3), lineWidth: 2)
                            .frame(width: 22, height: 22)
                        if todo.completed {
                            Circle().fill(GTDTheme.green).frame(width: 22, height: 22)
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .buttonStyle(.plain)

                Text(todo.text)
                    .foregroundStyle(todo.completed ? Color.white.opacity(0.3) : .white)
                    .strikethrough(todo.completed)
                    .font(.callout.weight(.medium))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Date
            Text(todo.date.formatted(.dateTime.year().month(.twoDigits).day(.twoDigits)))
                .font(.caption)
                .foregroundStyle(GTDTheme.textSecondary)
                .frame(width: 120)

            // Category
            Group {
                if let cat = category {
                    HStack(spacing: 6) {
                        Circle().fill(cat.swiftColor).frame(width: 10, height: 10)
                        Text(cat.name)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.white.opacity(0.8))
                    }
                } else {
                    Text("—")
                        .foregroundStyle(Color.white.opacity(0.2))
                }
            }
            .frame(width: 120)

            // Delete
            Button {
                withAnimation(GTDTheme.spring) { modelContext.delete(todo) }
            } label: {
                Image(systemName: "trash")
                    .font(.caption)
                    .foregroundStyle(isHovering ? GTDTheme.red.opacity(0.8) : Color.white.opacity(0.2))
            }
            .buttonStyle(.plain)
            .frame(width: 80)
            .opacity(isHovering ? 1.0 : 0.0) // 模仿 opacity-0 group-hover:opacity-100
        }
        .padding(.horizontal, GTDTheme.spacingXL)
        .padding(.vertical, GTDTheme.spacingMD)
        .background(isHovering ? Color.white.opacity(0.05) : Color.white.opacity(0.001))
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
        .overlay(alignment: .bottom) {
            Divider().overlay(Color.white.opacity(0.05))
        }
    }
}

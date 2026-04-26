import SwiftUI
import SwiftData

// MARK: - Calendar View matching web Calendar.tsx

struct CalendarView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GTDItem.date) private var allTodos: [GTDItem]

    @State private var currentMonth = Date()
    @State private var newTodoText = ""

    private var calendar: Calendar { Calendar.current }

    private var monthStart: Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
    }

    private var calendarDays: [Date] {
        let range = calendar.range(of: .day, in: .month, for: monthStart)!
        let firstWeekday = calendar.component(.weekday, from: monthStart) - 1

        var days: [Date] = []
        // Previous month padding
        for i in stride(from: firstWeekday - 1, through: 0, by: -1) {
            if let date = calendar.date(byAdding: .day, value: -i - 1, to: monthStart) {
                days.append(date)
            }
        }
        // Current month
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: monthStart) {
                days.append(date)
            }
        }
        // Next month padding to fill 6 rows
        while days.count < 42 {
            if let last = days.last, let next = calendar.date(byAdding: .day, value: 1, to: last) {
                days.append(next)
            } else {
                break
            }
        }
        return days
    }

    private var filteredTodos: [GTDItem] {
        if let catId = appState.selectedCategoryId {
            return allTodos.filter { $0.categoryId == catId }
        }
        return allTodos
    }

    private var selectedDateTodos: [GTDItem] {
        guard let selected = appState.selectedDate else { return [] }
        return filteredTodos.filter { calendar.isDate($0.date, inSameDayAs: selected) }
    }

    private let weekDays = ["日", "一", "二", "三", "四", "五", "六"]

    var body: some View {
        HStack(alignment: .top, spacing: GTDTheme.spacingXL) {
            // Calendar Grid
            calendarGrid
                .frame(maxWidth: .infinity)

            // Side Panel
            daySidePanel
                .frame(width: 340)
        }
    }

    // MARK: - Calendar Grid matching web
    private var calendarGrid: some View {
        VStack(spacing: GTDTheme.spacingLG) {
            // Month header
            HStack {
                Text(monthTitle)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)

                Spacer()

                HStack(spacing: 8) {
                    Button { withAnimation { currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth)! } } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    .buttonStyle(.plain)

                    Button { withAnimation { currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth)! } } label: {
                        Image(systemName: "chevron.right")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    .buttonStyle(.plain)
                }
            }

            // Week day headers
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 7), spacing: 12) {
                ForEach(weekDays, id: \.self) { day in
                    Text(day)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(GTDTheme.textSecondary)
                        .textCase(.uppercase)
                }
            }

            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 7), spacing: 12) {
                ForEach(calendarDays, id: \.self) { day in
                    CalendarDayCellView(
                        day: day,
                        monthStart: monthStart,
                        selectedDate: appState.selectedDate,
                        dayTodos: filteredTodos.filter { calendar.isDate($0.date, inSameDayAs: day) }
                    ) {
                        withAnimation(GTDTheme.spring) {
                            appState.selectedDate = day
                        }
                    }
                }
            }
        }
        .glassCard()
    }

    // MARK: - Side Panel matching web DaySidePanel.tsx
    private var daySidePanel: some View {
        VStack(alignment: .leading, spacing: GTDTheme.spacingLG) {
            // Date title
            if let selected = appState.selectedDate {
                Text(selected.formatted(.dateTime.month().day().weekday(.wide).locale(Locale(identifier: "zh_CN"))))
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
            } else {
                Text("选择一个日期")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
            }

            // Add todo form
            if appState.selectedDate != nil {
                HStack(spacing: 8) {
                    TextField("添加新任务…", text: $newTodoText)
                        .textFieldStyle(.plain)
                        .foregroundStyle(.white)
                        .padding(12)
                        .background {
                            RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                                .fill(Color.black.opacity(0.2))
                                .overlay {
                                    RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                                        .strokeBorder(GTDTheme.pillBorder, lineWidth: 1)
                                }
                        }
                        .onSubmit { addTodo() }

                    Button(action: addTodo) {
                        Image(systemName: "plus")
                            .font(.callout.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(GTDTheme.indigo)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .disabled(newTodoText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            // Todo list
            ScrollView {
                if selectedDateTodos.isEmpty {
                    Text("当天暂无任务")
                        .foregroundStyle(GTDTheme.textTertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else {
                    VStack(spacing: 10) {
                        ForEach(selectedDateTodos) { todo in
                            TodoRowView(todo: todo)
                        }
                    }
                }
            }
        }
        .glassCard()
    }

    // MARK: - Helpers
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: currentMonth)
    }

    private func addTodo() {
        let text = newTodoText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, let date = appState.selectedDate else { return }
        let item = GTDItem(text: text, date: date, categoryId: appState.newTodoCategoryId ?? "")
        modelContext.insert(item)
        newTodoText = ""
    }
}

// MARK: - Calendar Day Cell matching web CalendarDayCell.tsx
struct CalendarDayCellView: View {
    let day: Date
    let monthStart: Date
    let selectedDate: Date?
    let dayTodos: [GTDItem]
    let onTap: () -> Void

    private var calendar: Calendar { Calendar.current }
    private var isToday: Bool { calendar.isDateInToday(day) }
    private var isSelected: Bool {
        guard let sel = selectedDate else { return false }
        return calendar.isDate(day, inSameDayAs: sel)
    }
    private var isSameMonth: Bool {
        calendar.isDate(day, equalTo: monthStart, toGranularity: .month)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(calendar.component(.day, from: day))")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isSelected ? .white : isToday ? GTDTheme.indigo : .white.opacity(0.9))

                // Todo indicators (dots)
                HStack(spacing: 3) {
                    ForEach(0..<min(dayTodos.count, 3), id: \.self) { _ in
                        Circle()
                            .fill(isSelected ? Color.white.opacity(0.8) : GTDTheme.indigo)
                            .frame(width: 5, height: 5)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                        .fill(GTDTheme.accentGradient)
                        .shadow(color: GTDTheme.indigo.opacity(0.4), radius: 8)
                        .scaleEffect(1.05)
                } else {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                        .fill(Color.white.opacity(0.05))
                        .overlay {
                            if isToday {
                                RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                                    .strokeBorder(GTDTheme.indigo.opacity(0.5), lineWidth: 2)
                            } else {
                                RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                                    .strokeBorder(Color.white.opacity(0.05), lineWidth: 1)
                            }
                        }
                }
            }
            .opacity(isSameMonth ? 1 : 0.3)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Todo Row matching web DaySidePanel todo item
struct TodoRowView: View {
    @Bindable var todo: GTDItem
    @Environment(\.modelContext) private var modelContext
    @State private var isHovering = false

    private var category: GTDCategory? {
        GTDCategory.defaults.first { $0.id == todo.categoryId }
    }

    var body: some View {
        HStack(spacing: 12) {
            // Checkbox matching web: rounded-full border-2
            Button {
                withAnimation(GTDTheme.spring) {
                    todo.completed.toggle()
                }
            } label: {
                ZStack {
                    Circle()
                        .strokeBorder(todo.completed ? GTDTheme.green : Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)

                    if todo.completed {
                        Circle()
                            .fill(GTDTheme.green)
                            .frame(width: 24, height: 24)
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(todo.text)
                    .foregroundStyle(todo.completed ? Color.white.opacity(0.4) : Color.white.opacity(0.9))
                    .strikethrough(todo.completed)

                if let cat = category {
                    HStack(spacing: 4) {
                        Image(systemName: cat.icon)
                            .font(.system(size: 10))
                        Text(cat.name)
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(cat.swiftColor)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }

            Spacer()

            // Delete button (visible on hover)
            if isHovering {
                Button {
                    withAnimation(GTDTheme.spring) {
                        modelContext.delete(todo)
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundStyle(GTDTheme.red.opacity(0.8))
                        .padding(6)
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                .fill(Color.black.opacity(0.2))
                .overlay {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                        .strokeBorder(isHovering ? Color.white.opacity(0.1) : Color.white.opacity(0.05), lineWidth: 1)
                }
        }
        .onHover { hovering in
            withAnimation(GTDTheme.quick) { isHovering = hovering }
        }
    }
}

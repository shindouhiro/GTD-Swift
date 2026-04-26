import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GTDItem.date, order: .reverse) private var allTodos: [GTDItem]

    var body: some View {
        ZStack {
            // Background gradient matching web: from-slate-900 via-purple-900 to-slate-900
            GTDTheme.backgroundGradient
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: GTDTheme.spacingXL) {
                    // App Header
                    AppHeaderView()

                    // Unified Control Bar
                    ControlBarView()

                    // Category Filter
                    CategoryFilterView()

                    // Main Content
                    if appState.viewMode == .calendar {
                        CalendarView()
                    } else {
                        TaskTableView()
                    }

                    // Statistics
                    StatisticsView()
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
            }
        }
        .frame(minWidth: 900, minHeight: 600)
        .onAppear { addSampleDataIfEmpty() }
    }

    private func addSampleDataIfEmpty() {
        let descriptor = FetchDescriptor<GTDItem>()
        guard let count = try? modelContext.fetchCount(descriptor), count == 0 else { return }

        let categories = GTDCategory.defaults
        let today = Date()
        let cal = Calendar.current

        let samples: [(String, Int, Bool, Int)] = [
            ("完成 SwiftUI 日历组件", 0, true, 0),
            ("阅读 Swift 6 文档", 0, false, 1),
            ("回复邮件", 0, false, 0),
            ("整理笔记", -1, true, 2),
            ("运动30分钟", 0, false, 3),
            ("阅读《原子习惯》", -1, true, 4),
            ("重构 API 模块", -2, false, 5),
            ("准备周会", 1, false, 0),
        ]

        for (text, dayOffset, completed, catIdx) in samples {
            let date = cal.date(byAdding: .day, value: dayOffset, to: today) ?? today
            let item = GTDItem(text: text, date: date, completed: completed, categoryId: categories[catIdx].id)
            modelContext.insert(item)
        }
    }
}

// MARK: - App Header
struct AppHeaderView: View {
    var body: some View {
        VStack(spacing: GTDTheme.spacingMD) {
            HStack(alignment: .center, spacing: GTDTheme.spacingLG) {
                Text("✅ GTD Task Manager")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
                    .tracking(-0.5)

                Spacer()

                // Navigation buttons matching web header
                NavigationLink(destination: Text("Statistics")) {
                    navButton(icon: "chart.bar.fill", label: "统计", colors: [GTDTheme.indigo, GTDTheme.purple])
                }
                navButton(icon: "tag.fill", label: "分类", colors: [GTDTheme.purple, GTDTheme.pink])
                navButton(icon: "gearshape.fill", label: "设置", colors: [Color.blue, GTDTheme.indigo])
            }

            Text("高效管理每一天的任务")
                .font(.title3)
                .foregroundStyle(GTDTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.bottom, GTDTheme.spacingLG)
    }

    private func navButton(icon: String, label: String, colors: [Color]) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.callout)
            Text(label)
                .font(.callout.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
        .clipShape(RoundedRectangle(cornerRadius: GTDTheme.radiusMD))
        .shadow(color: colors[0].opacity(0.4), radius: 8, y: 4)
        .scaleEffect(1.0)
    }
}

// MARK: - Control Bar (View Switcher + Data Toolbar)
struct ControlBarView: View {
    @Environment(AppState.self) private var appState
    @Query(sort: \GTDItem.date) private var allTodos: [GTDItem]

    var body: some View {
        @Bindable var appState = appState

        ZStack {
            // Glow effect
            RoundedRectangle(cornerRadius: GTDTheme.radiusXL)
                .fill(
                    LinearGradient(
                        colors: [GTDTheme.indigo.opacity(0.2), GTDTheme.purple.opacity(0.2), GTDTheme.indigo.opacity(0.2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .blur(radius: 20)
                .opacity(0.5)

            VStack(spacing: GTDTheme.spacingLG) {
                HStack(spacing: GTDTheme.spacingLG) {
                    // View Switcher - matching web: bg-black/40 backdrop-blur-xl rounded-2xl
                    viewSwitcher

                    Spacer()

                    // Stats bar
                    statsBar
                }

                if appState.viewMode == .table {
                    Divider().overlay(Color.white.opacity(0.1))
                    dateFilterBar
                }
            }
            .glassCard(padding: 20)
        }
    }

    // View Switcher matching web ViewSwitcher.tsx
    private var viewSwitcher: some View {
        HStack(spacing: 0) {
            ForEach(ViewMode.allCases) { mode in
                Button {
                    withAnimation(GTDTheme.spring) {
                        appState.viewMode = mode
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: mode.icon)
                            .font(.caption)
                        Text(mode.label)
                            .font(.caption.weight(.bold))
                    }
                    .foregroundStyle(appState.viewMode == mode ? .white : .white.opacity(0.6))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background {
                        if appState.viewMode == mode {
                            GTDTheme.accentGradient
                                .clipShape(RoundedRectangle(cornerRadius: GTDTheme.radiusMD))
                                .shadow(color: GTDTheme.indigo.opacity(0.3), radius: 8)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background {
            RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                .fill(Color.black.opacity(0.4))
                .overlay {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                        .strokeBorder(GTDTheme.pillBorder, lineWidth: 1)
                }
        }
    }

    // Stats bar matching web DataToolbar.tsx
    private var statsBar: some View {
        HStack(spacing: 8) {
            statPill(label: "总计", value: "\(allTodos.count)", color: GTDTheme.indigo)
            statPill(label: "完成", value: "\(allTodos.filter(\.completed).count)", color: GTDTheme.green)
            statPill(label: "待办", value: "\(allTodos.filter { !$0.completed }.count)", color: GTDTheme.orange)
        }
        .padding(6)
        .background {
            RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                .fill(Color.black.opacity(0.4))
                .overlay {
                    RoundedRectangle(cornerRadius: GTDTheme.radiusLG)
                        .strokeBorder(GTDTheme.pillBorder, lineWidth: 1)
                }
        }
    }

    private func statPill(label: String, value: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(GTDTheme.textSecondary)
                .textCase(.uppercase)
            Text(value)
                .font(.caption.weight(.bold))
                .foregroundStyle(color)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(color.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: GTDTheme.radiusMD))
    }

    // Date filter matching web DateFilter
    private var dateFilterBar: some View {
        HStack(spacing: 8) {
            ForEach(DateFilterType.allCases) { filter in
                Button {
                    withAnimation(GTDTheme.spring) {
                        appState.dateFilter = filter
                    }
                } label: {
                    Text(filter.label)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(appState.dateFilter == filter ? .white : GTDTheme.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background {
                            if appState.dateFilter == filter {
                                GTDTheme.accentGradient
                                    .clipShape(RoundedRectangle(cornerRadius: GTDTheme.radiusMD))
                            } else {
                                RoundedRectangle(cornerRadius: GTDTheme.radiusMD)
                                    .fill(Color.white.opacity(0.05))
                            }
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }
}

#Preview {
    ContentView()
        .environment(AppState())
        .modelContainer(for: [GTDItem.self], inMemory: true)
}

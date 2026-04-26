import SwiftUI

struct EmptyStateView: View {
    let section: SidebarSection

    var body: some View {
        VStack(spacing: GTDTheme.spacingLG) {
            Image(systemName: emptyIcon)
                .font(.system(size: 48, weight: .thin))
                .foregroundStyle(GTDTheme.sectionColor(for: section).opacity(0.6))
                .symbolEffect(.pulse, options: .repeating.speed(0.3))

            Text(emptyTitle)
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)

            Text(emptySubtitle)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var emptyIcon: String {
        switch section {
        case .inbox: "tray"
        case .today: "sun.max"
        case .nextActions: "bolt.slash"
        case .projects: "folder"
        case .waiting: "clock"
        case .someday: "sparkles"
        case .completed: "party.popper"
        }
    }

    private var emptyTitle: String {
        switch section {
        case .inbox: "收集箱是空的"
        case .today: "今天没有任务"
        case .nextActions: "没有下一步行动"
        case .projects: "还没有项目"
        case .waiting: "没有等待中的任务"
        case .someday: "暂无将来计划"
        case .completed: "还没有完成任何任务"
        }
    }

    private var emptySubtitle: String {
        switch section {
        case .inbox: "按 ⌘N 快速捕获一个想法"
        case .today: "好好享受自由的一天 ☀️"
        case .nextActions: "从收集箱处理任务到这里"
        case .projects: "创建项目来组织多步骤的工作"
        case .waiting: "委派给别人的任务会在这里"
        case .someday: "将来想做的事情放在这里"
        case .completed: "完成任务后会出现在这里 ✨"
        }
    }
}

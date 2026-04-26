import SwiftUI
import SwiftData

// MARK: - Statistics View matching web Statistics.tsx
struct StatisticsView: View {
    @Query(sort: \GTDItem.date) private var allTodos: [GTDItem]

    private var totalCount: Int { allTodos.count }
    private var completedCount: Int { allTodos.filter(\.completed).count }
    private var pendingCount: Int { totalCount - completedCount }
    private var completionRate: Int {
        totalCount > 0 ? Int(round(Double(completedCount) / Double(totalCount) * 100)) : 0
    }

    var body: some View {
        VStack(spacing: GTDTheme.spacingXL) {
            // Overview Cards matching web StatCard
            HStack(spacing: GTDTheme.spacingLG) {
                statCard(icon: "target", label: "总任务", value: "\(totalCount)", gradient: [.blue, GTDTheme.cyan])
                statCard(icon: "checkmark.circle.fill", label: "已完成", value: "\(completedCount)", gradient: [GTDTheme.green, Color(red: 0.06, green: 0.78, blue: 0.49)])
                statCard(icon: "circle", label: "待完成", value: "\(pendingCount)", gradient: [GTDTheme.orange, Color(red: 0.96, green: 0.75, blue: 0.04)])
                statCard(icon: "arrow.up.right", label: "完成率", value: "\(completionRate)%", gradient: [GTDTheme.purple, GTDTheme.pink])
            }

            // Progress + Weekly chart
            HStack(alignment: .top, spacing: GTDTheme.spacingXL) {
                // Completion circle
                progressCircle

                // Last 7 days
                weeklyChart
            }
        }
    }

    // MARK: - Stat Card matching web
    private func statCard(icon: String, label: String, value: String, gradient: [Color]) -> some View {
        HStack(spacing: GTDTheme.spacingLG) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: GTDTheme.radiusLG))

            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                Text(label)
                    .font(.caption)
                    .foregroundStyle(GTDTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(padding: GTDTheme.spacingLG)
    }

    // MARK: - Progress Circle matching web SVG circle
    private var progressCircle: some View {
        VStack(spacing: GTDTheme.spacingLG) {
            Text("整体进度")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 14)
                    .frame(width: 200, height: 200)

                // Progress arc
                Circle()
                    .trim(from: 0, to: CGFloat(completionRate) / 100)
                    .stroke(
                        GTDTheme.accentGradient,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1), value: completionRate)

                VStack(spacing: 4) {
                    Text("\(completionRate)%")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundStyle(.white)
                    Text("完成")
                        .font(.callout)
                        .foregroundStyle(GTDTheme.textSecondary)
                }
            }

            HStack(spacing: GTDTheme.spacingXL) {
                VStack {
                    Text("\(completedCount)")
                        .font(.title.weight(.bold))
                        .foregroundStyle(GTDTheme.green)
                    Text("已完成")
                        .font(.caption)
                        .foregroundStyle(GTDTheme.textSecondary)
                }
                VStack {
                    Text("\(pendingCount)")
                        .font(.title.weight(.bold))
                        .foregroundStyle(GTDTheme.orange)
                    Text("待完成")
                        .font(.caption)
                        .foregroundStyle(GTDTheme.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    // MARK: - Weekly Chart matching web last7Days
    private var weeklyChart: some View {
        let last7 = getLast7DaysData()

        return VStack(alignment: .leading, spacing: GTDTheme.spacingLG) {
            Text("近7天")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            VStack(spacing: GTDTheme.spacingMD) {
                ForEach(last7, id: \.date) { day in
                    VStack(spacing: 6) {
                        HStack {
                            Text(day.label)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Color.white.opacity(0.8))
                            Spacer()
                            Text("\(day.completed)/\(day.total)")
                                .font(.caption)
                                .foregroundStyle(GTDTheme.textSecondary)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 10)

                                RoundedRectangle(cornerRadius: 6)
                                    .fill(GTDTheme.accentGradient)
                                    .frame(width: geo.size.width * day.rate, height: 10)
                                    .animation(.easeOut(duration: 0.5), value: day.rate)
                            }
                        }
                        .frame(height: 10)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    // MARK: - Data
    private struct DayData {
        let date: Date
        let label: String
        let total: Int
        let completed: Int
        var rate: CGFloat { total > 0 ? CGFloat(completed) / CGFloat(total) : 0 }
    }

    private func getLast7DaysData() -> [DayData] {
        let cal = Calendar.current
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEE"

        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: Date())!
            let dayTodos = allTodos.filter { cal.isDate($0.date, inSameDayAs: date) }
            return DayData(
                date: date,
                label: formatter.string(from: date),
                total: dayTodos.count,
                completed: dayTodos.filter(\.completed).count
            )
        }
    }
}

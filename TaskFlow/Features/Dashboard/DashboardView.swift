import Charts
import SwiftUI
import UIKit

struct DashboardView: View {
    @Bindable var store: TaskFlowStore
    @State private var selectedRange = 30

    private var completionPoints: [DailyCompletion] {
        store.completions(inLast: selectedRange)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    MetricCard(title: "Boards", value: "\(store.boards.count)", symbol: "rectangle.3.group", tint: .blue)
                    MetricCard(title: "Open cards", value: "\(store.cards.filter { !$0.isCompleted }.count)", symbol: "checklist", tint: .orange)
                    MetricCard(title: "Overdue", value: "\(store.overdueCount())", symbol: "calendar.badge.exclamationmark", tint: .red)
                }

                Picker("Date range", selection: $selectedRange) {
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                    Text("90 days").tag(90)
                }
                .pickerStyle(.segmented)

                chartSection(title: "Cards by list", subtitle: "Current work across your boards") {
                    if store.statusCounts().allSatisfy({ $0.count == 0 }) {
                        EmptyChartMessage()
                    } else {
                        Chart(store.statusCounts()) { item in
                            BarMark(
                                x: .value("List", item.name),
                                y: .value("Cards", item.count)
                            )
                            .foregroundStyle(.tint.gradient)
                            .annotation(position: .top) {
                                Text("\(item.count)").font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        .chartYAxis { AxisMarks(position: .leading) }
                        .frame(height: 210)
                        .accessibilityLabel("Bar chart of cards by list")
                    }
                }

                chartSection(title: "Tasks per user", subtitle: "Open cards by assignee") {
                    let assignees = Dictionary(grouping: store.cards.filter { !$0.isCompleted }) {
                        $0.assignee.isEmpty ? "Unassigned" : $0.assignee
                    }
                    let counts = assignees.map { StatusCount(name: $0.key, count: $0.value.count) }
                        .sorted { $0.count > $1.count }
                    if counts.isEmpty {
                        EmptyChartMessage()
                    } else {
                        Chart(counts) { item in
                            BarMark(
                                x: .value("Cards", item.count),
                                y: .value("Assignee", item.name)
                            )
                            .foregroundStyle(.orange.gradient)
                        }
                        .chartXAxis { AxisMarks(position: .bottom) }
                        .frame(height: max(130, CGFloat(counts.count * 38)))
                        .accessibilityLabel("Bar chart of open cards by assignee")
                    }
                }

                chartSection(title: "Completion trend", subtitle: "Cards completed each day") {
                    if completionPoints.allSatisfy({ $0.completed == 0 }) {
                        EmptyChartMessage()
                    } else {
                        Chart(completionPoints) { point in
                            BarMark(
                                x: .value("Date", point.date, unit: .day),
                                y: .value("Completed", point.completed)
                            )
                            .foregroundStyle(.green.gradient)
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day, count: selectedRange > 30 ? 14 : 5)) {
                                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            }
                        }
                        .frame(height: 190)
                        .accessibilityLabel("Bar chart of daily completed cards")
                    }
                }

                chartSection(title: "Remaining work", subtitle: "Open cards over the selected period") {
                    if completionPoints.isEmpty {
                        EmptyChartMessage()
                    } else {
                        Chart(completionPoints) { point in
                            AreaMark(
                                x: .value("Date", point.date),
                                y: .value("Remaining", point.remaining)
                            )
                            .foregroundStyle(.blue.opacity(0.15).gradient)
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Remaining", point.remaining)
                            )
                            .foregroundStyle(.blue)
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day, count: selectedRange > 30 ? 14 : 5)) {
                                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            }
                        }
                        .frame(height: 190)
                        .accessibilityLabel("Area chart of remaining open cards")
                    }
                }
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Overview")
        .refreshable {
            do { try store.refresh() } catch { store.errorMessage = error.localizedDescription }
        }
        .taskFlowErrors(store)
    }

    private func chartSection<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .font(.title3)
            Text(value)
                .font(.title2.weight(.bold))
                .contentTransition(.numericText())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}

private struct EmptyChartMessage: View {
    var body: some View {
        ContentUnavailableView("No data yet", systemImage: "chart.bar", description: Text("Create or complete cards to see your progress."))
            .frame(height: 180)
    }
}

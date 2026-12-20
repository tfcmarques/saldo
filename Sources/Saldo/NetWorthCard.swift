import SaldoUI
import SwiftUI

/// The figure the app is about, with how it got there.
struct NetWorthCard: View {
    let store: LedgerStore
    let series: [HistoryChart.Series]
    /// Oldest first within each series.
    let points: [HistoryChart.Point]
    /// How much net worth moved over the time range.
    let change: Double
    /// Names the accounts left out, if any.
    let excluded: String?
    @Binding var grouping: DashboardView.HistoryGrouping
    @Binding var timeRange: DashboardView.TimeRange
    @Binding var hiddenSeriesIDs: Set<String>
    @Environment(AppRouter.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// While counting up after unlocking.
    @State private var countingFigure: Double?

    private var code: String { store.settings.currencyCode }
    private var showsNetWorth: Bool { grouping == .netWorth }

    /// No sign: the arrow and the colour already say which way it moved.
    private var changeText: String {
        let amount = change.magnitude.formatted(.currency(code: code))
        let before = store.netWorth - change
        guard before != 0 else { return amount }
        let share = (change / before).magnitude.formatted(.percent.precision(.fractionLength(1)))
        return "\(amount) (\(share))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.m) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: DS.Space.xxs) {
                    Text("Net worth")
                        .font(DS.Typeface.small)
                        .foregroundStyle(DS.Palette.textSecondary)
                    FigureText(
                        amount: countingFigure ?? store.netWorth, currencyCode: code,
                        font: DS.Typeface.display)
                    HStack(spacing: DS.Space.xs) {
                        StatusBadge(
                            text: changeText,
                            systemImage: change >= 0 ? "arrow.up.right" : "arrow.down.right",
                            tone: change >= 0 ? .success : .danger
                        )
                        .accessibilityLabel("\(change >= 0 ? "Up" : "Down") \(changeText)")
                        if let excluded { DetailLine([excluded]) }
                    }
                }
                Spacer(minLength: DS.Space.l)
                PillPicker(
                    title: "Time range", selection: $timeRange,
                    options: DashboardView.TimeRange.allCases.reversed().map {
                        PillOption(value: $0, label: $0.rawValue, systemImage: "calendar")
                    },
                    help: "How far back the chart, the change and the account lines go")
                PillPicker(
                    title: "Show", selection: $grouping,
                    options: DashboardView.HistoryGrouping.allCases.map {
                        PillOption(value: $0, label: $0.rawValue, systemImage: $0.symbol)
                    },
                    help: "Show net worth, each account, or each account type")
            }

            if !showsNetWorth {
                ScrollView(.horizontal) {
                    HStack(spacing: DS.Space.m) {
                        ForEach(series) { legendItem($0) }
                    }
                }
                .scrollIndicators(.hidden)
            }

            HistoryChart(
                series: series, points: points, marksEnds: showsNetWorth,
                format: { $0.formatted(.currency(code: code)) }, formatDate: store.formattedDate
            )
            .frame(maxHeight: .infinity)
        }
        .surface(fillHeight: true)
        .task { await countUp() }
    }

    /// Rolls the figure up from zero, fast then settling, like an odometer.
    private func countUp() async {
        guard router.countsUpNetWorth else { return }
        router.countsUpNetWorth = false
        guard !reduceMotion else { return }
        let steps = 28
        for step in 0..<steps {
            let progress = Double(step) / Double(steps)
            countingFigure = store.netWorth * (1 - pow(1 - progress, 3))
            try? await Task.sleep(for: .milliseconds(32))
        }
        countingFigure = nil
    }

    private func legendItem(_ series: HistoryChart.Series) -> some View {
        let hidden = hiddenSeriesIDs.contains(series.id)
        return Button {
            if hidden {
                hiddenSeriesIDs.remove(series.id)
            } else {
                hiddenSeriesIDs.insert(series.id)
            }
        } label: {
            HStack(spacing: 6) {
                Circle()
                    .fill(series.color)
                    .frame(width: 8, height: 8)
                    .opacity(hidden ? 0.3 : 1)
                Text(series.title)
                    .font(DS.Typeface.caption)
                    .strikethrough(hidden)
                    .foregroundStyle(hidden ? DS.Palette.textSecondary : DS.Palette.textPrimary)
                    .lineLimit(1)
                // Where the line ends today. A hidden line has no points to read.
                if let last = points.last(where: { $0.seriesID == series.id }) {
                    Text(last.value.formatted(.currency(code: code).precision(.fractionLength(0))))
                        .font(DS.Typeface.caption.monospacedDigit())
                        .foregroundStyle(DS.Palette.textSecondary)
                        .lineLimit(1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(hidden ? "Show \(series.title)" : "Hide \(series.title)")
    }
}

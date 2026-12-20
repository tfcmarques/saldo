import SaldoUI
import SwiftUI

struct DataDemos: View {
    private let series = (0..<200).map { day -> Double in
        let wave = abs(sin(Double(day) * 0.5)) * 60
        return 40 + wave + Double(day % 7) * 4
    }
    private let balance = [2100, 2180, 2160, 2400, 2350, 2320, 2890, 2810, 3120.44]
    private let spending: [Date: Double] = {
        let today = Calendar.current.startOfDay(for: .now)
        var days: [Date: Double] = [:]
        for offset in 0..<120 where offset % 3 != 1 {
            days[Calendar.current.date(byAdding: .day, value: -offset, to: today)!] =
                abs(sin(Double(offset) * 1.7)) * 80
        }
        return days
    }()

    private let history: [HistoryChart.Point] = [2100, 2180, 2160, 2400, 2350, 2320, 2890, 2810, 3120]
        .enumerated().map { week, amount in
            let date = Date.now.addingTimeInterval(Double(week - 8) * 7 * 86400)
            return .init(seriesID: "worth", date: date, value: amount)
        }

    var body: some View {
        Demo("HistoryChart, point at it") {
            HistoryChart(
                series: [.init(id: "worth", title: "Net worth", color: DS.Palette.textPrimary)],
                points: history, marksEnds: true, format: euros
            )
            .frame(height: 190)
        }
        Demo("StatTile") { StatTile(title: "Everyday", values: balance, currencyCode: "EUR") }
        Demo("DayHeatmap") { DayHeatmap(values: spending, format: euros) }
        Demo("WindowedBars") {
            WindowedBars(values: series, format: euros)
        }
        Demo("BreakdownRing") {
            BreakdownRing(
                parts: [
                    .init(title: "Housing", amount: 950, color: .blue),
                    .init(title: "Food", amount: 420, color: .green),
                    .init(title: "Travel", amount: 260, color: .orange),
                ], format: euros)
        }
    }
}

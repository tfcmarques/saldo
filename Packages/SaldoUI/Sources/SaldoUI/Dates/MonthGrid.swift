import SwiftUI

/// The days of one month in weeks, following the Mac's calendar. The date pickers below share it.
public struct MonthGrid<Day: View>: View {
    @Binding var month: Date
    @ViewBuilder let day: (Date) -> Day
    private let calendar = Calendar.current

    public init(month: Binding<Date>, @ViewBuilder day: @escaping (Date) -> Day) {
        _month = month
        self.day = day
    }

    /// The month's days, with nils before the first so it lands on its weekday.
    private var days: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
            let count = calendar.range(of: .day, in: .month, for: month)?.count
        else { return [] }
        let lead =
            (calendar.component(.weekday, from: interval.start) - calendar.firstWeekday + 7) % 7
        return Array(repeating: nil, count: lead)
            + (0..<count).map { calendar.date(byAdding: .day, value: $0, to: interval.start) }
    }

    private var weekdays: [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    public var body: some View {
        VStack(spacing: DS.Space.xs) {
            HStack {
                Text(month, format: .dateTime.month(.wide).year()).font(DS.Typeface.title3)
                Spacer()
                Button("Previous month", systemImage: "chevron.left") { turn(-1) }
                Button("Next month", systemImage: "chevron.right") { turn(1) }
            }
            .buttonStyle(.icon)
            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(32), spacing: 2), count: 7), spacing: 2
            ) {
                ForEach(weekdays, id: \.self) { weekday in
                    Text(weekday.prefix(2))
                        .font(DS.Typeface.caption).foregroundStyle(DS.Palette.textMuted)
                        .frame(height: 20)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                    if let date { day(date) } else { Color.clear.frame(height: 30) }
                }
            }
        }
        .frame(width: 236)
    }

    private func turn(_ months: Int) {
        guard let next = calendar.date(byAdding: .month, value: months, to: month) else { return }
        withAnimation(DS.Motion.quick) { month = next }
    }
}

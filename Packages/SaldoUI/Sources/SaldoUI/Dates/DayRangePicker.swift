import SwiftUI

/// Two clicks on a month: the first day, then the last. A third starts again.
public struct DayRangePicker: View {
    @Binding var range: ClosedRange<Date>?
    @State private var month = Date.now
    @State private var start: Date?

    public init(range: Binding<ClosedRange<Date>?>) {
        _range = range
    }

    public var body: some View {
        MonthGrid(month: $month) { day in
            DayCell(
                date: day,
                isChosen: day == start || day == range?.lowerBound || day == range?.upperBound,
                isInRange: range?.contains(day) ?? false
            ) {
                withAnimation(DS.Motion.quick) { pick(day) }
            }
        }
        .surface(padding: DS.Space.m)
        .fixedSize()
    }

    private func pick(_ day: Date) {
        if let first = start {
            range = min(first, day)...max(first, day)
            start = nil
        } else {
            (start, range) = (day, nil)
        }
    }
}

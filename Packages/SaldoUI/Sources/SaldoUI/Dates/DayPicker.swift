import SwiftUI

/// A date in a button that opens a month.
public struct DayPicker: View {
    let title: String
    @Binding var date: Date
    var range: ClosedRange<Date> = .distantPast ... .distantFuture
    @State private var isOpen = false
    @State private var month = Date.now

    public init(
        title: String, date: Binding<Date>,
        range: ClosedRange<Date> = .distantPast ... .distantFuture
    ) {
        self.title = title
        _date = date
        self.range = range
    }

    public var body: some View {
        Button {
            month = date
            isOpen = true
        } label: {
            Label(dayTitle(date), systemImage: "calendar")
        }
        .buttonStyle(.pill(.secondary, compact: true))
        .accessibilityLabel("\(title), \(dayTitle(date))")
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            MonthGrid(month: $month) { day in
                DayCell(
                    date: day, isChosen: Calendar.current.isDate(day, inSameDayAs: date),
                    isEnabled: range.contains(day)
                ) {
                    date = day
                    isOpen = false
                }
            }
            .padding(DS.Space.m)
        }
    }
}

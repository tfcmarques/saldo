import SaldoUI
import SwiftUI

struct DateDemos: View {
    @State private var date = Date.now
    @State private var month = Date.now
    @State private var range: ClosedRange<Date>? = {
        let today = Calendar.current.startOfDay(for: .now)
        return today.addingTimeInterval(-4 * 86400)...today
    }()
    @State private var reminder: Date?
    @State private var events: [DaySchedule.Event] = [
        .init(id: "Design review", startMinute: 600, minutes: 60),
        .init(id: "Lunch with Sam", startMinute: 720, minutes: 45),
    ]

    var body: some View {
        Demo("DayPicker") { DayPicker(title: "Date", date: $date) }
        Demo("DayRangePicker") { DayRangePicker(range: $range) }
        Demo("WeekStrip") { WeekStrip(date: $date) }
        Demo("WhenPicker") { WhenPicker(date: $reminder) }
        Demo("DaySchedule") { DaySchedule(events: $events, hours: 9...14) }
    }
}

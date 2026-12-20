import SwiftUI

/// When to be reminded: the moments people pick, without a calendar.
public struct WhenPicker: View {
    @Binding var date: Date?
    @State private var isOpen = false
    private let calendar = Calendar.current

    public init(date: Binding<Date?>) {
        _date = date
    }

    private var presets: [(title: String, date: Date)] {
        let today = calendar.startOfDay(for: .now)
        func at(_ hour: Int, in days: Int) -> Date {
            calendar.date(
                byAdding: .hour, value: hour,
                to: calendar.date(byAdding: .day, value: days, to: today) ?? today) ?? today
        }
        let toSaturday = (7 - calendar.component(.weekday, from: today) + 7) % 7
        return [
            ("This evening", at(19, in: 0)), ("Tomorrow morning", at(9, in: 1)),
            ("This weekend", at(10, in: toSaturday == 0 ? 7 : toSaturday)),
            ("Next week", at(9, in: 7)),
        ].filter { $0.date > .now }
    }

    public var body: some View {
        Button {
            isOpen = true
        } label: {
            Label(
                date?.formatted(.dateTime.weekday().hour().minute()) ?? "Remind me",
                systemImage: date == nil ? "bell" : "bell.fill")
        }
        .buttonStyle(.pill(date == nil ? .secondary : .primary, compact: true))
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            VStack(spacing: 2) {
                ForEach(presets, id: \.title) { preset in
                    Button {
                        date = preset.date
                        isOpen = false
                    } label: {
                        HStack {
                            Text(preset.title)
                            Spacer(minLength: DS.Space.l)
                            Text(preset.date, format: .dateTime.weekday().hour().minute()).formHint()
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if date != nil {
                    Divider()
                    Button("Remove reminder") {
                        date = nil
                        isOpen = false
                    }
                    .buttonStyle(.pill(.tertiary, compact: true))
                }
            }
            .padding(DS.Space.s)
            .frame(width: 230)
        }
    }
}

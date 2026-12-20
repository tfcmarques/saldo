import SwiftUI

/// One week in a row, with arrows to the weeks around it.
public struct WeekStrip: View {
    @Binding var date: Date
    @State private var thumb: Thumb
    private let slot: CGFloat = 38
    private let calendar = Calendar.current

    public init(date: Binding<Date>) {
        _date = date
        _thumb = State(initialValue: Thumb(at: Self.index(of: date.wrappedValue)))
    }

    private static func index(of date: Date) -> Int {
        (Calendar.current.component(.weekday, from: date) - Calendar.current.firstWeekday + 7) % 7
    }

    private var days: [Date] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: date) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
    }

    public var body: some View {
        HStack(spacing: DS.Space.xxs) {
            Button("Previous week", systemImage: "chevron.left") { turn(-7) }
            HStack(spacing: 0) {
                ForEach(days, id: \.self) { day in
                    let isOn = calendar.isDate(day, inSameDayAs: date)
                    Button {
                        date = day
                    } label: {
                        VStack(spacing: 3) {
                            Text(day, format: .dateTime.weekday(.abbreviated))
                                .font(DS.Typeface.caption)
                            Text(day, format: .dateTime.day())
                                .font(DS.Typeface.bodyStrong.monospacedDigit())
                        }
                        .foregroundStyle(isOn ? DS.Palette.onInverse : DS.Palette.textPrimary)
                        .frame(width: slot, height: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .background(alignment: .leading) {
                RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    .fill(DS.Palette.inverse)
                    .frame(width: max(0, (thumb.end - thumb.start) * slot))
                    .offset(x: thumb.start * slot)
            }
            Button("Next week", systemImage: "chevron.right") { turn(7) }
        }
        .buttonStyle(.icon)
        .onChange(of: date) { Thumb.move($thumb, to: Self.index(of: date)) }
    }

    private func turn(_ days: Int) {
        if let next = calendar.date(byAdding: .day, value: days, to: date) { date = next }
    }
}

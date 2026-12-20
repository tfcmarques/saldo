import SwiftUI

/// A day with events that move by dragging, in quarter hours.
public struct DaySchedule: View {
    public struct Event: Identifiable {
        public let id: String
        public var startMinute: Int
        public let minutes: Int

        public init(id: String, startMinute: Int, minutes: Int) {
            self.id = id
            self.startMinute = startMinute
            self.minutes = minutes
        }
    }

    @Binding var events: [Event]
    let hours: ClosedRange<Int>
    private let hourHeight: CGFloat = 44
    @State private var dragged: (id: String, minutes: Int)?

    public init(events: Binding<[Event]>, hours: ClosedRange<Int>) {
        _events = events
        self.hours = hours
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(hours), id: \.self) { hour in
                HStack(spacing: DS.Space.xs) {
                    Text(time(hour * 60)).font(DS.Typeface.caption.monospacedDigit())
                        .foregroundStyle(DS.Palette.textMuted).frame(width: 44, alignment: .trailing)
                    Rectangle().fill(DS.Palette.border).frame(height: 1)
                }
                .frame(height: 12)
                .offset(y: CGFloat(hour - hours.lowerBound) * hourHeight - 6)
            }
            ForEach($events) { $event in
                let move = dragged?.id == event.id ? dragged?.minutes ?? 0 : 0
                let start = event.startMinute + move
                VStack(alignment: .leading, spacing: 1) {
                    Text(event.id).font(DS.Typeface.small.weight(.medium)).lineLimit(1)
                    Text("\(time(start)) to \(time(start + event.minutes))").formHint()
                }
                .padding(.horizontal, DS.Space.xs)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: max(CGFloat(event.minutes) / 60 * hourHeight - 3, 24))
                .background(
                    DS.Palette.surface,
                    in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
                .overlay(alignment: .leading) {
                    Capsule().fill(move == 0 ? DS.Palette.inverse : DS.Palette.accent)
                        .frame(width: 3).padding(.vertical, 6)
                }
                .shadow(color: .black.opacity(move == 0 ? 0.06 : 0.2), radius: move == 0 ? 2 : 8)
                .padding(.leading, 60)
                .offset(y: CGFloat(start - hours.lowerBound * 60) / 60 * hourHeight + 1)
                .zIndex(move == 0 ? 0 : 1)
                .gesture(
                    DragGesture()
                        .onChanged { drag in
                            let raw = drag.translation.height / hourHeight * 60
                            dragged = (event.id, limited(event, by: Int((raw / 15).rounded()) * 15))
                        }
                        .onEnded { _ in
                            withAnimation(DS.Motion.flow) { event.startMinute += move }
                            dragged = nil
                        }
                )
                .accessibilityElement(children: .combine)
                .accessibilityAdjustableAction { direction in
                    event.startMinute += limited(event, by: direction == .increment ? 15 : -15)
                }
            }
        }
        .frame(height: CGFloat(hours.count - 1) * hourHeight + 12, alignment: .top)
    }

    private func limited(_ event: Event, by minutes: Int) -> Int {
        min(
            max(minutes, hours.lowerBound * 60 - event.startMinute),
            hours.upperBound * 60 - event.startMinute - event.minutes)
    }

    private func time(_ minute: Int) -> String {
        let day = Calendar.current.startOfDay(for: .now)
        return day.addingTimeInterval(Double(minute) * 60).formatted(date: .omitted, time: .shortened)
    }
}

import SwiftUI

/// A day per cell and a week per column, in the accent, stronger where more happened. It shows as
/// many weeks as fit, ending today. Pointing at a day reads it in a tooltip.
public struct DayHeatmap: View {
    let values: [Date: Double]
    let format: (Double) -> String
    let pick: ((Date) -> Void)?
    @State private var pointed: Date?
    @State private var width: CGFloat = 0
    private let calendar = Calendar.current
    private let cell: CGFloat = 14
    private let gap: CGFloat = 3

    /// - Parameters:
    ///   - values: Keyed by the start of each day.
    ///   - pick: Called with the day that is clicked.
    public init(
        values: [Date: Double], format: @escaping (Double) -> String = { $0.formatted() },
        pick: ((Date) -> Void)? = nil
    ) {
        self.values = values
        self.format = format
        self.pick = pick
    }

    private var weeks: [Date] {
        let count = min(max(Int((width + gap) / (cell + gap)), 1), 53)
        guard let now = calendar.dateInterval(of: .weekOfYear, for: .now)?.start else { return [] }
        return (0..<count).reversed().compactMap {
            calendar.date(byAdding: .weekOfYear, value: -$0, to: now)
        }
    }

    /// Where each shade starts: quarters of the days that have a value, so one huge day does
    /// not wash out the rest.
    private var steps: [Double] {
        let sorted = values.values.filter { $0 > 0 }.sorted()
        guard !sorted.isEmpty else { return [] }
        return [0.25, 0.5, 0.75].map { sorted[min(Int(Double(sorted.count) * $0), sorted.count - 1)] }
    }

    public var body: some View {
        let weeks = weeks
        let steps = steps
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            HStack(alignment: .bottom, spacing: gap) {
                ForEach(Array(weeks.enumerated()), id: \.element) { index, week in
                    VStack(alignment: .leading, spacing: gap) {
                        month(of: week, after: index > 0 ? weeks[index - 1] : nil)
                        ForEach(0..<7, id: \.self) { weekday in
                            let day =
                                calendar.date(byAdding: .day, value: weekday, to: week) ?? week
                            square(day, value: values[day] ?? 0, steps: steps)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlayPreferenceValue(PointedSquare.self) { anchor in
                GeometryReader { geometry in
                    if let anchor, let pointed {
                        let square = geometry[anchor]
                        ChartTooltip(title: dayTitle(pointed), value: format(values[pointed] ?? 0))
                            .position(
                                x: min(max(square.midX, 72), max(72, geometry.size.width - 72)),
                                y: square.minY - 30)
                    }
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    /// The month's name over its first week. It overhangs the next columns.
    private func month(of week: Date, after previous: Date?) -> some View {
        let isNew =
            previous.map { !calendar.isDate($0, equalTo: week, toGranularity: .month) } ?? false
        return Text(isNew ? week.formatted(.dateTime.month(.abbreviated)) : " ")
            .font(DS.Typeface.caption)
            .foregroundStyle(DS.Palette.textMuted)
            .fixedSize()
            .frame(width: cell, alignment: .leading)
    }

    private func square(_ day: Date, value: Double, steps: [Double]) -> some View {
        let shade = value <= 0 ? 0 : 1 + steps.filter { value > $0 }.count
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
        return shape
            .fill(
                shade == 0
                    ? DS.Palette.textPrimary.opacity(0.06)
                    : DS.Palette.accent.opacity([0.3, 0.5, 0.75, 1][shade - 1]))
            .overlay {
                if day == pointed || calendar.isDateInToday(day) {
                    shape.strokeBorder(DS.Palette.textPrimary, lineWidth: 1.5)
                }
            }
            .anchorPreference(key: PointedSquare.self, value: .bounds) { day == pointed ? $0 : nil }
            .frame(width: cell, height: cell)
            .opacity(day > .now ? 0 : 1)
            .contentShape(Rectangle())
            .onHover { inside in
                if inside { pointed = day } else if pointed == day { pointed = nil }
            }
            .onTapGesture { if day <= .now, value > 0 { pick?(day) } }
            .accessibilityLabel(dayTitle(day))
            .accessibilityValue(format(value))
            .accessibilityAddTraits(pick == nil ? [] : .isButton)
            .accessibilityAction { pick?(day) }
            .accessibilityHidden(value <= 0)
    }
}

private struct PointedSquare: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

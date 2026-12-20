import SwiftUI

/// One day in a `MonthGrid`: plain, chosen, or inside a chosen range.
struct DayCell: View {
    let date: Date
    var isChosen = false
    var isInRange = false
    var isEnabled = true
    let pick: () -> Void

    var body: some View {
        Button(action: pick) {
            Text(date, format: .dateTime.day())
                .font(DS.Typeface.small.weight(isChosen ? .semibold : .regular).monospacedDigit())
                .foregroundStyle(isChosen ? DS.Palette.onInverse : DS.Palette.textPrimary)
                .frame(width: 32, height: 30)
                .background(
                    isChosen ? DS.Palette.inverse
                        : DS.Palette.textPrimary.opacity(isInRange ? 0.09 : 0),
                    in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                )
                .overlay(alignment: .bottom) {
                    if Calendar.current.isDateInToday(date) {
                        Circle().fill(DS.Palette.accent).frame(width: 4, height: 4).padding(.bottom, 3)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.3)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

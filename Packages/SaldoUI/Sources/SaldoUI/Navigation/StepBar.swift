import SwiftUI

/// The steps of a task across the top, with the current one named.
public struct StepBar: View {
    let steps: [String]
    @Binding var current: Int
    /// The furthest step reached; anything up to it can be clicked.
    let reached: Int

    public init(steps: [String], current: Binding<Int>, reached: Int) {
        self.steps = steps
        _current = current
        self.reached = reached
    }

    public var body: some View {
        HStack(spacing: DS.Space.xxs) {
            ForEach(steps.indices, id: \.self) { step in
                Button {
                    withAnimation(DS.Motion.flow) { current = step }
                } label: {
                    HStack(spacing: 6) {
                        if step < current {
                            Image(systemName: "checkmark").font(.system(size: 10, weight: .bold))
                        } else {
                            Text(step + 1, format: .number).monospacedDigit()
                        }
                        if step == current { Text(steps[step]).fixedSize() }
                    }
                    .font(DS.Typeface.small.weight(.medium))
                    .foregroundStyle(
                        step == current ? DS.Palette.onInverse
                            : step <= reached ? DS.Palette.textPrimary : DS.Palette.textMuted)
                    .padding(.horizontal, step == current ? DS.Space.s : 0)
                    .frame(minWidth: 30, minHeight: 30)
                    .background(
                        step == current ? DS.Palette.inverse : DS.Palette.textPrimary.opacity(0.07),
                        in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(step > reached)
                .accessibilityLabel(steps[step])
                .accessibilityAddTraits(step == current ? .isSelected : [])
                if step < steps.count - 1 {
                    Capsule()
                        .fill(step < current ? DS.Palette.inverse : DS.Palette.border)
                        .frame(width: 18, height: 2)
                }
            }
        }
    }
}

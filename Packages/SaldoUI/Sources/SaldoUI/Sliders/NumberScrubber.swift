import SwiftUI

/// Minus, a number and plus. Hold a button to keep going, or drag the number sideways.
public struct NumberScrubber: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    @State private var dragStart: Int?

    public init(title: String, value: Binding<Int>, range: ClosedRange<Int>) {
        self.title = title
        _value = value
        self.range = range
    }

    public var body: some View {
        HStack(spacing: DS.Space.xxs) {
            button("minus", "Less", by: -1)
            Text(value, format: .number)
                .font(DS.Typeface.title3.monospacedDigit())
                .contentTransition(.numericText(value: Double(value)))
                .frame(minWidth: 44)
                .frame(height: 30)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { drag in
                            let start = dragStart ?? value
                            dragStart = start
                            set(start + Int(drag.translation.width / 10))
                        }
                        .onEnded { _ in dragStart = nil })
                .help("Drag sideways to change it quickly")
            button("plus", "More", by: 1)
        }
        .accessibilityRepresentation {
            Stepper(title, value: $value, in: range)
        }
    }

    private func button(_ image: String, _ help: String, by step: Int) -> some View {
        Button(help, systemImage: image) { set(value + step) }
            .buttonStyle(.icon)
            .background(DS.Palette.textPrimary.opacity(0.06), in: Circle())
            .buttonRepeatBehavior(.enabled)
            .disabled(!range.contains(value + step))
            .help(help)
    }

    private func set(_ next: Int) {
        let next = min(max(next, range.lowerBound), range.upperBound)
        guard next != value else { return }
        withAnimation(DS.Motion.quick) { value = next }
    }
}

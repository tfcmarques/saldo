import SwiftUI

/// Preset values in a row. Drag across for anything in between.
public struct ZoomStops: View {
    let stops: [Double]
    @Binding var value: Double
    @State private var dragStart: Double?

    private var nearest: Double { stops.min { abs($0 - value) < abs($1 - value) } ?? 1 }

    public init(stops: [Double], value: Binding<Double>) {
        self.stops = stops
        _value = value
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(stops, id: \.self) { stop in
                let isOn = stop == nearest
                Text(isOn ? text(value) : text(stop))
                    .font(DS.Typeface.small.weight(.medium).monospacedDigit())
                    .foregroundStyle(isOn ? DS.Palette.onInverse : DS.Palette.textSecondary)
                    .frame(width: 42, height: 28)
                    .background(isOn ? DS.Palette.inverse : .clear, in: Capsule())
                    .contentShape(Rectangle())
                    .onTapGesture { withAnimation(DS.Motion.flow) { value = stop } }
            }
        }
        .padding(2)
        .glassFill(DS.Palette.textPrimary.opacity(0.06), in: Capsule(), interactive: false)
        .gesture(
            DragGesture(minimumDistance: 4)
                .onChanged { drag in
                    let start = dragStart ?? value
                    dragStart = start
                    let range = (stops.min() ?? 1)...(stops.max() ?? 1)
                    let raw = start + drag.translation.width / 60
                    value = min(max((raw * 10).rounded() / 10, range.lowerBound), range.upperBound)
                }
                .onEnded { _ in dragStart = nil })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Zoom")
        .accessibilityValue(text(value))
        .accessibilityAdjustableAction { direction in
            let sorted = stops.sorted()
            value =
                direction == .increment
                ? sorted.first { $0 > value } ?? value : sorted.last { $0 < value } ?? value
        }
    }

    private func text(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1))) + "x"
    }
}

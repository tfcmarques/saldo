import SwiftUI

/// Picks a low and a high value on one line, like an amount from 20 to 80.
public struct SpanSlider: View {
    @Binding var span: ClosedRange<Double>
    let range: ClosedRange<Double>
    var step: Double = 1
    var format: (Double) -> String = { $0.formatted() }
    private let knob: CGFloat = 20

    public init(
        span: Binding<ClosedRange<Double>>, range: ClosedRange<Double>, step: Double = 1,
        format: @escaping (Double) -> String = { $0.formatted() }
    ) {
        _span = span
        self.range = range
        self.step = step
        self.format = format
    }

    public var body: some View {
        VStack(spacing: DS.Space.xs) {
            HStack {
                Text(format(span.lowerBound))
                Spacer()
                Text(format(span.upperBound))
            }
            .font(DS.Typeface.small.weight(.medium).monospacedDigit())
            GeometryReader { geometry in
                let length = max(geometry.size.width - knob, 1)
                let low = position(span.lowerBound) * length
                let high = position(span.upperBound) * length
                ZStack(alignment: .leading) {
                    Capsule().fill(DS.Palette.textPrimary.opacity(0.1)).frame(height: 4)
                    Capsule().fill(DS.Palette.inverse)
                        .frame(width: max(high - low, 0), height: 4)
                        .offset(x: low + knob / 2)
                    handle("Lowest", at: low, length: length, value: span.lowerBound) {
                        span = min($0, span.upperBound)...span.upperBound
                    }
                    handle("Highest", at: high, length: length, value: span.upperBound) {
                        span = span.lowerBound...max($0, span.lowerBound)
                    }
                }
                .coordinateSpace(.named("span"))
            }
            .frame(height: knob)
        }
    }

    private func position(_ value: Double) -> CGFloat {
        CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
    }

    private func handle(
        _ title: String, at x: CGFloat, length: CGFloat, value: Double,
        set: @escaping (Double) -> Void
    ) -> some View {
        Circle().fill(DS.Palette.surfaceRaised)
            .overlay(Circle().strokeBorder(DS.Palette.inverse, lineWidth: 2))
            .frame(width: knob, height: knob)
            .offset(x: x)
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .named("span")).onChanged { drag in
                    let part = min(max((drag.location.x - knob / 2) / length, 0), 1)
                    set(snapped(range.lowerBound + Double(part) * (range.upperBound - range.lowerBound)))
                }
            )
            .accessibilityElement()
            .accessibilityLabel(title)
            .accessibilityValue(format(value))
            .accessibilityAdjustableAction { direction in
                set(snapped(value + (direction == .increment ? step : -step)))
            }
    }

    private func snapped(_ value: Double) -> Double {
        min(max((value / step).rounded() * step, range.lowerBound), range.upperBound)
    }
}

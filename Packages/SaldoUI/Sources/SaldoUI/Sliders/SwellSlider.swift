import SwiftUI

/// A thin bar that grows under the pointer, with its value above while it is held.
public struct SwellSlider: View {
    let title: String
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...1
    var format: (Double) -> String = { $0.formatted(.percent.precision(.fractionLength(0))) }
    @State private var isHeld = false
    @State private var isHovered = false

    public init(
        title: String, value: Binding<Double>, range: ClosedRange<Double> = 0...1,
        format: @escaping (Double) -> String = { $0.formatted(.percent.precision(.fractionLength(0))) }
    ) {
        self.title = title
        _value = value
        self.range = range
        self.format = format
    }

    private var fraction: CGFloat {
        CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
    }

    public var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            Capsule().fill(DS.Palette.textPrimary.opacity(0.1))
                .overlay(alignment: .leading) {
                    Rectangle().fill(DS.Palette.inverse).frame(width: width * fraction)
                }
                .clipShape(Capsule())
                .frame(height: isHeld ? 20 : isHovered ? 10 : 6)
                .overlay(alignment: .topLeading) {
                    if isHeld {
                        ValueFlag(text: format(value))
                            .fixedSize()
                            .offset(x: width * fraction - 20, y: -32)
                            .transition(.opacity.combined(with: .offset(y: 8)))
                    }
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            withAnimation(DS.Motion.leadingEdge) { isHeld = true }
                            let part = min(max(drag.location.x / max(width, 1), 0), 1)
                            value =
                                range.lowerBound + Double(part)
                                * (range.upperBound - range.lowerBound)
                        }
                        .onEnded { _ in withAnimation(DS.Motion.flow) { isHeld = false } })
        }
        .frame(height: 24)
        .onHover { inside in withAnimation(DS.Motion.quick) { isHovered = inside } }
        .accessibilityRepresentation { Slider(value: $value, in: range) { Text(title) } }
    }
}

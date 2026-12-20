import SwiftUI

/// Thin progress track. Unlike the system's bar it draws nothing at zero.
public struct ProgressBar: View {
    let value: Double
    let total: Double
    var tint: Color = DS.Palette.inverse

    private var fraction: Double { min(max(value / max(total, 0.01), 0), 1) }

    public init(value: Double, total: Double, tint: Color = DS.Palette.inverse) {
        self.value = value
        self.total = total
        self.tint = tint
    }

    public var body: some View {
        GeometryReader { geometry in
            Capsule().fill(DS.Palette.textPrimary.opacity(0.08))
                .overlay(alignment: .leading) {
                    Capsule().fill(tint).frame(width: geometry.size.width * fraction)
                }
                .animation(DS.Motion.flow, value: fraction)
        }
        .frame(height: 6)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue(fraction.formatted(.percent.precision(.fractionLength(0))))
    }
}

import SwiftUI

/// An amount shown in one currency or unit, with a switch to the other.
public struct ConvertedValue: View {
    public struct Unit {
        public let title: String
        /// How many of this unit one base unit is.
        public let rate: Double
        public let format: (Double) -> String

        public init(title: String, rate: Double, format: @escaping (Double) -> String) {
            self.title = title
            self.rate = rate
            self.format = format
        }
    }

    let value: Double
    let units: [Unit]
    @State private var shown = 0

    public init(value: Double, units: [Unit]) {
        self.value = value
        self.units = units
    }

    public var body: some View {
        HStack(spacing: DS.Space.s) {
            Text(units[shown].format(value * units[shown].rate))
                .font(DS.Typeface.figure.monospacedDigit())
                .contentTransition(.numericText(value: value * units[shown].rate))
            SegmentedPicker(
                "Unit", selection: $shown,
                options: units.indices.map { PillOption(value: $0, label: units[$0].title) })
        }
        .animation(DS.Motion.flow, value: shown)
    }
}

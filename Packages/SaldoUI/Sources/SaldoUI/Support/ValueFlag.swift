import SwiftUI

/// The small solid label that rides a slider or a chart.
public struct ValueFlag: View {
    let text: String

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(DS.Typeface.caption.weight(.semibold).monospacedDigit())
            .foregroundStyle(DS.Palette.onInverse)
            .padding(.horizontal, DS.Space.xs)
            .padding(.vertical, 4)
            .background(DS.Palette.inverse, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}

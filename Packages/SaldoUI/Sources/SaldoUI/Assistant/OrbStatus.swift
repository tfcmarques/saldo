import SwiftUI

/// The orb at text size beside what is going on.
public struct OrbStatus: View {
    let text: String
    var tint: Color = DS.Palette.accent

    public init(text: String, tint: Color = DS.Palette.accent) {
        self.text = text
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: DS.Space.xs) {
            PulseOrb(tint: tint, size: 22)
            Text(text).font(DS.Typeface.small.weight(.medium)).contentTransition(.opacity)
        }
        .padding(.leading, 6).padding(.trailing, DS.Space.s)
        .frame(height: 34)
        .glassFill(DS.Palette.textPrimary.opacity(0.06), in: Capsule(), interactive: false)
        .accessibilityElement(children: .combine)
    }
}

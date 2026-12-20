import SwiftUI

/// A card: flat fill with a hairline that is brightest along the top edge.
public struct CardBackground: View {
    public init() {
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
        shape.fill(DS.Palette.surface)
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            DS.Palette.textPrimary.opacity(0.1), DS.Palette.textPrimary.opacity(0.03),
                        ], startPoint: .top, endPoint: .bottom)))
    }
}

extension View {
    /// A grouped area on the page background.
    public func surface(padding: CGFloat = DS.Space.l, fillHeight: Bool = false) -> some View {
        self.padding(padding)
            .frame(
                maxWidth: .infinity, maxHeight: fillHeight ? .infinity : nil,
                alignment: .topLeading
            )
            .background(CardBackground())
    }
}

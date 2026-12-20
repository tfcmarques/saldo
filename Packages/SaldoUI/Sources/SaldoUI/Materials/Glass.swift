import SwiftUI

extension View {
    /// The material of controls and floating panels: Liquid Glass where it exists, otherwise
    /// a flat fill with a hairline.
    public func glassFill(
        _ color: Color, radius: CGFloat = DS.Radius.control, interactive: Bool = true
    ) -> some View {
        glassFill(
            color, in: RoundedRectangle(cornerRadius: radius, style: .continuous),
            interactive: interactive)
    }

    /// The same material in another shape, like a capsule.
    @ViewBuilder
    public func glassFill(
        _ color: Color, in shape: some InsettableShape, interactive: Bool = true
    ) -> some View {
        if DS.usesLiquidGlass, #available(macOS 26, *) {
            // Only controls are tinted, for hover. An opaque tint on a panel turns it solid.
            glassEffect(
                interactive ? .regular.tint(color).interactive() : .regular, in: shape)
        } else {
            background(color, in: shape)
                .overlay(shape.strokeBorder(DS.Palette.textPrimary.opacity(0.08)))
        }
    }
}

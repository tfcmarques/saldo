import SwiftUI

/// Neutral tile with an outline symbol, used for accounts, categories and transfers. The
/// symbol carries the colour the person chose.
public struct IconTile: View {
    let systemName: String
    var tint: Color = DS.Palette.textPrimary
    var size: CGFloat = 36

    public init(systemName: String, tint: Color = DS.Palette.textPrimary, size: CGFloat = 36) {
        self.systemName = systemName
        self.tint = tint
        self.size = size
    }

    public var body: some View {
        Image(systemName: Symbol.outline(systemName))
            .font(.system(size: size * 0.42, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(
                DS.Palette.textPrimary.opacity(0.06),
                in: RoundedRectangle(cornerRadius: size * 0.31, style: .continuous))
            .accessibilityHidden(true)
    }
}

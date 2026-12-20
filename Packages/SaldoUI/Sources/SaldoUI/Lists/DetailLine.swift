import SwiftUI

/// Secondary facts side by side, told apart by space and tone. Saldo never joins text with
/// separator glyphs (dots, bars, dashes).
public struct DetailLine: View {
    let parts: [String]

    public init(_ parts: [String]) {
        self.parts = parts.filter { !$0.isEmpty }
    }

    public var body: some View {
        HStack(spacing: DS.Space.xs) {
            ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                HighlightedText(part)
                    .foregroundStyle(index == 0 ? DS.Palette.textSecondary : DS.Palette.textMuted)
            }
        }
        .font(DS.Typeface.caption)
        .lineLimit(1)
    }
}

import SwiftUI

/// A figure with its name above and what it means below. Put several in a row or a column of
/// one surface, with a `Divider` between them.
public struct KeyFigure<Caption: View>: View {
    let title: String
    let amount: Double
    let currencyCode: String
    let tint: Color
    let signed: Bool
    @ViewBuilder let caption: Caption

    public init(
        _ title: String, amount: Double, currencyCode: String,
        tint: Color = DS.Palette.textPrimary, signed: Bool = false,
        @ViewBuilder caption: () -> Caption
    ) {
        self.title = title
        self.amount = amount
        self.currencyCode = currencyCode
        self.tint = tint
        self.signed = signed
        self.caption = caption()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xxs) {
            Text(title)
                .font(DS.Typeface.small)
                .foregroundStyle(DS.Palette.textSecondary)
            FigureText(amount: amount, currencyCode: currencyCode, tint: tint, signed: signed)
            VStack(alignment: .leading, spacing: 2) { caption }
                .font(DS.Typeface.caption)
                .foregroundStyle(DS.Palette.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

/// An amount in tabular figures. Money coming in is green with a plus sign.
public struct MoneyText: View {
    let amount: Double
    let currencyCode: String
    var font: Font = DS.Typeface.bodyStrong
    /// Colours income green and prefixes "+". Off for balances.
    var signed = false

    public init(
        amount: Double, currencyCode: String, font: Font = DS.Typeface.bodyStrong,
        signed: Bool = false
    ) {
        self.amount = amount
        self.currencyCode = currencyCode
        self.font = font
        self.signed = signed
    }

    public var body: some View {
        Text(formatted)
            .font(font)
            .monospacedDigit()
            .foregroundStyle(signed && amount > 0 ? DS.Palette.success : DS.Palette.textPrimary)
            .lineLimit(1)
    }

    private var formatted: String {
        let style = FloatingPointFormatStyle<Double>.Currency(code: currencyCode)
        return signed ? amount.formatted(style.sign(strategy: .always()))
            : amount.formatted(style)
    }
}

import SwiftUI

/// A key figure. The decimals step back so the whole amount reads first, and the digits roll
/// when the amount changes.
public struct FigureText: View {
    let amount: Double
    let currencyCode: String
    var font: Font = DS.Typeface.figure
    var tint: Color = DS.Palette.textPrimary
    /// Prefixes "+" and turns money in green, like `MoneyText`.
    var signed = false

    public init(
        amount: Double, currencyCode: String, font: Font = DS.Typeface.figure,
        tint: Color = DS.Palette.textPrimary, signed: Bool = false
    ) {
        self.amount = amount
        self.currencyCode = currencyCode
        self.font = font
        self.tint = tint
        self.signed = signed
    }

    public var body: some View {
        Text(formatted)
            .font(font)
            .monospacedDigit()
            .tracking(-0.5)
            .foregroundStyle(signed && amount > 0 ? DS.Palette.success : tint)
            .contentTransition(.numericText(value: amount))
            .animation(DS.Motion.flow, value: amount)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private var formatted: AttributedString {
        let style = FloatingPointFormatStyle<Double>.Currency(code: currencyCode)
        var text = amount.formatted(
            signed ? style.sign(strategy: .always()).attributed : style.attributed)
        let color = signed && amount > 0 ? DS.Palette.success : tint
        for run in text.runs
        where run.numberPart == .fraction || run.numberSymbol == .decimalSeparator {
            text[run.range].foregroundColor = color.opacity(0.55)
        }
        return text
    }
}

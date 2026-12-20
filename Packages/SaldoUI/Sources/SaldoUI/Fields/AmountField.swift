import SwiftUI

/// A money field that accepts arithmetic. A finished calculation shows its result at the
/// trailing edge of the same row, or below the figure when it is prominent.
public struct AmountField: View {
    let title: String
    @Binding var value: Double
    var currencyCode: String
    var isValid: Binding<Bool>
    var fractionDigits: Int = 2
    var focusesOnAppear = false
    /// A large centred figure, for the one amount a sheet is about.
    var isProminent = false

    @State private var text: String
    @State private var isApplyingExternalValue = false
    @FocusState private var isFocused: Bool

    public init(
        _ title: String, value: Binding<Double>, currencyCode: String, isValid: Binding<Bool>,
        fractionDigits: Int = 2, focusesOnAppear: Bool = false, isProminent: Bool = false
    ) {
        self.title = title
        _value = value
        self.currencyCode = currencyCode
        self.isValid = isValid
        self.fractionDigits = fractionDigits
        self.focusesOnAppear = focusesOnAppear
        self.isProminent = isProminent
        let initial = value.wrappedValue
        _text = State(
            initialValue: initial == 0
                ? ""
                : AmountExpression.formattedNumber(initial, fractionDigits: fractionDigits))
    }

    public var body: some View {
        field
            .tint(DS.Palette.accent)
            .help("You can type a calculation, like 12.50 + 3 or 100 - 10%")
            .onAppear {
                syncFromText()
                // Next run loop: a field rebuilt inside an open sheet ignores focus set during onAppear.
                if focusesOnAppear { DispatchQueue.main.async { isFocused = true } }
            }
            .onChange(of: text) { syncFromText() }
            .onChange(of: isFocused) { finishPlainNumber() }
            .onChange(of: value) { applyExternalValue() }
    }

    @ViewBuilder
    private var field: some View {
        if isProminent {
            VStack(spacing: DS.Space.xxs) {
                Text(title).formHint().accessibilityHidden(true)
                // The currency, then the amount with the caret after it. Until something is typed
                // the amount is a faint 0, which the first digit replaces.
                HStack(alignment: .firstTextBaseline, spacing: DS.Space.xxs) {
                    Text(currencySymbol)
                        .foregroundStyle(DS.Palette.textSecondary)
                        .accessibilityHidden(true)
                    // Sizes the field to what it holds, so the row stays centred.
                    Text(text.isEmpty ? "0" : text)
                        .foregroundStyle(
                            text.isEmpty ? DS.Palette.textPrimary.opacity(0.2) : .clear)
                        .padding(.trailing, 3)
                        .accessibilityHidden(true)
                        .overlay(alignment: .trailing) {
                            TextField(title, text: $text)
                                .textFieldStyle(.plain)
                                .labelsHidden()
                                .multilineTextAlignment(.trailing)
                                .focused($isFocused)
                                // Wider than the text, so a new digit never scrolls it.
                                .frame(width: 400)
                        }
                }
                .font(DS.Typeface.display.monospacedDigit())
                .lineLimit(1)
                // A form row can measure the field before its font applies and clip it.
                .frame(height: DS.Typeface.size(60))
                // Always takes its line, so the sheet does not jump when a result appears.
                ZStack {
                    Text(" ").accessibilityHidden(true)
                    result
                }
                .font(DS.Typeface.small.monospacedDigit())
            }
            .frame(maxWidth: .infinity)
        } else {
            TextField(title, text: $text, prompt: Text("0"))
                .monospacedDigit()
                .focused($isFocused)
                .safeAreaInset(edge: .trailing, spacing: resultText == nil ? 0 : 10) {
                    result.font(DS.Typeface.small.monospacedDigit())
                }
        }
    }

    @ViewBuilder
    private var result: some View {
        if let resultText {
            Text("= \(resultText)")
                .foregroundStyle(DS.Palette.textSecondary)
                .fixedSize()
                .accessibilityLabel("Result \(resultText)")
                .allowsHitTesting(false)
        }
    }

    /// Shown only once the expression has a result, so the row stays a normal field until then.
    private var resultText: String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard AmountExpression.isCalculation(trimmed),
            case .value(let raw) = AmountExpression.evaluate(trimmed)
        else { return nil }
        return formattedAmount(raw)
    }

    private func syncFromText() {
        if isApplyingExternalValue {
            isApplyingExternalValue = false
            return
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            isValid.wrappedValue = true
            if value != 0 { value = 0 }
            return
        }
        switch AmountExpression.evaluate(trimmed) {
        case .value(let raw):
            let rounded = AmountExpression.rounded(raw, fractionDigits: fractionDigits)
            isValid.wrappedValue = true
            if value != rounded { value = rounded }
        case .incomplete, .invalid:
            isValid.wrappedValue = false
        }
    }

    /// Tidies a plain number when editing ends. Calculations stay put so the result remains visible.
    private func finishPlainNumber() {
        guard !isFocused else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !AmountExpression.isCalculation(trimmed),
            case .value(let raw) = AmountExpression.evaluate(trimmed)
        else { return }
        let rendered = display(
            AmountExpression.rounded(raw, fractionDigits: fractionDigits))
        if text != rendered { text = rendered }
    }

    private func applyExternalValue() {
        guard !isFocused else { return }
        let rendered = display(value)
        guard rendered != text else { return }
        isApplyingExternalValue = true
        text = rendered
        isValid.wrappedValue = true
    }

    private func display(_ value: Double) -> String {
        guard value != 0 else { return "" }
        return AmountExpression.formattedNumber(value, fractionDigits: fractionDigits)
    }

    private var currencySymbol: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        return formatter.currencySymbol
    }

    private func formattedAmount(_ raw: Double) -> String {
        let rounded = AmountExpression.rounded(raw, fractionDigits: fractionDigits)
        guard currencyCode.count == 3 else {
            return AmountExpression.formattedNumber(rounded, fractionDigits: fractionDigits)
        }
        return rounded.formatted(
            .currency(code: currencyCode).precision(.fractionLength(fractionDigits)))
    }
}

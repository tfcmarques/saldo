import Foundation
import Testing

@testable import SaldoUI

/// The one component that decides what number is saved, so its arithmetic is pinned down.
struct AmountExpressionTests {
    private let english = Locale(identifier: "en_US")

    @Test(arguments: [
        ("12.50 + 3", 15.5), ("100 - 10%", 90), ("100 + 10%", 110), ("200 * 15%", 30),
        ("2 + 3 * 4", 14), ("(2 + 3) * 4", 20), ("-5", -5), ("1 + 1 =", 2),
    ])
    func evaluates(text: String, expected: Double) {
        guard case .value(let result) = AmountExpression.evaluate(text, locale: english) else {
            return #expect(Bool(false), "\(text) did not evaluate")
        }
        #expect(abs(result - expected) < 0.000_001)
    }

    @Test func refusesWhatIsNotANumber() {
        #expect(AmountExpression.evaluate("12 +", locale: english) == .incomplete)
        #expect(AmountExpression.evaluate("", locale: english) == .incomplete)
        #expect(AmountExpression.evaluate("1 / 0", locale: english) == .invalid)
        #expect(AmountExpression.evaluate("abc", locale: english) == .invalid)
    }
}

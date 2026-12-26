import SwiftUI

/// One ledger line: icon tile, title over detail, signed amount on the right.
public struct TransactionRow: View {
    let symbol: String
    let tint: Color
    let title: String
    let details: [String]
    let amount: Double
    let currencyCode: String
    var badge: StatusBadge?
    var accessoryBadge: StatusBadge?
    /// No sign or colour, for a transfer shown as one row: it neither adds nor removes money.
    var neutralAmount = false

    public init(
        symbol: String, tint: Color, title: String, details: [String], amount: Double,
        currencyCode: String, badge: StatusBadge? = nil, accessoryBadge: StatusBadge? = nil,
        neutralAmount: Bool = false
    ) {
        self.symbol = symbol
        self.tint = tint
        self.title = title
        self.details = details
        self.amount = amount
        self.currencyCode = currencyCode
        self.badge = badge
        self.accessoryBadge = accessoryBadge
        self.neutralAmount = neutralAmount
    }

    public var body: some View {
        HStack(spacing: DS.Space.s) {
            IconTile(systemName: symbol, tint: tint)
            VStack(alignment: .leading, spacing: 2) {
                HighlightedText(title)
                    .font(DS.Typeface.bodyStrong)
                    .foregroundStyle(DS.Palette.textPrimary)
                    .lineLimit(1)
                DetailLine(details)
            }
            Spacer(minLength: DS.Space.s)
            VStack(alignment: .trailing, spacing: 2) {
                MoneyText(
                    amount: neutralAmount ? abs(amount) : amount, currencyCode: currencyCode,
                    signed: !neutralAmount)
                if badge != nil || accessoryBadge != nil {
                    HStack(spacing: DS.Space.xxs) {
                        if let accessoryBadge { accessoryBadge }
                        if let badge { badge }
                    }
                    .fixedSize()
                }
            }
        }
        .padding(.vertical, DS.Space.xxs)
    }
}

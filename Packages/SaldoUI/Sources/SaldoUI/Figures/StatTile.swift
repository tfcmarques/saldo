import SwiftUI

/// A key figure with its change and a small line. Point at the line to read an earlier value.
public struct StatTile: View {
    let title: String
    /// Oldest first.
    let values: [Double]
    let currencyCode: String
    @State private var pointed: Int?

    public init(title: String, values: [Double], currencyCode: String) {
        self.title = title
        self.values = values
        self.currencyCode = currencyCode
    }

    public var body: some View {
        let shown = pointed.map { values[$0] } ?? values.last ?? 0
        let change = shown - (values.first ?? 0)
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            HStack {
                Text(title).font(DS.Typeface.small).foregroundStyle(DS.Palette.textSecondary)
                Spacer()
                StatusBadge(
                    text: change.magnitude.formatted(.currency(code: currencyCode)),
                    systemImage: change >= 0 ? "arrow.up.right" : "arrow.down.right",
                    tone: change >= 0 ? .success : .danger
                )
                .accessibilityLabel(
                    "\(change >= 0 ? "Up" : "Down") \(change.magnitude.formatted(.currency(code: currencyCode)))")
            }
            FigureText(amount: shown, currencyCode: currencyCode)
            GeometryReader { geometry in
                let points = values.enumerated().map { CGPoint(x: Double($0.offset), y: $0.element) }
                Sparkline(points: points)
                    .contentShape(Rectangle())
                    .onContinuousHover { phase in
                        guard case .active(let place) = phase, values.count > 1 else {
                            return pointed = nil
                        }
                        let part = place.x / max(geometry.size.width, 1) * CGFloat(values.count - 1)
                        pointed = min(max(Int(part), 0), values.count - 1)
                    }
            }
            .frame(height: 44)
        }
        .surface(padding: DS.Space.m)
    }
}

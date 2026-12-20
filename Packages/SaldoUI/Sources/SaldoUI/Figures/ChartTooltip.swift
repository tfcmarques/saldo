import SwiftUI

/// The flag that rides a chart's reading.
public struct ChartTooltip: View {
    let title: String
    let value: String
    var detail: String?

    public init(title: String, value: String, detail: String? = nil) {
        self.title = title
        self.value = value
        self.detail = detail
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(DS.Typeface.caption.weight(.semibold))
            Text(value)
                .font(DS.Typeface.caption)
            if let detail {
                Text(detail)
                    .font(DS.Typeface.micro)
                    .foregroundStyle(DS.Palette.textSecondary)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .glassFill(DS.Palette.surfaceRaised, radius: DS.Radius.small, interactive: false)
        .fixedSize()
        .allowsHitTesting(false)
    }
}

/// Above the anchor, kept inside the chart.
public func chartTooltipPosition(_ anchor: CGPoint, in size: CGSize) -> CGPoint {
    CGPoint(
        x: min(max(anchor.x, 72), max(72, size.width - 72)),
        y: min(max(anchor.y - 34, 22), max(22, size.height - 22))
    )
}

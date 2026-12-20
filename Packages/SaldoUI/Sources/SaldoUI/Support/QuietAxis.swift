import Charts
import SwiftUI

/// Y axis with faint dashed gridlines and muted labels.
@AxisContentBuilder
@MainActor public func quietYAxis() -> some AxisContent {
    AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in
        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 3]))
            .foregroundStyle(DS.Palette.border)
        AxisValueLabel()
            .foregroundStyle(DS.Palette.textMuted)
    }
}

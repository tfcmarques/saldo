import SwiftUI

/// Centred bars for sound levels from 0 to 1, resampled to the width they get.
public struct LevelBars: View {
    let levels: [CGFloat]
    /// How much of it has played, from 0 to 1. The rest is muted.
    var progress: CGFloat = 1
    var tint: Color = DS.Palette.accent

    public init(levels: [CGFloat], progress: CGFloat = 1, tint: Color = DS.Palette.accent) {
        self.levels = levels
        self.progress = progress
        self.tint = tint
    }

    public var body: some View {
        Canvas { context, size in
            let count = max(Int(size.width / 4), 1)
            guard !levels.isEmpty else { return }
            for bar in 0..<count {
                let level = levels[min(bar * levels.count / count, levels.count - 1)]
                let height = max(2, min(level, 1) * size.height)
                let rect = CGRect(
                    x: CGFloat(bar) * 4, y: (size.height - height) / 2, width: 2, height: height)
                let played = CGFloat(bar) / CGFloat(count) < progress
                context.fill(
                    Path(roundedRect: rect, cornerRadius: 1),
                    with: .color(played ? tint : DS.Palette.textPrimary.opacity(0.22)))
            }
        }
        .accessibilityHidden(true)
    }
}

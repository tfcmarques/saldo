import SwiftUI

/// Slow folds of colour, for behind a title. It holds still when motion is reduced.
public struct WaveBackdrop: View {
    var tint: Color = DS.Palette.accent

    public init(tint: Color = DS.Palette.accent) {
        self.tint = tint
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: DS.Motion.isReduced)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate * 0.18
            Canvas { context, size in
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(tint))
                for fold in 0..<7 {
                    let part = Double(fold) / 6
                    var path = Path()
                    // Wider than the canvas, so the blur never shows an edge.
                    path.move(to: CGPoint(x: -40, y: size.height + 40))
                    for x in stride(from: -40, through: size.width + 40, by: 8) {
                        let across = Double(x / size.width)
                        let y =
                            part * size.height
                            + sin(across * 4 + time * 2 + part * 5) * size.height * 0.12
                            + sin(across * 9 - time * 3 + part * 8) * size.height * 0.03
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    path.addLine(to: CGPoint(x: size.width + 40, y: size.height + 40))
                    path.closeSubpath()
                    var layer = context
                    layer.addFilter(.blur(radius: 14))
                    layer.fill(
                        path,
                        with: .color(fold.isMultiple(of: 2) ? .black.opacity(0.2) : .white.opacity(0.12)))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

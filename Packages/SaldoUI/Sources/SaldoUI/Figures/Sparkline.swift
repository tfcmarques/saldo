import SwiftUI

/// A tiny balance line with no axis, for the shape of a change beside its figure.
public struct Sparkline: View {
    /// Oldest first. `x` is any steady measure of time.
    let points: [CGPoint]
    var tint: Color = DS.Palette.textPrimary

    public init(points: [CGPoint], tint: Color = DS.Palette.textPrimary) {
        self.points = points
        self.tint = tint
    }

    public var body: some View {
        Line(points: points)
            .stroke(tint, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            .accessibilityHidden(true)
    }

    private struct Line: Shape {
        let points: [CGPoint]

        func path(in rect: CGRect) -> Path {
            guard let first = points.first, let last = points.last, last.x > first.x else {
                return Path()
            }
            let low = points.map(\.y).min() ?? 0
            let range = (points.map(\.y).max() ?? 0) - low
            func place(_ point: CGPoint) -> CGPoint {
                CGPoint(
                    x: rect.minX + (point.x - first.x) / (last.x - first.x) * rect.width,
                    // A balance that never moved is a line through the middle.
                    y: range > 0 ? rect.maxY - (point.y - low) / range * rect.height : rect.midY)
            }
            return Path { path in
                path.move(to: place(first))
                for (previous, point) in zip(points, points.dropFirst()) {
                    // Steps, like the history chart: money holds until the next entry.
                    path.addLine(to: CGPoint(x: place(point).x, y: place(previous).y))
                    path.addLine(to: place(point))
                }
            }
        }
    }
}

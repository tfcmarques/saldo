import SwiftUI

/// A field of dots that swell and warm around the pointer.
public struct DotField: View {
    var spacing: CGFloat = 16
    @State private var pointer: CGPoint?

    public init(spacing: CGFloat = 16) {
        self.spacing = spacing
    }

    public var body: some View {
        Canvas { context, size in
            for x in stride(from: spacing / 2, to: size.width, by: spacing) {
                for y in stride(from: spacing / 2, to: size.height, by: spacing) {
                    let near = pointer.map { max(0, 1 - hypot($0.x - x, $0.y - y) / 90) } ?? 0
                    let radius = 1 + near * 3.2
                    context.fill(
                        Path(
                            ellipseIn: CGRect(
                                x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                        with: .color(
                            near > 0.05
                                ? DS.Palette.accent.opacity(0.35 + near * 0.65)
                                : DS.Palette.textPrimary.opacity(0.18)))
                }
            }
        }
        .contentShape(Rectangle())
        .onContinuousHover { phase in
            if case .active(let place) = phase { pointer = place } else { pointer = nil }
        }
        .accessibilityHidden(true)
    }
}

import SwiftUI

/// A dark glass ball with a wave inside, for something that is listening or thinking.
public struct PulseOrb: View {
    var tint: Color = DS.Palette.accent
    var size: CGFloat = 120
    var isActive = true

    public init(tint: Color = DS.Palette.accent, size: CGFloat = 120, isActive: Bool = true) {
        self.tint = tint
        self.size = size
        self.isActive = isActive
    }

    public var body: some View {
        TimelineView(
            .animation(minimumInterval: 1 / 30, paused: !isActive || DS.Motion.isReduced)
        ) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, canvas in
                let middle = canvas.height / 2
                for band in 0..<4 {
                    let shift = time * (0.9 + Double(band) * 0.23) + Double(band) * 1.4
                    var wave = Path()
                    for x in stride(from: 0, through: canvas.width, by: 2) {
                        let part = x / canvas.width
                        // Nothing at the edges, so the wave never touches the glass.
                        let height = sin(part * .pi) * canvas.height * 0.17
                        let y = middle + sin(part * 7 + shift) * height
                        x == 0
                            ? wave.move(to: CGPoint(x: x, y: y))
                            : wave.addLine(to: CGPoint(x: x, y: y))
                    }
                    var layer = context
                    layer.addFilter(.blur(radius: band == 3 ? 0.5 : size * 0.05))
                    layer.stroke(
                        wave, with: .color(band == 3 ? .white.opacity(0.85) : tint.opacity(0.75)),
                        lineWidth: band == 3 ? 1.2 : size * 0.09)
                }
            }
        }
        .background(Color.black)
        .clipShape(Circle())
        .overlay(
            Circle().strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.6), .white.opacity(0.05), tint.opacity(0.7)],
                    startPoint: .topTrailing, endPoint: .bottomLeading), lineWidth: max(size * 0.015, 1))
        )
        .overlay(alignment: .top) {
            Ellipse().fill(.white.opacity(0.16)).blur(radius: size * 0.05)
                .frame(width: size * 0.5, height: size * 0.18).padding(.top, size * 0.07)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

import SwiftUI

/// A card that leans towards the pointer, with light that moves across it.
public struct TiltCard<Content: View>: View {
    var degrees: Double = 7
    @ViewBuilder let content: Content
    @State private var point = UnitPoint.center

    public init(degrees: Double = 7, @ViewBuilder content: () -> Content) {
        self.degrees = degrees
        self.content = content()
    }

    public var body: some View {
        let x = point.x - 0.5
        let y = point.y - 0.5
        content
            .surface()
            .overlay {
                RadialGradient(
                    colors: [.white.opacity(point == .center ? 0 : 0.14), .clear], center: point,
                    startRadius: 0, endRadius: 220
                )
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
                .allowsHitTesting(false)
            }
            .rotation3DEffect(.degrees(x * 2 * degrees), axis: (0, 1, 0), perspective: 0.5)
            .rotation3DEffect(.degrees(-y * 2 * degrees), axis: (1, 0, 0), perspective: 0.5)
            .shadow(color: .black.opacity(0.12), radius: 14, x: -x * 16, y: 8 - y * 12)
            .overlay {
                GeometryReader { geometry in
                    Color.clear.contentShape(Rectangle())
                        .onContinuousHover { phase in
                            guard !DS.Motion.isReduced else { return }
                            withAnimation(DS.Motion.leadingEdge) {
                                if case .active(let place) = phase {
                                    point = UnitPoint(
                                        x: place.x / geometry.size.width,
                                        y: place.y / geometry.size.height)
                                } else {
                                    point = .center
                                }
                            }
                        }
                }
            }
    }
}

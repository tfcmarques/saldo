import SwiftUI

/// Two faces of one card. Click it, or turn it by dragging sideways.
public struct TwoSidedCard<Front: View, Back: View>: View {
    @Binding var showsBack: Bool
    @ViewBuilder let front: Front
    @ViewBuilder let back: Back
    @State private var drag: Double = 0

    private var angle: Double { (showsBack ? 180 : 0) + drag }
    private var facesBack: Bool { cos(angle * .pi / 180) < 0 }

    public init(
        showsBack: Binding<Bool>, @ViewBuilder front: () -> Front, @ViewBuilder back: () -> Back
    ) {
        _showsBack = showsBack
        self.front = front()
        self.back = back()
    }

    public var body: some View {
        ZStack {
            front.surface().opacity(facesBack ? 0 : 1).accessibilityHidden(facesBack)
            back.surface()
                .rotation3DEffect(.degrees(180), axis: (0, 1, 0))
                .opacity(facesBack ? 1 : 0).accessibilityHidden(!facesBack)
        }
        .rotation3DEffect(.degrees(angle), axis: (0, 1, 0), perspective: 0.4)
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(DS.Motion.flow) { showsBack.toggle() } }
        .gesture(
            DragGesture(minimumDistance: 6)
                .onChanged { drag = min(max($0.translation.width * 0.6, -180), 180) }
                .onEnded { _ in
                    withAnimation(DS.Motion.flow) {
                        if abs(drag) > 70 { showsBack.toggle() }
                        drag = 0
                    }
                })
        .accessibilityAction(named: "Turn over") { showsBack.toggle() }
    }
}

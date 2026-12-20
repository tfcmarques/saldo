import SwiftUI

extension View {
    /// Lets this view be dragged away to close it. It shrinks with the distance.
    public func tossToClose(_ close: @escaping () -> Void) -> some View {
        modifier(TossToClose(close: close))
    }
}

private struct TossToClose: ViewModifier {
    let close: () -> Void
    @State private var offset = CGSize.zero

    func body(content: Content) -> some View {
        let distance = min(hypot(offset.width, offset.height) / 260, 1)
        content
            .scaleEffect(1 - distance * 0.2)
            .opacity(1 - distance * 0.4)
            .offset(offset)
            .gesture(
                DragGesture()
                    .onChanged { offset = $0.translation }
                    .onEnded { drag in
                        let end = drag.predictedEndTranslation
                        if hypot(end.width, end.height) > 260 {
                            withAnimation(DS.Motion.quick) { offset = end } completion: { close() }
                        } else {
                            withAnimation(DS.Motion.flow) { offset = .zero }
                        }
                    }
            )
            .onExitCommand(perform: close)
            .accessibilityAction(.escape, close)
    }
}

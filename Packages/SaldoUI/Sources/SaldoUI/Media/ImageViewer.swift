import SwiftUI

/// Looks closely at a picture: pinch or double-click to zoom, drag to move around.
public struct ImageViewer: View {
    let image: Image
    let close: () -> Void
    @State private var zoom: CGFloat = 1
    @State private var pinch: CGFloat = 1
    @State private var offset = CGSize.zero
    @State private var drag = CGSize.zero

    public init(image: Image, close: @escaping () -> Void) {
        self.image = image
        self.close = close
    }

    public var body: some View {
        image.resizable().scaledToFit()
            .scaleEffect(zoom * pinch)
            .offset(x: offset.width + drag.width, y: offset.height + drag.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { set(zoom > 1 ? 1 : 2.5) }
            .gesture(
                DragGesture()
                    .onChanged { if zoom > 1 { drag = $0.translation } }
                    .onEnded { _ in
                        offset = CGSize(
                            width: offset.width + drag.width, height: offset.height + drag.height)
                        drag = .zero
                    })
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { pinch = $0.magnification }
                    .onEnded { _ in
                        let next = zoom * pinch
                        pinch = 1
                        zoom = next
                        set(min(max(next, 1), 5))
                    })
            .overlay(alignment: .topTrailing) {
                Button("Close", systemImage: "xmark", action: close)
                    .buttonStyle(.icon)
                    .glassFill(DS.Palette.surfaceRaised, radius: DS.Radius.small)
                    .padding(DS.Space.s)
            }
            .onExitCommand(perform: close)
    }

    private func set(_ next: CGFloat) {
        withAnimation(DS.Motion.flow) {
            zoom = next
            if next == 1 { offset = .zero }
        }
    }
}

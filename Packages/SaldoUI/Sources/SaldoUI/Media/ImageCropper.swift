import AppKit
import SwiftUI

/// Fits a picture into a frame by dragging and zooming. It always covers the frame.
public struct ImageCropper: View {
    let image: NSImage
    var isRound = false
    var side: CGFloat = 200
    @Binding var zoom: CGFloat
    @Binding var offset: CGSize
    @State private var dragStart: CGSize?

    public init(
        image: NSImage, isRound: Bool = false, side: CGFloat = 200, zoom: Binding<CGFloat>,
        offset: Binding<CGSize>
    ) {
        self.image = image
        self.isRound = isRound
        self.side = side
        _zoom = zoom
        _offset = offset
    }

    /// The picture at zoom 1, just covering the frame.
    private var base: CGSize {
        let size = image.size
        let scale = side / max(min(size.width, size.height), 1)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    private var frame: AnyShape {
        isRound
            ? AnyShape(Circle())
            : AnyShape(RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            Image(nsImage: image).resizable()
                .frame(width: base.width * zoom, height: base.height * zoom)
                .offset(offset)
                .frame(width: side, height: side)
                .clipShape(frame)
                .overlay(frame.stroke(DS.Palette.textPrimary.opacity(0.2), lineWidth: 1.5))
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { drag in
                            let start = dragStart ?? offset
                            dragStart = start
                            offset = limited(
                                CGSize(
                                    width: start.width + drag.translation.width,
                                    height: start.height + drag.translation.height))
                        }
                        .onEnded { _ in dragStart = nil })
            SwellSlider(
                title: "Zoom",
                value: Binding(get: { Double(zoom) }, set: { zoom = CGFloat($0) }), range: 1...4,
                format: { $0.formatted(.number.precision(.fractionLength(1))) + "x" }
            )
            .frame(width: side)
        }
        .onChange(of: zoom) { offset = limited(offset) }
        .animation(DS.Motion.flow, value: isRound)
    }

    private func limited(_ wanted: CGSize) -> CGSize {
        let x = max((base.width * zoom - side) / 2, 0)
        let y = max((base.height * zoom - side) / 2, 0)
        return CGSize(
            width: min(max(wanted.width, -x), x), height: min(max(wanted.height, -y), y))
    }
}

import SwiftUI

/// Marks a spot on a picture, like a plan or a map the app already has: the picture moves
/// under a pin that stays still.
public struct PinPlacer<Picture: View>: View {
    /// The marked spot, as a part of the picture's width and height.
    @Binding var spot: UnitPoint
    let pictureSize: CGSize
    @ViewBuilder let picture: Picture
    @State private var start: UnitPoint?

    public init(
        spot: Binding<UnitPoint>, pictureSize: CGSize, @ViewBuilder picture: () -> Picture
    ) {
        _spot = spot
        self.pictureSize = pictureSize
        self.picture = picture()
    }

    public var body: some View {
        GeometryReader { geometry in
            picture
                .frame(width: pictureSize.width, height: pictureSize.height)
                .offset(
                    x: geometry.size.width / 2 - spot.x * pictureSize.width,
                    y: geometry.size.height / 2 - spot.y * pictureSize.height)
        }
        .clipped()
        .overlay {
            Image(systemName: "mappin")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(DS.Palette.accent)
                .shadow(color: .black.opacity(0.3), radius: 3, y: 3)
                // The tip marks the spot, so the pin sits above the middle and lifts while moving.
                .offset(y: start == nil ? -13 : -21)
        }
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onChanged { drag in
                    if start == nil { withAnimation(DS.Motion.quick) { start = spot } }
                    let from = start ?? spot
                    spot = UnitPoint(
                        x: min(max(from.x - drag.translation.width / pictureSize.width, 0), 1),
                        y: min(max(from.y - drag.translation.height / pictureSize.height, 0), 1))
                }
                .onEnded { _ in withAnimation(DS.Motion.flow) { start = nil } })
        .accessibilityLabel("Drag the picture to place the pin")
    }
}

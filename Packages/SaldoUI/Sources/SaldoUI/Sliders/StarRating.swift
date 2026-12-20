import SwiftUI

/// One to five stars, clicked or dragged across.
public struct StarRating: View {
    @Binding var rating: Int
    var count = 5

    public init(rating: Binding<Int>, count: Int = 5) {
        _rating = rating
        self.count = count
    }

    public var body: some View {
        HStack(spacing: 4) {
            ForEach(1...count, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: 18))
                    .foregroundStyle(star <= rating ? DS.Palette.inverse : DS.Palette.textMuted)
                    .scaleEffect(star == rating ? 1.14 : 1)
                    .frame(width: 24, height: 26)
            }
        }
        .animation(DS.Motion.flow, value: rating)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { drag in
                rating = min(max(Int(drag.location.x / 28) + 1, 1), count)
            })
        .accessibilityElement()
        .accessibilityLabel("Rating")
        .accessibilityValue("\(rating) of \(count)")
        .accessibilityAdjustableAction { direction in
            rating = min(max(rating + (direction == .increment ? 1 : -1), 0), count)
        }
    }
}

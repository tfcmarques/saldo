import SwiftUI

/// The band of light of `WorkingIndicator` and `skeleton(_:)`.
struct Sweep: View {
    let time: TimeInterval

    var body: some View {
        let place = time.truncatingRemainder(dividingBy: 1.5) / 1.5 * 1.6 - 0.3
        LinearGradient(
            stops: [
                .init(color: .black.opacity(0.4), location: max(place - 0.25, 0).clamped),
                .init(color: .black, location: place.clamped),
                .init(color: .black.opacity(0.4), location: (place + 0.25).clamped),
            ], startPoint: .leading, endPoint: .trailing)
    }
}

extension Double {
    fileprivate var clamped: CGFloat { CGFloat(min(max(self, 0), 1)) }
}

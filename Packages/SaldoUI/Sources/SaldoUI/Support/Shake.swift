import SwiftUI

/// A short sideways shake for "no". Add one to `animatableData` to play it.
public struct Shake: GeometryEffect {
    public var animatableData: CGFloat

    public init(animatableData: CGFloat) {
        self.animatableData = animatableData
    }

    public func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: 5 * sin(animatableData * .pi * 6), y: 0))
    }
}

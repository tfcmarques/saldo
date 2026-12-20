import SwiftUI

/// The moving part of `SegmentedPicker` and `InkToggleStyle`, in units of one slot. Its two
/// edges travel separately, so it stretches towards the new slot and then gathers in.
struct Thumb {
    var start: CGFloat
    var end: CGFloat

    init(at slot: Int) {
        start = CGFloat(slot)
        end = CGFloat(slot + 1)
    }

    @MainActor static func move(_ thumb: Binding<Thumb>, to slot: Int) {
        let forward = CGFloat(slot) > thumb.wrappedValue.start
        withAnimation(forward ? DS.Motion.leadingEdge : DS.Motion.trailingEdge) {
            thumb.wrappedValue.end = CGFloat(slot + 1)
        }
        withAnimation(forward ? DS.Motion.trailingEdge : DS.Motion.leadingEdge) {
            thumb.wrappedValue.start = CGFloat(slot)
        }
    }
}

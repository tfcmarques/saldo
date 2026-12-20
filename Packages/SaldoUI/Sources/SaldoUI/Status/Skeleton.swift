import SwiftUI

extension View {
    /// Shows this view's shape as grey blocks with a sweep of light until its content is ready.
    @ViewBuilder
    public func skeleton(_ isLoading: Bool) -> some View {
        if isLoading {
            redacted(reason: .placeholder)
                .modifier(SweepMask())
                .allowsHitTesting(false)
                .accessibilityLabel("Loading")
        } else {
            transition(.opacity)
        }
    }
}

private struct SweepMask: ViewModifier {
    func body(content: Content) -> some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: DS.Motion.isReduced)) { timeline in
            content.mask(Sweep(time: timeline.date.timeIntervalSinceReferenceDate))
        }
    }
}

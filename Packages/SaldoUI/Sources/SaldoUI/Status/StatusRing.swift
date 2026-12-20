import SwiftUI

/// One stroke for the whole story: it turns while something works, closes into a ring, and
/// fills with a tick or a cross.
public struct StatusRing: View {
    let phase: AsyncButton.Phase
    var size: CGFloat = 44
    var lineWidth: CGFloat = 3

    public init(phase: AsyncButton.Phase, size: CGFloat = 44, lineWidth: CGFloat = 3) {
        self.phase = phase
        self.size = size
        self.lineWidth = lineWidth
    }

    private var tint: Color {
        switch phase {
        case .idle, .working: DS.Palette.accent
        case .done: DS.Palette.success
        case .failed: DS.Palette.danger
        }
    }

    public var body: some View {
        ZStack {
            Circle().stroke(DS.Palette.textMuted.opacity(0.25), lineWidth: lineWidth)
            if phase == .working {
                TimelineView(.animation(paused: DS.Motion.isReduced)) { timeline in
                    arc(0.28).rotationEffect(
                        .degrees(
                            timeline.date.timeIntervalSinceReferenceDate
                                .truncatingRemainder(dividingBy: 1) * 360))
                }
            } else if phase != .idle {
                arc(1)
                Circle().fill(tint).transition(.scale)
                Image(systemName: phase == .done ? "checkmark" : "xmark")
                    .font(.system(size: size * 0.42, weight: .bold))
                    .foregroundStyle(DS.Palette.onInverse)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
            }
        }
        .frame(width: size, height: size)
        .animation(DS.Motion.flow, value: phase)
        .accessibilityHidden(true)
    }

    private func arc(_ length: CGFloat) -> some View {
        Circle().trim(from: 0, to: length)
            .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }
}

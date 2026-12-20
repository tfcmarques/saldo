import SwiftUI

/// Press and hold to record; letting go finishes it. The app does the recording and feeds the
/// levels (0 to 1) back, so this never touches the microphone.
public struct RecordButton: View {
    let levels: [CGFloat]
    let start: () -> Void
    let stop: () -> Void
    @State private var startedAt: Date?

    public init(levels: [CGFloat], start: @escaping () -> Void, stop: @escaping () -> Void) {
        self.levels = levels
        self.start = start
        self.stop = stop
    }

    public var body: some View {
        HStack(spacing: DS.Space.xs) {
            if let startedAt {
                HStack(spacing: DS.Space.s) {
                    LevelBars(levels: levels).frame(width: 96, height: 18)
                    Text(startedAt, style: .timer)
                        .font(DS.Typeface.small.monospacedDigit())
                        .frame(width: 34, alignment: .trailing)
                }
                .padding(.horizontal, DS.Space.s)
                .frame(height: 36)
                .glassFill(DS.Palette.textPrimary.opacity(0.06), interactive: false)
                .transition(.scale(scale: 0.6, anchor: .trailing).combined(with: .opacity))
            }
            Image(systemName: "mic.fill")
                .foregroundStyle(startedAt == nil ? DS.Palette.textPrimary : DS.Palette.accent)
                .frame(width: 36, height: 36)
                .background(
                    startedAt == nil ? DS.Palette.textPrimary.opacity(0.07) : DS.Palette.inverse,
                    in: Circle())
                .scaleEffect(startedAt == nil ? 1 : 1.12)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if startedAt == nil { begin() } }
                        .onEnded { _ in end() })
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Record")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { startedAt == nil ? begin() : end() }
        .help("Hold to record")
    }

    private func begin() {
        withAnimation(DS.Motion.flow) { startedAt = .now }
        start()
    }

    private func end() {
        guard startedAt != nil else { return }
        withAnimation(DS.Motion.flow) { startedAt = nil }
        stop()
    }
}

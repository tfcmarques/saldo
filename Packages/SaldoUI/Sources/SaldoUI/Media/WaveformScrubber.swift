import SwiftUI

/// A recording as bars. Click or drag anywhere on it to move.
public struct WaveformScrubber: View {
    let levels: [CGFloat]
    let duration: TimeInterval
    @Binding var time: TimeInterval
    @Binding var isPlaying: Bool
    @State private var isHeld = false

    public init(
        levels: [CGFloat], duration: TimeInterval, time: Binding<TimeInterval>,
        isPlaying: Binding<Bool>
    ) {
        self.levels = levels
        self.duration = duration
        _time = time
        _isPlaying = isPlaying
    }

    public var body: some View {
        HStack(spacing: DS.Space.s) {
            Button(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill") {
                isPlaying.toggle()
            }
            .labelStyle(.iconOnly).buttonStyle(.plain)
            .foregroundStyle(DS.Palette.accent)
            .frame(width: 34, height: 34)
            .background(DS.Palette.inverse, in: Circle())
            GeometryReader { geometry in
                let part = CGFloat(time / max(duration, 0.01))
                LevelBars(levels: levels, progress: part, tint: DS.Palette.textPrimary)
                    .overlay(alignment: .topLeading) {
                        if isHeld {
                            ValueFlag(text: PlayerBar.clock(time)).fixedSize()
                                .offset(x: geometry.size.width * part - 16, y: -26)
                        }
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                isHeld = true
                                let place = min(max(drag.location.x / geometry.size.width, 0), 1)
                                time = Double(place) * duration
                            }
                            .onEnded { _ in isHeld = false })
            }
            .frame(height: 30)
            .accessibilityRepresentation {
                Slider(value: $time, in: 0...max(duration, 1)) { Text("Position") }
            }
            Text(PlayerBar.clock(duration - time)).font(DS.Typeface.caption.monospacedDigit())
                .foregroundStyle(DS.Palette.textSecondary)
        }
        .padding(DS.Space.xs)
        .padding(.trailing, DS.Space.xxs)
        .glassFill(DS.Palette.textPrimary.opacity(0.06), in: Capsule(), interactive: false)
    }
}

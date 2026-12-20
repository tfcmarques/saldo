import SwiftUI

/// What is playing, in one bar that opens into the full controls.
public struct PlayerBar: View {
    let title: String
    let detail: String
    let duration: TimeInterval
    @Binding var time: TimeInterval
    @Binding var isPlaying: Bool
    var picture: Image = Image(systemName: "waveform")
    @State private var isOpen = false
    @Namespace private var space

    public init(
        title: String, detail: String, duration: TimeInterval, time: Binding<TimeInterval>,
        isPlaying: Binding<Bool>, picture: Image = Image(systemName: "waveform")
    ) {
        self.title = title
        self.detail = detail
        self.duration = duration
        _time = time
        _isPlaying = isPlaying
        self.picture = picture
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            if isOpen {
                artwork(size: 150)
                VStack(spacing: 2) {
                    Text(title).font(DS.Typeface.title3)
                    Text(detail).formHint()
                }
                SwellSlider(
                    title: "Position", value: $time, range: 0...max(duration, 1), format: Self.clock)
                HStack {
                    Text(Self.clock(time))
                    Spacer()
                    playButton
                    Spacer()
                    Text(Self.clock(duration))
                }
                .font(DS.Typeface.caption.monospacedDigit())
                .foregroundStyle(DS.Palette.textSecondary)
            } else {
                HStack(spacing: DS.Space.s) {
                    artwork(size: 36)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(title).font(DS.Typeface.bodyStrong)
                        Text(detail).formHint()
                    }
                    .lineLimit(1)
                    Spacer(minLength: 0)
                    playButton
                }
                .overlay(alignment: .bottom) {
                    ProgressBar(value: time, total: duration, tint: DS.Palette.accent)
                        .scaleEffect(y: 0.34).offset(y: 6)
                }
            }
        }
        .padding(isOpen ? DS.Space.l : DS.Space.xs)
        .frame(width: 290)
        .glassFill(
            DS.Palette.surfaceRaised, radius: isOpen ? DS.Radius.card : DS.Radius.control + 4,
            interactive: false)
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(DS.Motion.flow) { isOpen.toggle() } }
    }

    private func artwork(size: CGFloat) -> some View {
        picture
            .font(.system(size: size * 0.4)).foregroundStyle(DS.Palette.onInverse)
            .frame(width: size, height: size)
            .background(
                DS.Palette.inverse,
                in: RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
            .matchedGeometryEffect(id: "artwork", in: space)
    }

    private var playButton: some View {
        Button(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill") {
            isPlaying.toggle()
        }
        .labelStyle(.iconOnly).buttonStyle(.plain)
        .foregroundStyle(DS.Palette.accent)
        .frame(width: 34, height: 34)
        .background(DS.Palette.inverse, in: Circle())
        .contentTransition(.symbolEffect(.replace))
    }

    public static func clock(_ seconds: TimeInterval) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond))
    }
}

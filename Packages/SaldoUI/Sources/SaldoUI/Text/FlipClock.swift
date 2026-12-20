import SwiftUI

/// Time left until a date, on cards that flip.
public struct FlipClock: View {
    let target: Date

    public init(target: Date) {
        self.target = target
    }

    public var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let left = max(Int(target.timeIntervalSince(timeline.date)), 0)
            HStack(alignment: .top, spacing: DS.Space.s) {
                unit(left / 86400, "days")
                unit(left / 3600 % 24, "hours")
                unit(left / 60 % 60, "minutes")
                unit(left % 60, "seconds")
            }
            .accessibilityElement()
            .accessibilityLabel("Time left")
            .accessibilityValue(
                Duration.seconds(left).formatted(
                    .units(allowed: [.days, .hours, .minutes], width: .wide)))
        }
    }

    private func unit(_ value: Int, _ name: String) -> some View {
        VStack(spacing: DS.Space.xxs) {
            HStack(spacing: 3) {
                FlipDigit(digit: value / 10 % 10)
                FlipDigit(digit: value % 10)
            }
            Text(name).formHint()
        }
    }
}

/// One digit on a split card. The top half falls over the middle and lands as the new digit.
private struct FlipDigit: View {
    let digit: Int
    @State private var old: Int
    @State private var fall: Double = 1

    init(digit: Int) {
        self.digit = digit
        _old = State(initialValue: digit)
    }

    var body: some View {
        FlipFaces(digit: digit, old: old, fall: fall)
            .onChange(of: digit) { previous, _ in
                old = previous
                guard !DS.Motion.isReduced else { return }
                fall = 0
                withAnimation(.easeIn(duration: 0.42)) { fall = 1 }
            }
    }
}

/// Animatable, because which halves show depends on how far the fall has come in each frame.
private struct FlipFaces: View, Animatable {
    let digit: Int
    let old: Int
    /// From 0, where the old digit stands, to 1, where the new one has landed.
    var fall: Double

    nonisolated var animatableData: Double {
        get { fall }
        set { fall = newValue }
    }

    var body: some View {
        ZStack {
            half(digit, top: true)
            half(fall < 1 ? old : digit, top: false)
            if fall < 0.5 {
                half(old, top: true)
                    .rotation3DEffect(.degrees(-180 * fall), axis: (1, 0, 0), perspective: 0.4)
            } else if fall < 1 {
                half(digit, top: false)
                    .rotation3DEffect(.degrees(180 * (1 - fall)), axis: (1, 0, 0), perspective: 0.4)
            }
            Rectangle().fill(DS.Palette.background).frame(height: 1)
        }
        .frame(width: 28, height: 40)
    }

    private func half(_ digit: Int, top: Bool) -> some View {
        Text(digit, format: .number)
            .font(.system(size: 26).monospacedDigit())
            .foregroundStyle(DS.Palette.textPrimary)
            .frame(width: 28, height: 40)
            .background(DS.Palette.surface, in: RoundedRectangle(cornerRadius: 6))
            .mask(alignment: top ? .top : .bottom) { Rectangle().frame(height: 20) }
    }
}

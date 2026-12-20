import SwiftUI

/// A countdown set by turning a handle around a ring. A full turn is `limit` seconds.
public struct DialTimer: View {
    @Binding var seconds: Int
    var limit = 60
    var step = 5
    private let size: CGFloat = 148

    private var fraction: CGFloat { CGFloat(seconds) / CGFloat(limit) }

    public init(seconds: Binding<Int>, limit: Int = 60, step: Int = 5) {
        _seconds = seconds
        self.limit = limit
        self.step = step
    }

    public var body: some View {
        ZStack {
            ForEach(0..<(limit / step), id: \.self) { tick in
                Capsule().fill(DS.Palette.textMuted.opacity(0.6))
                    .frame(width: 1.5, height: 5)
                    .offset(y: -size / 2 + 18)
                    .rotationEffect(.degrees(Double(tick * step) / Double(limit) * 360))
            }
            Circle().inset(by: 5).stroke(DS.Palette.textPrimary.opacity(0.08), lineWidth: 10)
            Circle().inset(by: 5).trim(from: 0, to: fraction)
                .stroke(DS.Palette.inverse, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Circle().fill(DS.Palette.accent).frame(width: 14, height: 14)
                .offset(y: -size / 2 + 5)
                .rotationEffect(.degrees(Double(fraction) * 360))
            Text(Duration.seconds(seconds), format: .time(pattern: .minuteSecond))
                .font(DS.Typeface.figure.monospacedDigit())
                .contentTransition(.numericText(value: Double(seconds)))
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { drag in
                var angle = atan2(drag.location.x - size / 2, size / 2 - drag.location.y)
                if angle < 0 { angle += 2 * .pi }
                let raw = angle / (2 * .pi) * Double(limit)
                let next = min(Int((raw / Double(step)).rounded()) * step, limit)
                if next != seconds { withAnimation(DS.Motion.quick) { seconds = next } }
            })
        .accessibilityElement()
        .accessibilityLabel("Timer")
        .accessibilityValue("\(seconds) seconds")
        .accessibilityAdjustableAction { direction in
            seconds = min(max(seconds + (direction == .increment ? step : -step), 0), limit)
        }
    }
}

import Charts
import SwiftUI

/// A long series with a window on it: bars for the window, and the whole series underneath to
/// drag the window along.
public struct WindowedBars: View {
    let values: [Double]
    var window = 30
    var format: (Double) -> String = { $0.formatted(.number.precision(.fractionLength(0))) }
    @State private var start: Int
    @State private var dragStart: Int?

    public init(
        values: [Double], window: Int = 30,
        format: @escaping (Double) -> String = {
            $0.formatted(.number.precision(.fractionLength(0)))
        }
    ) {
        self.values = values
        self.window = min(window, values.count)
        self.format = format
        _start = State(initialValue: max(values.count - window, 0))
    }

    public var body: some View {
        let shown = Array(values[start..<min(start + window, values.count)])
        let average = shown.isEmpty ? 0 : shown.reduce(0, +) / Double(shown.count)
        VStack(alignment: .leading, spacing: DS.Space.s) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Average").formHint()
                Text(format(average)).font(DS.Typeface.figure.monospacedDigit())
                    .contentTransition(.numericText(value: average))
            }
            Chart {
                ForEach(Array(shown.enumerated()), id: \.offset) { index, value in
                    RectangleMark(
                        xStart: .value("Day", Double(index) + 0.2),
                        xEnd: .value("Day", Double(index) + 0.8),
                        yStart: .value("Value", 0), yEnd: .value("Value", value)
                    )
                    .foregroundStyle(DS.Palette.textPrimary)
                    .cornerRadius(2)
                }
                RuleMark(y: .value("Average", average))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                    .foregroundStyle(DS.Palette.accent)
            }
            .chartXScale(domain: 0...Double(window))
            .chartXAxis(.hidden)
            .chartYAxis { quietYAxis() }
            .frame(height: 120)
            overview
        }
        .animation(DS.Motion.quick, value: start)
    }

    private var overview: some View {
        GeometryReader { geometry in
            let step = geometry.size.width / CGFloat(max(values.count, 1))
            let top = max(values.max() ?? 0, 0.01)
            Canvas { context, size in
                for (index, value) in values.enumerated() {
                    let height = CGFloat(value / top) * (size.height - 10)
                    let inside = index >= start && index < start + window
                    context.fill(
                        Path(
                            CGRect(
                                x: CGFloat(index) * step, y: size.height - 5 - height,
                                width: max(step * 0.6, 0.5), height: height)),
                        with: .color(DS.Palette.textPrimary.opacity(inside ? 0.9 : 0.25)))
                }
            }
            RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous)
                .strokeBorder(DS.Palette.textPrimary.opacity(0.5), lineWidth: 1.5)
                .background(
                    DS.Palette.textPrimary.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
                .frame(width: step * CGFloat(window))
                .offset(x: step * CGFloat(start))
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(coordinateSpace: .global)
                        .onChanged { drag in
                            let from = dragStart ?? start
                            dragStart = from
                            move(to: from + Int(drag.translation.width / max(step, 0.01)))
                        }
                        .onEnded { _ in dragStart = nil })
        }
        .frame(height: 36)
        .background(
            DS.Palette.textPrimary.opacity(0.04),
            in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
        .accessibilityElement()
        .accessibilityLabel("Visible period")
        .accessibilityAdjustableAction { move(to: start + ($0 == .increment ? 7 : -7)) }
    }

    private func move(to index: Int) { start = min(max(index, 0), values.count - window) }
}

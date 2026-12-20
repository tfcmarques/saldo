import SwiftUI

/// A sheet of paper to sign with the pointer. Slow strokes are thicker, like a pen.
public struct SignatureField: View {
    @Binding var strokes: [[CGPoint]]

    public init(strokes: Binding<[[CGPoint]]>) {
        _strokes = strokes
    }

    public var body: some View {
        VStack(alignment: .trailing, spacing: DS.Space.xs) {
            Canvas { context, size in
                for stroke in strokes {
                    for (previous, point) in zip(stroke, stroke.dropFirst()) {
                        let speed = hypot(point.x - previous.x, point.y - previous.y)
                        var segment = Path()
                        segment.move(to: previous)
                        segment.addLine(to: point)
                        context.stroke(
                            segment, with: .color(DS.Palette.textPrimary),
                            style: StrokeStyle(
                                lineWidth: max(1.2, 3.4 - speed * 0.12), lineCap: .round))
                    }
                }
                var line = Path()
                line.move(to: CGPoint(x: 24, y: size.height - 30))
                line.addLine(to: CGPoint(x: size.width - 24, y: size.height - 30))
                context.stroke(line, with: .color(DS.Palette.border))
            }
            .overlay {
                if strokes.isEmpty { Text("Sign here").foregroundStyle(DS.Palette.textMuted) }
            }
            .frame(height: 140)
            .background(CardBackground())
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { drag in
                    if drag.translation == .zero { strokes.append([]) }
                    guard !strokes.isEmpty else { return }
                    strokes[strokes.count - 1].append(drag.location)
                })
            HStack(spacing: DS.Space.xs) {
                Button("Undo") { _ = strokes.popLast() }
                Button("Clear") { strokes = [] }
            }
            .buttonStyle(.pill(.secondary, compact: true))
            .disabled(strokes.isEmpty)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Signature")
        .accessibilityValue(strokes.isEmpty ? "Empty" : "Signed")
    }
}

import SwiftUI

/// Something is being worked out: dots while it starts, bars where text will land, or a label.
public struct WorkingIndicator: View {
    public enum Style { case dots, bars, label(String) }
    var style = Style.dots

    public init(style: Style = Style.dots) {
        self.style = style
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: DS.Motion.isReduced)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            switch style {
            case .dots:
                HStack(spacing: 5) {
                    ForEach(0..<3, id: \.self) { dot in
                        Circle().fill(DS.Palette.accent).frame(width: 6, height: 6)
                            .offset(y: -3 * max(0, sin(time * 5 - Double(dot) * 0.7)))
                    }
                }
                .frame(height: 14)
            case .bars:
                VStack(alignment: .leading, spacing: 7) {
                    bar(width: 220)
                    bar(width: 140)
                }
                .mask(Sweep(time: time))
            case .label(let text):
                Text(text).font(DS.Typeface.body).mask(Sweep(time: time))
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Working")
    }

    private func bar(width: CGFloat) -> some View {
        Capsule().fill(DS.Palette.textPrimary.opacity(0.35)).frame(width: width, height: 9)
    }
}

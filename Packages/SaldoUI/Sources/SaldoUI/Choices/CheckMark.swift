import SwiftUI

/// A ring that fills with ink, or a colour, while a tick draws itself.
public struct CheckMark: View {
    let isOn: Bool
    var size: CGFloat = 20
    /// The fill, with a white tick. Nil for ink.
    var tint: Color?

    public init(isOn: Bool, size: CGFloat = 20, tint: Color? = nil) {
        self.isOn = isOn
        self.size = size
        self.tint = tint
    }

    public var body: some View {
        ZStack {
            Circle().strokeBorder(DS.Palette.textMuted, lineWidth: 1.5)
            Circle().fill(tint ?? DS.Palette.inverse).scaleEffect(isOn ? 1 : 0.001)
            Tick()
                .trim(from: 0, to: isOn ? 1 : 0)
                .stroke(
                    tint == nil ? DS.Palette.onInverse : .white,
                    style: StrokeStyle(lineWidth: size * 0.1, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
        .animation(DS.Motion.flow, value: isOn)
        .accessibilityHidden(true)
    }

    private struct Tick: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.width * 0.29, y: rect.height * 0.52))
                path.addLine(to: CGPoint(x: rect.width * 0.44, y: rect.height * 0.66))
                path.addLine(to: CGPoint(x: rect.width * 0.71, y: rect.height * 0.36))
            }
        }
    }
}

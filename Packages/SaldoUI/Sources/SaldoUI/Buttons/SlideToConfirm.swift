import SwiftUI

/// Drag the handle all the way across to confirm. For moments when a click is too easy.
/// VoiceOver and the keyboard get a plain button.
public struct SlideToConfirm: View {
    let title: String
    var doneTitle = "Done"
    let action: () -> Void
    @State private var offset: CGFloat = 0
    @State private var isDone = false
    @State private var width: CGFloat = 0
    private let handle: CGFloat = 36

    private var reach: CGFloat { max(width - handle - 6, 1) }

    public init(title: String, doneTitle: String = "Done", action: @escaping () -> Void) {
        self.title = title
        self.doneTitle = doneTitle
        self.action = action
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            Text(isDone ? doneTitle : title)
                .font(DS.Typeface.bodyStrong)
                .foregroundStyle(isDone ? DS.Palette.onInverse : DS.Palette.textSecondary)
                .frame(maxWidth: .infinity)
                .opacity(isDone ? 1 : 1 - offset / reach)
            Image(systemName: isDone ? "checkmark" : "arrow.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isDone ? DS.Palette.inverse : DS.Palette.accent)
                .frame(width: handle, height: handle)
                .background(
                    isDone ? DS.Palette.onInverse : DS.Palette.inverse,
                    in: RoundedRectangle(cornerRadius: DS.Radius.control - 2, style: .continuous))
                .padding(3)
                .offset(x: offset)
                .gesture(drag)
        }
        .frame(height: handle + 6)
        .background(alignment: .leading) {
            // Ink follows the handle, so the track shows how far is left.
            RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                .fill(DS.Palette.inverse.opacity(isDone ? 1 : 0.14))
                .frame(width: isDone ? width : offset + handle + 6)
        }
        .glassFill(DS.Palette.textPrimary.opacity(0.06), interactive: false)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .focusable(interactions: .activate)
        .onKeyPress(.return) { finish(); return .handled }
        .accessibilityRepresentation { Button(title, action: finish) }
    }

    private var drag: some Gesture {
        DragGesture()
            .onChanged { if !isDone { offset = min(max($0.translation.width, 0), reach) } }
            .onEnded { _ in
                if offset > reach * 0.92 { finish() } else {
                    withAnimation(DS.Motion.flow) { offset = 0 }
                }
            }
    }

    private func finish() {
        guard !isDone else { return }
        withAnimation(DS.Motion.flow) { (offset, isDone) = (reach, true) }
        action()
    }
}

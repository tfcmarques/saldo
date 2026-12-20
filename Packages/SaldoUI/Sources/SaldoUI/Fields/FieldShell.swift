import SwiftUI

/// The shared shell of every text field here: glass, with an ink ring while it has focus.
struct FieldShell: ViewModifier {
    let isFocused: Bool
    var isWrong = false

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, DS.Space.s)
            .glassFill(DS.Palette.textPrimary.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    .strokeBorder(
                        isWrong ? DS.Palette.danger : isFocused ? DS.Palette.textPrimary : .clear,
                        lineWidth: 1.5)
            )
            .animation(DS.Motion.quick, value: isFocused)
    }
}

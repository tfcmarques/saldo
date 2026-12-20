import SwiftUI

/// Search field with a magnifying glass, a clear button and an ink focus ring.
public struct SearchField: View {
    let prompt: String
    @Binding var text: String
    var focus: FocusState<Bool>.Binding

    public init(prompt: String, text: Binding<String>, focus: FocusState<Bool>.Binding) {
        self.prompt = prompt
        _text = text
        self.focus = focus
    }

    public var body: some View {
        HStack(spacing: DS.Space.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DS.Palette.textMuted)
            TextField(prompt, text: $text, prompt: Text(""))
                .textFieldStyle(.plain)
                .tint(DS.Palette.accent)
                .focused(focus)
                .fieldPrompt(prompt, isShown: text.isEmpty)
            if !text.isEmpty {
                Button("Clear search", systemImage: "xmark.circle.fill") { text = "" }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(DS.Palette.textMuted)
            }
        }
        .font(DS.Typeface.small)
        .padding(.vertical, 9)
        .frame(width: 216)
        .modifier(FieldShell(isFocused: focus.wrappedValue))
    }
}

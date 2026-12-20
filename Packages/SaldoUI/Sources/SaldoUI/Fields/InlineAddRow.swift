import SwiftUI

/// The last row of a list, which becomes a field when clicked. Return adds and keeps going;
/// Return on nothing, or Escape, puts it away.
public struct InlineAddRow: View {
    let title: String
    let add: (String) -> Void
    @State private var draft = ""
    @State private var isAdding = false
    @FocusState private var isFocused: Bool

    public init(title: String, add: @escaping (String) -> Void) {
        self.title = title
        self.add = add
    }

    public var body: some View {
        HStack(spacing: DS.Space.s) {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(isAdding ? DS.Palette.accent : DS.Palette.textSecondary)
                .frame(width: 20)
            if isAdding {
                TextField(title, text: $draft, prompt: Text(""))
                    .textFieldStyle(.plain)
                    .fieldPrompt(title, isShown: draft.isEmpty)
                    .tint(DS.Palette.accent)
                    .focused($isFocused)
                    .onSubmit(submit)
                    .onExitCommand(perform: close)
                    .onAppear { isFocused = true }
            } else {
                Text(title).foregroundStyle(DS.Palette.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .frame(height: 32)
        .contentShape(Rectangle())
        .onTapGesture { isAdding = true }
        .accessibilityAddTraits(isAdding ? [] : .isButton)
    }

    private func submit() {
        let name = draft.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return close() }
        withAnimation(DS.Motion.flow) { add(name) }
        draft = ""
        isFocused = true
    }

    private func close() { (draft, isAdding) = ("", false) }
}

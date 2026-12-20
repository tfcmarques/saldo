import SwiftUI

/// A pill that grows into a small form for capturing one thing, with optional chips.
public struct QuickCapture: View {
    let title: String
    let prompt: String
    let chips: [String]
    let save: (String, Set<String>) -> Void
    @State private var isOpen = false
    @State private var draft = ""
    @State private var chosen: Set<String> = []
    @FocusState private var isFocused: Bool

    public init(
        title: String, prompt: String, chips: [String],
        save: @escaping (String, Set<String>) -> Void
    ) {
        self.title = title
        self.prompt = prompt
        self.chips = chips
        self.save = save
    }

    public var body: some View {
        Group {
            if isOpen {
                VStack(alignment: .leading, spacing: DS.Space.s) {
                    HStack {
                        TextField(prompt, text: $draft, prompt: Text(""))
                            .textFieldStyle(.plain)
                            .fieldPrompt(prompt, isShown: draft.isEmpty)
                            .font(DS.Typeface.title3)
                            .tint(DS.Palette.accent)
                            .focused($isFocused)
                            .onSubmit(finish)
                        Button("Close", systemImage: "xmark", action: close).buttonStyle(.icon)
                    }
                    ChipGroup(
                        chips: chips.map { .init(value: $0, title: $0) }, selection: $chosen)
                    if !draft.isEmpty {
                        Button("Save", action: finish)
                            .buttonStyle(.pill(.primary, compact: true))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .transition(.scale(scale: 0.6, anchor: .trailing).combined(with: .opacity))
                    }
                }
                .padding(DS.Space.m)
                .frame(width: 300)
                .glassFill(DS.Palette.surfaceRaised, radius: DS.Radius.card, interactive: false)
                .onAppear { isFocused = true }
                .onExitCommand(perform: close)
                .transition(.scale(scale: 0.7, anchor: .topLeading).combined(with: .opacity))
            } else {
                Button(title, systemImage: "plus") {
                    withAnimation(DS.Motion.flow) { isOpen = true }
                }
                .buttonStyle(.pill(.primary))
                .transition(.opacity)
            }
        }
        .animation(DS.Motion.flow, value: draft.isEmpty)
    }

    private func finish() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        save(text, chosen)
        close()
    }

    private func close() {
        withAnimation(DS.Motion.flow) { (isOpen, draft, chosen) = (false, "", []) }
    }
}

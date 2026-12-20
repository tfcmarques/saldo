import SwiftUI

/// Search that stays out of the way until it is asked for.
public struct RevealingSearch: View {
    let prompt: String
    @Binding var text: String
    @State private var isOpen = false
    @FocusState private var isFocused: Bool

    public init(prompt: String, text: Binding<String>) {
        self.prompt = prompt
        _text = text
    }

    public var body: some View {
        HStack(spacing: DS.Space.xs) {
            if isOpen {
                SearchField(prompt: prompt, text: $text, focus: $isFocused)
                    .onExitCommand(perform: close)
                    .transition(.scale(scale: 0.3, anchor: .leading).combined(with: .opacity))
                Button("Cancel", action: close).buttonStyle(.pill(.tertiary, compact: true))
            } else {
                Button("Search", systemImage: "magnifyingglass") {
                    withAnimation(DS.Motion.flow) { isOpen = true }
                    isFocused = true
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.icon)
                .help(prompt)
            }
        }
    }

    private func close() {
        text = ""
        withAnimation(DS.Motion.flow) { isOpen = false }
    }
}

import SwiftUI

/// Things to ask, arriving one after another. Picking one clears the rest.
public struct SuggestionChips: View {
    public struct Suggestion: Identifiable {
        public let title: String
        public let systemImage: String

        public init(title: String, systemImage: String) {
            self.title = title
            self.systemImage = systemImage
        }

        public var id: String { title }
    }

    let suggestions: [Suggestion]
    let pick: (String) -> Void
    @State private var isShown = false
    @State private var picked: String?

    public init(suggestions: [Suggestion], pick: @escaping (String) -> Void) {
        self.suggestions = suggestions
        self.pick = pick
    }

    public var body: some View {
        FlowLayout {
            ForEach(Array(suggestions.enumerated()), id: \.element.id) { index, suggestion in
                Button(suggestion.title, systemImage: suggestion.systemImage) {
                    withAnimation(DS.Motion.flow) { picked = suggestion.id }
                    pick(suggestion.title)
                }
                .buttonStyle(.pill(.secondary, compact: true))
                .opacity(isShown && picked == nil ? 1 : 0)
                .offset(y: isShown ? 0 : 10)
                .scaleEffect(picked == nil ? 1 : 0.8)
                .animation(DS.Motion.flow.delay(Double(index) * 0.05), value: isShown)
            }
        }
        .allowsHitTesting(picked == nil)
        .onAppear { isShown = true }
        .onChange(of: suggestions.map(\.id)) { picked = nil }
    }
}

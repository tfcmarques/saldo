import SwiftUI

/// A field that suggests as you type. Arrow keys move, Return picks.
public struct SuggestField: View {
    let title: String
    @Binding var text: String
    let suggestions: (String) -> [String]
    @State private var highlighted = 0
    @State private var isPicked = false
    @FocusState private var isFocused: Bool

    public init(title: String, text: Binding<String>, suggestions: @escaping (String) -> [String]) {
        self.title = title
        _text = text
        self.suggestions = suggestions
    }

    private var matches: [String] {
        guard isFocused, !isPicked, !text.isEmpty else { return [] }
        return Array(suggestions(text).prefix(5))
    }

    public var body: some View {
        let matches = matches
        VStack(alignment: .leading, spacing: DS.Space.xxs) {
            TextField(title, text: $text, prompt: Text(""))
                .textFieldStyle(.plain)
                .fieldPrompt(title, isShown: text.isEmpty)
                .tint(DS.Palette.accent)
                .focused($isFocused)
                .frame(height: 36)
                .modifier(FieldShell(isFocused: isFocused))
                .onKeyPress(.downArrow) { move(1, in: matches) }
                .onKeyPress(.upArrow) { move(-1, in: matches) }
                .onSubmit { if matches.indices.contains(highlighted) { pick(matches[highlighted]) } }
            if !matches.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(matches.enumerated()), id: \.element) { index, match in
                        Button {
                            pick(match)
                        } label: {
                            HighlightedText(match)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, DS.Space.s)
                                .frame(height: 28)
                                .background(
                                    DS.Palette.textPrimary.opacity(index == highlighted ? 0.08 : 0),
                                    in: RoundedRectangle(
                                        cornerRadius: DS.Radius.small, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .onHover { if $0 { highlighted = index } }
                    }
                }
                .environment(\.searchTerm, text)
                .padding(DS.Space.xxs)
                .glassFill(DS.Palette.surfaceRaised, interactive: false)
                .transition(.offset(y: -6).combined(with: .opacity))
            }
        }
        .animation(DS.Motion.quick, value: matches)
        .onChange(of: text) { old, new in
            highlighted = 0
            if old != new, isPicked, !suggestions(new).contains(new) { isPicked = false }
        }
    }

    private func move(_ step: Int, in matches: [String]) -> KeyPress.Result {
        guard !matches.isEmpty else { return .ignored }
        highlighted = (highlighted + step + matches.count) % matches.count
        return .handled
    }

    private func pick(_ match: String) {
        isPicked = true
        text = match
    }
}

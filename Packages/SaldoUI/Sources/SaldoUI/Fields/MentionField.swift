import SwiftUI

/// A message field that offers people after an @.
public struct MentionField: View {
    let title: String
    @Binding var text: String
    let people: [String]
    @FocusState private var isFocused: Bool

    public init(title: String, text: Binding<String>, people: [String]) {
        self.title = title
        _text = text
        self.people = people
    }

    /// What is typed after the last @, while it could still be a name.
    private var query: String? {
        guard let at = text.lastIndex(of: "@") else { return nil }
        let typed = String(text[text.index(after: at)...])
        return typed.count < 24 && !typed.hasSuffix(" ") ? typed : nil
    }

    private var matches: [String] {
        guard isFocused, let query else { return [] }
        return people.filter { query.isEmpty || $0.localizedCaseInsensitiveContains(query) }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xxs) {
            if !matches.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(matches.prefix(4), id: \.self) { name in
                        Button {
                            guard let at = text.lastIndex(of: "@") else { return }
                            text = text[..<at] + "@\(name) "
                        } label: {
                            HStack(spacing: DS.Space.xs) {
                                Avatar(name: name, size: 22)
                                HighlightedText(name)
                                Spacer()
                            }
                            .padding(DS.Space.xxs)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .environment(\.searchTerm, query ?? "")
                .padding(DS.Space.xxs)
                .glassFill(DS.Palette.surfaceRaised, interactive: false)
                .transition(.offset(y: 6).combined(with: .opacity))
            }
            TextField(title, text: $text, prompt: Text(""))
                .textFieldStyle(.plain)
                .fieldPrompt(title, isShown: text.isEmpty)
                .tint(DS.Palette.accent)
                .focused($isFocused)
                .frame(height: 36)
                .modifier(FieldShell(isFocused: isFocused))
        }
        .animation(DS.Motion.quick, value: matches)
    }
}

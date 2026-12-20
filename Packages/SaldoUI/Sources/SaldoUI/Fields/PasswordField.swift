import SwiftUI

/// A password with a button to show it, and its rules ticking off as they are met.
public struct PasswordField: View {
    public struct Rule: Identifiable {
        public let title: String
        public let isMet: (String) -> Bool

        public init(title: String, isMet: @escaping (String) -> Bool) {
            self.title = title
            self.isMet = isMet
        }

        public var id: String { title }
    }

    let title: String
    @Binding var text: String
    var rules: [Rule] = []
    @State private var isShown = false
    @FocusState private var focus: Field?

    private enum Field { case hidden, shown }

    public init(title: String, text: Binding<String>, rules: [Rule] = []) {
        self.title = title
        _text = text
        self.rules = rules
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            HStack(spacing: DS.Space.xs) {
                Group {
                    if isShown {
                        TextField(title, text: $text, prompt: Text("")).focused($focus, equals: .shown)
                    } else {
                        SecureField(title, text: $text, prompt: Text("")).focused($focus, equals: .hidden)
                    }
                }
                .textFieldStyle(.plain)
                .fieldPrompt(title, isShown: text.isEmpty)
                .tint(DS.Palette.accent)
                Button(isShown ? "Hide" : "Show", systemImage: isShown ? "eye.slash" : "eye") {
                    let hadFocus = focus != nil
                    isShown.toggle()
                    if hadFocus { focus = isShown ? .shown : .hidden }
                }
                .buttonStyle(.icon)
                .help(isShown ? "Hide the password" : "Show the password")
            }
            .frame(height: 38)
            .modifier(FieldShell(isFocused: focus != nil))
            ForEach(rules) { rule in
                let isMet = rule.isMet(text)
                HStack(spacing: 6) {
                    CheckMark(isOn: isMet, size: 14)
                    Text(rule.title).formHint()
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(isMet ? "Met" : "Not met")
            }
        }
    }
}

import SwiftUI

/// A text field whose label moves up out of the way once it is used. Problems only show after
/// leaving the field, so nobody is corrected mid-word.
public struct FloatingField: View {
    let title: String
    @Binding var text: String
    var systemImage: String?
    var hint = ""
    var limit: Int?
    /// Says what is wrong, or nil when the text is fine.
    var problem: (String) -> String? = { _ in nil }
    @FocusState private var isFocused: Bool
    @State private var wasLeft = false

    private var message: String? { wasLeft && !isFocused ? problem(text) : nil }
    private var isRaised: Bool { isFocused || !text.isEmpty }

    public init(
        title: String, text: Binding<String>, systemImage: String? = nil, hint: String = "",
        limit: Int? = nil, problem: @escaping (String) -> String? = { _ in nil }
    ) {
        self.title = title
        _text = text
        self.systemImage = systemImage
        self.hint = hint
        self.limit = limit
        self.problem = problem
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xxs) {
            HStack(spacing: DS.Space.xs) {
                if let systemImage {
                    Image(systemName: systemImage).foregroundStyle(DS.Palette.textSecondary)
                }
                ZStack(alignment: .leading) {
                    Text(title)
                        .font(isRaised ? DS.Typeface.caption : DS.Typeface.body)
                        .foregroundStyle(DS.Palette.textSecondary)
                        .offset(y: isRaised ? -10 : 0)
                        .accessibilityHidden(true)
                    TextField(title, text: $text, prompt: Text(""))
                        .textFieldStyle(.plain)
                        .labelsHidden()
                        .focused($isFocused)
                        .tint(DS.Palette.accent)
                        .offset(y: isRaised ? 7 : 0)
                }
                if isFocused, !text.isEmpty {
                    Button("Clear \(title)", systemImage: "xmark") { text = "" }
                        .buttonStyle(.icon)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(height: 46)
            .modifier(FieldShell(isFocused: isFocused, isWrong: message != nil))
            .contentShape(Rectangle())
            .onTapGesture { isFocused = true }
            HStack {
                Text(message ?? hint)
                    .font(DS.Typeface.caption)
                    .foregroundStyle(message == nil ? DS.Palette.textSecondary : DS.Palette.danger)
                Spacer()
                if let limit {
                    Text("\(text.count) of \(limit)")
                        .font(DS.Typeface.caption.monospacedDigit())
                        .foregroundStyle(
                            text.count >= limit ? DS.Palette.danger : DS.Palette.textMuted)
                }
            }
        }
        .animation(DS.Motion.flow, value: isRaised)
        .onChange(of: isFocused) { _, focused in if !focused { wasLeft = true } }
        .onChange(of: text) { if let limit, text.count > limit { text = String(text.prefix(limit)) } }
    }
}

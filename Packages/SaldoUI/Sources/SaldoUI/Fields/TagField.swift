import SwiftUI

/// Words that become chips on Return or a comma. Backspace in the empty field takes the last.
public struct TagField: View {
    let title: String
    @Binding var tags: [String]
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    public init(title: String, tags: Binding<[String]>) {
        self.title = title
        _tags = tags
    }

    public var body: some View {
        FlowLayout(spacing: 6) {
            ForEach(tags, id: \.self) { tag in
                HStack(spacing: 4) {
                    Text(tag).font(DS.Typeface.small.weight(.medium))
                    Button("Remove \(tag)", systemImage: "xmark") {
                        withAnimation(DS.Motion.flow) { tags.removeAll { $0 == tag } }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(DS.Palette.textMuted)
                }
                .padding(.horizontal, DS.Space.xs)
                .frame(height: 24)
                .background(
                    DS.Palette.textPrimary.opacity(0.09),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
            TextField(title, text: $draft, prompt: Text(""))
                .textFieldStyle(.plain)
                .fieldPrompt(title, isShown: tags.isEmpty && draft.isEmpty)
                .tint(DS.Palette.accent)
                .focused($isFocused)
                .frame(width: 110, height: 24)
                .onSubmit(commit)
                .onChange(of: draft) { if draft.contains(",") { commit() } }
                .onKeyPress(.delete) {
                    guard draft.isEmpty, !tags.isEmpty else { return .ignored }
                    withAnimation(DS.Motion.flow) { _ = tags.removeLast() }
                    return .handled
                }
        }
        .padding(.vertical, DS.Space.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(FieldShell(isFocused: isFocused))
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }

    private func commit() {
        let new = draft.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        withAnimation(DS.Motion.flow) {
            for tag in new
            where !tags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) {
                tags.append(tag)
            }
        }
        draft = ""
        isFocused = true
    }
}

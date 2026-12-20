import SwiftUI

/// Something to do: a check, a title that strikes through, and an optional label.
public struct CheckRow: View {
    let title: String
    var detail = ""
    var label: String?
    @Binding var isDone: Bool

    public init(title: String, detail: String = "", label: String? = nil, isDone: Binding<Bool>) {
        self.title = title
        self.detail = detail
        self.label = label
        _isDone = isDone
    }

    public var body: some View {
        Button {
            withAnimation(DS.Motion.flow) { isDone.toggle() }
        } label: {
            HStack(spacing: DS.Space.s) {
                CheckMark(isOn: isDone)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(DS.Typeface.bodyStrong)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? DS.Palette.textMuted : DS.Palette.textPrimary)
                    if !detail.isEmpty, !isDone { Text(detail).formHint() }
                }
                Spacer(minLength: 0)
                if let label, !isDone { StatusBadge(text: label, tone: .warning) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isDone ? "Done" : "Not done")
    }
}
